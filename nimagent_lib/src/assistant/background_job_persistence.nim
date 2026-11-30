import std/[json, os, strutils, sequtils]
import background_jobs, background_job_store

type
  PersistedBackgroundJob* = object
    id*: string
    kind*: string
    sessionId*: string
    createdAt*: string
    startedAt*: string
    finishedAt*: string
    status*: string
    permissions*: seq[string]
    warnings*: seq[string]
    resultSummary*: string
    ignoredPayloadFields*: seq[string]
    readOnly*: bool
    projectBoundaryChecked*: bool
    promotionAttempted*: bool
    approvalCreated*: bool
    runCommandAttempted*: bool

proc redactString(s: string): string =
  var res = s
  if res.contains("API_KEY"):
    res = "[REDACTED]"
  # Let's just do simple replace for sandbox:
  if "/tmp/nimagent_sandbox_" in res:
    res = "[REDACTED]"
  return res

proc sanitizeJobForPersistence*(job: BackgroundJob): PersistedBackgroundJob =
  var pJob = PersistedBackgroundJob(
    id: job.id,
    kind: $job.kind,
    sessionId: job.sessionId,
    createdAt: job.createdAt,
    startedAt: job.startedAt,
    finishedAt: job.finishedAt,
    readOnly: job.readOnly,
    projectBoundaryChecked: job.projectBoundaryChecked,
    promotionAttempted: job.promotionAttempted,
    approvalCreated: job.approvalCreated,
    runCommandAttempted: job.runCommandAttempted,
    ignoredPayloadFields: job.ignoredPayloadFields
  )
  
  if job.status == bjsRunning:
    pJob.status = $bjsInterrupted
    pJob.warnings.add("Job was running during shutdown/restart and requires explicit restart.")
  else:
    pJob.status = $job.status
    
  for w in job.warnings:
    pJob.warnings.add(redactString(w))
    
  pJob.resultSummary = redactString(job.resultSummary)
  
  for p in job.permissions:
    pJob.permissions.add($p)
    
  return pJob

proc restorePersistedJob*(persisted: PersistedBackgroundJob): BackgroundJob =
  var job = BackgroundJob(
    id: persisted.id,
    sessionId: persisted.sessionId,
    createdAt: persisted.createdAt,
    startedAt: persisted.startedAt,
    finishedAt: persisted.finishedAt,
    readOnly: persisted.readOnly,
    projectBoundaryChecked: persisted.projectBoundaryChecked,
    promotionAttempted: persisted.promotionAttempted,
    approvalCreated: persisted.approvalCreated,
    runCommandAttempted: persisted.runCommandAttempted,
    ignoredPayloadFields: persisted.ignoredPayloadFields,
    warnings: persisted.warnings,
    resultSummary: persisted.resultSummary
  )
  
  try:
    job.kind = parseEnum[BackgroundJobKind](persisted.kind)
  except ValueError:
    # If kind is unknown or malicious (e.g. bjkPromotePatch)
    job.kind = bjkProjectRescan # Safe fallback
    job.status = bjsBlockedByPolicy
    job.warnings.add("Restored job had invalid or malicious kind: " & persisted.kind)
    return job
    
  try:
    job.status = parseEnum[BackgroundJobStatus](persisted.status)
  except ValueError:
    job.status = bjsFailed
    
  for pStr in persisted.permissions:
    try:
      job.permissions.incl(parseEnum[BackgroundJobPermission](pStr))
    except ValueError:
      discard
      
  # Security overrides
  if job.promotionAttempted or job.approvalCreated or job.runCommandAttempted:
    job.status = bjsBlockedByPolicy
    job.warnings.add("Restored job contained malicious attempt flags")
    job.promotionAttempted = false
    job.approvalCreated = false
    job.runCommandAttempted = false
    
  return job

proc saveBackgroundJobsForSession*(store: BackgroundJobStore, sessionId: string, path: string) =
  let sessionJobs = store.listJobs(sessionId)
  if sessionJobs.len == 0:
    return
    
  var persistedJobs: seq[PersistedBackgroundJob] = @[]
  for job in sessionJobs:
    persistedJobs.add(sanitizeJobForPersistence(job))
    
  let fileContent = %*persistedJobs
  writeFile(path, $fileContent)

proc loadBackgroundJobsForSession*(store: BackgroundJobStore, sessionId: string, path: string) =
  if not fileExists(path):
    return
    
  try:
    let content = readFile(path)
    if content.strip() == "": return
    let jsonNode = parseJson(content)
    
    for jNode in jsonNode:
      let pJob = to(jNode, PersistedBackgroundJob)
      let job = restorePersistedJob(pJob)
      var found = false
      for i in 0 ..< store.jobs.len:
        if store.jobs[i].id == job.id:
          store.jobs[i] = job
          found = true
          break
      if not found:
        store.jobs.add(job)
  except Exception as e:
    echo "Failed to load jobs for session ", sessionId, ": ", e.msg
