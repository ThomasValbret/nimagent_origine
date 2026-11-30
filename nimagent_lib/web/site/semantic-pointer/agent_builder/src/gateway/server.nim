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
## Launch: nim c --threads:off -r src/gateway/server.nim
## Note: --threads:off required because agent.run uses trace globals (single-threaded async only).

import ../utils/async_compat
import ../utils/json_compat
import ../agent
import ../providers/base
import ../providers/openai_compatible
import ../providers/ollama
import ../tools/registry
import ../tools/builtin/calculator
import ../tools/builtin/time
import ../tools/builtin/workspace
import std/[asynchttpserver, json, strutils, tables, times]

type
  GatewayState = ref object
    agents: Table[string, Agent]
    tools: ToolRegistry
    startTime: float

proc newGatewayState(): GatewayState =
  GatewayState(
    agents: initTable[string, Agent](),
    tools: newToolRegistry(),
    startTime: epochTime()
  )

proc makeProvider(req: JsonNode): LLMProvider =
  ## Factory: create provider from JSON request.
  let kind = req["provider"].getStr("openai")
  let model = req["model"].getStr("gpt-4o-mini")
  let apiKey = req.getOrDefault("apiKey").getStr("")
  case kind:
  of "openai": return newOpenAIProvider(apiKey, model)
  of "ollama": return newOllamaProvider(model = model)
  else: return newOpenAIProvider(apiKey, model)

proc handleChat(state: GatewayState, req: JsonNode): Future[JsonNode] {.async, gcsafe.} =
  ## POST /agent/chat — simple chat with no tools.
  let provider = makeProvider(req)
  let agent = newAgent("gateway", provider)
  let prompt = req["prompt"].getStr("")
  let response = await agent.chat(prompt)
  return %*{"response": response}

proc handleRun(state: GatewayState, req: JsonNode): Future[JsonNode] {.async, gcsafe.} =
  ## POST /agent/run — full ReAct with tools.
  let provider = makeProvider(req)
  let agent = newAgent("gateway", provider)
  # Register tools if specified
  if req.hasKey("tools"):
    for t in req["tools"]:
      # TODO: lookup by name from state.tools
      discard
  let prompt = req["prompt"].getStr("")
  let response = await agent.run(prompt)
  return %*{"response": response}

proc handleListTools(state: GatewayState): JsonNode {.gcsafe.} =
  ## POST /tools/list
  var arr = newJArray()
  for name, tool in state.tools.tools:
    arr.add(%*{
      "name": tool.name,
      "description": tool.description,
      "schema": tool.schema
    })
  return %*{"tools": arr}

proc handleHealth(state: GatewayState): JsonNode {.gcsafe.} =
  ## GET /health
  return %*{
    "status": "ok",
    "uptime": epochTime() - state.startTime,
    "agents_active": state.agents.len,
    "tools_registered": state.tools.tools.len
  }

proc dispatch(state: GatewayState, path: string, body: JsonNode): Future[JsonNode] {.async, gcsafe.} =
  ## Route dispatch.
  case path:
  of "/agent/chat": return await handleChat(state, body)
  of "/agent/run": return await handleRun(state, body)
  of "/tools/list": return handleListTools(state)
  of "/health": return handleHealth(state)
  else: return %*{"error": "Unknown endpoint", "path": path}

proc startGateway*(port: int = 8765) {.async.} =
  ## Starts the gateway server.
  let state = newGatewayState()
  # Pre-register builtin tools
  state.tools.register(calculatorTool())
  state.tools.register(timeNowTool())
  state.tools.register(workspaceListTool())

  var server = newAsyncHttpServer()
  proc handler(req: Request) {.async, gcsafe.} =
    var body = newJObject()
    if req.body.len > 0:
      try: body = parseJson(req.body)
      except: discard
    let resp = await dispatch(state, req.url.path, body)
    await req.respond(Http200, $resp,
      newHttpHeaders([("Content-Type", "application/json")]))

  server.listen(Port(port))
  echo "[GATEWAY] nimagent gateway listening on http://localhost:" & $port
  asyncCheck server.serve(Port(port), handler)

when isMainModule:
  waitFor startGateway()
