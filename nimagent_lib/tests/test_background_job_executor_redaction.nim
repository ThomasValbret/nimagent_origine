import std/[unittest, os, strutils, options, asyncdispatch]
import ../src/assistant/[assistant_daemon, assistant_config, assistant_mode_executor, background_jobs, background_job_store, background_job_executor, project_workspace]

suite "Passe 103 - Background Job Redaction":
  setup:
    let testDir = getCurrentDir() / ".nimagent_test_redaction"
    createDir(testDir)
    createDir(testDir / "project")
    
    var config = getDefaultAssistantConfig()
    config.workspaceRoot = testDir / "project"
    let deps = AssistantExecutionDeps()
    let daemon = newAssistantDaemon(deps, config)
    daemon.projectWorkspace = some(initProjectWorkspace("test-session", config.workspaceRoot))
    let store = newBackgroundJobStore()

  teardown:
    removeDir(getCurrentDir() / ".nimagent_test_redaction")

  test "test_executor_trace_export_redacts_secret_and_sandbox_path":
    let job = store.enqueueJob(bjkExportMissionTrace, "test-session", 100)
    
    let res = waitFor executeBackgroundJob(store, job.id, daemon)
    check res.status == bjsCompleted
    check res.readOnly == true
    check not res.resultSummary.contains("API_KEY")
    check not res.resultSummary.contains("/tmp/nimagent_sandbox_")
