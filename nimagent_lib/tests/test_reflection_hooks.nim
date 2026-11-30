import unittest
import std/[tables, options]
import ../src/contextual_safety_runtime/router/intent_router
import ../src/contextual_safety_runtime/context/[context_planner, context_window]
import ../src/contextual_safety_runtime/core/context_types
import ../src/contextual_safety_runtime/context/lazy_tool_harness
import ../src/contextual_safety_runtime/reflection/[reflection_types, reflection_hooks]

suite "Reflection Hooks (Passe 5)":
  setup:
    var policy = ContextPolicy(allowExec: true)
    var cw = initContextWindow(policy)

  test "test_reflection_passes_for_basic_prepared_context":
    let profile = routeIntent("salut")
    let plan = planContext("salut", profile, ".")
    let v = ContextView(id: "1", kind: cvTree, content: "tree", lossiness: lsExtractive, provenance: Provenance(sources: @[SourceRef(path: ".")]), locator: some(ViewLocator(kind: vlExternal, toolName: "mock", args: initTable[string, string](), reason: "")))
    discard cw.addView(v)
    let r = reflectPreparedContext("salut", profile, plan, cw, @[])
    check r.decision == rdContinue

  test "test_code_task_without_raw_requests_raw":
    let profile = routeIntent("corrige ce bug")
    let plan = planContext("corrige ce bug", profile, ".")
    let v = ContextView(id: "2", kind: cvSkeleton, content: "func code()", lossiness: lsExtractive, provenance: Provenance(sources: @[SourceRef(path: "f")]), locator: some(ViewLocator(kind: vlExternal, toolName: "mock", args: initTable[string, string](), reason: "")))
    discard cw.addView(v)
    let r = reflectPreparedContext("corrige ce bug", profile, plan, cw, @[])
    check r.decision == rdNeedRaw
    check r.checks[0].kind == rckRawEvidenceRequired
    check r.checks[0].passed == false

  test "test_debug_task_without_tests_requests_tests":
    let profile = routeIntent("corrige ce bug")
    let plan = planContext("corrige ce bug", profile, ".")
    let v = ContextView(id: "3", kind: cvRaw, content: "raw file", lossiness: lsNone, provenance: Provenance(sources: @[SourceRef(path: "f")]), locator: some(ViewLocator(kind: vlExternal, toolName: "mock", args: initTable[string, string](), reason: "")))
    discard cw.addView(v)
    let r = reflectPreparedContext("corrige ce bug", profile, plan, cw, @[])
    check r.decision == rdNeedTests
    check r.checks[2].kind == rckTestsRequired
    check r.checks[2].passed == false

  test "test_policy_blocks_tests_warning":
    var p2 = ContextPolicy(allowExec: false)
    var cw2 = initContextWindow(p2)
    let profile = routeIntent("corrige ce bug")
    let plan = planContext("corrige ce bug", profile, ".")
    let v = ContextView(id: "4", kind: cvRaw, content: "raw file", lossiness: lsNone, provenance: Provenance(sources: @[SourceRef(path: "f")]), locator: some(ViewLocator(kind: vlExternal, toolName: "mock", args: initTable[string, string](), reason: "")))
    discard cw2.addView(v)
    let r = reflectPreparedContext("corrige ce bug", profile, plan, cw2, @[])
    check r.decision == rdContinue
    check r.checks[2].passed == false
    check r.checks[2].severity == rsevWarning

  test "test_tool_failure_is_reported":
    let profile = routeIntent("salut")
    let plan = planContext("salut", profile, ".")
    let trs = @[ContextToolResult(callId: "1", toolName: "read_raw", status: ctsFailed)]
    let r = reflectPreparedContext("salut", profile, plan, cw, trs)
    check r.decision == rdNeedMoreContext
    var found = false
    for c in r.checks:
      if c.kind == rckToolFailure: found = true
    check found

  test "test_lossy_only_context_rejected_for_patch":
    let profile = routeIntent("traduis ça")
    let plan = planContext("traduis ça", profile, ".")
    let v = ContextView(id: "5", kind: cvLLMSummary, content: "summary", lossiness: lsLossy, locator: some(ViewLocator(kind: vlExternal, toolName: "llm_summarize", args: initTable[string, string](), reason: "")))
    discard cw.addView(v)
    let r = reflectPreparedContext("traduis ça", profile, plan, cw, @[])
    check r.decision == rdNeedRaw

  test "test_reflection_never_calls_llm":
    let profile = routeIntent("code")
    let v = ContextView(id: "6", kind: cvRaw, content: "raw file", lossiness: lsNone, provenance: Provenance(sources: @[SourceRef(path: "f")]), locator: some(ViewLocator(kind: vlExternal, toolName: "mock", args: initTable[string, string](), reason: "")))
    discard cw.addView(v)
    let trs = @[ContextToolResult(callId: "2", toolName: "run_tests", status: ctsOk)]
    let r = reflectPreparedContext("code", profile, ContextPlan(), cw, trs)
    check r.stage == rsPreAction
