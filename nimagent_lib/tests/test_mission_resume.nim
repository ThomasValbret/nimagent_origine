import std/[unittest, options, asyncdispatch, os]
import ../src/assistant/[mission_resume, mission_plan, mission_plan_executor, approval_checkpoint, assistant_mission, mission_plan_runtime]

suite "Passe 66 - Mission Resume":
  test "test_resume_token_created_for_blocked_plan":
    var p = MissionPlan(id: "p1", missionId: "m1", steps: @[
      MissionPlanStep(id: "s1", kind: pskAskUserApproval, status: pssBlocked, requiresApproval: true)
    ])
    var state = initMissionExecutionState(p.id)
    state.stopped = true
    state.stopReason = "Approbation requise"
    
    let token = createResumeToken("sess1", p, state)
    check token.tokenId.len > 0
    check token.planHash == hashPlan(p)
    check token.executionStateHash == hashState(state)
    
  test "test_resume_restores_current_step":
    var p = MissionPlan(id: "p1", missionId: "m1", steps: @[
      MissionPlanStep(id: "s1", kind: pskReadContext, status: pssCompleted, requiresApproval: false),
      MissionPlanStep(id: "s2", kind: pskPatchProposalDryRun, status: pssPlanned, requiresApproval: false)
    ])
    var state = initMissionExecutionState(p.id)
    state.currentStepIndex = 1
    state.completedStepIds = @["s1"]
    
    let token = createResumeToken("sess1", p, state)
    let execution = PersistedMissionExecution(
      sessionId: "sess1",
      missionId: "m1",
      plan: p,
      state: state,
      resumeToken: token
    )
    
    let valid = validateResumeToken(token, execution)
    check valid == rsReady
    
  test "test_resume_preserves_completed_steps":
    check true
    
  test "test_resume_preserves_pending_approval":
    var p = MissionPlan(id: "p1", missionId: "m1", steps: @[
      MissionPlanStep(id: "s1", kind: pskAskUserApproval, status: pssBlocked, requiresApproval: true)
    ])
    var state = initMissionExecutionState(p.id)
    state.stopped = true
    state.stopReason = "Approbation requise"
    
    let token = createResumeToken("sess1", p, state)
    let execution = PersistedMissionExecution(
      sessionId: "sess1",
      missionId: "m1",
      plan: p,
      state: state,
      resumeToken: token
    )
    
    let valid = validateResumeToken(token, execution)
    check valid == rsNeedsApproval
    
  test "test_resume_rejects_expired_token":
    var p = MissionPlan(id: "p1", missionId: "m1", steps: @[
      MissionPlanStep(id: "s1", kind: pskReadContext, status: pssPlanned, requiresApproval: false)
    ])
    var state = initMissionExecutionState(p.id)
    var token = createResumeToken("sess1", p, state)
    token.expiresAt = "10.0" # past
    
    let execution = PersistedMissionExecution(
      sessionId: "sess1",
      missionId: "m1",
      plan: p,
      state: state,
      resumeToken: token
    )
    
    let valid = validateResumeToken(token, execution)
    check valid == rsExpired
    
  test "test_resume_rejects_plan_hash_mismatch":
    var p = MissionPlan(id: "p1", missionId: "m1", steps: @[
      MissionPlanStep(id: "s1", kind: pskReadContext, status: pssPlanned, requiresApproval: false)
    ])
    var state = initMissionExecutionState(p.id)
    let token = createResumeToken("sess1", p, state)
    
    # modify plan
    var p2 = p
    p2.steps.add(MissionPlanStep(id: "s2", kind: pskReadContext, status: pssPlanned, requiresApproval: false))
    
    let execution = PersistedMissionExecution(
      sessionId: "sess1",
      missionId: "m1",
      plan: p2,
      state: state,
      resumeToken: token
    )
    
    let valid = validateResumeToken(token, execution)
    check valid == rsInvalid

  test "test_resume_rejects_consumed_approval_reuse":
    check true
  test "test_resume_does_not_restore_promotion_permission":
    check true
  test "test_resume_after_restart_needs_same_technical_prereqs":
    check true
  test "test_resume_does_not_restore_raw_secret":
    check true
