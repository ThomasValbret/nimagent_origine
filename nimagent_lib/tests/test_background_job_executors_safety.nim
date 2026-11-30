import std/[unittest, asyncdispatch, os, strutils, options]
import ../src/assistant/[background_jobs, background_job_store, background_job_executor, assistant_daemon, assistant_config, assistant_mode_executor, project_workspace]

suite "Passe 102 - Background Job Executors Safety":
  setup:
    let store = newBackgroundJobStore()
    var config = getDefaultAssistantConfig()
    config.workspaceRoot = ".nimagent_test_executors_safety"
    createDir(config.workspaceRoot)
    let deps = AssistantExecutionDeps()
    let daemon = newAssistantDaemon(deps, config)
    daemon.projectWorkspace = some(initProjectWorkspace("test-session", config.workspaceRoot))

  teardown:
    removeDir(".nimagent_test_executors_safety")

  test "test_executor_build_rag_ignores_env":
    # Let's create an .env file
    writeFile(config.workspaceRoot / ".env", "SECRET=12345")
    
    let job = store.enqueueJob(bjkBuildProjectRag, "test-session")
    let res = waitFor executeBackgroundJob(store, job.id, daemon)
    
    check res.status == bjsCompleted
    check res.projectBoundaryChecked
    # Check that warnings/results don't contain the secret
    check not res.resultSummary.contains("12345")

  test "test_executor_generate_architecture_report_readonly":
    let job = store.enqueueJob(bjkGenerateArchitectureReport, "test-session")
    let res = waitFor executeBackgroundJob(store, job.id, daemon)
    
    check res.readOnly
    check res.status == bjsCompleted
    
  test "test_executor_never_promotes":
    let job = store.enqueueJob(bjkProjectRescan, "test-session")
    let res = waitFor executeBackgroundJob(store, job.id, daemon)
    check not res.promotionAttempted
    
  test "test_executor_never_creates_approval":
    let job = store.enqueueJob(bjkGenerateArchitectureReport, "test-session")
    let res = waitFor executeBackgroundJob(store, job.id, daemon)
    check not res.approvalCreated

  test "test_executor_never_runs_command":
    let job = store.enqueueJob(bjkBuildProjectRag, "test-session")
    let res = waitFor executeBackgroundJob(store, job.id, daemon)
    check not res.runCommandAttempted
