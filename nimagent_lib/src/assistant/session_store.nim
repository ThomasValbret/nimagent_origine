import std/[json, tables, os, strutils, times, options]
import assistant_daemon, conversation_history, assistant_config, assistant_mode_executor, mission_resume, approval_checkpoint

type
  PersistedSessionRecord* = object
    sessionId*: string
    title*: string
    createdAt*: string
    updatedAt*: string
    turnCount*: int
    history*: ConversationHistory
    lastAuditSafe*: string
    lastWorkspaceSummary*: string
    warnings*: seq[string]
    activeMission*: Option[PersistedMissionExecution]

  SessionStore* = object
    rootPath*: string
    sessions*: Table[string, PersistedSessionRecord]

proc initSessionStore*(path: string): SessionStore =
  result = SessionStore(
    rootPath: path,
    sessions: initTable[string, PersistedSessionRecord]()
  )
  if not dirExists(path):
    createDir(path)

proc loadSessionStore*(path: string): SessionStore =
  result = initSessionStore(path)
  for file in walkFiles(path / "*.json"):
    if file.endsWith("sessions_index.json") or file.endsWith("_jobs.json"): continue
    try:
      let content = readFile(file)
      let node = parseJson(content)
      let record = to(node, PersistedSessionRecord)
      result.sessions[record.sessionId] = record
    except Exception as e:
      echo "[Warning] Failed to load session file ", file, ": ", e.msg

proc saveSessionStore*(store: SessionStore) =
  for k, v in store.sessions:
    let filePath = store.rootPath / (k & ".json")
    let node = %v
    writeFile(filePath, $node)

proc saveSession*(store: var SessionStore, daemon: AssistantDaemon, sessionId: string) =
  let nowStr = $now()
  var record: PersistedSessionRecord
  if store.sessions.hasKey(sessionId):
    record = store.sessions[sessionId]
    record.updatedAt = nowStr
  else:
    record = PersistedSessionRecord(
      sessionId: sessionId,
      title: "Session " & sessionId,
      createdAt: nowStr,
      updatedAt: nowStr,
      warnings: @[]
    )
  
  record.turnCount = daemon.turnCount
  record.history = daemon.history
  
  if daemon.history.turns.len > 0:
    let last = daemon.history.turns[^1]
    record.lastAuditSafe = last.fullAudit
    record.lastWorkspaceSummary = last.workspaceSummary
  else:
    record.lastAuditSafe = ""
    record.lastWorkspaceSummary = ""
    
  if daemon.lastMissionPlan.isSome and daemon.activeMissionState.isSome:
    let plan = daemon.lastMissionPlan.get()
    let state = daemon.activeMissionState.get()
    
    let token = if daemon.activeResumeToken.isSome:
      daemon.activeResumeToken.get()
    else:
      createResumeToken(sessionId, plan, state)
      
    daemon.activeResumeToken = some(token)
    
    let execution = PersistedMissionExecution(
      sessionId: sessionId,
      missionId: plan.missionId,
      plan: plan,
      state: state,
      pendingApprovals: daemon.pendingApprovals,
      activeTokens: daemon.activeTokens,
      consumedTokens: @[],
      runtimeEvents: @[],
      updatedAt: nowStr,
      resumeToken: token
    )
    record.activeMission = some(execution)
  else:
    record.activeMission = none(PersistedMissionExecution)
    
  store.sessions[sessionId] = record
  
  # Also persist immediately to disk
  let filePath = store.rootPath / (sessionId & ".json")
  let node = %record
  writeFile(filePath, $node)

proc restoreSession*(store: SessionStore, sessionId: string, deps: AssistantExecutionDeps, config: AssistantLocalConfig): AssistantDaemon =
  if not store.sessions.hasKey(sessionId):
    return nil
  
  let record = store.sessions[sessionId]
  result = newAssistantDaemon(deps, config)
  result.turnCount = record.turnCount
  
  if record.history != nil:
    result.history = record.history
  else:
    result.history = newConversationHistory(config.maxContextTurns)
    
  if record.activeMission.isSome:
    let exec = record.activeMission.get()
    result.lastMissionPlan = some(exec.plan)
    result.activeMissionState = some(exec.state)
    result.pendingApprovals = exec.pendingApprovals
    
    # Validation stricte des tokens à la restauration
    var validTokens: seq[ApprovalToken] = @[]
    for t in exec.activeTokens:
      if not t.consumed:
        if t.expiresAt > epochTime():
          validTokens.add(t)
          
    result.activeTokens = validTokens
    result.activeResumeToken = some(exec.resumeToken)
