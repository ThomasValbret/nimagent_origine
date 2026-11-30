## nimagent Gateway — HTTP API for cross-language agent control
##
## Endpoints:
##   POST /agent/chat       {provider, model, prompt, apiKey?} → {response}
##   POST /agent/run        {provider, model, prompt, tools[], config?} → {response, steps}
##   POST /tools/list       {} → [{name, description, schema}]
##   POST /tools/register   {name, description, schema, code?} → {toolId}
##   POST /tools/call       {toolId, args} → {result}
##   GET  /health           → {status, uptime}
##
## IMPORTANT: This module REQUIRES --threads:off (single-threaded mode)
##   nim c --threads:off -r src/gateway/server.nim
##
## The HTTP server requires gcsafe callbacks but agent internals are not gcsafe.
## Single-threaded execution makes this safe while satisfying the compiler.

import ../utils/async_compat
import ../utils/json_compat
import ../agent
import ../providers/base
import ../providers/openai_compatible
import ../providers/ollama
import ../tools/registry
import ../tools/builtin/calculator
import ../tools/builtin/time
import std/[asynchttpserver, json, strutils, tables, times]

type
  GatewayState = ref object
    agents: Table[string, Agent]
    tools: ToolRegistry
    startTime: float

# Global state for single-threaded operation
# This is safe because the module must run with --threads:off
var gatewayState*: GatewayState = nil

proc initGatewayState() =
  gatewayState = GatewayState(
    agents: initTable[string, Agent](),
    tools: newToolRegistry(),
    startTime: epochTime()
  )
  # Register builtin tools
  gatewayState.tools.register(calculatorTool())
  gatewayState.tools.register(timeNowTool())
  # TODO: workspaceListTool requires gcsafe audit
  # gatewayState.tools.register(workspaceListTool())

proc makeProvider(req: JsonNode): LLMProvider =
  ## Factory: create provider from JSON request.
  let kind = req["provider"].getStr("openai")
  let model = req["model"].getStr("gpt-4o-mini")
  let apiKey = req.getOrDefault("apiKey").getStr("")
  case kind:
  of "openai": return newOpenAIProvider(apiKey, model)
  of "ollama": return newOllamaProvider(model = model)
  else: return newOpenAIProvider(apiKey, model)

proc handleChat(req: JsonNode): Future[JsonNode] {.async.} =
  ## POST /agent/chat — simple chat with no tools.
  let provider = makeProvider(req)
  let agent = newAgent("gateway", provider)
  let prompt = req["prompt"].getStr("")
  let response = await agent.chat(prompt)
  return %*{"response": response}

proc handleRun(req: JsonNode): Future[JsonNode] {.async.} =
  ## POST /agent/run — full ReAct with tools.
  let provider = makeProvider(req)
  let agent = newAgent("gateway", provider)
  let prompt = req["prompt"].getStr("")
  let response = await agent.run(prompt)
  return %*{"response": response}

proc handleListTools(): JsonNode =
  ## POST /tools/list
  var arr = newJArray()
  for name, tool in gatewayState.tools.tools:
    arr.add(%*{
      "name": tool.name,
      "description": tool.description,
      "schema": tool.schema
    })
  return %*{"tools": arr}

proc handleHealth(): JsonNode =
  ## GET /health
  return %*{
    "status": "ok",
    "uptime": epochTime() - gatewayState.startTime,
    "agents_active": gatewayState.agents.len,
    "tools_registered": gatewayState.tools.tools.len
  }

proc dispatch(path: string, body: JsonNode): Future[JsonNode] {.async.} =
  ## Route dispatch.
  case path:
  of "/agent/chat": return await handleChat(body)
  of "/agent/run": return await handleRun(body)
  of "/tools/list": return handleListTools()
  of "/health": return handleHealth()
  else: return %*{"error": "Unknown endpoint", "path": path}

proc startGateway*(port: int = 8765) {.async.} =
  ## Starts the gateway server.
  ## 
  ## IMPORTANT: Must be compiled with --threads:off
  initGatewayState()
  
  var server = newAsyncHttpServer()
  
  # Handler for HTTP requests. Marked gcsafe for asynchttpserver API compatibility.
  # Safe because module runs single-threaded with --threads:off.
  proc handler(req: Request) {.async, gcsafe.} =
    var body = newJObject()
    if req.body.len > 0:
      try: body = parseJson(req.body)
      except CatchableError as e:
        echo "[GATEWAY] JSON parse error: " & e.msg
    {.cast(gcsafe).}:
      let resp = await dispatch(req.url.path, body)
      await req.respond(Http200, $resp,
        newHttpHeaders([("Content-Type", "application/json")]))

  server.listen(Port(port))
  echo "[GATEWAY] nimagent gateway listening on http://localhost:" & $port
  echo "[GATEWAY] WARNING: Running in single-threaded mode (--threads:off required)"
  asyncCheck server.serve(Port(port), handler)

when isMainModule:
  static:
    when compileOption("threads"):
      {.error: "This module requires --threads:off. Compile with: nim c --threads:off -r src/gateway/server.nim".}
  waitFor startGateway()