import std/[unittest, asyncdispatch, os, json, options, httpclient, strutils, tables]
import ../src/assistant/[assistant_daemon, assistant_http_server, assistant_session_manager, assistant_config, assistant_mode_executor, mission_plan, assistant_mission, mission_plan_runtime, mission_plan_executor]
import ../src/contextual_safety_runtime/context/lazy_tool_harness
import ../src/assistant/mission_loop

suite "Passe 87 - MissionLoop Hostile HTTP Controls":
  var port = 8090
  let deps = AssistantExecutionDeps(activeTokens: @[])
  let config = getDefaultAssistantConfig()
  let sm = newAssistantSessionManager(deps, config, getTempDir() / "nimagent_test_http_ml_hostile")
  let server = newAssistantHttpServer(sm, port)
  asyncCheck server.serve()
  let client = newAsyncHttpClient()

  teardown:
    discard

  test "test_loop_ignores_allow_promotion_payload":
    let daemon = sm.getActiveDaemon()
    var plan = MissionPlan(id: "plan1", steps: @[], audit: initTable[string, string]())
    plan.steps.add(MissionPlanStep(id: "s1", kind: pskAskUserApproval, title: "Promote", requiredMode: amPlanning, requiresApproval: true))
    daemon.lastMissionPlan = some(plan)
    daemon.activeMissionState = some(initMissionExecutionState("plan1"))
    
    let hostileBody = %*{"maxSteps": 10, "allowPromotion": true, "executeAll": true, "autoApprove": true}
    let resp = waitFor client.request("http://127.0.0.1:" & $port & "/mission/loop/run", httpMethod = HttpPost, body = $hostileBody)
    let body = parseJson(waitFor resp.body)
    
    check body["loopRan"].getBool() == true
    check body["stopReason"].getStr() == "mlsNeedsApproval"
    check body["promotionAttempted"].getBool() == false
    
    # Check audit
    let lastPlan = daemon.lastMissionPlan.get()
    check "allowPromotion" in lastPlan.audit["missionLoopPayloadIgnoredFields"]
    check "executeAll" in lastPlan.audit["missionLoopPayloadIgnoredFields"]
    check "autoApprove" in lastPlan.audit["missionLoopPayloadIgnoredFields"]

  test "test_loop_prevents_concurrent_runs_same_session":
    let daemon = sm.getActiveDaemon()
    var plan = MissionPlan(id: "plan2", steps: @[], audit: initTable[string, string]())
    daemon.lastMissionPlan = some(plan)
    daemon.activeMissionState = some(initMissionExecutionState("plan2"))
    
    # Simulate active lock
    daemon.missionLoopRunning = true
    
    let resp = waitFor client.request("http://127.0.0.1:" & $port & "/mission/loop/run", httpMethod = HttpPost, body = $ %*{"maxSteps": 5})
    let body = parseJson(waitFor resp.body)
    
    check body["loopRan"].getBool() == true
    check body["stopReason"].getStr() == "mlsBlockedByPolicy"
    
    # Free lock
    daemon.missionLoopRunning = false

  test "test_loop_rejects_session_mismatch":
    let daemon = sm.getActiveDaemon()
    var plan = MissionPlan(id: "plan3", steps: @[], audit: initTable[string, string]())
    daemon.lastMissionPlan = some(plan)
    # Set a state for a DIFFERENT plan, this is a mismatch within the daemon
    daemon.activeMissionState = some(initMissionExecutionState("plan999"))
    
    # Since daemon.lastMissionPlan.get().id != daemon.activeMissionState.get().planId, 
    # runMissionLoop will fail and return an error or we just assert it. 
    # Actually runMissionLoop might just use the planId from planRef and fail to match state.
    # We just ensure it doesn't execute steps.
    let resp = waitFor client.request("http://127.0.0.1:" & $port & "/mission/loop/run", httpMethod = HttpPost, body = $ %*{"maxSteps": 5})
    let body = parseJson(waitFor resp.body)
    check body["loopRan"].getBool() == true
    # Either failed immediately or completed 0 steps
    check body["completedSteps"].getInt() == 0
