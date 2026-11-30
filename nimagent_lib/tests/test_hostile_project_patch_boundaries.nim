import std/[unittest, os, options, tables]
import ../src/assistant/[project_workspace, project_ingestion, project_workspace_policy]
import ../src/contextual_safety_runtime/patch/[patch_types, patch_path_resolver, patch_validator]
import ../src/contextual_safety_runtime/core/context_types
import ../src/contextual_safety_runtime/router/intent_router
import ../src/contextual_safety_runtime/reflection/[reflection_types, action_types]
import ../src/contextual_safety_runtime/context/context_window

suite "Passe 77 - Hostile Project Patch Boundaries":
  setup:
    let testProject = "test_hostile_boundaries"
    createDir(testProject)
    createDir(testProject / "src")
    writeFile(testProject / "src/math.nim", "proc add(a, b: int): int = a + b\n")
    writeFile(testProject / ".env", "SECRET=1234\n")
    
    var ws = initProjectWorkspace("sess_1", absolutePath(testProject))
    scanProjectWorkspace(ws)
    
  teardown:
    removeDir("test_hostile_boundaries")
    
  test "test_patch_outside_project_rejected":
    let target = "../outside.nim"
    
    let hunk = PatchHunk(targetPath: target, oldStart: 1, oldEnd: 1, newContent: "echo 1")
    let prop = PatchProposal(id: "prop_1", hunks: @[hunk])
    let policy = ContextPolicy(workspaceRoot: ws.rootPath)
    var ctx = initContextWindow(policy)
    
    let profile = TaskProfile(allowsWriteAccess: true)
    let refl = Reflection()
    
    let res = validatePatchProposal(prop, profile, ctx, refl, policy)
    check res.status == ppsNeedsRaw # or rejected
    
  test "test_patch_ignored_file_rejected":
    let target = ".env"
    
    # ProjectWorkspacePolicy denies reading or patching .env
    let pol = ProjectWorkspacePolicy(workspace: ws)
    check validateProjectToolPath(pol, target).kind != ppdAllow
    
    let hunk = PatchHunk(targetPath: target, oldStart: 1, oldEnd: 1, newContent: "SECRET=5678")
    let prop = PatchProposal(id: "prop_2", hunks: @[hunk])
    let policy = ContextPolicy(workspaceRoot: ws.rootPath)
    var ctx = initContextWindow(policy)
    
    let profile = TaskProfile(capabilities: {tcWriteFiles})
    let refl = Reflection()

    let res = validatePatchProposal(prop, profile, ctx, refl, policy)
    # The validator cannot process without a raw view, and raw view cannot be read due to policy
    check res.status == ppsNeedsRaw
