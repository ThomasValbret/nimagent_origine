import unittest
import ../src/contextual_safety_runtime/core/context_types
import ../src/contextual_safety_runtime/context/view_builder
import ../src/contextual_safety_runtime/context/context_window
import std/[options, strutils, tables]

suite "Context Window":
  setup:
    var policy = ContextPolicy(maxInputTokens: 1000)
    var cw = initContextWindow(policy)

  test "test_init_context_window":
    check cw.currentTokens == 0
    check cw.activeViews.len == 0

  test "test_add_view_updates_token_count":
    let view = buildRawView("tests/fixtures/fake_nim_project/src/simple.nim")
    let res = cw.addView(view)
    check res.status == avAdded
    check cw.currentTokens == view.tokenEstimate
    check cw.activeViews.len == 1

  test "test_add_duplicate_view_is_not_added_twice":
    let view1 = buildRawView("tests/fixtures/fake_nim_project/src/simple.nim")
    var view2 = buildRawView("tests/fixtures/fake_nim_project/src/simple.nim")
    view2.id = "different_id" # Change ID but fingerprint remains same
    let res1 = cw.addView(view1)
    let res2 = cw.addView(view2)
    check res1.status == avAdded
    check res2.status == avAlreadyPresent
    check res2.viewId == res1.viewId # Should return the ID of the already existing view
    check cw.activeViews.len == 1

  test "test_evict_view_moves_to_evicted":
    let view = buildRawView("tests/fixtures/fake_nim_project/src/simple.nim")
    let res = cw.addView(view)
    check cw.evictView(res.viewId, erManual)
    check cw.activeViews.len == 0
    check cw.evictedViews.len == 1
    check cw.currentTokens == 0

  test "test_pinned_view_is_not_evicted_by_budget":
    cw.policy.maxInputTokens = 10
    let view = buildRawView("tests/fixtures/fake_nim_project/src/simple.nim")
    let res = cw.addView(view)
    # The view alone is larger than budget, should be added but pinned
    check res.status == avTooLargeButPinned
    check cw.activeViews.len == 1
    check cw.activeViews[res.viewId].status == vsPinned
    check cw.currentTokens == view.tokenEstimate

  test "test_mark_stale":
    let view = buildRawView("tests/fixtures/fake_nim_project/src/simple.nim")
    let res = cw.addView(view)
    check cw.markStale(res.viewId)
    check cw.activeViews[res.viewId].status == vsStale
    check cw.currentTokens == 0 # Stale views don't count towards budget

  test "test_stale_view_not_fresh":
    let view = buildRawView("tests/fixtures/fake_nim_project/src/simple.nim")
    let res = cw.addView(view)
    check cw.hasFreshView(view) == true
    discard cw.markStale(res.viewId)
    check cw.hasFreshView(view) == false

  test "test_token_pressure":
    cw.policy.maxInputTokens = 100
    let view = buildRawView("tests/fixtures/fake_nim_project/src/simple.nim")
    discard cw.addView(view)
    check cw.tokenPressure() > 0.0

  test "test_active_context_text_contains_metadata":
    let view = buildRawView("tests/fixtures/fake_nim_project/src/simple.nim")
    discard cw.addView(view)
    let text = cw.activeContextText()
    check "=== ContextView " in text
    check "kind: cvRaw" in text
    check "lossiness: lsNone" in text
    check "locator: read_raw(path=tests/fixtures/fake_nim_project/src/simple.nim)" in text

  test "test_budget_eviction_removes_low_priority_view":
    cw.policy.maxInputTokens = 100
    var v1 = buildSkeletonView("tests/fixtures/fake_nim_project/src/simple.nim")
    var v2 = buildRawView("tests/fixtures/fake_nim_project/src/types_block.nim")
    v1.id = "skel1"
    v2.id = "raw2"
    v1.tokenEstimate = 40
    v2.tokenEstimate = 80
    
    discard cw.addView(v1)
    let res2 = cw.addView(v2)
    # v1 + v2 = 120 > 100.
    # v1 is lsStructural (score 20). v2 is lsNone (score 10).
    # v1 has higher eviction score! v1 will be evicted!
    check cw.currentTokens <= 100
    check cw.activeViews.len == 1
    check cw.evictedViews.len == 1

  test "test_budget_eviction_preserves_pinned_view":
    cw.policy.maxInputTokens = 100
    var v1 = buildSkeletonView("tests/fixtures/fake_nim_project/src/simple.nim")
    var v2 = buildRawView("tests/fixtures/fake_nim_project/src/types_block.nim")
    v1.id = "skel1_pin"
    v2.id = "raw2_evict"
    v1.tokenEstimate = 80
    v2.tokenEstimate = 80
    
    let res1 = cw.addView(v1)
    check cw.pinView(res1.viewId)
    
    let res2 = cw.addView(v2)
    # Both together = 160. Policy = 100.
    # v1 is pinned. v2 MUST be evicted.
    check cw.activeViews.len == 1
    check cw.activeViews.hasKey(res1.viewId)
    check cw.evictedViews.hasKey(res2.viewId)
