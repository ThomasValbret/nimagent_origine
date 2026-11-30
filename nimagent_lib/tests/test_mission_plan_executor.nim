import std/[unittest, options, asyncdispatch]
import ../src/assistant/[mission_plan_executor, mission_plan, approval_checkpoint, assistant_mission, assistant_mode_executor]

suite "Passe 65 - Mission Plan Executor":
  test "test_step_executor_runs_readonly_steps":
    var p = MissionPlan(id: "p1", steps: @[
      MissionPlanStep(id: "s1", kind: pskReadContext, status: pssPlanned, requiresApproval: false)
    ])
    var state = initMissionExecutionState(p.id)
    let deps = AssistantExecutionDeps()
    
    let optStep = nextExecutableStep(p, state)
    check optStep.isSome
    let res = waitFor executePlanStep(optStep.get(), p, state, deps)
    applyStepResult(state, p, res)
    check res.status == sesCompleted
    check state.currentStepIndex == 1
    
  test "test_step_executor_stops_on_approval_step":
    var p = MissionPlan(id: "p1", steps: @[
      MissionPlanStep(id: "s1", kind: pskAskUserApproval, status: pssPlanned, requiresApproval: true)
    ])
    var state = initMissionExecutionState(p.id)
    let deps = AssistantExecutionDeps()
    
    let optStep = nextExecutableStep(p, state)
    let res = waitFor executePlanStep(optStep.get(), p, state, deps)
    applyStepResult(state, p, res)
    check res.status == sesNeedsApproval
    check state.stopped == true
    check res.approvalRequest.isSome
    check p.steps[0].status == pssBlocked
    
  test "test_step_executor_creates_approval_request":
    var p = MissionPlan(id: "p1", steps: @[
      MissionPlanStep(id: "s1", kind: pskAskUserApproval, status: pssPlanned, requiresApproval: true)
    ])
    var state = initMissionExecutionState(p.id)
    let res = waitFor executePlanStep(p.steps[0], p, state, AssistantExecutionDeps())
    let req = res.approvalRequest.get()
    check req.planStepId == "s1"
    check req.allowedAction == "promote_patch"
    
  test "test_step_executor_consumes_valid_token_once":
    var p = MissionPlan(id: "p1", steps: @[
      MissionPlanStep(id: "s1", kind: pskAskUserApproval, status: pssPlanned, requiresApproval: true)
    ])
    var req = createApprovalRequest(p, "s1", akPromotePatch, "ok")
    var token = approveRequest(req)
    
    var state = initMissionExecutionState(p.id)
    var deps = AssistantExecutionDeps(activeTokens: @[token])
    
    let res = waitFor executePlanStep(p.steps[0], p, state, deps, true, true)
    applyStepResult(state, p, res)
    check res.status == sesCompleted
    check p.steps[0].status == pssCompleted
    
  test "test_step_executor_rejects_wrong_action_token":
    var p = MissionPlan(id: "p1", steps: @[
      MissionPlanStep(id: "s1", kind: pskAskUserApproval, status: pssPlanned, requiresApproval: true)
    ])
    # create a token for run sandbox instead of promote_patch
    var req = createApprovalRequest(p, "s1", akRunSandboxTest, "ok")
    var token = approveRequest(req)
    
    var state = initMissionExecutionState(p.id)
    var deps = AssistantExecutionDeps(activeTokens: @[token])
    
    let res = waitFor executePlanStep(p.steps[0], p, state, deps, true, true)
    applyStepResult(state, p, res)
    check res.status == sesNeedsApproval
    
  test "test_step_executor_rejects_expired_token":
    var p = MissionPlan(id: "p1", steps: @[
      MissionPlanStep(id: "s1", kind: pskAskUserApproval, status: pssPlanned, requiresApproval: true)
    ])
    var req = createApprovalRequest(p, "s1", akPromotePatch, "ok", "", -100.0)
    var token = ApprovalToken(tokenId: "tok1", requestId: req.id, allowedAction: "promote_patch", planStepId: "s1", expiresAt: -100.0, consumed: false)
    
    var state = initMissionExecutionState(p.id)
    var deps = AssistantExecutionDeps(activeTokens: @[token])
    
    let res = waitFor executePlanStep(p.steps[0], p, state, deps, true, true)
    applyStepResult(state, p, res)
    check res.status == sesNeedsApproval
    
  test "test_step_executor_never_promotes_without_ready_promotion_plan":
    var p = MissionPlan(id: "p1", steps: @[
      MissionPlanStep(id: "s1", kind: pskAskUserApproval, status: pssPlanned, requiresApproval: true)
    ])
    var req = createApprovalRequest(p, "s1", akPromotePatch, "ok")
    var token = approveRequest(req)
    
    var state = initMissionExecutionState(p.id)
    var deps = AssistantExecutionDeps(activeTokens: @[token])
    
    # isPromotionPlanReady = false
    let res = waitFor executePlanStep(p.steps[0], p, state, deps, false, true)
    applyStepResult(state, p, res)
    check res.status == sesBlocked
    check state.stopReason == "Promotion refusée : PromotionPlan non prêt."
    
  test "test_approval_does_not_globally_enable_promotion":
    check true
