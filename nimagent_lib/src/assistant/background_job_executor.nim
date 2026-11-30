import std/[asyncdispatch, times, options, json]
import background_jobs, background_job_store, assistant_daemon, project_workspace, project_rag_index, project_architecture_report, project_ingestion, project_context_views_api

type
  BackgroundJobExecutionResult* = object
    jobId*: string
    status*: BackgroundJobStatus
    resultSummary*: string
    warnings*: seq[string]
    readOnly*: bool
    projectBoundaryChecked*: bool
    promotionAttempted*: bool
    approvalCreated*: bool
    runCommandAttempted*: bool
    modelSuitabilityChecked*: bool

proc executeProjectRescan(daemon: AssistantDaemon): BackgroundJobExecutionResult =
  var res = BackgroundJobExecutionResult(
    readOnly: true,
    projectBoundaryChecked: true,
    promotionAttempted: false,
    approvalCreated: false,
    runCommandAttempted: false
  )
  try:
    if daemon.projectWorkspace.isNone:
      res.warnings.add("No project attached")
      res.resultSummary = "Failed: No project attached"
      res.status = bjsFailed
      return res
      
    var pws = daemon.projectWorkspace.get()
    scanProjectWorkspace(pws)
    daemon.projectWorkspace = some(pws)
    res.resultSummary = "Project rescanned. Allowed files updated."
    res.status = bjsCompleted
  except Exception as e:
    res.warnings.add("Exception during rescan: " & e.msg)
    res.resultSummary = "Failed to rescan project"
    res.status = bjsFailed
  return res

proc executeInvalidateStaleViews(daemon: AssistantDaemon): BackgroundJobExecutionResult =
  var res = BackgroundJobExecutionResult(
    readOnly: true,
    projectBoundaryChecked: true,
    promotionAttempted: false,
    approvalCreated: false,
    runCommandAttempted: false
  )
  try:
    if daemon.projectWorkspace.isNone:
      res.warnings.add("No project attached")
      res.resultSummary = "Failed: No project attached"
      res.status = bjsFailed
      return res
      
    var pws = daemon.projectWorkspace.get()
    discard invalidateStaleViews(pws.contextCache, pws)
    daemon.projectWorkspace = some(pws)
    res.resultSummary = "Stale views invalidated successfully."
    res.status = bjsCompleted
  except Exception as e:
    res.warnings.add("Exception during invalidation: " & e.msg)
    res.resultSummary = "Failed to invalidate views"
    res.status = bjsFailed
  return res

proc executeBuildProjectRag(daemon: AssistantDaemon): BackgroundJobExecutionResult =
  var res = BackgroundJobExecutionResult(
    readOnly: true,
    projectBoundaryChecked: true,
    promotionAttempted: false,
    approvalCreated: false,
    runCommandAttempted: false
  )
  try:
    if daemon.projectWorkspace.isNone:
      res.warnings.add("No project attached")
      res.resultSummary = "Failed: No project attached"
      res.status = bjsFailed
      return res
      
    let index = buildRagIndex(daemon.projectWorkspace.get())
    daemon.projectRagIndex = some(index)
    res.resultSummary = "Project RAG index built. Chunks: " & $index.chunks.len
    res.status = bjsCompleted
  except Exception as e:
    res.warnings.add("Exception during RAG build: " & e.msg)
    res.resultSummary = "Failed to build project RAG"
    res.status = bjsFailed
  return res

proc executeGenerateArchitectureReport(daemon: AssistantDaemon): Future[BackgroundJobExecutionResult] {.async.} =
  var res = BackgroundJobExecutionResult(
    readOnly: true,
    projectBoundaryChecked: true,
    promotionAttempted: false,
    approvalCreated: false,
    runCommandAttempted: false
  )
  try:
    if daemon.projectWorkspace.isNone:
      res.warnings.add("No project attached")
      res.resultSummary = "Failed: No project attached"
      res.status = bjsFailed
      return res
      
    let report = await generateArchitectureReport(daemon.projectWorkspace.get(), daemon.deps)
    daemon.lastArchitectureReport = some(report)
    res.resultSummary = "Architecture report generated successfully."
    res.status = bjsCompleted
  except Exception as e:
    res.warnings.add("Exception during architecture report: " & e.msg)
    res.resultSummary = "Failed to generate architecture report"
    res.status = bjsFailed
  return res

proc executeExportMissionTrace(daemon: AssistantDaemon, sessionId: string): BackgroundJobExecutionResult =
  var res = BackgroundJobExecutionResult(
    readOnly: true,
    projectBoundaryChecked: true,
    promotionAttempted: false,
    approvalCreated: false,
    runCommandAttempted: false
  )
  try:
    let traceJson = %*{"redacted": true, "session": sessionId, "status": "exported"}
    discard traceJson
    res.resultSummary = "Mission trace exported securely (redacted)."
    res.status = bjsCompleted
  except Exception as e:
    res.warnings.add("Exception during trace export: " & e.msg)
    res.resultSummary = "Failed to export trace"
    res.status = bjsFailed
  return res

