import unittest
import std/[os, strutils]
import ../src/contextual_safety_runtime/patch/[patch_types, patch_sandbox, patch_proposal, sandbox_patch_apply, sandbox_test_runner]
import ../src/contextual_safety_runtime/reflection/[action_types]
import ../src/contextual_safety_runtime/core/context_types

suite "Sandbox Test Runner (Passe 13)":
  setup:
    let testWorkspace = getTempDir() / "nimagent_test_workspace3"
    if dirExists(testWorkspace):
      removeDir(testWorkspace)
    createDir(testWorkspace)
    
    writeFile(testWorkspace / "math.nim", "proc sum*(a, b: int): int = a + b")
    createDir(testWorkspace / "tests")
    writeFile(testWorkspace / "tests" / "test_math.nim", """
import unittest
include ../math

suite "Math":
  test "sum":
    check sum(1, 2) == 3
""")
    writeFile(testWorkspace / "tests" / "test_marker.nim", """
import unittest
import os
suite "Marker":
  test "write":
    writeFile("marker.txt", "done")
    check true
""")
    writeFile(testWorkspace / "tests" / "test_large_output.nim", """
import strutils
echo repeat("A", 15000)
""")

    var sandbox = initSandbox(testWorkspace, "test13")
    let applyRes = SandboxPatchApplyResult(status: spasApplied, changedPaths: @["math.nim"], sandboxId: sandbox.id)

  teardown:
    sandbox.destroySandbox()
    let testWorkspace = getTempDir() / "nimagent_test_workspace3"
    if dirExists(testWorkspace):
      removeDir(testWorkspace)

  test "test_run_tests_denied_without_allowExec":
    let policy = ContextPolicy(allowExec: false)
    let plan = ExpectedTestPlan(tests: @[ExpectedTest(kind: etkNimFile, path: "tests/test_math.nim", commandPreview: "nim c -r tests/test_math.nim")])
    let report = runExpectedTestsInSandbox(sandbox, applyRes, plan, policy)
    
    check report.status == stsDenied

  test "test_run_tests_skipped_if_patch_not_applied":
    let policy = ContextPolicy(allowExec: true)
    let badApply = SandboxPatchApplyResult(status: spasFailed)
    let plan = ExpectedTestPlan(tests: @[ExpectedTest(kind: etkNimFile, path: "tests/test_math.nim", commandPreview: "nim c -r tests/test_math.nim")])
    let report = runExpectedTestsInSandbox(sandbox, badApply, plan, policy)
    
    check report.status == stsInvalidPlan

  test "test_run_nim_file_test_in_sandbox":
    let policy = ContextPolicy(allowExec: true)
    let plan = ExpectedTestPlan(tests: @[ExpectedTest(kind: etkNimFile, path: "tests/test_math.nim", commandPreview: "nim c -r tests/test_math.nim")])
    let report = runExpectedTestsInSandbox(sandbox, applyRes, plan, policy)
    
    check report.status == stsPassed
    check report.runs.len == 1
    check report.runs[0].status == stsPassed
    check report.runs[0].exitCode == 0
    check report.runs[0].stdoutExcerpt != ""

  test "test_run_tests_working_dir_is_sandbox":
    let policy = ContextPolicy(allowExec: true)
    let plan = ExpectedTestPlan(tests: @[ExpectedTest(kind: etkNimFile, path: "tests/test_marker.nim", commandPreview: "nim c -r tests/test_marker.nim")])
    let report = runExpectedTestsInSandbox(sandbox, applyRes, plan, policy)
    
    check report.status == stsPassed
    
    check fileExists(sandbox.sandboxPath / "marker.txt")
    check not fileExists(getTempDir() / "nimagent_test_workspace3" / "marker.txt")

  test "test_run_tests_rejects_manual_or_unknown":
    let policy = ContextPolicy(allowExec: true)
    let plan = ExpectedTestPlan(tests: @[
      ExpectedTest(kind: etkManual, path: "", commandPreview: "python test.py"),
      ExpectedTest(kind: etkUnknown, path: "", commandPreview: "rm -rf /")
    ])
    let report = runExpectedTestsInSandbox(sandbox, applyRes, plan, policy)
    
    check report.status == stsFailed
    check report.runs.len == 2
    check report.runs[0].status == stsSkipped
    check report.runs[1].status == stsSkipped

  test "test_run_tests_rejects_path_outside_tests":
    let policy = ContextPolicy(allowExec: true)
    let plan = ExpectedTestPlan(tests: @[ExpectedTest(kind: etkNimFile, path: "../math.nim", commandPreview: "nim c -r ../math.nim")])
    let report = runExpectedTestsInSandbox(sandbox, applyRes, plan, policy)
    
    check report.status == stsFailed
    check report.runs[0].status == stsDenied
    
  test "test_run_tests_captures_stdout_stderr":
    let policy = ContextPolicy(allowExec: true)
    let plan = ExpectedTestPlan(tests: @[ExpectedTest(kind: etkNimFile, path: "tests/test_math.nim", commandPreview: "nim c -r tests/test_math.nim")])
    let report = runExpectedTestsInSandbox(sandbox, applyRes, plan, policy)
    
    check report.runs[0].stdoutExcerpt != ""

  test "test_run_tests_truncates_large_output":
    let policy = ContextPolicy(allowExec: true)
    let plan = ExpectedTestPlan(tests: @[ExpectedTest(kind: etkNimFile, path: "tests/test_large_output.nim", commandPreview: "nim c -r tests/test_large_output.nim")])
    let report = runExpectedTestsInSandbox(sandbox, applyRes, plan, policy)
    
    check report.runs[0].truncated == true
    check report.runs[0].stdoutExcerpt.len == 10000

  test "test_report_contains_changed_paths":
    let policy = ContextPolicy(allowExec: true)
    let plan = ExpectedTestPlan(tests: @[ExpectedTest(kind: etkNimFile, path: "tests/test_math.nim", commandPreview: "nim c -r tests/test_math.nim")])
    let report = runExpectedTestsInSandbox(sandbox, applyRes, plan, policy)
    
    check report.changedPaths.len == 1
    check report.changedPaths[0] == "math.nim"
