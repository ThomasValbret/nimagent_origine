import std/[unittest, options, json, asyncdispatch, strutils, httpclient, os]
import ../src/assistant/[assistant_mission, assistant_async_runner, assistant_mode_executor, mission_plan, assistant_runtime_adapter, assistant_session_manager, assistant_config, assistant_daemon, patch_observability]
import ../src/assistant/assistant_http_server
import ../src/providers/base
import ../src/messages

type MockHTTPLLM = ref object of LLMProvider
method generate*(p: MockHTTPLLM, context: seq[Message], toolsSchema: JsonNode = nil, forceJson: bool = false, responseSchema: JsonNode = nil): Future[Message] {.async.} =
  return Message(role: Assistant, content: "Mock")

suite "Passe 76 - HTTP Patch Observability":
  let deps = AssistantExecutionDeps(provider: some(MockHTTPLLM().LLMProvider))
  let cfg = getDefaultAssistantConfig()
  let sm = newAssistantSessionManager(deps, cfg, ".nimagent/test_sessions_patch_obs")
  let srv = newAssistantHttpServer(sm, 8086)
  asyncCheck srv.serve()
    
  test "test_http_debug_last_without_patch_returns_empty_state":
    let client = newAsyncHttpClient()
    let resp1 = waitFor client.get("http://127.0.0.1:8086/debug/last")
    let body1 = waitFor resp1.body
    let j1 = parseJson(body1)
    check j1 == %*{}

  test "test_http_debug_last_returns_safe_summary":
    let client = newAsyncHttpClient()
    # Inject a summary manually into the active daemon
    let daemon = sm.getActiveDaemon()
    daemon.lastDebugSummary = some(PatchObservabilitySummary(
      hasPatchProposal: true,
      patchProposalId: "prop_999",
      targetPaths: @["src/math.nim"],
      hunksCount: 1,
      diffPreview: "--- src/math.nim\n+++ src/math.nim\n+ proc add()",
      patchReviewDecision: "prdAcceptForProposal",
      patchReviewWarnings: @[],
      sandboxUsed: true,
      sandboxApplyStatus: "spasApplied",
      testsRun: true,
      testStatus: "stsPassed",
      testOutputPreview: "OK",
      promotionPlanStatus: "pdNeedsApproval",
      approvalRequired: true,
      approvalRequestId: "req_999",
      promotionAttempted: false,
      warnings: @[]
    ))
    
    let resp1 = waitFor client.get("http://127.0.0.1:8086/debug/last")
    let body1 = waitFor resp1.body
    let j1 = parseJson(body1)
    check j1.hasKey("hasPatchProposal")
    check j1["hasPatchProposal"].getBool() == true
    check j1["targetPaths"].elems[0].getStr() == "src/math.nim"
    check j1["sandboxUsed"].getBool() == true
    check j1["testStatus"].getStr() == "stsPassed"
    check j1["approvalRequired"].getBool() == true
    check j1["promotionAttempted"].getBool() == false
    check not j1.hasKey("sandboxPath") # No leak

