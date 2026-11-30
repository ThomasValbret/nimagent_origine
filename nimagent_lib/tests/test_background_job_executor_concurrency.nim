import std/[unittest, os, strutils, options, asyncdispatch]
import ../src/assistant/[assistant_daemon, assistant_config, assistant_mode_executor, background_jobs, background_job_store, background_job_executor, project_workspace]

suite "Passe 103 - Background Job Concurrency":
  setup:
    let testDir = getCurrentDir() / ".nimagent_test_concurrency"
    createDir(testDir)
    createDir(testDir / "project")
    
    var config = getDefaultAssistantConfig()
    config.workspaceRoot = testDir / "project"
    let deps = AssistantExecutionDeps()
    let daemon = newAssistantDaemon(deps, config)
    daemon.projectWorkspace = some(initProjectWorkspace("test-session", config.workspaceRoot))
    let store = newBackgroundJobStore()

  teardown:
    removeDir(getCurrentDir() / ".nimagent_test_concurrency")

  test "test_executor_running_cancel_state_consistent":
    let job = store.enqueueJob(bjkProjectRescan, "test-session", 100)
    
    # We can simulate running by modifying the job directly
    var runningJob = store.getJob(job.id)
    runningJob.status = bjsRunning
    store.updateJob(runningJob)
    
    # Try to cancel
    store.cancelJob(job.id)
    
    # Check that cancel succeeded
    let canceledJob = store.getJob(job.id)
    check canceledJob.status == bjsCancelled
    
    # Try to execute now
    expect ValueError:
      discard waitFor executeBackgroundJob(store, job.id, daemon)

  test "test_executor_double_start_is_idempotent_or_rejected":
    let job = store.enqueueJob(bjkProjectRescan, "test-session", 100)
    
    # Start the first one
    let res1 = waitFor executeBackgroundJob(store, job.id, daemon)
    check res1.status == bjsCompleted
    
    # Try to start again
    expect ValueError:
      discard waitFor executeBackgroundJob(store, job.id, daemon)
