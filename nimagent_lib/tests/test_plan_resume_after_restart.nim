import std/[unittest, options, asyncdispatch, os, json]
import ../src/assistant/[session_store, assistant_daemon, assistant_config, assistant_mode_executor, mission_plan, approval_checkpoint, mission_resume, mission_plan_executor]

suite "Passe 66 - Plan Resume After Restart":
  test "test_resume_after_restart_preserves_state":
    let storePath = "./test_session_store_passe66"
    var store = initSessionStore(storePath)
    
    let deps = AssistantExecutionDeps()
    let config = getDefaultAssistantConfig()
    var daemon = newAssistantDaemon(deps, config)
    
    # Simulate a mission
    var plan = MissionPlan(id: "p1", missionId: "m1", steps: @[
      MissionPlanStep(id: "s1", kind: pskReadContext, status: pssCompleted, requiresApproval: false),
      MissionPlanStep(id: "s2", kind: pskPatchProposalDryRun, status: pssCompleted, requiresApproval: false),
      MissionPlanStep(id: "s3", kind: pskSandboxTest, status: pssCompleted, requiresApproval: false),
      MissionPlanStep(id: "s4", kind: pskAskUserApproval, status: pssBlocked, requiresApproval: true)
    ])
    
    var state = initMissionExecutionState(plan.id)
    state.currentStepIndex = 3
    state.completedStepIds = @["s1", "s2", "s3"]
    state.stopped = true
    state.stopReason = "Approbation requise"
    
    daemon.lastMissionPlan = some(plan)
    daemon.activeMissionState = some(state)
    let req = createApprovalRequest(plan, "s4", akPromotePatch, "Need approval")
    daemon.pendingApprovals.add(req)
    
    saveSession(store, daemon, "sess1")
    
    # Restart
    let store2 = loadSessionStore(storePath)
    let daemon2 = restoreSession(store2, "sess1", deps, config)
    
    check daemon2 != nil
    check daemon2.lastMissionPlan.isSome
    check daemon2.activeMissionState.isSome
    check daemon2.pendingApprovals.len == 1
    
    let state2 = daemon2.activeMissionState.get()
    check state2.currentStepIndex == 3
    check state2.stopped == true
    check daemon2.pendingApprovals[0].id == req.id
    
    # cleanup
    removeDir(storePath)

  test "test_resume_rejects_expired_approval_after_restart":
    let storePath = "./test_session_store_passe66_2"
    var store = initSessionStore(storePath)
    
    let deps = AssistantExecutionDeps()
    let config = getDefaultAssistantConfig()
    var daemon = newAssistantDaemon(deps, config)
    
    var plan = MissionPlan(id: "p1", missionId: "m1", steps: @[
      MissionPlanStep(id: "s1", kind: pskAskUserApproval, status: pssBlocked, requiresApproval: true)
    ])
    var state = initMissionExecutionState(plan.id)
    state.stopped = true
    state.stopReason = "Approbation requise"
    
    daemon.lastMissionPlan = some(plan)
    daemon.activeMissionState = some(state)
    
    let req = createApprovalRequest(plan, "s1", akPromotePatch, "Need approval")
    daemon.pendingApprovals.add(req)
    # create expired token
    let token = ApprovalToken(tokenId: "tok1", requestId: req.id, allowedAction: "promote_patch", planStepId: "s1", expiresAt: -100.0, consumed: false)
    daemon.activeTokens.add(token)
    
    saveSession(store, daemon, "sess1")
    
    # Restart
    let store2 = loadSessionStore(storePath)
    var daemon2 = restoreSession(store2, "sess1", deps, config)
    
    # we simulate resume with tokens
    let state2 = daemon2.activeMissionState.get()
    var deps2 = deps
    deps2.activeTokens = daemon2.activeTokens
    
    let res = waitFor executePlanStep(plan.steps[0], plan, state2, deps2, true, true)
    check res.status == sesNeedsApproval
    
    removeDir(storePath)
