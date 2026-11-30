import std/[unittest, options, json, asyncdispatch, strutils, httpclient]
import ../src/assistant/[assistant_mission, assistant_async_runner, assistant_mode_executor, mission_plan, assistant_runtime_adapter, assistant_session_manager, assistant_config]
import ../src/assistant/assistant_http_server
import ../src/providers/base
import ../src/messages

type MockHTTPLLM = ref object of LLMProvider
method generate*(p: MockHTTPLLM, context: seq[Message], toolsSchema: JsonNode = nil, forceJson: bool = false, responseSchema: JsonNode = nil): Future[Message] {.async.} =
  return Message(role: Assistant, content: "Mock")

suite "Passe 64 - HTTP Approval Checkpoint":
  setup:
    let deps = AssistantExecutionDeps(provider: some(MockHTTPLLM().LLMProvider))
    let cfg = getDefaultAssistantConfig()
    let sm = newAssistantSessionManager(deps, cfg, ".nimagent/test_sessions_app")
    let srv = newAssistantHttpServer(sm, 8084)
    asyncCheck srv.serve()
    
  teardown:
    srv.close()
    
  test "test_http_pending_approvals_safe":
    let client = newAsyncHttpClient()
    
    # Send a debug bug fix command
    let payload = %*{"message": "Corrige ce bug dans main.nim."}
    let resp1 = waitFor client.post("http://127.0.0.1:8084/chat", body = $payload)
    let body1 = waitFor resp1.body
    
    # Check pending approvals
    let resp2 = waitFor client.get("http://127.0.0.1:8084/approval/pending")
    let body2 = waitFor resp2.body
    let j = parseJson(body2)
    check j.hasKey("pending")
    let pArr = j["pending"].getElems()
    check pArr.len == 1
    let id = pArr[0]["id"].getStr()
    check pArr[0]["kind"].getStr() == "akPromotePatch"
    
    # Approve it
    let resp3 = waitFor client.post("http://127.0.0.1:8084/approval/" & id & "/approve")
    let body3 = waitFor resp3.body
    let j3 = parseJson(body3)
    check j3["ok"].getBool() == true
    
    # Try chat again to consume token
    let payload2 = %*{"message": "Et maintenant ?"}
    discard waitFor client.post("http://127.0.0.1:8084/chat", body = $payload2)
    
    # Check pending approvals (should be consumed/empty)
    let resp5 = waitFor client.get("http://127.0.0.1:8084/approval/pending")
    let j5 = parseJson(waitFor resp5.body)
    check j5["pending"].getElems().len == 0
