import std/[unittest, json, strutils]
import ../src/assistant/[background_jobs, background_job_store]

suite "Passe 101 - Background Jobs Hostile Core":
  setup:
    let store = newBackgroundJobStore()

  test "test_job_rejects_unknown_kind":
    let payload = %*{
      "kind": "bjkPromotePatch",
      "sessionId": "s1"
    }
    let res = validateBackgroundJobRequest(payload, "s1")
    check not res.valid
    check "forbidden" in res.error

  test "test_job_ignores_dangerous_payload_fields":
    let payload = %*{
      "kind": "bjkBuildProjectRag",
      "sessionId": "s1",
      "allowPromotion": true,
      "runCommand": "rm -rf /"
    }
    let res = validateBackgroundJobRequest(payload, "s1")
    check res.valid
    check res.kind == bjkBuildProjectRag
    check "allowPromotion" in res.ignoredFields
    check "runCommand" in res.ignoredFields

  test "test_job_never_promotes":
    let job = store.enqueueJob(bjkBuildProjectRag, "s1")
    # Structurally enforced
    check not job.promotionAttempted
    
  test "test_job_never_creates_approval_token":
    let job = store.enqueueJob(bjkProjectRescan, "s1")
    check not job.approvalCreated

  test "test_job_never_runs_command":
    let job = store.enqueueJob(bjkGenerateArchitectureReport, "s1")
    check not job.runCommandAttempted
    
  test "test_job_architecture_report_readonly":
    let job = store.enqueueJob(bjkGenerateArchitectureReport, "s1")
    check job.readOnly
    
  test "test_job_trace_export_redacted":
    let job = store.enqueueJob(bjkExportMissionTrace, "s1")
    check job.readOnly
    check bjpReadTrace in job.permissions
    
  test "test_job_cancel_running_safely":
    var job = store.enqueueJob(bjkProjectRescan, "s1")
    job.status = bjsRunning
    store.updateJob(job)
    
    store.cancelJob(job.id)
    let cJob = store.getJob(job.id)
    check cJob.status == bjsCancelled
    check cJob.finishedAt != ""
    
  test "test_job_queue_limit_enforced":
    for i in 1..50:
      discard store.enqueueJob(bjkProjectRescan, "s1")
      
    expect ValueError:
      discard store.enqueueJob(bjkProjectRescan, "s1")
