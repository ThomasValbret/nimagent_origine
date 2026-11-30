import unittest, std/[os, strutils, json]
import ../scripts/apply_cleanup_quarantine
import ../scripts/rollback_cleanup_quarantine

suite "Passe 108.2 - Quarantine Cleanup":
  proc prepareRoot(): string =
    let dir = getTempDir() / "nimagent_test_quarantine"
    removeDir(dir)
    createDir(dir)
    # mock nimble
    writeFile(dir / "nimagent.nimble", "version = \"1.0.0\"")
    # test binary (no extension)
    createDir(dir / "tests")
    writeFile(dir / "tests" / "test_something", "binary data")
    writeFile(dir / "tests" / "test_something.nim", "nim source")
    # runtime artifact
    createDir(dir / ".nimagent")
    writeFile(dir / ".nimagent" / "test_cache", "cache data")
    # examples source and binary
    createDir(dir / "src" / "examples")
    writeFile(dir / "src" / "examples" / "demo.nim", "nim source")
    writeFile(dir / "src" / "examples" / "demo_bin", "binary data")
    # core module - should stay untouched
    createDir(dir / "src" / "assistant")
    writeFile(dir / "src" / "assistant" / "runner.nim", "core source")
    return dir

  test "test_quarantine_does_not_delete_files":
    let root = prepareRoot()
    let manifest = applyQuarantine(root)
    check fileExists(manifest)

  test "test_quarantine_moves_test_binaries":
    let root = prepareRoot()
    discard applyQuarantine(root)
    check not fileExists(root / "tests" / "test_something")
    check fileExists(root / "tests" / "test_something.nim")

  test "test_quarantine_moves_runtime_artifacts":
    let root = prepareRoot()
    discard applyQuarantine(root)
    check not fileExists(root / ".nimagent" / "test_cache")

  test "test_quarantine_moves_examples_sources_only":
    let root = prepareRoot()
    discard applyQuarantine(root)
    check not fileExists(root / "src" / "examples" / "demo.nim")
    check not fileExists(root / "src" / "examples" / "demo_bin")
    check fileExists(root / "examples" / "demo.nim")
    # binaries are placed in quarantine, not in examples folder
    check not fileExists(root / "examples" / "demo_bin")

  test "test_quarantine_does_not_touch_core_modules":
    let root = prepareRoot()
    discard applyQuarantine(root)
    check fileExists(root / "src" / "assistant" / "runner.nim")

  test "test_quarantine_generates_manifest":
    let root = prepareRoot()
    let manifestPath = applyQuarantine(root)
    check fileExists(manifestPath)
    let content = readFile(manifestPath)
    check content.contains("moved")

  test "test_quarantine_can_be_reverted":
    let root = prepareRoot()
    let manifestPath = applyQuarantine(root)
    check not fileExists(root / "tests" / "test_something")
    check not fileExists(root / ".nimagent" / "test_cache")
    rollback(manifestPath)
    check fileExists(root / "tests" / "test_something")
    check fileExists(root / ".nimagent" / "test_cache")
