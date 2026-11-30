## MCP Client (Model Context Protocol)
## ===================================
## Permet d'intégrer dynamiquement n'importe quel serveur MCP (Anthropic standard)
## comme outils natifs dans le NimAgent (sans écrire de wrappers manuels !).

import std/[json, osproc, streams, asyncdispatch, tables, strutils, stringtabs]
import ./registry
import ./permissions
import ../runtime/trace

type
  McpMessage = object
    data: string
    isStderr: bool
    isExit: bool

  McpClient* = ref object
    process: Process
    channel: ptr Channel[McpMessage]
    reqIdCounter: int
    pendingRequests: Table[int, Future[JsonNode]]
    serverName: string
    initialized: bool
    stderrLog: seq[string]

proc mcpStdoutReaderThread(args: tuple[p: Process, chan: ptr Channel[McpMessage]]) {.thread.} =
  let outStream = args.p.outputStream
  while args.p.running():
    try:
      let line = outStream.readLine()
      if line.len > 0:
        args.chan[].send(McpMessage(data: line, isStderr: false, isExit: false))
    except IOError, EOFError:
      break
  args.chan[].send(McpMessage(data: "", isStderr: false, isExit: true))

proc mcpStderrReaderThread(args: tuple[p: Process, chan: ptr Channel[McpMessage]]) {.thread.} =
  let errStream = args.p.errorStream
  while args.p.running():
    try:
      let line = errStream.readLine()
      if line.len > 0:
        args.chan[].send(McpMessage(data: line, isStderr: true, isExit: false))
    except IOError, EOFError:
      break

proc newMcpClient*(serverName: string, cmd: string, args: seq[string], env: StringTableRef = nil): McpClient =
  ## Démarre un serveur MCP via un sous-processus et crée les canaux de communication (stdio).
  ## Strict MCP Spec: stdout is for JSON-RPC, stderr is for logs (we DO NOT merge them).
  let p = startProcess(cmd, args = args, env = env, options = {poUsePath})
  let chan = cast[ptr Channel[McpMessage]](allocShared0(sizeof(Channel[McpMessage])))
  chan[].open()
  
  result = McpClient(
    process: p,
    channel: chan,
    reqIdCounter: 1,
    pendingRequests: initTable[int, Future[JsonNode]](),
    serverName: serverName,
    initialized: false,
    stderrLog: @[]
  )
  
  var thrOut, thrErr: Thread[tuple[p: Process, chan: ptr Channel[McpMessage]]]
  createThread(thrOut, mcpStdoutReaderThread, (p, chan))
  createThread(thrErr, mcpStderrReaderThread, (p, chan))

proc pollMcp*(client: McpClient) =
  ## Vide la file d'attente des messages reçus du serveur MCP et résout les promesses en attente.
  while true:
    let (dataAvailable, msg) = client.channel[].tryRecv()
    if not dataAvailable: break
    if msg.isExit: continue
    
    if msg.isStderr:
      client.stderrLog.add(msg.data)
      if client.stderrLog.len > 50: # Keep only last 50 lines
        client.stderrLog.delete(0)
      continue
    
    try:
      let j = parseJson(msg.data)
      if j.hasKey("id"):
        let id = j["id"].getInt()
        if client.pendingRequests.hasKey(id):
          client.pendingRequests[id].complete(j)
          client.pendingRequests.del(id)
    except CatchableError as e:
      # If the payload couldn't be parsed, log it to avoid silent hanging
      client.stderrLog.add("JSON Parse Error (" & e.msg & ") on stdout: " & msg.data)

proc sendRequest*(client: McpClient, methodStr: string, params: JsonNode = newJObject()): Future[JsonNode] {.async.} =
  let id = client.reqIdCounter
  client.reqIdCounter += 1
  
  let req = %*{
    "jsonrpc": "2.0",
    "id": id,
    "method": methodStr,
    "params": params
  }
  
  let fut = newFuture[JsonNode]("sendRequest")
  client.pendingRequests[id] = fut
  
  # Envoi via stdin au serveur
  client.process.inputStream.writeLine($req)
  client.process.inputStream.flush()
  
  import std/times
  let startTime = epochTime()
  
  # Polling asynchrone non-bloquant pour la réponse
  while not fut.finished:
    client.pollMcp()
    if fut.finished: break
    
    if epochTime() - startTime > 60.0:
      raise newException(CatchableError, "MCP Server '" & client.serverName & "' timed out after 60s.\nLast Stderr logs:\n" & client.stderrLog.join("\n"))
      
    await sleepAsync(10)
    if not client.process.running():
      raise newException(CatchableError, "MCP Server '" & client.serverName & "' crashed or exited.\nLast Stderr logs:\n" & client.stderrLog.join("\n"))
      
  let res = fut.read()
  if res.hasKey("error"):
    raise newException(CatchableError, "MCP Error: " & $res["error"])
  return res["result"]

proc initialize*(client: McpClient) {.async.} =
  if client.initialized: return
  
  let initParams = %*{
    "protocolVersion": "2024-11-05",
    "clientInfo": {
      "name": "nimagent_lib",
      "version": "1.0.0"
    },
    "capabilities": {
      "roots": {"listChanged": false},
      "sampling": {}
    }
  }
  
  let initResult = await client.sendRequest("initialize", initParams)
  if initResult.hasKey("error"):
    traceError("mcp_client", "initialize failed: " & $initResult["error"])
  
  # Notification obligatoire post-initialisation
  let notif = %*{
    "jsonrpc": "2.0",
    "method": "notifications/initialized",
    "params": {}
  }
  client.process.inputStream.writeLine($notif)
  client.process.inputStream.flush()
  client.initialized = true

proc registerMcpTools*(registry: ToolRegistry, serverName: string, cmd: string, args: seq[string], env: StringTableRef = nil) {.async.} =
  ## Connecte un serveur MCP, liste ses outils, et les instancie dynamiquement dans le registre de l'agent.
  let client = newMcpClient(serverName, cmd, args, env)
  await client.initialize()
  
  let toolsList = await client.sendRequest("tools/list")
  if toolsList.hasKey("tools"):
    var count = 0
    for t in toolsList["tools"]:
      let toolName = t["name"].getStr()
      let toolDesc = if t.hasKey("description"): t["description"].getStr() else: "Outil MCP " & toolName
      let toolSchema = t["inputSchema"]
      
      let safeName = serverName & "_" & toolName
      
      let dynamicTool = Tool(
        name: safeName,
        description: "[MCP] " & toolDesc,
        schema: toolSchema,
        permissions: {tpDangerous, tpRequiresConfirmation}, # Les outils MCP externes sont dangereux par défaut
        action: proc(callArgs: JsonNode): Future[ToolResult] {.async, closure.} =
          let callParams = %*{
            "name": toolName,
            "arguments": callArgs
          }
          try:
            let callRes = await client.sendRequest("tools/call", callParams)
            if callRes.hasKey("content") and callRes["content"].kind == JArray and callRes["content"].len > 0:
              let txt = callRes["content"][0]["text"].getStr()
              let isError = callRes.hasKey("isError") and callRes["isError"].getBool(false)
              let status = if isError: tsError else: tsSuccess
              return ToolResult(status: status, data: txt, metadata: nil)
            return ToolResult(status: tsSuccess, data: $callRes, metadata: nil)
          except CatchableError as e:
            return ToolResult(status: tsError, data: "MCP Call Error: " & e.msg, metadata: nil)
      )
      
      registry.register(dynamicTool)
      count += 1
      
    echo "🔌 [MCP] Serveur '", serverName, "' connecté. ", count, " outil(s) enregistré(s) !"
