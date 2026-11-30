import unittest
import std/[options, tables, strutils]
import ../src/contextual_safety_runtime/patch/[patch_types, patch_proposal, patch_review, test_plan]
import ../src/contextual_safety_runtime/reflection/[action_types, action_gate, reflection_types]
import ../src/contextual_safety_runtime/core/context_types
import ../src/contextual_safety_runtime/context/context_window
import ../src/contextual_safety_runtime/router/intent_router

suite "Patch Review (Passe 10)":
  setup:
    let policy = ContextPolicy(allowExec: false, allowGitRead: true)
    let profile = TaskProfile(primaryKind: tkCode, confidence: 0.9)
    let reflection = Reflection(decision: rdContinue)
    var cw = initContextWindow(policy)
    let loc = some(ViewLocator(kind: vlReadRaw, toolName: "mock"))

  test "test_review_rejects_invalid_patch":
    let action = ActionRequest(kind: akProposePatch, targetPath: "main.nim")
    let proposal = newPatchProposal("test task", action, @[], "fix bug", "test_agent")
    
    let res = reviewPatchProposal(proposal, profile, cw, reflection, policy)
    check res.decision == prdReject
    check res.validation.status == ppsRejected
    
  test "test_review_needs_raw_if_validation_needs_raw":
    let action = ActionRequest(kind: akProposePatch, targetPath: "main.nim")
    let hunk = PatchHunk(targetPath: "main.nim", oldStart: 10, oldEnd: 20, newContent: "echo 1")
    let proposal = newPatchProposal("test task", action, @[hunk], "fix bug", "test_agent")
    
    let res = reviewPatchProposal(proposal, profile, cw, reflection, policy)
    check res.decision == prdNeedsRaw
    
  test "test_review_requires_expected_tests_for_code":
    let action = ActionRequest(kind: akProposePatch, targetPath: "main.nim")
    let hunk = PatchHunk(targetPath: "main.nim", oldStart: 10, oldEnd: 20, newContent: "echo 1")
    let proposal = newPatchProposal("test task", action, @[hunk], "fix bug", "test_agent")
    
    let prov = Provenance(sources: @[SourceRef(path: "main.nim", contentHash: contentHash("hash123"))])
    discard cw.addView(ContextView(id: "1", kind: cvRaw, lossiness: lsNone, sourceUri: some("main.nim"), provenance: prov, locator: loc))
    
    let res = reviewPatchProposal(proposal, profile, cw, reflection, policy)
    check res.decision == prdNeedsTests
    
  test "test_review_accepts_valid_patch_with_expected_tests":
    let action = ActionRequest(kind: akProposePatch, targetPath: "main.nim")
    let hunk = PatchHunk(targetPath: "main.nim", oldStart: 10, oldEnd: 20, newContent: "echo 1")
    var proposal = newPatchProposal("test task", action, @[hunk], "fix bug", "test_agent")
    proposal.expectedTests = @["tests/test_main.nim"]
    
    let prov = Provenance(sources: @[SourceRef(path: "main.nim", contentHash: contentHash("hash123"))])
    discard cw.addView(ContextView(id: "1", kind: cvRaw, lossiness: lsNone, sourceUri: some("main.nim"), provenance: prov, locator: loc))
    
    let res = reviewPatchProposal(proposal, profile, cw, reflection, policy)
    check res.decision == prdAcceptForProposal
    
  test "test_review_warns_tests_not_executed_against_patch":
    let action = ActionRequest(kind: akProposePatch, targetPath: "main.nim")
    let hunk = PatchHunk(targetPath: "main.nim", oldStart: 10, oldEnd: 20, newContent: "echo 1")
    var proposal = newPatchProposal("test task", action, @[hunk], "fix bug", "test_agent")
    proposal.expectedTests = @["tests/test_main.nim"]
    
    let prov = Provenance(sources: @[SourceRef(path: "main.nim", contentHash: contentHash("hash123"))])
    discard cw.addView(ContextView(id: "1", kind: cvRaw, lossiness: lsNone, sourceUri: some("main.nim"), provenance: prov, locator: loc))
    
    let res = reviewPatchProposal(proposal, profile, cw, reflection, policy)
    check res.warnings.len > 0
    check "not executed" in res.warnings[0]
    
  test "test_review_rejects_path_traversal":
    let action = ActionRequest(kind: akProposePatch, targetPath: "../main.nim")
    let hunk = PatchHunk(targetPath: "../main.nim", oldStart: 10, oldEnd: 20, newContent: "echo 1")
    let proposal = newPatchProposal("test task", action, @[hunk], "fix bug", "test_agent")
    
    let prov = Provenance(sources: @[SourceRef(path: "../main.nim", contentHash: contentHash("hash123"))])
    discard cw.addView(ContextView(id: "1", kind: cvRaw, lossiness: lsNone, sourceUri: some("../main.nim"), provenance: prov, locator: loc))
    
    let res = reviewPatchProposal(proposal, profile, cw, reflection, policy)
    check res.decision == prdReject
    
  test "test_review_requires_approval_for_large_hunk":
    let action = ActionRequest(kind: akProposePatch, targetPath: "main.nim")
    let hunk = PatchHunk(targetPath: "main.nim", oldStart: 10, oldEnd: 300, newContent: "echo 1")
    var proposal = newPatchProposal("test task", action, @[hunk], "fix bug", "test_agent")
    proposal.expectedTests = @["tests/test_main.nim"]
    
    let prov = Provenance(sources: @[SourceRef(path: "main.nim", contentHash: contentHash("hash123"))])
    discard cw.addView(ContextView(id: "1", kind: cvRaw, lossiness: lsNone, sourceUri: some("main.nim"), provenance: prov, locator: loc))
    
    let res = reviewPatchProposal(proposal, profile, cw, reflection, policy)
    check res.decision == prdNeedsHumanApproval
    
  test "test_review_rejects_generated_cache_paths":
    let action = ActionRequest(kind: akProposePatch, targetPath: "nimcache/main.nim")
    let hunk = PatchHunk(targetPath: "nimcache/main.nim", oldStart: 10, oldEnd: 20, newContent: "echo 1")
    var proposal = newPatchProposal("test task", action, @[hunk], "fix bug", "test_agent")
    proposal.expectedTests = @["tests/test_main.nim"]
    
    let prov = Provenance(sources: @[SourceRef(path: "nimcache/main.nim", contentHash: contentHash("hash123"))])
    discard cw.addView(ContextView(id: "1", kind: cvRaw, lossiness: lsNone, sourceUri: some("nimcache/main.nim"), provenance: prov, locator: loc))
    
    let res = reviewPatchProposal(proposal, profile, cw, reflection, policy)
    check res.decision == prdReject
    
  test "test_expected_test_plan_requires_exec_permission":
    let action = ActionRequest(kind: akProposePatch, targetPath: "main.nim")
    let hunk = PatchHunk(targetPath: "main.nim", oldStart: 10, oldEnd: 20, newContent: "echo 1")
    var proposal = newPatchProposal("test task", action, @[hunk], "fix bug", "test_agent")
    proposal.expectedTests = @["tests/test_main.nim"]
    
    let prov = Provenance(sources: @[SourceRef(path: "main.nim", contentHash: contentHash("hash123"))])
    discard cw.addView(ContextView(id: "1", kind: cvRaw, lossiness: lsNone, sourceUri: some("main.nim"), provenance: prov, locator: loc))
    
    let res = reviewPatchProposal(proposal, profile, cw, reflection, policy)
    check res.testPlan.requiresExecPermission == true
    check res.testPlan.canRunAutomatically == false
