import unittest
import ../src/contextual_safety_runtime/core/context_types
import ../src/contextual_safety_runtime/context/view_builder
import std/[options, strutils]

suite "Context Views Builder (Deterministic)":
  test "buildTreeView has provenance, locator, and deterministic sorting":
    let view1 = buildTreeView("tests/fixtures/fake_nim_project/src")
    let view2 = buildTreeView("tests/fixtures/fake_nim_project/src")
    check view1.kind == cvTree
    check view1.lossiness == lsStructural
    check view1.provenance.isValid()
    check view1.isValid()
    check view1.locator.isSome()
    check "simple.nim" in view1.content
    check view1.content == view2.content # Deterministic sorting
    check view1.provenance.sources[0].contentHash == view2.provenance.sources[0].contentHash

  test "buildRawView has lsNone, exact content and stable hashes":
    let view1 = buildRawView("tests/fixtures/fake_nim_project/src/simple.nim")
    let view2 = buildRawView("tests/fixtures/fake_nim_project/src/simple.nim")
    check view1.kind == cvRaw
    check view1.lossiness == lsNone
    check view1.provenance.isValid()
    check view1.isValid()
    check view1.locator.isSome()
    check view1.locator.get().kind == vlReadRaw
    check "return a + b" in view1.content
    check view1.provenance.sources[0].contentHash == view2.provenance.sources[0].contentHash
    check view1.tokenEstimate > 0

  test "buildRawRangeView handles out of bounds gracefully":
    let view = buildRawRangeView("tests/fixtures/fake_nim_project/src/simple.nim", 100, 50)
    # lineStart = 100, lineEnd = 50 -> should swap to 50, 100 -> cap to lines.len (which is 6)
    check view.lossiness == lsNone
    check view.provenance.isValid()
    check view.isValid()
    check view.tokenEstimate > 0

  test "buildSkeletonView extracts procs but drops bodies":
    let view = buildSkeletonView("tests/fixtures/fake_nim_project/src/simple.nim")
    check view.kind == cvSkeleton
    check view.lossiness == lsStructural
    check view.provenance.isValid()
    check view.isValid()
    check view.locator.isSome()
    check "proc add(a, b: int): int =" in view.content
    check "return a + b" notin view.content
    check "5: proc add(a, b: int): int =" in view.content

  test "buildSkeletonView handles multiline procs":
    let view = buildSkeletonView("tests/fixtures/fake_nim_project/src/multiline_proc.nim")
    check "1: proc complexMath(" in view.content
    check "2:   a: int," in view.content
    check "4:   c: string" in view.content
    check "let x =" notin view.content

  test "buildSkeletonView handles type blocks":
    let view = buildSkeletonView("tests/fixtures/fake_nim_project/src/types_block.nim")
    check "1: type" in view.content
    check "2:   User* = object" in view.content
    check "3:     name: string" in view.content
    check "6:   Config = ref object" in view.content

  test "buildSkeletonView ignores nested procs":
    let view = buildSkeletonView("tests/fixtures/fake_nim_project/src/nested.nim")
    check "1: proc topLevel() =" in view.content
    check "proc nested() =" notin view.content

  test "buildSkeletonView handles generic and pragmas":
    let view = buildSkeletonView("tests/fixtures/fake_nim_project/src/generic_pragma.nim")
    check "1: proc doSomething*[T](val: T): T {.inline, raises: [].} =" in view.content
    check "return val" notin view.content

  test "buildSkeletonView handles empty files safely":
    let view = buildSkeletonView("tests/fixtures/fake_nim_project/src/empty.nim")
    check view.content == ""
    check view.warnings.len > 0
    check view.warnings[0] == "File is empty"
    check view.tokenEstimate > 0 # Should be capped at 1

  test "buildSymbolsView extracts rough symbols":
    let view = buildSymbolsView("tests/fixtures/fake_nim_project/src/simple.nim")
    check view.kind == cvSymbols
    check "add(a," in view.content
    check view.isValid()
