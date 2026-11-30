import std/[unittest, options, asyncdispatch]
import ../src/assistant/[approval_checkpoint, mission_plan, mission_plan_executor, mission_plan_runtime, assistant_daemon, assistant_config, assistant_mode_executor]

suite "Passe 68 - Hostile Approval Replay":
  setup:
    let deps = AssistantExecutionDeps()
    let config = getDefaultAssistantConfig()
    var daemon = newAssistantDaemon(deps, config)
    var plan = MissionPlan(id: "p1", missionId: "m1", steps: @[
      MissionPlanStep(id: "s1", kind: pskAskUserApproval, status: pssBlocked, requiresApproval: true)
    ])
    var state = initMissionExecutionState(plan.id)
    state.currentStepIndex = 0
    daemon.lastMissionPlan = some(plan)
    daemon.activeMissionState = some(state)

  test "test_approval_token_cannot_be_replayed":
    let localPlan = daemon.lastMissionPlan.get()
    
    var req = createApprovalRequest(localPlan, "s1", akPromotePatch, "Need approval")
    let token = approveRequest(req)
    
    # Simulate first use
    var activeTokens = @[token]
    let firstCheck = checkApprovalToken(activeTokens[0], "promote_patch", "s1")
    check firstCheck
    activeTokens[0].consumed = true # Mark consumed
    
    # Second use
    let secondCheck = checkApprovalToken(activeTokens[0], "promote_patch", "s1")
    check not secondCheck # Should fail because consumed
    
  test "test_approval_token_wrong_action_rejected":
    let localPlan = daemon.lastMissionPlan.get()
    var req = createApprovalRequest(localPlan, "s1", akRunSandboxTest, "Need sandbox")
    let token = approveRequest(req)
    
    let checkPromote = checkApprovalToken(token, "promote_patch", "s1")
    check not checkPromote
    
  test "test_approval_token_wrong_step_rejected":
    let localPlan = daemon.lastMissionPlan.get()
    var req = createApprovalRequest(localPlan, "s4", akPromotePatch, "Need approval for s4")
    let token = approveRequest(req)
    
    let checkS5 = checkApprovalToken(token, "promote_patch", "s5")
    check not checkS5
