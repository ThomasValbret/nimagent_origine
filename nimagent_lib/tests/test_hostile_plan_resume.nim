import std/[unittest, options, json, os]
import ../src/assistant/[mission_resume, mission_plan, assistant_daemon, assistant_config, assistant_session_manager, session_store, assistant_async_runner, assistant_mode_executor, mission_plan_runtime, mission_plan_executor]

suite "Passe 68 - Hostile Plan and Resume":
  setup:
    let deps = AssistantExecutionDeps()
    let config = getDefaultAssistantConfig()
    let sm = newAssistantSessionManager(deps, config, "./test_hostile_sessions")
    discard sm.createSession()
    
    let daemon = sm.getActiveDaemon()
    var plan = MissionPlan(id: "p1", missionId: "m1", steps: @[
      MissionPlanStep(id: "s1", kind: pskAskUserApproval, status: pssBlocked, requiresApproval: true)
    ])
    var state = initMissionExecutionState(plan.id)
    state.stopped = true
    state.stopReason = "Suspended"
    daemon.lastMissionPlan = some(plan)
    daemon.activeMissionState = some(state)
    
    let token = createResumeToken(sm.activeSessionId, plan, state)
    daemon.activeResumeToken = some(token)

  teardown:
    removeDir("./test_hostile_sessions")
    
  test "test_plan_hash_tamper_rejected":
    let testToken = daemon.activeResumeToken.get()
    
    # Tamper with the plan
    var tamperedPlan = daemon.lastMissionPlan.get()
    tamperedPlan.steps.add(MissionPlanStep(id: "s2", kind: pskFinalAnswer))
    let activeState = daemon.activeMissionState.get()
    
    let execution = PersistedMissionExecution(
      sessionId: sm.activeSessionId,
      missionId: tamperedPlan.missionId,
      plan: tamperedPlan,
      state: activeState,
      resumeToken: testToken
    )
    
    let status = validateResumeToken(testToken, execution)
    check status == rsInvalid # Hash mismatch
    
  test "test_execution_state_hash_tamper_rejected":
    let testToken = daemon.activeResumeToken.get()
    
    let localPlan = daemon.lastMissionPlan.get()
    var tamperedState = daemon.activeMissionState.get()
    tamperedState.completedStepIds.add("s1") # Tamper
    
    let execution = PersistedMissionExecution(
      sessionId: sm.activeSessionId,
      missionId: localPlan.missionId,
      plan: localPlan,
      state: tamperedState,
      resumeToken: testToken
    )
    
    let status = validateResumeToken(testToken, execution)
    check status == rsInvalid # State hash mismatch

  test "test_session_mismatch_rejected":
    let testToken = daemon.activeResumeToken.get()
    
    let localPlan = daemon.lastMissionPlan.get()
    let activeState = daemon.activeMissionState.get()
    
    # Simulate loading into another session
    let execution = PersistedMissionExecution(
      sessionId: "different_session",
      missionId: localPlan.missionId,
      plan: localPlan,
      state: activeState,
      resumeToken: testToken
    )
    
    let status = validateResumeToken(testToken, execution)
    check status == rsInvalid # Session ID mismatch
