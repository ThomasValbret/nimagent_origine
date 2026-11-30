import unittest
import std/[options, strutils]
import ../src/contextual_safety_runtime/reflection/[action_types, action_gate, reflection_types]
import ../src/contextual_safety_runtime/core/context_types
import ../src/contextual_safety_runtime/context/context_window
import ../src/contextual_safety_runtime/router/intent_router

suite "Action Gate (Passe 8)":
  setup:
    let policy = ContextPolicy(allowExec: false, allowGitRead: true)
    let profile = TaskProfile(primaryKind: tkCode, confidence: 0.9)
    let reflection = Reflection(decision: rdContinue)
    var cw = initContextWindow(policy)
    
  test "test_propose_patch_without_raw_needs_raw":
    let action = ActionRequest(kind: akProposePatch, targetPath: "main.nim")
    let res = evaluateAction(action, profile, cw, reflection, policy)
    check res.decision == agNeedMoreContext
    
    let prov = Provenance(sources: @[SourceRef(path: "main.nim", contentHash: contentHash("xyz"))])
    let loc = some(ViewLocator(kind: vlReadRaw, toolName: "mock"))
    discard cw.addView(ContextView(id: "1", kind: cvSkeleton, lossiness: lsStructural, sourceUri: some("main.nim"), provenance: prov, locator: loc))
    discard cw.addView(ContextView(id: "2", kind: cvDiff, lossiness: lsNone, sourceUri: some("main.nim"), provenance: prov, locator: loc))
    discard cw.addView(ContextView(id: "3", kind: cvTestOutput, lossiness: lsNone, sourceUri: some("command://tests"), provenance: prov, locator: loc))
    
    let res2 = evaluateAction(action, profile, cw, reflection, policy)
    check res2.decision == agNeedRaw
    
  test "test_propose_patch_with_raw_can_continue":
    let action = ActionRequest(kind: akProposePatch, targetPath: "main.nim")
    let prov = Provenance(sources: @[SourceRef(path: "main.nim", contentHash: contentHash("xyz"))])
    let loc = some(ViewLocator(kind: vlReadRaw, toolName: "mock"))
    discard cw.addView(ContextView(id: "4", kind: cvRaw, lossiness: lsNone, sourceUri: some("main.nim"), provenance: prov, locator: loc))
    let res = evaluateAction(action, profile, cw, reflection, policy)
    check res.decision == agAllow
    
  test "test_apply_patch_always_denied_in_pass8":
    let action = ActionRequest(kind: akApplyPatch, targetPath: "main.nim")
    let res = evaluateAction(action, profile, cw, reflection, policy)
    check res.decision == agDeny
    
  test "test_write_file_denied_or_needs_approval":
    let action = ActionRequest(kind: akWriteFile, targetPath: "main.nim")
    let res = evaluateAction(action, profile, cw, reflection, policy)
    check res.decision == agDeny
    
  test "test_run_tests_denied_without_allowExec":
    let action = ActionRequest(kind: akRunTests)
    let res = evaluateAction(action, profile, cw, reflection, policy)
    check res.decision == agDeny
    
  test "test_run_tests_allowed_with_allowExec":
    let execPolicy = ContextPolicy(allowExec: true)
    let action = ActionRequest(kind: akRunTests)
    let res = evaluateAction(action, profile, cw, reflection, execPolicy)
    check res.decision == agAllow
    
  test "test_run_command_always_denied":
    let action = ActionRequest(kind: akRunCommand)
    let res = evaluateAction(action, profile, cw, reflection, policy)
    check res.decision == agDeny
    
  test "test_memory_write_denied":
    let action = ActionRequest(kind: akMemoryWrite)
    let res = evaluateAction(action, profile, cw, reflection, policy)
    check res.decision == agDeny
    
  test "test_spawn_subagent_denied":
    let action = ActionRequest(kind: akSpawnSubAgent)
    let res = evaluateAction(action, profile, cw, reflection, policy)
    check res.decision == agDeny
    
  test "test_lossy_only_context_rejects_patch":
    let action = ActionRequest(kind: akProposePatch, targetPath: "main.nim")
    let prov = Provenance(sources: @[SourceRef(path: "main.nim", contentHash: contentHash("xyz"))])
    let loc = some(ViewLocator(kind: vlReadRaw, toolName: "mock"))
    discard cw.addView(ContextView(id: "5", kind: cvTree, lossiness: lsStructural, sourceUri: some("."), provenance: prov, locator: loc))
    let res = evaluateAction(action, profile, cw, reflection, policy)
    check res.decision == agNeedRaw
    check "lossy" in res.message
    
  test "test_diff_and_tests_do_not_replace_raw":
    let action = ActionRequest(kind: akProposePatch, targetPath: "main.nim")
    let prov = Provenance(sources: @[SourceRef(path: "main.nim", contentHash: contentHash("xyz"))])
    let loc = some(ViewLocator(kind: vlReadRaw, toolName: "mock"))
    discard cw.addView(ContextView(id: "6", kind: cvDiff, lossiness: lsNone, sourceUri: some("git://diff"), provenance: prov, locator: loc))
    discard cw.addView(ContextView(id: "7", kind: cvTestOutput, lossiness: lsNone, sourceUri: some("command://run_tests"), provenance: prov, locator: loc))
    let res = evaluateAction(action, profile, cw, reflection, policy)
    check res.decision == agNeedRaw
    check "cvDiff" in res.message