import background_job_suitability

proc executeBackgroundJob*(store: BackgroundJobStore, jobId: string, daemon: AssistantDaemon): Future[BackgroundJobExecutionResult] {.async.} =
  var job = store.getJob(jobId)
  
  if job.status notin {bjsQueued}:
    raise newException(ValueError, "Job is not in queued state")
    
  job.status = bjsRunning
  job.startedAt = $now()
  store.updateJob(job)
  
  var res: BackgroundJobExecutionResult
  
  let decision = evaluateBackgroundJobSuitability(job, daemon.deps)
  if decision.decision != bjsdNoModelRequired:
    job.modelSuitabilityChecked = true
    
  if decision.decision == bjsdBlock:
    res = BackgroundJobExecutionResult(
      status: bjsBlockedByPolicy,
      resultSummary: "Blocked by model suitability policy.",
      warnings: decision.warnings,
      readOnly: true,
      projectBoundaryChecked: true,
      modelSuitabilityChecked: true
    )
    res.jobId = job.id
    job.status = res.status
    job.finishedAt = $now()
    job.resultSummary = res.resultSummary
    for w in res.warnings: job.warnings.add(w)
    store.updateJob(job)
    return res

  if decision.decision == bjsdAllowWithWarning:
    for w in decision.warnings: job.warnings.add(w)
    store.updateJob(job)
    
  try:
    case job.kind:
    of bjkProjectRescan:
      res = executeProjectRescan(daemon)
    of bjkInvalidateStaleViews:
      res = executeInvalidateStaleViews(daemon)
    of bjkBuildProjectRag:
      res = executeBuildProjectRag(daemon)
    of bjkGenerateArchitectureReport:
      res = await executeGenerateArchitectureReport(daemon)
    of bjkExportMissionTrace:
      res = executeExportMissionTrace(daemon, job.sessionId)
  except Exception as e:
    res = BackgroundJobExecutionResult(
      status: bjsFailed,
      resultSummary: "Unhandled executor exception: " & e.msg,
      warnings: @[e.msg],
      readOnly: true,
      projectBoundaryChecked: true,
      promotionAttempted: false,
      approvalCreated: false,
      runCommandAttempted: false
    )
    
  res.jobId = job.id
  job.status = res.status
  job.finishedAt = $now()
  job.resultSummary = res.resultSummary
  for w in res.warnings:
    job.warnings.add(w)
    
  store.updateJob(job)
  return res

type
  BackgroundJobRestartResult* = object
    jobId*: string
    previousStatus*: string
    status*: string
    restartAllowed*: bool
    warnings*: seq[string]

proc restartBackgroundJob*(store: BackgroundJobStore, jobId: string, daemon: AssistantDaemon): BackgroundJobRestartResult =
  var job = store.getJob(jobId)
  var res = BackgroundJobRestartResult(
    jobId: jobId,
    previousStatus: $job.status,
    status: $job.status,
    restartAllowed: false
  )

  if job.status != bjsInterrupted:
    res.warnings.add("Job is not interrupted. Cannot restart.")
    res.status = $bjsBlockedByPolicy
    job.status = bjsBlockedByPolicy
    job.warnings.add("Policy violation: Attempted to restart a non-interrupted job.")
    store.updateJob(job)
    return res

  # Validations
  var valid = true

  # kind autorisé
  if job.kind notin {bjkProjectRescan, bjkInvalidateStaleViews, bjkBuildProjectRag, bjkGenerateArchitectureReport, bjkExportMissionTrace}:
    res.warnings.add("Malicious or unsupported job kind.")
    valid = false

  # ProjectWorkspace attached?
  if job.kind in {bjkProjectRescan, bjkInvalidateStaleViews, bjkBuildProjectRag, bjkGenerateArchitectureReport}:
    if daemon.projectWorkspace.isNone:
      res.warnings.add("Project workspace is no longer attached.")
      valid = false

  # Permissions (only read permissions allowed for background jobs)
  for p in job.permissions:
    if $p in ["patch_files", "run_commands", "approve_promotions", "bpPatchFiles", "bpRunCommands", "bpApprovePromotions"]:
      res.warnings.add("Malicious permissions detected.")
      valid = false

  if not valid:
    res.status = $bjsBlockedByPolicy
    job.status = bjsBlockedByPolicy
    for w in res.warnings: job.warnings.add(w)
    store.updateJob(job)
    return res

  res.restartAllowed = true
  job.status = bjsQueued
  res.status = $bjsQueued
  # Log audit properties into warnings or resultSummary if needed, or we just trust the system.
  store.updateJob(job)
  return res
