import std/[unittest, json, options, strutils, os]
import ../src/assistant/[background_jobs, background_job_store, assistant_config, assistant_daemon]

suite "Passe 100 - Controlled Background Jobs (Core)":
  setup:
    let store = newBackgroundJobStore()

  test "test_job_create_project_rescan":
    let j = store.enqueueJob(bjkProjectRescan, "sess1")
    check j.status == bjsQueued
    check j.kind == bjkProjectRescan
    check bjpReadProject in j.permissions
    check bjpWriteLocalReport notin j.permissions
    
  test "test_job_create_build_rag":
    let j = store.enqueueJob(bjkBuildProjectRag, "sess2")
    check j.status == bjsQueued
    check bjpReadProject in j.permissions
    check bjpUseProvider in j.permissions
    
  test "test_job_create_architecture_report":
    let j = store.enqueueJob(bjkGenerateArchitectureReport, "sess3")
    check bjpWriteLocalReport in j.permissions
    check j.status == bjsQueued
    
  test "test_job_can_be_cancelled":
    let j = store.enqueueJob(bjkProjectRescan, "sess4")
    store.cancelJob(j.id)
    
    let cancelledJob = store.getJob(j.id)
    check cancelledJob.status == bjsCancelled
    check cancelledJob.finishedAt != ""

  test "test_job_records_trace":
    # Since background jobs are safe/local, their execution (not yet implemented in v0)
    # would record trace. For now, we just ensure it has a field or placeholder
    # that could be audited, like resultSummary and warnings.
    let j = store.enqueueJob(bjkExportMissionTrace, "sess5")
    check j.resultSummary == ""
    check j.warnings.len == 0
    check bjpReadTrace in j.permissions
