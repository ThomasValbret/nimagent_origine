import std/[unittest, json, asyncdispatch, os, options, strutils]
import ../src/assistant/[background_jobs, background_job_store, background_job_executor, assistant_daemon, assistant_config, assistant_mode_executor, project_workspace]

suite "Passe 102 - Background Job Executors":
  setup:
    let store = newBackgroundJobStore()
    var config = getDefaultAssistantConfig()
    config.workspaceRoot = ".nimagent_test_executors"
    createDir(config.workspaceRoot)
    let deps = AssistantExecutionDeps()
    let daemon = newAssistantDaemon(deps, config)
    daemon.projectWorkspace = some(initProjectWorkspace("test-session", config.workspaceRoot))

  teardown:
    removeDir(".nimagent_test_executors")

  test "test_executor_project_rescan_updates_summary":
    let job = store.enqueueJob(bjkProjectRescan, "test-session")
    let res = waitFor executeBackgroundJob(store, job.id, daemon)
    
    check res.status == bjsCompleted
    check res.readOnly
    check res.projectBoundaryChecked
    check "rescanned" in res.resultSummary.toLowerAscii()
    
  test "test_executor_invalidate_stale_views_readonly":
    let job = store.enqueueJob(bjkInvalidateStaleViews, "test-session")
    let res = waitFor executeBackgroundJob(store, job.id, daemon)
    
    check res.status == bjsCompleted
    check res.readOnly
    check "invalidated" in res.resultSummary.toLowerAscii()
    
  test "test_executor_export_trace_redacted":
    let job = store.enqueueJob(bjkExportMissionTrace, "test-session")
    let res = waitFor executeBackgroundJob(store, job.id, daemon)
    
    check res.status == bjsCompleted
    check res.readOnly
    check "redacted" in res.resultSummary.toLowerAscii()
    
  test "test_executor_unknown_or_blocked_job_not_run":
    let job = store.enqueueJob(bjkProjectRescan, "test-session")
    # Mark it as running to simulate improper state
    var j = store.getJob(job.id)
    j.status = bjsRunning
    store.updateJob(j)
    
    expect ValueError:
      discard waitFor executeBackgroundJob(store, job.id, daemon)

  test "test_executor_sets_completed_or_failed":
    # Let's break the project to induce failure
    daemon.projectWorkspace = none(ProjectWorkspace)
    let job = store.enqueueJob(bjkProjectRescan, "test-session")
    let res = waitFor executeBackgroundJob(store, job.id, daemon)
    
    check res.status == bjsFailed
    check res.warnings.len > 0
    check "attached" in res.warnings[0].toLowerAscii()
