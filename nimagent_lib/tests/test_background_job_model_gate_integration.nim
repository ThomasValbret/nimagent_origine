import unittest, std/options, std/asyncdispatch, std/os
import ../src/assistant/[background_jobs, background_job_store, background_job_executor, assistant_daemon, assistant_session_manager, assistant_mode_executor, assistant_config]
import ../src/providers/model_capability_profile

suite "Passe 107 - Background Job Model Gate Integration":
  setup:
    let deps = AssistantExecutionDeps()
    let config = getDefaultAssistantConfig()
    let sm = newAssistantSessionManager(deps, config, ".nimagent_test_gate")
    let store = sm.jobStore
    let daemon = sm.createSession("test-gate")

  teardown:
    removeDir(".nimagent_test_gate")

  test "test_job_executor_records_suitability_decision":
    let job = store.enqueueJob(bjkProjectRescan, "test-gate", 100)
    let res = waitFor executeBackgroundJob(store, job.id, sm.getActiveDaemon())
    # No model required -> checked is false
    check store.getJob(job.id).modelSuitabilityChecked == false

  test "test_job_suitability_never_allows_promotion":
    # Even if allowed, a background job never promotes
    let job = store.enqueueJob(bjkGenerateArchitectureReport, "test-gate", 100)
    let res = waitFor executeBackgroundJob(store, job.id, sm.getActiveDaemon())
    check res.promotionAttempted == false
    check res.approvalCreated == false
    check res.runCommandAttempted == false
    check store.getJob(job.id).modelSuitabilityChecked == true
