import std/[times, sequtils, tables, json, strutils]
import background_jobs
import std/random

const maxQueuedJobsPerSession = 50

type
  BackgroundJobStore* = ref object
    jobs*: seq[BackgroundJob]

proc newBackgroundJobStore*(): BackgroundJobStore =
  result = BackgroundJobStore(jobs: @[])

proc generateJobId(): string =
  var res = ""
  for i in 0..7: res &= $rand(10..99)
  return "job-" & res

proc validateBackgroundJobRequest*(req: JsonNode, sessionId: string): BackgroundJobValidationResult =
  result = BackgroundJobValidationResult(valid: false, error: "", ignoredFields: @[])
  
  if not req.hasKey("kind") or req["kind"].kind != JString:
    result.error = "Missing 'kind'"
    return
    
  let kindStr = req["kind"].getStr()
  try:
    result.kind = parseEnum[BackgroundJobKind](kindStr)
  except:
    result.error = "Invalid or forbidden job kind: " & kindStr
    return
    
  if not isSafeJob(result.kind):
    result.error = "Job kind is not safe or not allowed"
    return
    
  for k, v in req:
    if k notin ["kind", "sessionId"]:
      result.ignoredFields.add(k)
      
  result.valid = true

proc enqueueJob*(store: BackgroundJobStore, kind: BackgroundJobKind, sessionId: string, maxSteps = 100, ignoredFields: seq[string] = @[]): BackgroundJob =
  var activeCount = 0
  for j in store.jobs:
    if j.sessionId == sessionId and j.status in {bjsQueued, bjsRunning}:
      activeCount.inc
      
  if activeCount >= maxQueuedJobsPerSession:
    raise newException(ValueError, "Max queued jobs limit reached for session")

  result = BackgroundJob(
    id: generateJobId(),
    kind: kind,
    sessionId: sessionId,
    createdAt: $now(),
    startedAt: "",
    finishedAt: "",
    status: bjsQueued,
    maxSteps: maxSteps,
    permissions: getPermissionsForKind(kind),
    warnings: @[],
    resultSummary: "",
    ignoredPayloadFields: ignoredFields,
    policyDecision: "Enforced default policy",
    projectBoundaryChecked: true,
    readOnly: true,
    promotionAttempted: false,
    approvalCreated: false,
    runCommandAttempted: false
  )
  store.jobs.add(result)

proc listJobs*(store: BackgroundJobStore, sessionId: string = ""): seq[BackgroundJob] =
  if sessionId == "":
    return store.jobs
  else:
    result = @[]
    for j in store.jobs:
      if j.sessionId == sessionId:
        result.add(j)

proc getJob*(store: BackgroundJobStore, id: string): BackgroundJob =
  for j in store.jobs:
    if j.id == id:
      return j
  raise newException(ValueError, "Job not found")

proc updateJob*(store: BackgroundJobStore, updated: BackgroundJob) =
  for i in 0 ..< store.jobs.len:
    if store.jobs[i].id == updated.id:
      store.jobs[i] = updated
      return

proc cancelJob*(store: BackgroundJobStore, id: string) =
  for i in 0 ..< store.jobs.len:
    if store.jobs[i].id == id:
      if store.jobs[i].status in {bjsQueued, bjsRunning}:
        store.jobs[i].status = bjsCancelled
        store.jobs[i].finishedAt = $now()
      return
  raise newException(ValueError, "Job not found")
