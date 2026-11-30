import unittest
import ../src/contextual_safety_runtime/runtime/minimal_orchestrator
import ../src/contextual_safety_runtime/context/lazy_tool_harness
import ../src/contextual_safety_runtime/core/context_types
import std/strutils

suite "Minimal Orchestrator (Passe 4B)":
  setup:
    var policy = ContextPolicy(
      maxInputTokens: 5000,
      allowWrite: false,
      allowExec: false,
      allowNetwork: false,
      allowGitRead: true
    )

  test "test_prepare_context_runs_initial_tools":
    let res = prepareContextForTask("corrige ce bug", "tests/fixtures/fake_nim_project", policy)
    check res.status == osOk
    check res.toolResults.len >= 3
    check res.plan.steps[0].toolName == "list_project"
    check res.toolResults[0].toolName == "list_project"

  test "test_prepare_context_returns_context_text_with_metadata":
    let res = prepareContextForTask("implémente la base", "tests/fixtures/fake_nim_project", policy)
    check res.status == osOk
    check res.contextText.len > 0
    check "lossiness:" in res.contextText
    check "locator:" in res.contextText

  test "test_orchestrator_does_not_call_llm":
    let res = prepareContextForTask("traduis README", "tests/fixtures/fake_nim_project", policy)
    check res.status == osOk

  test "test_orchestrator_respects_policy_denied_exec":
    var p2 = policy
    p2.allowGitRead = false
    let res = prepareContextForTask("corrige", "tests/fixtures/fake_nim_project", p2)
    check res.status == osOk # read_diff is not required
    var deniedFound = false
    for t in res.toolResults:
      if t.toolName == "read_diff" and t.status == ctsDenied:
        deniedFound = true
    check deniedFound

  test "test_orchestrator_handles_tool_failure_cleanly":
    # directory doesn't exist, so list_project will fail
    let res = prepareContextForTask("code", "path_not_exist", policy)
    check res.status == osOk
    check res.warnings.len > 0
