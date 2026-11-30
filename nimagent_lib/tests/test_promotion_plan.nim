import unittest
import std/[os, strutils, hashes, tables]
import ../src/contextual_safety_runtime/patch/[patch_types, patch_sandbox, patch_proposal, promotion_plan]
import ../src/contextual_safety_runtime/reflection/[action_types]
import ../src/contextual_safety_runtime/core/context_types

proc computeHash(path: string): ContentHash =
  contentHash($hash(readFile(path)))

suite "Promotion Plan (Passe 14A)":
  setup:
    let testWorkspace = getTempDir() / "nimagent_test_workspace4"
    if dirExists(testWorkspace):
      removeDir(testWorkspace)
    createDir(testWorkspace)
    writeFile(testWorkspace / "math.nim", "proc sum*(a, b: int): int = a + b")
    
    var sandbox = initSandbox(testWorkspace, "test14")
    writeFile(sandbox.sandboxPath / "math.nim", "proc sum*(a, b: int): int = a + b + 0")
    
    let baseHash = computeHash(testWorkspace / "math.nim")
    
    var proposal = newPatchProposal("task", ActionRequest(), @[], "fix", "agent")
    proposal.baseHashes["math.nim"] = baseHash
    
    let review = PatchReviewResult(decision: prdAcceptForProposal)
    let applyRes = SandboxPatchApplyResult(status: spasApplied, changedPaths: @["math.nim"], sandboxId: sandbox.id)

  teardown:
    sandbox.destroySandbox()
    let testWorkspace = getTempDir() / "nimagent_test_workspace4"
    if dirExists(testWorkspace):
      removeDir(testWorkspace)

  test "test_promotion_plan_ready_when_tests_passed":
    let testReport = SandboxTestReport(status: stsPassed, runs: @[SandboxTestRun(status: stsPassed)])
    let plan = buildPromotionPlan(proposal, review, applyRes, testReport, testWorkspace, sandbox)
    
    check plan.decision == pdReady
    check plan.files.len == 1
    check plan.files[0].workspaceMatchesBase == true

  test "test_promotion_plan_rejects_failed_tests":
    let testReport = SandboxTestReport(status: stsFailed, runs: @[SandboxTestRun(status: stsFailed)])
    let plan = buildPromotionPlan(proposal, review, applyRes, testReport, testWorkspace, sandbox)
    
    check plan.decision == pdRejected

  test "test_promotion_plan_requires_approval_when_tests_missing":
    let testReport = SandboxTestReport(status: stsPassed, runs: @[])
    let plan = buildPromotionPlan(proposal, review, applyRes, testReport, testWorkspace, sandbox)
    
    check plan.decision == pdNeedsApproval

  test "test_promotion_plan_detects_workspace_changed":
    let testReport = SandboxTestReport(status: stsPassed, runs: @[SandboxTestRun(status: stsPassed)])
    
    writeFile(testWorkspace / "math.nim", "proc sum*(a, b: int): int = a + b + 1")
    
    let plan = buildPromotionPlan(proposal, review, applyRes, testReport, testWorkspace, sandbox)
    
    check plan.decision == pdWorkspaceChanged
    check plan.files[0].workspaceMatchesBase == false

  test "test_promotion_plan_rejects_path_traversal":
    let testReport = SandboxTestReport(status: stsPassed, runs: @[SandboxTestRun(status: stsPassed)])
    let applyResTraversal = SandboxPatchApplyResult(status: spasApplied, changedPaths: @["../outside.nim"], sandboxId: sandbox.id)
    
    let plan = buildPromotionPlan(proposal, review, applyResTraversal, testReport, testWorkspace, sandbox)
    
    check plan.decision == pdRejected

  test "test_promotion_plan_uses_only_changed_paths":
    let testReport = SandboxTestReport(status: stsPassed, runs: @[SandboxTestRun(status: stsPassed)])
    writeFile(sandbox.sandboxPath / "parasite.nim", "echo hack")
    
    let plan = buildPromotionPlan(proposal, review, applyRes, testReport, testWorkspace, sandbox)
    
    check plan.files.len == 1
    check plan.files[0].relativePath == "math.nim"

  test "test_promotion_plan_requires_approval_if_review_requires_it":
    let reviewNeedsApproval = PatchReviewResult(decision: prdNeedsHumanApproval)
    let testReport = SandboxTestReport(status: stsPassed, runs: @[SandboxTestRun(status: stsPassed)])
    
    let plan = buildPromotionPlan(proposal, reviewNeedsApproval, applyRes, testReport, testWorkspace, sandbox)
    
    check plan.decision == pdNeedsApproval
