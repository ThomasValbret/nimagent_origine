import std/[unittest, asyncdispatch, os]
import ../src/nimagent

suite "Public API - Background Jobs Tests":
  test "enqueue, start, list, and cancel background jobs":
    let options = AssistantOptions(
      sessionId: "jobs_test_session",
      providerName: "mock",
      modelName: "mock-model",
      memoryEnabled: false
    )
    let assistant = newAssistant(options)
    
    # Attach project so jobs don't fail immediately
    let target = getCurrentDir()
    discard assistant.attachProjectReadonly(target)
    
    # 1. Enqueue Job
    let job = assistant.enqueueSafeJob(sjInvalidateStaleViews)
    check job.id.len > 0
    check job.kind == "bjkInvalidateStaleViews"
    check job.status == "bjsQueued"
    
    # 2. List Jobs
    let jobsList = assistant.listJobs()
    check jobsList.len > 0
    var found = false
    for j in jobsList:
      if j.id == job.id:
        found = true
    check found
    
    # 3. Start Job
    let runJob = waitFor assistant.startJob(job.id)
    check runJob.status == "bjsCompleted"
    
    # 4. Cancel Job
    let canceledJob = assistant.cancelJob(job.id)
    check canceledJob.status == "bjsCanceled" or canceledJob.status == "bjsCompleted"
    
    assistant.close()
