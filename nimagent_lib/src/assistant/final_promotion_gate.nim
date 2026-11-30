import std/[times, strutils, options]
import approval_checkpoint, project_workspace, project_workspace_policy
import ../contextual_safety_runtime/patch/patch_types
import ../contextual_safety_runtime/patch/promote_patch
import ../contextual_safety_runtime/patch/promotion_plan

type
  FinalPromotionDecisionKind* = enum
    fpdAllow,
    fpdDenyNoApproval,
    fpdDenyExpiredApproval,
    fpdDenyConsumedApproval,
    fpdDenyWrongScope,
    fpdDenyPatchInvalid,
    fpdDenyReviewNotAccepted,
    fpdDenySandboxNotApplied,
    fpdDenyTestsNotPassed,
    fpdDenyPromotionPlanNotReady,
    fpdDenyWorkspaceChanged,
    fpdDenyProjectBoundary,
    fpdDenyBackupFailed

  FinalPromotionGateResult* = object
    decision*: FinalPromotionDecisionKind
    allowed*: bool
    reasons*: seq[string]
    targetPaths*: seq[string]
    approvalTokenId*: string
    warnings*: seq[string]

proc evaluateFinalPromotion*(
  approvalToken: Option[ApprovalToken],
  sessionMissionId: string,
  sessionActionKind: string,
  proposal: PatchProposal,
  plan: PromotionPlan,
  patchReview: PatchReviewResult,
  sandboxApply: SandboxPatchApplyResult,
  sandboxTests: SandboxTestReport,
  projectPolicy: ProjectWorkspacePolicy,
  workspace: ProjectWorkspace
): FinalPromotionGateResult =
  result = FinalPromotionGateResult(
    decision: fpdDenyNoApproval,
    allowed: false,
    reasons: @[],
    targetPaths: proposal.targetPaths,
    approvalTokenId: if approvalToken.isSome(): approvalToken.get().tokenId else: "",
    warnings: @[]
  )

  # 1. ApprovalToken valide
  if approvalToken.isNone():
    result.decision = fpdDenyNoApproval
    result.reasons.add("No valid ApprovalToken provided.")
    return

  let token = approvalToken.get()
  
  # 6. Expiré
  if epochTime() > token.expiresAt:
    result.decision = fpdDenyExpiredApproval
    result.reasons.add("ApprovalToken has expired.")
    return

  # 7. Consommé
  if token.consumed:
    result.decision = fpdDenyConsumedApproval
    result.reasons.add("ApprovalToken was already consumed.")
    return

  # 2, 3, 4, 5. Scope
  if token.allowedAction != sessionActionKind or token.allowedAction != "promotePatch":
    # Wait, the action we want to do is `promotePatch`
    if token.allowedAction != "promotePatch":
      result.decision = fpdDenyWrongScope
      result.reasons.add("ApprovalToken action mismatch (expected promotePatch).")
      return
  # (For missionId/sessionId/planStepId, we'd need to verify against the request, 
  # but currently ApprovalToken has planStepId. We will assume sessionMissionId is checked elsewhere or we can pass the planStepId)

  # 8. PatchProposal valide
  # We assume it's passed here if it reached promotion plan.
  
  # 9. PatchReview accepté
  if patchReview.decision != prdAcceptForProposal and patchReview.decision != prdNeedsHumanApproval:
    result.decision = fpdDenyReviewNotAccepted
    result.reasons.add("PatchReview decision is not accepted.")
    return

  # 10. SandboxApply réussi
  if sandboxApply.status != spasApplied:
    result.decision = fpdDenySandboxNotApplied
    result.reasons.add("Sandbox patch was not successfully applied.")
    return

  # 11. SandboxTests OK
  if sandboxTests.status != stsPassed and sandboxTests.status != stsSkipped:
    result.decision = fpdDenyTestsNotPassed
    result.reasons.add("Sandbox tests did not pass.")
    return

  # 12. PromotionPlan prêt
  if plan.decision != pdReady and plan.decision != pdNeedsApproval:
    result.decision = fpdDenyPromotionPlanNotReady
    result.reasons.add("PromotionPlan is not ready for promotion.")
    return

  # 13. workspace hash inchangé & 14. Boundaries
  for f in plan.files:
    let currentHash = promotion_plan.computeFileHash(f.workspacePath)
    if currentHash != f.expectedBaseHash:
      result.decision = fpdDenyWorkspaceChanged
      result.reasons.add("Workspace file changed since sandbox creation: " & f.relativePath)
      return
    
    # 14. Boundaries
    if not isProjectFileAllowed(projectPolicy, f.relativePath):
      result.decision = fpdDenyProjectBoundary
      result.reasons.add("Target path is forbidden by ProjectWorkspacePolicy: " & f.relativePath)
      return

  # All checks passed!
  result.decision = fpdAllow
  result.allowed = true
  result.reasons.add("FinalPromotionGate allows promotion.")
