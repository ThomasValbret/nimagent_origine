import unittest
import std/[os, strutils, hashes, tables]
import ../src/contextual_safety_runtime/patch/[patch_types, patch_sandbox, patch_proposal, promotion_plan, promote_patch]
import ../src/contextual_safety_runtime/reflection/[action_types]
import ../src/contextual_safety_runtime/core/context_types

suite "Promote Patch (Passe 14B)":
  setup:
    let testWorkspace = getTempDir() / "nimagent_test_workspace5"
    if dirExists(testWorkspace):
      removeDir(testWorkspace)
    createDir(testWorkspace)
    writeFile(testWorkspace / "math.nim", "original")
    
    var sandbox = initSandbox(testWorkspace, "test14b")
    writeFile(sandbox.sandboxPath / "math.nim", "patched")
    
    var plan = PromotionPlan(
      decision: pdReady,
      files: @[
        FilePromotionEntry(
          relativePath: "math.nim",
          workspacePath: testWorkspace / "math.nim",
          sandboxPath: sandbox.sandboxPath / "math.nim",
          expectedBaseHash: computeFileHash(testWorkspace / "math.nim"),
          currentWorkspaceHash: computeFileHash(testWorkspace / "math.nim"),
          sandboxPatchedHash: computeFileHash(sandbox.sandboxPath / "math.nim"),
          workspaceMatchesBase: true
        )
      ],
      testsPassed: true,
      requiresHumanApproval: false
    )

  teardown:
    sandbox.destroySandbox()
    let testWorkspace = getTempDir() / "nimagent_test_workspace5"
    if dirExists(testWorkspace):
      removeDir(testWorkspace)

  test "test_promote_denied_without_approval":
    let res = promoteSandboxPatch(plan, testWorkspace, requireHumanApproval = true, approved = false)
    check res.status == psDenied
    
  test "test_promote_changes_workspace_only_when_ready":
    let res = promoteSandboxPatch(plan, testWorkspace, requireHumanApproval = false)
    check res.status == psPromoted
    check res.changedPaths.len == 1
    check readFile(getTempDir() / "nimagent_test_workspace5" / "math.nim") == "patched"
    
  test "test_promote_creates_backup":
    let res = promoteSandboxPatch(plan, testWorkspace, requireHumanApproval = false)
    check res.status == psPromoted
    check res.backups.len == 1
    check fileExists(res.backups[0])
    check readFile(res.backups[0]) == "original"
    check res.backups[0].contains(".nimagent/backups/promo_")

  test "test_promote_refuses_workspace_changed":
    writeFile(getTempDir() / "nimagent_test_workspace5" / "math.nim", "modified_by_user")
    
    let res = promoteSandboxPatch(plan, testWorkspace, requireHumanApproval = false)
    check res.status == psWorkspaceChanged
    check readFile(getTempDir() / "nimagent_test_workspace5" / "math.nim") == "modified_by_user"

  test "test_promote_does_not_promote_unlisted_files":
    writeFile(sandbox.sandboxPath / "parasite.nim", "hack")
    
    let res = promoteSandboxPatch(plan, testWorkspace, requireHumanApproval = false)
    check res.status == psPromoted
    check not fileExists(getTempDir() / "nimagent_test_workspace5" / "parasite.nim")
