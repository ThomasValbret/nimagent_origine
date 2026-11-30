import std/[unittest, os, strutils, options, json]
import ../src/assistant/[background_jobs, background_job_store, background_job_persistence]

suite "Passe 104 - Background Job Persistence":
  setup:
    let testDir = getCurrentDir() / ".nimagent_test_persistence"
    createDir(testDir)
    
  teardown:
    removeDir(getCurrentDir() / ".nimagent_test_persistence")

  test "test_persist_queued_job":
    var store = newBackgroundJobStore()
    let job = store.enqueueJob(bjkProjectRescan, "test-session", 100)
    
    saveBackgroundJobsForSession(store, "test-session", getCurrentDir() / ".nimagent_test_persistence/jobs.json")
    
    var loadedStore = newBackgroundJobStore()
    loadBackgroundJobsForSession(loadedStore, "test-session", getCurrentDir() / ".nimagent_test_persistence/jobs.json")
    
    let loadedJob = loadedStore.getJob(job.id)
    check loadedJob.status == bjsQueued
    check loadedJob.kind == bjkProjectRescan
    check loadedJob.sessionId == "test-session"

  test "test_persist_completed_job_summary_redacted":
    var store = newBackgroundJobStore()
    let job = store.enqueueJob(bjkProjectRescan, "test-session", 100)
    var j = store.getJob(job.id)
    j.status = bjsCompleted
    j.resultSummary = "Found API_KEY=abc and /tmp/nimagent_sandbox_123"
    store.updateJob(j)
    
    saveBackgroundJobsForSession(store, "test-session", getCurrentDir() / ".nimagent_test_persistence/jobs2.json")
    
    var loadedStore = newBackgroundJobStore()
    loadBackgroundJobsForSession(loadedStore, "test-session", getCurrentDir() / ".nimagent_test_persistence/jobs2.json")
    
    let loadedJob = loadedStore.getJob(job.id)
    check loadedJob.status == bjsCompleted
    check not loadedJob.resultSummary.contains("API_KEY=abc")
    check not loadedJob.resultSummary.contains("/tmp/nimagent_sandbox_123")
    check loadedJob.resultSummary.contains("[REDACTED]")

  test "test_restore_running_as_interrupted":
    var store = newBackgroundJobStore()
    let job = store.enqueueJob(bjkProjectRescan, "test-session", 100)
    var j = store.getJob(job.id)
    j.status = bjsRunning
    store.updateJob(j)
    
    saveBackgroundJobsForSession(store, "test-session", getCurrentDir() / ".nimagent_test_persistence/jobs3.json")
    
    var loadedStore = newBackgroundJobStore()
    loadBackgroundJobsForSession(loadedStore, "test-session", getCurrentDir() / ".nimagent_test_persistence/jobs3.json")
    
    let loadedJob = loadedStore.getJob(job.id)
    check loadedJob.status == bjsInterrupted
    check loadedJob.warnings.len > 0

  test "test_restore_preserves_cancelled":
    var store = newBackgroundJobStore()
    let job = store.enqueueJob(bjkProjectRescan, "test-session", 100)
    store.cancelJob(job.id)
    
    saveBackgroundJobsForSession(store, "test-session", getCurrentDir() / ".nimagent_test_persistence/jobs4.json")
    
    var loadedStore = newBackgroundJobStore()
    loadBackgroundJobsForSession(loadedStore, "test-session", getCurrentDir() / ".nimagent_test_persistence/jobs4.json")
    
    let loadedJob = loadedStore.getJob(job.id)
    check loadedJob.status == bjsCancelled

  test "test_restore_rejects_unknown_kind":
    var pJob = PersistedBackgroundJob(
      id: "malicious-123",
      kind: "bjkPromotePatch",
      sessionId: "test-session",
      status: "bjsQueued"
    )
    
    let job = restorePersistedJob(pJob)
    check job.status == bjsBlockedByPolicy
    # It defaults to rescan when unknown/malicious enum isn't in BackgroundJobKind
    check job.kind == bjkProjectRescan 

  test "test_restore_rejects_malicious_promote_kind":
    var pJob = PersistedBackgroundJob(
      id: "malicious-456",
      kind: "bjkProjectRescan",
      sessionId: "test-session",
      status: "bjsQueued",
      promotionAttempted: true,
      approvalCreated: true
    )
    
    let job = restorePersistedJob(pJob)
    check job.status == bjsBlockedByPolicy
    check job.promotionAttempted == false
    check job.approvalCreated == false
