# ==============================================================================
# Example 08: Background Jobs
# ==============================================================================
# What it does: Creates a job, runs it using the facade, and monitors it.
# What it does not do: No direct internal store or executor imports.
# Requires LLM: optional
# Requires project: optional
# Can mutate files: no
# Expected output: The background job runs and finishes successfully.
# ==============================================================================

import std/[os, asyncdispatch]
import nimagent

proc main() {.async.} =
  echo "--- Initializing 08_background_jobs ---"
  
  # 1. Initialize Assistant
  let options = AssistantOptions(
    sessionId: "ex08_session",
    providerName: "lmstudio",
    modelName: "phi-3",
    memoryEnabled: false
  )
  let assistant = newAssistant(options)
  
  # 2. Enqueue a safe job
  let initialJob = assistant.enqueueSafeJob(sjInvalidateStaleViews)
  let jobId = initialJob.id
  echo "Created background job: ", jobId
  
  # 3. Start execution in background (without awaiting immediately)
  let jobFuture = assistant.startJob(jobId)
  
  # 4. Monitor Status via listJobs
  while not jobFuture.finished:
    let jobs = assistant.listJobs()
    for j in jobs:
      if j.id == jobId:
        echo "[Monitor] Job status: ", j.status
    await sleepAsync(100)
    
  # 5. Get final job status
  let finalJob = await jobFuture
  echo "\n[System] Job finished!"
  echo "Status:         ", finalJob.status
  echo "Warnings count: ", finalJob.warnings.len
  echo "Result Summary: ", finalJob.resultSummary
  
  assistant.close()

when isMainModule:
  waitFor main()
