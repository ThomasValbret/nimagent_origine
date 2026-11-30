import std/[json, times, options, strutils, os, tables]
import checksums/sha1
import mission_plan, mission_plan_executor, mission_plan_runtime, approval_checkpoint

type
  ResumeStatus* = enum
    rsReady,
    rsBlocked,
    rsNeedsApproval,
    rsExpired,
    rsInvalid,
    rsCompleted

  MissionResumeToken* = object
    tokenId*: string
    sessionId*: string
    missionId*: string
    planId*: string
    currentStepId*: string
    createdAt*: string
    expiresAt*: string
    planHash*: string
    executionStateHash*: string
    consumedApprovalIds*: seq[string]

  PersistedMissionExecution* = object
    sessionId*: string
    missionId*: string
    plan*: MissionPlan
    state*: MissionExecutionState
    pendingApprovals*: seq[ApprovalRequest]
    activeTokens*: seq[ApprovalToken]
    consumedTokens*: seq[string]
    runtimeEvents*: seq[PlanRuntimeEvent]
    updatedAt*: string
    resumeToken*: MissionResumeToken

proc hashPlan*(plan: MissionPlan): string =
  var s = plan.id & plan.missionId & $plan.steps.len
  for step in plan.steps:
    s &= step.id & $step.kind & $step.requiresApproval & $step.status
  return $secureHash(s)

proc hashState*(state: MissionExecutionState): string =
  var s = state.planId & $state.currentStepIndex & $state.completedStepIds.len & $state.stopped & state.stopReason
  return $secureHash(s)

proc createResumeToken*(
  sessionId: string,
  plan: MissionPlan,
  state: MissionExecutionState,
  consumedApprovalIds: seq[string] = @[]
): MissionResumeToken =
  let now = epochTime()
  var currentStepId = ""
  if state.currentStepIndex < plan.steps.len:
    currentStepId = plan.steps[state.currentStepIndex].id
  
  result = MissionResumeToken(
    tokenId: "rtok_" & $now,
    sessionId: sessionId,
    missionId: plan.missionId,
    planId: plan.id,
    currentStepId: currentStepId,
    createdAt: $now,
    expiresAt: $(now + 3600.0 * 24.0), # 1 day
    planHash: hashPlan(plan),
    executionStateHash: hashState(state),
    consumedApprovalIds: consumedApprovalIds
  )

proc validateResumeToken*(
  token: MissionResumeToken,
  execution: PersistedMissionExecution
): ResumeStatus =
  let now = epochTime()
  let expires = parseFloat(token.expiresAt)
  if now > expires:
    return rsExpired
    
  if token.sessionId != execution.sessionId:
    return rsInvalid
    
  if token.missionId != execution.missionId:
    return rsInvalid
    
  let pHash = hashPlan(execution.plan)
  if pHash != token.planHash:
    return rsInvalid
    
  let sHash = hashState(execution.state)
  if sHash != token.executionStateHash:
    return rsInvalid
    
  if execution.state.stopped:
    if execution.state.stopReason == "Approbation requise":
      return rsNeedsApproval
    return rsBlocked
    
  if execution.state.currentStepIndex >= execution.plan.steps.len:
    return rsCompleted
    
  return rsReady

proc saveMissionExecution*(
  path: string,
  execution: PersistedMissionExecution
) =
  if not dirExists(path):
    createDir(path)
  let filePath = path / ("mission_" & execution.missionId & ".json")
  let node = %execution
  writeFile(filePath, $node)

proc loadMissionExecution*(
  path: string,
  missionId: string
): Option[PersistedMissionExecution] =
  let filePath = path / ("mission_" & missionId & ".json")
  if not fileExists(filePath):
    return none(PersistedMissionExecution)
  try:
    let content = readFile(filePath)
    let node = parseJson(content)
    let record = to(node, PersistedMissionExecution)
    return some(record)
  except Exception as e:
    echo "[Warning] Failed to load mission execution file ", filePath, ": ", e.msg
    return none(PersistedMissionExecution)
