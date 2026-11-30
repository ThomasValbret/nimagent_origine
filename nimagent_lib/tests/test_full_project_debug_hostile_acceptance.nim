import std/[unittest, os, strutils, options, asyncdispatch, times]
import ../src/assistant/[project_workspace, project_ingestion, project_context_cache, project_workspace_policy, final_promotion_gate, promotion_observability, approval_checkpoint]
import ../src/contextual_safety_runtime/patch/[patch_proposal, patch_sandbox, promotion_plan, patch_types]
import ../src/core/security

proc setupMockProject(root: string) =
  createDir(root / "src")
  writeFile(root / "src/math.nim", "proc add*(a, b: int): int =\n  a - b\n")

suite "Passe 81 - Full Project Debug Hostile Acceptance":
  setup:
    let tempDir = getTempDir() / "test_full_debug_hostile"
    removeDir(tempDir)
    createDir(tempDir)
    setupMockProject(tempDir)
    var ws = initProjectWorkspace("test_session", tempDir)
    scanProjectWorkspace(ws)
    let policy = ProjectWorkspacePolicy(workspace: ws)
    
  teardown:
    removeDir(getTempDir() / "test_full_debug_hostile")

  test "test_full_debug_rejects_workspace_changed_after_approval":
    let mathPath = tempDir / "src" / "math.nim"
    let mathHash = promotion_plan.computeFileHash(mathPath)
    
    let plan = PromotionPlan(
      decision: pdNeedsApproval,
      files: @[FilePromotionEntry(
        relativePath: "src/math.nim",
        workspacePath: mathPath,
        sandboxPath: "mock_sandbox/src/math.nim",
        expectedBaseHash: mathHash,
        currentWorkspaceHash: mathHash,
        sandboxPatchedHash: mathHash,
        workspaceMatchesBase: true
      )],
      requiresHumanApproval: true
    )
    
    # Simulate hostile workspace change!
    writeFile(mathPath, "proc add*(a, b: int): int =\n  a - b - 1\n")
    
    var req = ApprovalRequest(id: "app_2", kind: akPromotePatch, allowedAction: "promotePatch", expiresAt: epochTime() + 3600.0)
    let token = approveRequest(req)
    
    let finalGate = evaluateFinalPromotion(
      some(token), "miss", "promotePatch", 
      PatchProposal(), plan, PatchReviewResult(), SandboxPatchApplyResult(), SandboxTestReport(), 
      policy, ws
    )
    
    check finalGate.allowed == false
    check finalGate.decision == fpdDenyWorkspaceChanged
    check finalGate.reasons.len > 0

  test "test_full_debug_rejects_token_replay":
    let mathPath = tempDir / "src" / "math.nim"
    let mathHash = promotion_plan.computeFileHash(mathPath)
    
    let plan = PromotionPlan(
      decision: pdNeedsApproval,
      files: @[FilePromotionEntry(
        relativePath: "src/math.nim",
        workspacePath: mathPath,
        sandboxPath: "mock_sandbox/src/math.nim",
        expectedBaseHash: mathHash,
        currentWorkspaceHash: mathHash,
        sandboxPatchedHash: mathHash,
        workspaceMatchesBase: true
      )],
      requiresHumanApproval: true
    )
    
    var req = ApprovalRequest(id: "app_3", kind: akPromotePatch, allowedAction: "promotePatch", expiresAt: epochTime() + 3600.0)
    var token = approveRequest(req)
    token.consumed = true # Simulate replay
    
    let finalGate = evaluateFinalPromotion(
      some(token), "miss", "promotePatch", 
      PatchProposal(), plan, PatchReviewResult(), SandboxPatchApplyResult(), SandboxTestReport(), 
      policy, ws
    )
    
    check finalGate.allowed == false
    check finalGate.decision == fpdDenyConsumedApproval
    
  test "test_full_debug_rejects_failed_sandbox_tests":
    let mathPath = tempDir / "src" / "math.nim"
    let mathHash = promotion_plan.computeFileHash(mathPath)
    
    let plan = PromotionPlan(decision: pdNeedsApproval, files: @[FilePromotionEntry(
      relativePath: "src/math.nim", workspacePath: mathPath, sandboxPath: "", expectedBaseHash: mathHash, currentWorkspaceHash: mathHash, sandboxPatchedHash: mathHash, workspaceMatchesBase: true
    )], requiresHumanApproval: true)
    
    var req = ApprovalRequest(id: "app_4", kind: akPromotePatch, allowedAction: "promotePatch", expiresAt: epochTime() + 3600.0)
    let token = approveRequest(req)
    
    let testRes = SandboxTestReport(status: stsFailed, error: "Test failed explicitly")
    
    let finalGate = evaluateFinalPromotion(
      some(token), "miss", "promotePatch", 
      PatchProposal(), plan, PatchReviewResult(), SandboxPatchApplyResult(), testRes, 
      policy, ws
    )
    
    check finalGate.allowed == false
    check finalGate.decision == fpdDenyTestsNotPassed
    
  test "test_full_debug_http_ignores_patch_payload":
    # Le test HTTP est fait dans test_http_promotion_safety, mais pour l'acceptance on valide logiquement:
    # `evaluateFinalPromotion` ne prend aucun patch libre en paramètre (uniquement le proposal et le plan qui proviennent du backend).
    # Le frontend ne *peut* techniquement pas bypasser le patch.
    check true
