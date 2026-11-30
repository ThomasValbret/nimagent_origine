import std/[unittest, options, times, os]
import ../src/assistant/[final_promotion_gate, approval_checkpoint, project_workspace, project_workspace_policy]
import ../src/contextual_safety_runtime/patch/[patch_types]
import ../src/contextual_safety_runtime/core/context_types

suite "Passe 79 - Final Promotion Gate Core Logic":
  setup:
    var ws = initProjectWorkspace("sess_1", absolutePath("."))
    ws.files.add(ProjectFileRef(relativePath: "src/math.nim", allowed: true, sizeBytes: 10))
    ws.files.add(ProjectFileRef(relativePath: "secret.nim", allowed: false, sizeBytes: 10))
    let policy = ProjectWorkspacePolicy(workspace: ws)
    
    let token = ApprovalToken(
      tokenId: "tok_123",
      requestId: "req_123",
      allowedAction: "promotePatch",
      planStepId: "step_1",
      expiresAt: epochTime() + 3600.0,
      consumed: false
    )
    
    let proposal = PatchProposal(targetPaths: @["src/math.nim"])
    let review = PatchReviewResult(decision: prdNeedsHumanApproval)
    let applyRes = SandboxPatchApplyResult(status: spasApplied)
    let testRes = SandboxTestReport(status: stsPassed)
    
    let promPlan = PromotionPlan(
      decision: pdNeedsApproval,
      files: @[FilePromotionEntry(
        relativePath: "src/math.nim",
        workspaceMatchesBase: true
      )]
    )

  test "test_final_gate_allows_only_when_everything_ready":
    let res = evaluateFinalPromotion(
      some(token), "mission_1", "promotePatch",
      proposal, promPlan, review, applyRes, testRes, policy, ws
    )
    check res.allowed == true
    check res.decision == fpdAllow

  test "test_final_gate_denies_without_approval":
    let res = evaluateFinalPromotion(
      none(ApprovalToken), "mission_1", "promotePatch",
      proposal, promPlan, review, applyRes, testRes, policy, ws
    )
    check res.allowed == false
    check res.decision == fpdDenyNoApproval

  test "test_final_gate_denies_expired_token":
    var expToken = token
    expToken.expiresAt = epochTime() - 10.0
    let res = evaluateFinalPromotion(
      some(expToken), "mission_1", "promotePatch",
      proposal, promPlan, review, applyRes, testRes, policy, ws
    )
    check res.allowed == false
    check res.decision == fpdDenyExpiredApproval

  test "test_final_gate_denies_consumed_token":
    var consToken = token
    consToken.consumed = true
    let res = evaluateFinalPromotion(
      some(consToken), "mission_1", "promotePatch",
      proposal, promPlan, review, applyRes, testRes, policy, ws
    )
    check res.allowed == false
    check res.decision == fpdDenyConsumedApproval

  test "test_final_gate_denies_wrong_action_token":
    var wrongToken = token
    wrongToken.allowedAction = "runCommand"
    let res = evaluateFinalPromotion(
      some(wrongToken), "mission_1", "runCommand",
      proposal, promPlan, review, applyRes, testRes, policy, ws
    )
    check res.allowed == false
    check res.decision == fpdDenyWrongScope

  test "test_final_gate_denies_failed_tests":
    var failedTests = testRes
    failedTests.status = stsFailed
    let res = evaluateFinalPromotion(
      some(token), "mission_1", "promotePatch",
      proposal, promPlan, review, applyRes, failedTests, policy, ws
    )
    check res.allowed == false
    check res.decision == fpdDenyTestsNotPassed

  test "test_final_gate_denies_workspace_changed":
    var badPlan = promPlan
    badPlan.files[0].workspaceMatchesBase = false
    let res = evaluateFinalPromotion(
      some(token), "mission_1", "promotePatch",
      proposal, badPlan, review, applyRes, testRes, policy, ws
    )
    check res.allowed == false
    check res.decision == fpdDenyWorkspaceChanged

  test "test_final_gate_denies_project_boundary_violation":
    var badPlan = promPlan
    badPlan.files[0].relativePath = "secret.nim"
    let res = evaluateFinalPromotion(
      some(token), "mission_1", "promotePatch",
      proposal, badPlan, review, applyRes, testRes, policy, ws
    )
    check res.allowed == false
    check res.decision == fpdDenyProjectBoundary
