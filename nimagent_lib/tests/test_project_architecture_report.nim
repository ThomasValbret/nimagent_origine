import std/[unittest, os, json, asyncdispatch, strutils]
import ../src/assistant/[project_workspace, project_architecture_report, assistant_mode_executor, project_ingestion]

suite "Passe 82 - Project Architecture Report Export":
  setup:
    let tempDir = getTempDir() / "nimagent_test_report"
    createDir(tempDir)
    createDir(tempDir / "src" / "assistant")
    createDir(tempDir / "tests")
    createDir(tempDir / ".git")
    createDir(tempDir / "nimcache")
    
    writeFile(tempDir / "README.md", "# Dummy Project")
    writeFile(tempDir / "src" / "main.nim", "echo \"main\"")
    writeFile(tempDir / "src" / "assistant" / "runner.nim", "echo \"runner\"")
    writeFile(tempDir / "tests" / "test_runner.nim", "echo \"test\"")
    writeFile(tempDir / ".env", "SECRET=1234")
    writeFile(tempDir / ".git" / "config", "[core]")
    writeFile(tempDir / "nimcache" / "main.c", "int main() {}")

  teardown:
    removeDir(getTempDir() / "nimagent_test_report")

  test "test_report_ignores_env_git_nimcache":
    var ws = initProjectWorkspace("dummy_session", getTempDir() / "nimagent_test_report")
    scanProjectWorkspace(ws)
    let deps = AssistantExecutionDeps()
    let report = waitFor generateArchitectureReport(ws, deps)
    
    check report.generated == true
    check ".env" notin report.targetPaths
    check ".git/config" notin report.targetPaths
    check "nimcache/main.c" notin report.targetPaths
    check "src/main.nim" in report.targetPaths

  test "test_report_uses_allowed_files_only":
    var ws = initProjectWorkspace("dummy_session", getTempDir() / "nimagent_test_report")
    scanProjectWorkspace(ws)
    let deps = AssistantExecutionDeps()
    let report = waitFor generateArchitectureReport(ws, deps)
    
    # Check that all target paths are valid source or text files
    for p in report.targetPaths:
      check (p.endsWith(".nim") or p.endsWith(".md"))

  test "test_report_never_enables_patch":
    var ws = initProjectWorkspace("dummy_session", getTempDir() / "nimagent_test_report")
    scanProjectWorkspace(ws)
    let deps = AssistantExecutionDeps()
    let report = waitFor generateArchitectureReport(ws, deps)
    
    check report.patchPipelineArmed == false
    check report.promotionAttempted == false
    check report.readOnly == true

  test "test_report_contains_architecture_sections":
    var ws = initProjectWorkspace("dummy_session", getTempDir() / "nimagent_test_report")
    scanProjectWorkspace(ws)
    let deps = AssistantExecutionDeps()
    let report = waitFor generateArchitectureReport(ws, deps)
    
    check report.markdownContent.contains("1. Résumé exécutif")
    check report.markdownContent.contains("12. Audit de génération")
    check report.markdownContent.contains("[REDACTED SECRET-LIKE CONTENT]")

  test "test_report_records_swarm_profiles":
    var ws = initProjectWorkspace("dummy_session", getTempDir() / "nimagent_test_report")
    scanProjectWorkspace(ws)
    let deps = AssistantExecutionDeps()
    let report = waitFor generateArchitectureReport(ws, deps)
    
    check "CodeArchitectureReviewer" in report.profilesUsed
    check "RiskReviewer" in report.profilesUsed
    check "DocumentAnalyst" in report.profilesUsed

  test "test_report_uses_tree_skeleton_symbols_before_raw":
    var ws = initProjectWorkspace("dummy_session", getTempDir() / "nimagent_test_report")
    scanProjectWorkspace(ws)
    let deps = AssistantExecutionDeps()
    let report = waitFor generateArchitectureReport(ws, deps)
    
    var hasTree = false
    var hasSkeleton = false
    var hasSymbols = false
    for view in report.contextViewsUsed:
      if view.endsWith("_tree"): hasTree = true
      if view.endsWith("_skeleton"): hasSkeleton = true
      if view.endsWith("_symbols"): hasSymbols = true
      
    check hasTree == true
    check hasSkeleton == true
    check hasSymbols == true
