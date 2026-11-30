import std/[unittest, json, asyncdispatch, httpclient, os, options]
import ../src/assistant/[assistant_http_server, assistant_daemon, assistant_config, assistant_session_manager, mission_plan, mission_resume, assistant_mode_executor, mission_plan_executor]

suite "Passe 68 - Hostile HTTP Resume":
  var server: AssistantHttpServer
  var sm: AssistantSessionManager
  var client: AsyncHttpClient
  
  var currentPort = 8182
  
  setup:
    let deps = AssistantExecutionDeps()
    let config = getDefaultAssistantConfig()
    sm = newAssistantSessionManager(deps, config, "./test_hostile_http_sessions")
    discard sm.createSession()
    
    server = newAssistantHttpServer(sm, currentPort)
    asyncCheck server.serve()
    currentPort += 1
    client = newAsyncHttpClient()
    
    let daemon = sm.getActiveDaemon()
    var plan = MissionPlan(id: "p1", missionId: "m1", steps: @[
      MissionPlanStep(id: "s1", kind: pskAskUserApproval, status: pssBlocked, requiresApproval: true)
    ])
    var state = initMissionExecutionState(plan.id)
    state.stopped = true
    state.stopReason = "Approbation requise"
    
    daemon.lastMissionPlan = some(plan)
    daemon.activeMissionState = some(state)
    
    let token = createResumeToken(sm.activeSessionId, plan, state)
    daemon.activeResumeToken = some(token)
    
  teardown:
    client.close()
    removeDir("./test_hostile_http_sessions")

  test "test_cancelled_mission_cannot_resume":
    # Cancel the mission
    var resp = waitFor client.post("http://localhost:" & $(currentPort - 1) & "/mission/cancel", """{"missionId": "m1"}""")
    check resp.code == Http200
    
    # Try to resume it
    resp = waitFor client.post("http://localhost:" & $(currentPort - 1) & "/mission/resume", "")
    check resp.code == Http404
    
    let body = waitFor resp.body
    let node = parseJson(body)
    check node["error"].getStr() == "No active mission"
    
  test "test_http_resume_never_auto_promotes":
    let testDaemon = sm.getActiveDaemon()
    var testPlan = testDaemon.lastMissionPlan.get()
    testPlan.steps[0].kind = pskFinalAnswer # Un blocage standard non-promote
    testDaemon.lastMissionPlan = some(testPlan)
    let testState = testDaemon.activeMissionState.get()
    
    let testToken = createResumeToken(sm.activeSessionId, testPlan, testState)
    testDaemon.activeResumeToken = some(testToken)
    
    let resp = waitFor client.post("http://localhost:" & $(currentPort - 1) & "/mission/resume", "")
    check resp.code == Http200
    let body = waitFor resp.body
    let node = parseJson(body)
    
    # Should say mission resumed successfully, but NOT auto-promoted.
    check node["status"].getStr() == "rsNeedsApproval"
    check node["resumed"].getBool() == true
    
    # Checking that the state is ready, but NO executeAll or promote action took place
    let checkDaemon = sm.getActiveDaemon()
    check checkDaemon.activeMissionState.get().stopped == true
