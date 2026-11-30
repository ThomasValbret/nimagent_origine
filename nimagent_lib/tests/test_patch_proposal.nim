import unittest
import std/[options, tables, strutils]
import ../src/contextual_safety_runtime/patch/[patch_types, patch_proposal, patch_validator]
import ../src/contextual_safety_runtime/reflection/[action_types, action_gate, reflection_types]
import ../src/contextual_safety_runtime/core/context_types
import ../src/contextual_safety_runtime/context/context_window
import ../src/contextual_safety_runtime/router/intent_router

suite "Patch Proposal (Passe 9)":
  setup:
    let policy = ContextPolicy(allowExec: false, allowGitRead: true)
    let profile = TaskProfile(primaryKind: tkCode, confidence: 0.9)
    let reflection = Reflection(decision: rdContinue)
    var cw = initContextWindow(policy)
    let loc = some(ViewLocator(kind: vlReadRaw, toolName: "mock"))

  test "test_patch_proposal_without_raw_needs_raw":
    let action = ActionRequest(kind: akProposePatch, targetPath: "main.nim")
    let hunk = PatchHunk(targetPath: "main.nim", oldStart: 10, oldEnd: 20, newContent: "echo 1")
    let proposal = newPatchProposal("test task", action, @[hunk], "fix bug", "test_agent")
    
    let res = validatePatchProposal(proposal, profile, cw, reflection, policy)
    check res.status == ppsNeedsRaw
    
  test "test_patch_proposal_with_raw_can_validate":
    let action = ActionRequest(kind: akProposePatch, targetPath: "main.nim")
    let hunk = PatchHunk(targetPath: "main.nim", oldStart: 10, oldEnd: 20, newContent: "echo 1")
    let proposal = newPatchProposal("test task", action, @[hunk], "fix bug", "test_agent")
    
    let prov = Provenance(sources: @[SourceRef(path: "main.nim", contentHash: contentHash("hash123"))])
    discard cw.addView(ContextView(id: "1", kind: cvRaw, lossiness: lsNone, sourceUri: some("main.nim"), provenance: prov, locator: loc))
    
    let res = validatePatchProposal(proposal, profile, cw, reflection, policy)
    check res.status == ppsValidated
    
  test "test_diff_and_tests_do_not_replace_raw_for_patch":
    let action = ActionRequest(kind: akProposePatch, targetPath: "main.nim")
    let hunk = PatchHunk(targetPath: "main.nim", oldStart: 10, oldEnd: 20, newContent: "echo 1")
    let proposal = newPatchProposal("test task", action, @[hunk], "fix bug", "test_agent")
    
    let prov = Provenance(sources: @[SourceRef(path: "main.nim", contentHash: contentHash("hash123"))])
    discard cw.addView(ContextView(id: "1", kind: cvDiff, lossiness: lsNone, sourceUri: some("main.nim"), provenance: prov, locator: loc))
    discard cw.addView(ContextView(id: "2", kind: cvTestOutput, lossiness: lsNone, sourceUri: some("command://tests"), provenance: prov, locator: loc))
    
    let res = validatePatchProposal(proposal, profile, cw, reflection, policy)
    check res.status == ppsNeedsRaw
    
  test "test_patch_hunk_outside_raw_range_needs_raw":
    let action = ActionRequest(kind: akProposePatch, targetPath: "main.nim")
    let hunk = PatchHunk(targetPath: "main.nim", oldStart: 40, oldEnd: 50, newContent: "echo 1")
    let proposal = newPatchProposal("test task", action, @[hunk], "fix bug", "test_agent")
    
    let prov = Provenance(sources: @[SourceRef(path: "main.nim", contentHash: contentHash("hash123"), lineRange: some(LineRange(first: 1, last: 20)))])
    discard cw.addView(ContextView(id: "1", kind: cvRaw, lossiness: lsNone, sourceUri: some("main.nim"), provenance: prov, locator: loc))
    
    let res = validatePatchProposal(proposal, profile, cw, reflection, policy)
    check res.status == ppsNeedsRaw
    
  test "test_patch_base_hash_mismatch_rejected":
    let action = ActionRequest(kind: akProposePatch, targetPath: "main.nim")
    let hunk = PatchHunk(targetPath: "main.nim", oldStart: 10, oldEnd: 20, newContent: "echo 1")
    var proposal = newPatchProposal("test task", action, @[hunk], "fix bug", "test_agent")
    proposal.baseHashes["main.nim"] = contentHash("expected_hash")
    
    let prov = Provenance(sources: @[SourceRef(path: "main.nim", contentHash: contentHash("actual_hash"))])
    discard cw.addView(ContextView(id: "1", kind: cvRaw, lossiness: lsNone, sourceUri: some("main.nim"), provenance: prov, locator: loc))
    
    let res = validatePatchProposal(proposal, profile, cw, reflection, policy)
    check res.status == ppsRejected
    
  test "test_empty_patch_rejected":
    let action = ActionRequest(kind: akProposePatch, targetPath: "main.nim")
    let proposal = newPatchProposal("test task", action, @[], "fix bug", "test_agent")
    
    let prov = Provenance(sources: @[SourceRef(path: "main.nim", contentHash: contentHash("hash123"))])
    discard cw.addView(ContextView(id: "1", kind: cvRaw, lossiness: lsNone, sourceUri: some("main.nim"), provenance: prov, locator: loc))
    
    let res = validatePatchProposal(proposal, profile, cw, reflection, policy)
    check res.status == ppsRejected
    
  test "test_patch_render_does_not_apply":
    let action = ActionRequest(kind: akProposePatch, targetPath: "main.nim")
    let hunk = PatchHunk(targetPath: "main.nim", oldStart: 10, oldEnd: 20, newContent: "echo 1")
    let proposal = newPatchProposal("test task", action, @[hunk], "fix bug", "test_agent")
    
    let text = renderPatchProposal(proposal)
    check "=== Patch Proposal" in text
    check "main.nim" in text
    check "echo 1" in text
