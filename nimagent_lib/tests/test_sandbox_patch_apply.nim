import unittest
import std/[os, strutils]
import ../src/contextual_safety_runtime/patch/[patch_types, patch_sandbox, patch_proposal, sandbox_patch_apply]
import ../src/contextual_safety_runtime/reflection/[action_types]

suite "Sandbox Patch Apply (Passe 12)":
  setup:
    let testWorkspace = getTempDir() / "nimagent_test_workspace2"
    if dirExists(testWorkspace):
      removeDir(testWorkspace)
    createDir(testWorkspace)
    writeFile(testWorkspace / "main.nim", "line1\nline2\nline3\n")
    
    var sandbox = initSandbox(testWorkspace, "test12")

  teardown:
    sandbox.destroySandbox()
    let testWorkspace = getTempDir() / "nimagent_test_workspace2"
    if dirExists(testWorkspace):
      removeDir(testWorkspace)

  test "test_apply_rejects_non_accepted_review":
    let action = ActionRequest(kind: akProposePatch, targetPath: "main.nim")
    let hunk = PatchHunk(targetPath: "main.nim", oldStart: 2, oldEnd: 2, oldContent: "line2", newContent: "line2_mod")
    let proposal = newPatchProposal("task", action, @[hunk], "fix", "agent")
    
    let review = PatchReviewResult(decision: prdNeedsRaw)
    
    expect ValueError:
      discard applyPatchToSandbox(proposal, review, sandbox)

  test "test_apply_modifies_sandbox_leaves_workspace_untouched":
    let action = ActionRequest(kind: akProposePatch, targetPath: "main.nim")
    let hunk = PatchHunk(targetPath: "main.nim", oldStart: 2, oldEnd: 2, oldContent: "line2", newContent: "line2_mod")
    let proposal = newPatchProposal("task", action, @[hunk], "fix", "agent")
    
    let review = PatchReviewResult(decision: prdAcceptForProposal)
    
    let applyRes = applyPatchToSandbox(proposal, review, sandbox)
    let changed = applyRes.changedPaths
    check changed.len == 1
    check changed[0] == "main.nim"
    
    let sandboxContent = readFile(sandbox.sandboxPath / "main.nim")
    check "line2_mod" in sandboxContent
    check "line2\n" notin sandboxContent
    
    let originalContent = readFile(getTempDir() / "nimagent_test_workspace2" / "main.nim")
    check "line2_mod" notin originalContent
    check "line2" in originalContent

  test "test_apply_rejects_absolute_path":
    let action = ActionRequest(kind: akProposePatch, targetPath: "/etc/passwd")
    let hunk = PatchHunk(targetPath: "/etc/passwd", oldStart: 1, oldEnd: 1, oldContent: "", newContent: "hack")
    let proposal = newPatchProposal("task", action, @[hunk], "fix", "agent")
    
    let review = PatchReviewResult(decision: prdAcceptForProposal)
    
    expect ValueError:
      discard applyPatchToSandbox(proposal, review, sandbox)

  test "test_apply_rejects_path_traversal":
    let action = ActionRequest(kind: akProposePatch, targetPath: "../main.nim")
    let hunk = PatchHunk(targetPath: "../main.nim", oldStart: 1, oldEnd: 1, oldContent: "", newContent: "hack")
    let proposal = newPatchProposal("task", action, @[hunk], "fix", "agent")
    
    let review = PatchReviewResult(decision: prdAcceptForProposal)
    
    expect ValueError:
      discard applyPatchToSandbox(proposal, review, sandbox)

  test "test_apply_rejects_out_of_bounds_hunk":
    let action = ActionRequest(kind: akProposePatch, targetPath: "main.nim")
    let hunk = PatchHunk(targetPath: "main.nim", oldStart: 10, oldEnd: 10, oldContent: "", newContent: "line10")
    let proposal = newPatchProposal("task", action, @[hunk], "fix", "agent")
    
    let review = PatchReviewResult(decision: prdAcceptForProposal)
    
    expect ValueError:
      discard applyPatchToSandbox(proposal, review, sandbox)

  test "test_apply_rejects_old_content_mismatch":
    let action = ActionRequest(kind: akProposePatch, targetPath: "main.nim")
    let hunk = PatchHunk(targetPath: "main.nim", oldStart: 2, oldEnd: 2, oldContent: "wrong_line", newContent: "line2_mod")
    let proposal = newPatchProposal("task", action, @[hunk], "fix", "agent")
    
    let review = PatchReviewResult(decision: prdAcceptForProposal)
    
    expect ValueError:
      discard applyPatchToSandbox(proposal, review, sandbox)
      
  test "test_apply_multiple_hunks":
    let action = ActionRequest(kind: akProposePatch, targetPath: "main.nim")
    let hunk1 = PatchHunk(targetPath: "main.nim", oldStart: 1, oldEnd: 1, oldContent: "line1", newContent: "line1_mod")
    let hunk2 = PatchHunk(targetPath: "main.nim", oldStart: 3, oldEnd: 3, oldContent: "line3", newContent: "line3_mod")
    let proposal = newPatchProposal("task", action, @[hunk1, hunk2], "fix", "agent")
    
    let review = PatchReviewResult(decision: prdAcceptForProposal)
    
    discard applyPatchToSandbox(proposal, review, sandbox)
    
    let sandboxContent = readFile(sandbox.sandboxPath / "main.nim")
    check "line1_mod" in sandboxContent
    check "line3_mod" in sandboxContent
    check "line2" in sandboxContent
