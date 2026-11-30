import std/[unittest, os, asyncdispatch, options, tables]
import ../src/assistant/[project_workspace, project_workspace_policy, project_ingestion]
import ../src/contextual_safety_runtime/core/context_types
import ../src/contextual_safety_runtime/context/[context_window, view_builder]
import ../src/contextual_safety_runtime/patch/[patch_types, patch_validator]
import ../src/contextual_safety_runtime/reflection/[action_types, reflection_types]
import ../src/contextual_safety_runtime/router/intent_router

const TestRoot = "/tmp/nimagent_stale_guard_root"

proc setupEnv() =
  removeDir(TestRoot)
  createDir(TestRoot)
  createDir(TestRoot / "src")
  writeFile(TestRoot / "src/math.nim", "proc add*(a, b: int): int =\n  a - b\n")

suite "Passe 75 - Project Code Debug Stale Guard":
  setup:
    setupEnv()
    
  test "test_patch_validator_rejects_stale_raw_view":
    # 1. Init workspace
    var ws = initProjectWorkspace("sess", TestRoot)
    scanProjectWorkspace(ws)
    
    # 2. Build Policy & ContextWindow
    var policy = ContextPolicy(
      allowPatch: true, 
      workspaceRoot: TestRoot,
      projectBoundary: some(ProjectWorkspacePolicy(workspace: ws))
    )
    var cw = initContextWindow(policy)
    
    # 3. Add fresh view
    let path = TestRoot / "src/math.nim"
    let view = buildRawRangeView(path, 1, 2)
    discard cw.addView(view)
    
    # 4. Modify file on disk to make view stale
    writeFile(path, "proc add*(a, b: int): int =\n  a + b\n")
    
    # 5. Propose patch targeting the file
    let prop = PatchProposal(
      relatedAction: ActionRequest(kind: akProposePatch, targetPath: "src/math.nim"),
      hunks: @[
        PatchHunk(
          targetPath: "src/math.nim",
          oldStart: 1, oldEnd: 2,
          newContent: "proc add*(a, b: int): int =\n  a + b\n"
        )
      ],
      baseHashes: {"src/math.nim": view.provenance.sources[0].contentHash}.toTable
    )
    
    let res = validatePatchProposal(prop, TaskProfile(primaryKind: tkCode), cw, Reflection(), policy)
    
    # The view should be ignored because it is stale relative to disk.
    # Therefore, no covering raw view is found -> ppsNeedsRaw
    check res.status == ppsNeedsRaw
    
    # Verify the check message
    var foundStaleCheck = false
    for c in res.checks:
      if c.kind == pvcRawCoversHunkRange and not c.passed:
        foundStaleCheck = true
    check foundStaleCheck == true

  teardown:
    removeDir(TestRoot)
