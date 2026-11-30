import unittest, json, options, os
import ../src/assistant/[background_jobs, background_job_store, background_job_executor, background_job_persistence, assistant_daemon, project_workspace, assistant_session_manager, assistant_config, assistant_mode_executor]

suite "Passe 105 - Background Job Resume Controls":
  setup:
    let deps = AssistantExecutionDeps()
    let config = getDefaultAssistantConfig()
    let sm = newAssistantSessionManager(deps, config, ".nimagent_test_restart")
    let store = sm.jobStore
    let _ = sm.createSession("test-session")
    let daemon = sm.getActiveDaemon()
    let ws = initProjectWorkspace("test-session", "/tmp/test_ws")
    daemon.projectWorkspace = some(ws)
    
  teardown:
    removeDir(".nimagent_test_restart")
    
  test "test_restart_interrupted_job_sets_queued":
    var job = store.enqueueJob(bjkProjectRescan, "test-session", 100)
    job.status = bjsInterrupted
    store.updateJob(job)
    
    let res = restartBackgroundJob(store, job.id, daemon)
    check res.restartAllowed == true
    check res.status == "bjsQueued"
    check store.getJob(job.id).status == bjsQueued
    
  test "test_restart_non_interrupted_job_denied":
    var job = store.enqueueJob(bjkProjectRescan, "test-session", 100)
    job.status = bjsFailed
    store.updateJob(job)
    
    let res = restartBackgroundJob(store, job.id, daemon)
    check res.restartAllowed == false
    check res.status == "bjsBlockedByPolicy"
    check store.getJob(job.id).status == bjsBlockedByPolicy

  test "test_restart_revalidates_project_workspace":
    var job = store.enqueueJob(bjkProjectRescan, "test-session", 100)
    job.status = bjsInterrupted
    store.updateJob(job)
    
    daemon.projectWorkspace = none(ProjectWorkspace)
    
    let res = restartBackgroundJob(store, job.id, daemon)
    check res.restartAllowed == false
    check res.status == "bjsBlockedByPolicy"
    check store.getJob(job.id).status == bjsBlockedByPolicy

  test "test_restart_preserves_ignored_payload_fields":
    var job = store.enqueueJob(bjkProjectRescan, "test-session", 100, @["dangerous_flag"])
    job.status = bjsInterrupted
    store.updateJob(job)
    
    let res = restartBackgroundJob(store, job.id, daemon)
    check res.restartAllowed == true
    let updatedJob = store.getJob(job.id)
    check updatedJob.status == bjsQueued
    check "dangerous_flag" in updatedJob.ignoredPayloadFields
