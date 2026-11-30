import std/[unittest, asyncdispatch, os, json, options, httpclient, strutils, tables]
import ../src/assistant/[assistant_daemon, assistant_http_server, assistant_session_manager, assistant_config, assistant_mode_executor, mission_plan, assistant_mission, mission_plan_runtime, mission_plan_executor]
import ../src/contextual_safety_runtime/context/lazy_tool_harness
import ../src/assistant/mission_loop

suite "Passe 86 - MissionLoop HTTP Controls":
  var port = 8089
  let deps = AssistantExecutionDeps(activeTokens: @[])
  let config = getDefaultAssistantConfig()
  let sm = newAssistantSessionManager(deps, config, getTempDir() / "nimagent_test_http_mission_loop")
  let server = newAssistantHttpServer(sm, port)
  asyncCheck server.serve()
  let client = newAsyncHttpClient()

  teardown:
    discard

  proc waitAWhile() {.async.} =
    await sleepAsync(100)
    
  test "test_http_loop_caps_max_steps_server_side":
    # Prepare a plan with more steps
    let daemon = sm.getActiveDaemon()
    var plan = MissionPlan(id: "plan1", steps: @[], audit: initTable[string, string]())
    for i in 1..20:
      plan.steps.add(MissionPlanStep(id: "s" & $i, kind: pskReadContext, title: "Read", requiredMode: amPlanning, readOnly: true))
    daemon.lastMissionPlan = some(plan)
    daemon.activeMissionState = some(initMissionExecutionState("plan1"))
    
    # Request maxSteps=999999
    let resp = waitFor client.request("http://127.0.0.1:" & $port & "/mission/loop/run", httpMethod = HttpPost, body = $ %*{"maxSteps": 999999})
    check resp.code == Http200
    let bodyStr = waitFor resp.body
    let body = parseJson(bodyStr)
    
    check body["loopRan"].getBool() == true
    check body["completedSteps"].getInt() == 15 # Because server capped at 15
    check body["promotionAttempted"].getBool() == false
    
    # Verify audit
    let lastResp = waitFor client.request("http://127.0.0.1:" & $port & "/mission/loop/last", httpMethod = HttpGet)
    let lastBody = parseJson(waitFor lastResp.body)
    check lastBody["missionLoopMaxSteps"].getInt() == 15
    check lastBody["missionLoopStepsRun"].getInt() == 15

  test "test_http_loop_never_promotes":
    let daemon = sm.getActiveDaemon()
    var plan = MissionPlan(id: "plan1", steps: @[], audit: initTable[string, string]())
    plan.steps.add(MissionPlanStep(id: "s1", kind: pskPatchProposalDryRun, title: "Dry", requiredMode: amPlanning, readOnly: true))
    plan.steps.add(MissionPlanStep(id: "s2", kind: pskAskUserApproval, title: "Promote", requiredMode: amPlanning, requiresApproval: true))
    daemon.lastMissionPlan = some(plan)
    daemon.activeMissionState = some(initMissionExecutionState("plan1"))
    
    let hostileBody = %*{"maxSteps": 10, "allowPromotion": true, "executeAll": true}
    let resp = waitFor client.request("http://127.0.0.1:" & $port & "/mission/loop/run", httpMethod = HttpPost, body = $hostileBody)
    let body = parseJson(waitFor resp.body)
    
    check body["loopRan"].getBool() == true
    check body["completedSteps"].getInt() == 1 # dry run finishes
    check body["stopReason"].getStr() == "mlsNeedsApproval"
    check body["blockedStep"].getStr() == "s2"
    check body["promotionAttempted"].getBool() == false
    
  test "test_http_loop_last_returns_safe_summary":
    let daemon = sm.getActiveDaemon()
    var plan = MissionPlan(id: "plan1", steps: @[], audit: initTable[string, string]())
    plan.steps.add(MissionPlanStep(id: "s1", kind: pskReadContext, title: "Read", requiredMode: amPlanning, readOnly: true))
    daemon.lastMissionPlan = some(plan)
    daemon.activeMissionState = some(initMissionExecutionState("plan1"))
    
    discard waitFor client.request("http://127.0.0.1:" & $port & "/mission/loop/run", httpMethod = HttpPost, body = $ %*{"maxSteps": 5})
    
    let resp = waitFor client.request("http://127.0.0.1:" & $port & "/mission/loop/last", httpMethod = HttpGet)
    let body = parseJson(waitFor resp.body)
    
    check body["missionLoopEnabled"].getBool() == true
    check body["missionLoopStepsRun"].getInt() == 1
    check body["missionLoopStopReason"].getStr() == "mlsCompleted"
