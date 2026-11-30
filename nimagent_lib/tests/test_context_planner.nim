import unittest
import ../src/contextual_safety_runtime/router/intent_router
import ../src/contextual_safety_runtime/context/context_planner
import ../src/contextual_safety_runtime/core/context_types
import std/[tables, strutils]

suite "Context Planner (Passe 4A)":
  test "test_debug_plan_includes_tree_diff_errors":
    let profile = routeIntent("corrige le crash")
    let plan = planContext("corrige le crash", profile, ".")
    check plan.steps.len >= 3
    check plan.steps[0].toolName == "list_project"
    check plan.steps[1].toolName == "read_diff"
    check plan.steps[2].toolName == "grep_errors"

  test "test_code_plan_prefers_deterministic_views":
    let profile = routeIntent("implémente la base")
    let plan = planContext("implémente la base", profile, ".")
    check plan.steps[0].toolName == "list_project"

  test "test_translation_plan_does_not_use_skeleton":
    let profile = routeIntent("traduis ça")
    let plan = planContext("traduis ça", profile, ".")
    if plan.steps.len > 0:
      check "list_project" != plan.steps[0].toolName

  test "test_unknown_plan_is_minimal":
    let profile = routeIntent("hello")
    let plan = planContext("hello", profile, ".")
    check plan.steps.len == 1
    check plan.steps[0].toolName == "list_project"
    check plan.warnings.len > 0

  test "test_planner_does_not_use_llm_summary":
    let profile = routeIntent("traduis README")
    let plan = planContext("traduis README", profile, ".")
    var hasWarning = false
    for w in plan.warnings:
      if "LLM summaries are forbidden" in w: hasWarning = true
    check hasWarning
