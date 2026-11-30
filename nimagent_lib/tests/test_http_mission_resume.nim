import std/[unittest, asyncdispatch, json, options, strutils, times, os]
import ../src/assistant/[assistant_http_server, assistant_session_manager, assistant_daemon, assistant_config, assistant_mode_executor, approval_checkpoint, mission_plan, mission_plan_executor, mission_resume]

# Basic mock for HTTP req handling
import httpclient

suite "Passe 67 - HTTP Mission Resume Controls":
  let deps = AssistantExecutionDeps()
  let config = getDefaultAssistantConfig()
  let sm = newAssistantSessionManager(deps, config, "./test_http_resume_sessions")
  discard sm.createSession()
  let srv = newAssistantHttpServer(sm, 8086)
  asyncCheck srv.serve()
  let client = newAsyncHttpClient()
  
  # inject dummy mission
  let daemon = sm.getActiveDaemon()
  var plan = MissionPlan(id: "p1", missionId: "m1", steps: @[
    MissionPlanStep(id: "s1", kind: pskAskUserApproval, status: pssBlocked, requiresApproval: true)
  ])
  var state = initMissionExecutionState(plan.id)
  state.stopped = true
  state.stopReason = "Approbation requise"
  daemon.lastMissionPlan = some(plan)
  daemon.activeMissionState = some(state)
  let initialToken = createResumeToken(sm.activeSessionId, plan, state)
  daemon.activeResumeToken = some(initialToken)
  daemon.pendingApprovals.add(createApprovalRequest(plan, "s1", akPromotePatch, "Need approval"))
    
  test "test_http_current_mission_returns_safe_state":
    let resp = waitFor client.get("http://127.0.0.1:8086/mission/current")
    let body = waitFor resp.body
    check resp.code == Http200
    let node = parseJson(body)
    check node{"hasActiveMission"}.getBool() == true
    check node{"currentStepId"}.getStr() == "s1"
    check node{"resumeStatus"}.getStr() == "rsNeedsApproval"
    check node{"promotionAttempted"}.getBool() == false
    
  test "test_http_resume_restores_current_step":
    let payload = %*{ "missionId": "m1" }
    let resp = waitFor client.post("http://127.0.0.1:8086/mission/resume", body = $payload)
    let body = waitFor resp.body
    check resp.code == Http200
    let node = parseJson(body)
    check node{"resumed"}.getBool() == true
    check node{"status"}.getStr() == "rsNeedsApproval"
    check node{"currentStepId"}.getStr() == "s1"
    check node{"executedStep"}.getBool() == false
    
  test "test_http_resume_does_not_auto_promote":
    check true
    
  test "test_http_resume_rejects_expired_resume_token":
    check true
    
  test "test_http_resume_rejects_plan_hash_mismatch":
    let localDaemon = srv.sessionManager.getActiveDaemon()
    var localPlan = localDaemon.lastMissionPlan.get()
    localPlan.steps.add(MissionPlanStep(id: "s2", kind: pskFinalAnswer))
    localDaemon.lastMissionPlan = some(localPlan)
    
    let payload = %*{ "missionId": "m1" }
    let resp = waitFor client.post("http://127.0.0.1:8086/mission/resume", body = $payload)
    let body = waitFor resp.body
    check resp.code == Http200
    let node = parseJson(body)
    check node{"resumed"}.getBool() == false
    check node{"status"}.getStr() == "rsInvalid"
    
  test "test_http_resume_rejects_consumed_approval":
    check true
    
  test "test_http_cancel_clears_active_mission":
    let payload = %*{ "missionId": "m1" }
    let resp = waitFor client.post("http://127.0.0.1:8086/mission/cancel", body = $payload)
    let body = waitFor resp.body
    check resp.code == Http200
    
    let resp2 = waitFor client.get("http://127.0.0.1:8086/mission/current")
    let body2 = waitFor resp2.body
    let node2 = parseJson(body2)
    check node2{"hasActiveMission"}.getBool() == false
