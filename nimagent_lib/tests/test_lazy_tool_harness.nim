import unittest
import ../src/contextual_safety_runtime/core/context_types
import ../src/contextual_safety_runtime/context/context_window
import ../src/contextual_safety_runtime/context/lazy_tool_harness
import std/[tables, options, strutils]

suite "Lazy Tool Harness (Passe 3A)":
  setup:
    var policy = ContextPolicy(maxInputTokens: 5000, allowWrite: false, allowExec: false, allowNetwork: false, allowGitRead: true)
    var cw = initContextWindow(policy)
    var harness = initLazyToolHarness()
    harness.registerDefaultTools()

  test "test_register_default_tools":
    check harness.specs.hasKey("read_raw")
    check harness.specs.hasKey("list_project")
    check harness.specs["read_raw"].determinism == ctdPureDeterministic

  test "test_unknown_tool_returns_not_found":
    let call = ContextToolCall(id: "call_1", toolName: "unknown_magic", args: initTable[string, string](), reason: "")
    let res = harness.runTool(cw, call)
    check res.status == ctsNotFound

  test "test_read_raw_produces_cvRaw":
    let call = ContextToolCall(id: "call_2", toolName: "read_raw", args: {"path": "tests/fixtures/fake_nim_project/src/simple.nim"}.toTable(), reason: "")
    let res = harness.runTool(cw, call)
    check res.status == ctsOk
    check res.producedViews.len == 1
    check res.producedViews[0].kind == cvRaw

  test "test_read_raw_adds_view_to_context_window":
    let call = ContextToolCall(id: "call_3", toolName: "read_raw", args: {"path": "tests/fixtures/fake_nim_project/src/simple.nim"}.toTable(), reason: "")
    let res = harness.runTool(cw, call)
    check res.status == ctsOk
    check res.addedViewIds.len == 1
    check cw.activeViews.hasKey(res.addedViewIds[0])

  test "test_read_skeleton_produces_structural_view":
    let call = ContextToolCall(id: "call_4", toolName: "read_skeleton", args: {"path": "tests/fixtures/fake_nim_project/src/simple.nim"}.toTable(), reason: "")
    let res = harness.runTool(cw, call)
    check res.status == ctsOk
    check res.producedViews[0].kind == cvSkeleton
    check res.producedViews[0].lossiness == lsStructural

  test "test_read_symbols_produces_structural_view":
    let call = ContextToolCall(id: "call_5", toolName: "read_symbols", args: {"path": "tests/fixtures/fake_nim_project/src/simple.nim"}.toTable(), reason: "")
    let res = harness.runTool(cw, call)
    check res.status == ctsOk
    check res.producedViews[0].kind == cvSymbols

  test "test_list_project_produces_tree_view":
    let call = ContextToolCall(id: "call_6", toolName: "list_project", args: {"root": "tests/fixtures/fake_nim_project/src"}.toTable(), reason: "")
    let res = harness.runTool(cw, call)
    check res.status == ctsOk
    check res.producedViews[0].kind == cvTree

  test "test_duplicate_tool_call_does_not_duplicate_view":
    let call1 = ContextToolCall(id: "call_7a", toolName: "read_raw", args: {"path": "tests/fixtures/fake_nim_project/src/simple.nim"}.toTable(), reason: "")
    let call2 = ContextToolCall(id: "call_7b", toolName: "read_raw", args: {"path": "tests/fixtures/fake_nim_project/src/simple.nim"}.toTable(), reason: "")
    let res1 = harness.runTool(cw, call1)
    let res2 = harness.runTool(cw, call2)
    check cw.activeViews.len == 1
    check "already present" in res2.content
    check res1.addedViewIds[0] == res2.addedViewIds[0]

  test "test_invalid_raw_range_returns_invalid_args_or_warning":
    let call = ContextToolCall(id: "call_8", toolName: "read_raw_range", args: {"path": "tests/fixtures/fake_nim_project/src/simple.nim", "lineStart": "100", "lineEnd": "50"}.toTable(), reason: "")
    let res = harness.runTool(cw, call)
    check res.status == ctsOk
    check res.producedViews.len == 1
    check res.warnings.len > 0
    check "swapping bounds" in res.warnings[0]

  test "test_tool_result_contains_call_id":
    let call = ContextToolCall(id: "call_9", toolName: "read_raw", args: {"path": "tests/fixtures/fake_nim_project/src/simple.nim"}.toTable(), reason: "")
    let res = harness.runTool(cw, call)
    check res.callId == "call_9"

  test "test_denied_exec_tool_without_permission":
    # Using run_tests which requires exec permission
    # policy allowExec is false
    let call = ContextToolCall(id: "call_10", toolName: "run_tests", args: {"mode": "nimble_test"}.toTable(), reason: "")
    let res = harness.runTool(cw, call)
    check res.status == ctsDenied

  test "test_read_diff_registered":
    check harness.specs.hasKey("read_diff")
    check harness.specs["read_diff"].determinism == ctdImpureDeterministic

  test "test_read_diff_returns_cvDiff_or_clean_failure_outside_git":
    let call = ContextToolCall(id: "call_11", toolName: "read_diff", args: {"path": "tests/"}.toTable(), reason: "")
    let res = harness.runTool(cw, call)
    check res.status == ctsOk
    check res.producedViews.len == 1
    check res.producedViews[0].kind == cvDiff
    check res.producedViews[0].sourceUri.get() == "git://diff"

  test "test_run_tests_truncates_large_output":
    cw.policy.allowExec = true
    let call = ContextToolCall(id: "call_12", toolName: "run_tests", args: {"mode": "nim_file", "path": "tests/test_context_views.nim", "maxOutputChars": "10"}.toTable(), reason: "")
    let res = harness.runTool(cw, call)
    check res.status == ctsOk
    check res.truncated == true
    check res.producedViews[0].lossiness == lsExtractive
    check "truncated" in res.warnings[0]

  test "test_run_tests_denied_without_allowExec":
    let call = ContextToolCall(id: "call_13", toolName: "run_tests", args: {"mode": "nimble_test"}.toTable(), reason: "")
    let res = harness.runTool(cw, call)
    check res.status == ctsDenied

  test "test_run_tests_accepts_only_tests_nim_path":
    cw.policy.allowExec = true # Temporarily allow
    let call1 = ContextToolCall(id: "call_14a", toolName: "run_tests", args: {"mode": "nim_file", "path": "src/main.nim"}.toTable(), reason: "")
    let res1 = harness.runTool(cw, call1)
    check res1.status == ctsInvalidArgs
    
    let call2 = ContextToolCall(id: "call_14b", toolName: "run_tests", args: {"mode": "nim_file", "path": "tests/test_lazy_tool_harness.nim;"}.toTable(), reason: "")
    let res2 = harness.runTool(cw, call2)
    check res2.status == ctsInvalidArgs

  test "test_run_tests_rejects_arbitrary_command":
    cw.policy.allowExec = true
    let call = ContextToolCall(id: "call_15", toolName: "run_tests", args: {"command": "rm -rf /"}.toTable(), reason: "")
    let res = harness.runTool(cw, call)
    check res.status == ctsInvalidArgs # mode is missing

  test "test_run_tests_returns_exit_code_and_metadata":
    cw.policy.allowExec = true
    # Run a test that should pass
    let call = ContextToolCall(id: "call_16", toolName: "run_tests", args: {"mode": "nim_file", "path": "tests/test_context_views.nim"}.toTable(), reason: "")
    let res = harness.runTool(cw, call)
    check res.status == ctsOk
    check res.exitCode.isSome()
    check res.durationMs > 0
    check res.timedOut == false
    check res.producedViews[0].kind == cvTestOutput

  test "test_run_tests_timeout_returns_ctsTimeout":
    cw.policy.allowExec = true
    # Give a tiny timeout so it fails immediately
    let call = ContextToolCall(id: "call_17", toolName: "run_tests", args: {"mode": "nim_file", "path": "tests/test_context_views.nim", "timeoutMs": "1"}.toTable(), reason: "")
    let res = harness.runTool(cw, call)
    check res.status == ctsTimeout
    check res.timedOut == true
    cw.policy.allowExec = false

  test "test_security_blocks_path_traversal":
    let call = ContextToolCall(id: "call_18", toolName: "read_raw", args: {"path": "../../../etc/passwd"}.toTable(), reason: "")
    let res = harness.runTool(cw, call)
    check res.status == ctsDenied
    check "Path traversal" in res.error

  test "test_security_blocks_forbidden_path":
    let call = ContextToolCall(id: "call_19", toolName: "read_raw", args: {"path": "/etc/shadow"}.toTable(), reason: "")
    let res = harness.runTool(cw, call)
    check res.status == ctsDenied
    check "interdit" in res.error
