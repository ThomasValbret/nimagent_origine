import std/[unittest, options, json, asyncdispatch, strutils, httpclient]
import ../src/assistant/[assistant_mission, assistant_async_runner, assistant_mode_executor, mission_plan, assistant_runtime_adapter, assistant_session_manager, assistant_config]
import ../src/assistant/assistant_http_server
import ../src/providers/base
import ../src/messages

type MockHTTPLLM = ref object of LLMProvider
method generate*(p: MockHTTPLLM, context: seq[Message], toolsSchema: JsonNode = nil, forceJson: bool = false, responseSchema: JsonNode = nil): Future[Message] {.async.} =
  return Message(role: Assistant, content: "Mock")

suite "Passe 63 - HTTP Mission Plan":
  setup:
    let deps = AssistantExecutionDeps(provider: some(MockHTTPLLM().LLMProvider))
    let cfg = getDefaultAssistantConfig()
    let sm = newAssistantSessionManager(deps, cfg, ".nimagent/test_sessions_plan")
    let srv = newAssistantHttpServer(sm, 8083)
    asyncCheck srv.serve()
    
  teardown:
    srv.close()
    
  test "test_http_plan_last_behaviors":
    # 1. No plan at start
    let client = newAsyncHttpClient()
    let resp1 = waitFor client.get("http://127.0.0.1:8083/plan/last")
    let body1 = waitFor resp1.body
    let j1 = parseJson(body1)
    check j1["missionPlanCreated"].getBool() == false
    
    # 2. Plan created after patch request
    let payload = %*{"message": "Corrige ce bug dans main.nim."}
    let resp2 = waitFor client.post("http://127.0.0.1:8083/chat", body = $payload)
    let body2 = waitFor resp2.body
    let chatJ = parseJson(body2)
    check chatJ.hasKey("reply")
    
    let resp3 = waitFor client.get("http://127.0.0.1:8083/plan/last")
    let body3 = waitFor resp3.body
    let j3 = parseJson(body3)
    check j3["missionPlanCreated"].getBool() == true
    var hasPatch = false
    var hasApprove = false
    for s in j3["steps"]:
      if s["kind"].getStr() == "pskPatchProposalDryRun": hasPatch = true
      if s["kind"].getStr() == "pskAskUserApproval": hasApprove = true
    check hasPatch
    check hasApprove
