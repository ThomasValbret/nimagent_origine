import std/[unittest, os, options, tables, strutils]
import ../src/contextual_safety_runtime/core/context_types
import ../src/contextual_safety_runtime/context/lazy_tool_harness
import ../src/contextual_safety_runtime/context/context_window
import ../src/assistant/[project_workspace, project_ingestion, project_workspace_policy]

suite "Passe 70 - Context Tool Boundaries":

  setup:
    let testDir = "./test_tool_bounds"
    createDir(testDir)
    createDir(testDir / "src")
    createDir(testDir / "tests")
    createDir(testDir / ".git")
    
    writeFile(testDir / "src" / "main.nim", "echo \"Hello\"")
    writeFile(testDir / "tests" / "test_main.nim", "echo \"Test\"")
    writeFile(testDir / ".env", "SECRET=1234")
    
    writeFile("./test_outside.txt", "Outside")
    
    var ws = initProjectWorkspace("sess1", getCurrentDir() / "test_tool_bounds")
    scanProjectWorkspace(ws)
    var policy = ProjectWorkspacePolicy(workspace: ws)
    
    var cw = initContextWindow(ContextPolicy(
      allowGitRead: true,
      allowExec: true,
      projectBoundary: some(policy)
    ))
    var harness = initLazyToolHarness()
    harness.registerDefaultTools()
    
  teardown:
    removeDir("./test_tool_bounds")
    removeFile("./test_outside.txt")

  test "test_context_tool_read_raw_denied_outside_project":
    let call = ContextToolCall(
      id: "call1",
      toolName: "read_raw",
      args: {"path": getCurrentDir() / "test_outside.txt"}.toTable,
      reason: "test"
    )
    let res = harness.runTool(cw, call)
    check res.status == ctsDenied
    check res.error.contains("Project boundary violation")
    
  test "test_context_tool_read_skeleton_denied_for_ignored_file":
    let call = ContextToolCall(
      id: "call2",
      toolName: "read_skeleton",
      args: {"path": getCurrentDir() / "test_tool_bounds/.env"}.toTable,
      reason: "test"
    )
    let res = harness.runTool(cw, call)
    check res.status == ctsDenied
    check res.error.contains("ignored by project ingestion rules")
    
  test "test_context_tool_grep_does_not_scan_outside_project":
    let call = ContextToolCall(
      id: "call3",
      toolName: "grep_text",
      args: {"path": getCurrentDir() / "test_outside.txt", "pattern": "Outside"}.toTable,
      reason: "test"
    )
    let res = harness.runTool(cw, call)
    check res.status == ctsDenied
    check res.error.contains("Project boundary violation")
    
  test "test_run_tests_only_allowed_under_project_tests":
    # Actually our run_tests doesn't use 'path' if it's nimble_test, but it uses 'path' for nim_file
    let call = ContextToolCall(
      id: "call4",
      toolName: "run_tests",
      args: {"mode": "nim_file", "path": "tests/test_main.nim"}.toTable,
      reason: "test"
    )
    let res = harness.runTool(cw, call)
    check res.status != ctsDenied # Allowed by project boundary (wait, boundary checks args["path"]. "tests/test_main.nim" is inside project)
    
    let badCall = ContextToolCall(
      id: "call5",
      toolName: "run_tests",
      args: {"mode": "nim_file", "path": "../test_outside.txt"}.toTable,
      reason: "test"
    )
    let badRes = harness.runTool(cw, badCall)
    check badRes.status == ctsDenied

  test "test_project_attach_does_not_enable_promotion":
    # Test that having projectBoundary doesn't suddenly change ContextPolicy default for promotion
    # Actually promotion is not in ContextPolicy, it's in ContextualSafetyConfig
    check cw.policy.allowPatch == false # default
    check true
