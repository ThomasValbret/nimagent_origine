import std/[asynchttpserver, asyncdispatch, json, strutils, uri, options, times, os, tables]
import assistant_daemon, assistant_config, assistant_async_runner, conversation_history, assistant_session_manager, session_store, mission_plan_render, approval_checkpoint, project_workspace, project_ingestion, mission_resume, mission_plan_executor, mission_plan, project_context_views_api, project_context_cache, project_rag_index, project_rag_provider, mission_trace_export, mission_trace_replay, mission_trace_compare, mission_timeline_render, trace_matrix_render, cockpit_status_render, background_jobs, background_job_store, background_job_executor
import ../memory/[personal_memory_store, memory_candidate, memory_commit_adapter]
import ../contextual_safety_runtime/context/lazy_tool_harness
import final_promotion_gate, project_workspace_policy, promotion_observability
import ../contextual_safety_runtime/patch/[patch_types, promote_patch]
import project_architecture_report

type
  AssistantHttpServer* = ref object
    sessionManager*: AssistantSessionManager
    port*: int
    address*: string
    server*: AsyncHttpServer

proc newAssistantHttpServer*(sessionManager: AssistantSessionManager, port = 8080, address = "127.0.0.1"): AssistantHttpServer =
  if address != "127.0.0.1" and address != "localhost":
    echo "[WARNING] Binding to non-localhost address is dangerous and disabled by default."
    
  result = AssistantHttpServer(
    sessionManager: sessionManager,
    port: port,
    address: "127.0.0.1",
    server: newAsyncHttpServer()
  )

proc respondJson(req: Request, data: JsonNode, status = Http200) {.async.} =
  let headers = newHttpHeaders([("Content-Type", "application/json")])
  await req.respond(status, $data, headers)

proc respondError(req: Request, msg: string, status = Http400) {.async.} =
  let payload = %*{ "error": msg }
  await respondJson(req, payload, status)

proc handleHealth(req: Request) {.async.} =
  let payload = %*{
    "ok": true,
    "service": "nimagent_assistant",
    "mode": "local"
  }
  await respondJson(req, payload)

proc handleStatus(sm: AssistantSessionManager, req: Request) {.async.} =
  let daemon = sm.getActiveDaemon()
  let pmsCount = if daemon.deps.memoryBackends.isSome and daemon.deps.memoryBackends.get().personal.isSome:
    daemon.deps.memoryBackends.get().personal.get().records.len
  else: 0
  
  let payload = %*{
    "sessionId": sm.activeSessionId,
    "turnCount": daemon.turnCount,
    "provider": daemon.config.providerName,
    "model": daemon.config.modelName,
    "memoryRecordsCount": pmsCount,
    "historyTurnsCount": daemon.history.turns.len,
    "promotionEnabled": daemon.config.enablePromotion,
    "promotionAttempted": false
  }
  await respondJson(req, payload)

proc handleSessionNew(sm: AssistantSessionManager, req: Request) {.async.} =
  if req.reqMethod != HttpPost:
    await respondError(req, "Method not allowed", Http405)
    return
  let id = sm.createSession()
  discard sm.setActiveSession(id)
  await respondJson(req, %*{ "sessionId": id })

proc handleSessionList(sm: AssistantSessionManager, req: Request) {.async.} =
  let sessions = sm.listSessions()
  let payload = %*{
    "sessions": sessions,
    "activeSessionId": sm.activeSessionId
  }
  await respondJson(req, payload)

proc handleSessionSelect(sm: AssistantSessionManager, req: Request) {.async.} =
  if req.reqMethod != HttpPost:
    await respondError(req, "Method not allowed", Http405)
    return
  var payload: JsonNode
  try:
    payload = parseJson(req.body)
  except:
    await respondError(req, "Invalid JSON body")
    return
    
  if not payload.hasKey("sessionId") or payload["sessionId"].kind != JString:
    await respondError(req, "Missing or invalid 'sessionId' field")
    return
    
  let id = payload["sessionId"].getStr()
  if sm.setActiveSession(id):
    await respondJson(req, %*{ "ok": true, "activeSessionId": id })
  else:
    await respondError(req, "Session not found", Http404)

proc handleChat(sm: AssistantSessionManager, req: Request) {.async.} =
  if req.reqMethod != HttpPost:
    await respondError(req, "Method not allowed", Http405)
    return
    
  let daemon = sm.getActiveDaemon()
  var payload: JsonNode
  try:
    payload = parseJson(req.body)
  except:
    await respondError(req, "Invalid JSON body")
    return
    
  if not payload.hasKey("message") or payload["message"].kind != JString:
    await respondError(req, "Missing or invalid 'message' field")
    return
    
  let msg = payload["message"].getStr()
  
  let turnRes = await daemon.processTurn(msg)
  sm.saveSession(sm.activeSessionId)
  
  let gateDecision = if turnRes.memoryDecision.isSome: $turnRes.memoryDecision.get().decision else: "N/A"
  let commitStatus = if turnRes.memoryCommit.isSome: $turnRes.memoryCommit.get().status else: "N/A"
  
  let responsePayload = %*{
    "reply": turnRes.output,
    "mode": $turnRes.mission.mode,
    "workspaceId": turnRes.workspace.missionId,
    "memoryCommitStatus": commitStatus,
    "memoryGateDecision": gateDecision,
    "status": $turnRes.status,
    "warnings": turnRes.warnings
  }
  await respondJson(req, responsePayload)

proc handleMemorySearch(sm: AssistantSessionManager, req: Request) {.async.} =
  let daemon = sm.getActiveDaemon()
  let queryStr = req.url.query
  var q = ""
  for key, val in decodeQuery(queryStr):
    if key == "q": q = val
    
  if daemon.deps.memoryBackends.isSome and daemon.deps.memoryBackends.get().personal.isSome:
    let pms = daemon.deps.memoryBackends.get().personal.get()
    let allRecords = pms.searchPersonalMemory(q, maxResults = 10)
    var safeRecords = newJArray()
    for r in allRecords:
      if r.kind != mckSecret and r.kind != mckSensitive:
        safeRecords.add(%*{
          "kind": $r.kind,
          "content": r.content,
          "createdAt": r.createdAt.format("yyyy-MM-dd'T'HH:mm:sszzz")
        })
    let payload = %*{ "results": safeRecords }
    await respondJson(req, payload)
  else:
    await respondError(req, "Personal Memory disabled", Http404)

proc handleHistory(sm: AssistantSessionManager, req: Request) {.async.} =
  let daemon = sm.getActiveDaemon()
  var safeHistory = newJArray()
  for t in daemon.history.turns:
    safeHistory.add(%*{
      "turnId": t.turnId,
      "userPrompt": t.userPrompt,
      "assistantResponse": t.assistantResponse,
      "mode": t.mode
    })
  let payload = %*{ "turns": safeHistory }
  await respondJson(req, payload)

proc handleWorkspaceLast(sm: AssistantSessionManager, req: Request) {.async.} =
  let daemon = sm.getActiveDaemon()
  if daemon.history.turns.len == 0:
    await respondError(req, "No workspace active", Http404)
    return
    
  let payload = %*{
    "summary": daemon.history.turns[^1].workspaceSummary
  }
  await respondJson(req, payload)

proc handleAuditLast(sm: AssistantSessionManager, req: Request) {.async.} =
  let daemon = sm.getActiveDaemon()
  if daemon.history.turns.len == 0:
    await respondError(req, "No audit available", Http404)
    return
    
  let last = daemon.history.turns[^1]
  let payload = %*{
    "turnId": last.turnId,
    "mode": last.mode,
    "gateDecision": last.gateDecision,
    "commitStatus": last.commitStatus,
    "fullAudit": last.fullAudit
  }
  await respondJson(req, payload)

proc handlePlanLast(sm: AssistantSessionManager, req: Request) {.async.} =
  let daemon = sm.getActiveDaemon()
  if daemon.lastMissionPlan.isSome:
    await respondJson(req, renderSafeMissionPlan(daemon.lastMissionPlan.get()))
  else:
    await respondJson(req, renderEmptyMissionPlan())

proc handleApprovalPending(sm: AssistantSessionManager, req: Request) {.async.} =
  let daemon = sm.getActiveDaemon()
  var res = newJArray()
  for p in daemon.pendingApprovals:
    if p.status == apsPending and p.expiresAt > epochTime():
      var fa = newJArray()
      for f in p.forbiddenActions: fa.add(%f)
      res.add(%*{
        "id": p.id,
        "kind": $p.kind,
        "title": p.title,
        "riskSummary": p.riskSummary,
        "allowedAction": p.allowedAction,
        "forbiddenActions": fa,
        "status": $p.status
      })
  await respondJson(req, %*{ "pending": res })

proc handleApprovalApprove(sm: AssistantSessionManager, req: Request, id: string) {.async.} =
  let daemon = sm.getActiveDaemon()
  for i in 0 ..< daemon.pendingApprovals.len:
    if daemon.pendingApprovals[i].id == id:
      try:
        let token = approveRequest(daemon.pendingApprovals[i])
        daemon.activeTokens.add(token)
        await respondJson(req, %*{ "ok": true, "tokenId": token.tokenId })
      except ValueError as e:
        await respondError(req, e.msg)
      return
  await respondError(req, "Approval non trouvée", Http404)

proc handleApprovalReject(sm: AssistantSessionManager, req: Request, id: string) {.async.} =
  let daemon = sm.getActiveDaemon()
  for i in 0 ..< daemon.pendingApprovals.len:
    if daemon.pendingApprovals[i].id == id:
      try:
        rejectRequest(daemon.pendingApprovals[i])
        await respondJson(req, %*{ "ok": true })
      except ValueError as e:
        await respondError(req, e.msg)
      return
  await respondError(req, "Approval non trouvée", Http404)

proc handleMissionCurrent(sm: AssistantSessionManager, req: Request) {.async.} =
  let daemon = sm.getActiveDaemon()
  if daemon.lastMissionPlan.isNone or daemon.activeMissionState.isNone:
    await respondJson(req, %*{ "hasActiveMission": false })
    return
    
  let plan = daemon.lastMissionPlan.get()
  let state = daemon.activeMissionState.get()
  
  var currentStepId = ""
  var currentStepKind = ""
  if state.currentStepIndex < plan.steps.len:
    let s = plan.steps[state.currentStepIndex]
    currentStepId = s.id
    currentStepKind = $s.kind
    
  let token = if daemon.activeResumeToken.isSome: daemon.activeResumeToken.get() else: createResumeToken(sm.activeSessionId, plan, state)
  daemon.activeResumeToken = some(token)
  let execution = PersistedMissionExecution(
    sessionId: sm.activeSessionId,
    missionId: plan.missionId,
    plan: plan,
    state: state,
    resumeToken: token
  )
  
  let validStatus = validateResumeToken(token, execution)
  
  var blockedSteps = 0
  for s in plan.steps:
    if s.status == pssBlocked:
      blockedSteps += 1
      
  let payload = %*{
    "hasActiveMission": true,
    "missionId": plan.missionId,
    "planId": plan.id,
    "currentStepId": currentStepId,
    "currentStepKind": currentStepKind,
    "resumeStatus": $validStatus,
    "completedSteps": state.completedStepIds.len,
    "blockedSteps": blockedSteps,
    "pendingApprovals": daemon.pendingApprovals.len,
    "promotionAttempted": false,
    "warnings": newJArray()
  }
  await respondJson(req, payload)

proc handleMissionResume(sm: AssistantSessionManager, req: Request) {.async.} =
  let daemon = sm.getActiveDaemon()
  if daemon.lastMissionPlan.isNone or daemon.activeMissionState.isNone:
    await respondError(req, "No active mission", Http404)
    return
    
  var payloadStr = req.body
  var mId = ""
  try:
    let node = parseJson(payloadStr)
    mId = node{"missionId"}.getStr()
  except:
    discard
    
  let plan = daemon.lastMissionPlan.get()
  let state = daemon.activeMissionState.get()
  
  if mId != "" and plan.missionId != mId:
    await respondError(req, "Mission ID mismatch", Http400)
    return
    
  let token = if daemon.activeResumeToken.isSome: daemon.activeResumeToken.get() else: createResumeToken(sm.activeSessionId, plan, state)
  daemon.activeResumeToken = some(token)
  let execution = PersistedMissionExecution(
    sessionId: sm.activeSessionId,
    missionId: plan.missionId,
    plan: plan,
    state: state,
    resumeToken: token
  )
  
  let validStatus = validateResumeToken(token, execution)
  
  var currentStepId = ""
  if state.currentStepIndex < plan.steps.len:
    currentStepId = plan.steps[state.currentStepIndex].id
    
  # Si on n'est pas "ready", on n'essaie meme pas d'executer pour l'instant.
  # Le MVP dit: "ne doit que reprendre l'état, pas forcément exécuter l'étape"
  let resPayload = %*{
    "resumed": validStatus in {rsReady, rsNeedsApproval},
    "status": $validStatus,
    "currentStepId": currentStepId,
    "executedStep": false,
    "needsApproval": validStatus == rsNeedsApproval
  }
  await respondJson(req, resPayload)

proc handleMissionCancel(sm: AssistantSessionManager, req: Request) {.async.} =
  let daemon = sm.getActiveDaemon()
  var payloadStr = req.body
  var mId = ""
  try:
    let node = parseJson(payloadStr)
    mId = node{"missionId"}.getStr()
  except:
    discard
    
  if daemon.lastMissionPlan.isSome and daemon.lastMissionPlan.get().missionId == mId:
    daemon.lastMissionPlan = none(MissionPlan)
    daemon.activeMissionState = none(MissionExecutionState)
    daemon.pendingApprovals = @[]
    daemon.activeTokens = @[]
    await respondJson(req, %*{ "cancelled": true, "missionId": mId })
  else:
    await respondError(req, "Mission non trouvée ou inactive", Http404)

proc handleProjectAttach(sm: AssistantSessionManager, req: Request) {.async.} =
  let daemon = sm.getActiveDaemon()
  var payloadStr = req.body
  try:
    let node = parseJson(payloadStr)
    let rootPath = node{"rootPath"}.getStr()
    if rootPath == "":
      await respondError(req, "Missing rootPath", Http400)
      return
      
    var ws = initProjectWorkspace(sm.activeSessionId, rootPath)
    scanProjectWorkspace(ws)
    daemon.projectWorkspace = some(ws)
    
    await respondJson(req, %*{
      "attached": true,
      "projectId": ws.id,
      "fileCount": ws.files.len,
      "ignoredCount": ws.ignoredPaths.len,
      "status": $ws.status,
      "warnings": ws.warnings
    })
  except:
    await respondError(req, "Invalid JSON", Http400)

proc handleProjectCurrent(sm: AssistantSessionManager, req: Request) {.async.} =
  let daemon = sm.getActiveDaemon()
  if daemon.projectWorkspace.isNone:
    await respondJson(req, %*{ "attached": false })
    return
    
  let ws = daemon.projectWorkspace.get()
  await respondJson(req, %*{
    "attached": true,
    "projectId": ws.id,
    "rootPath": ws.rootPath,
    "fileCount": ws.files.len,
    "ignoredCount": ws.ignoredPaths.len,
    "status": $ws.status,
    "warnings": ws.warnings,
    "updatedAt": ws.updatedAt
  })

proc handleProjectRescan(sm: AssistantSessionManager, req: Request) {.async.} =
  let daemon = sm.getActiveDaemon()
  if daemon.projectWorkspace.isNone:
    await respondError(req, "No active project", Http404)
    return
    
  var ws = daemon.projectWorkspace.get()
  scanProjectWorkspace(ws)
  daemon.projectWorkspace = some(ws)
  
  await respondJson(req, %*{
    "rescanned": true,
    "projectId": ws.id,
    "fileCount": ws.files.len,
    "ignoredCount": ws.ignoredPaths.len,
    "status": $ws.status,
    "warnings": ws.warnings
  })

proc handleProjectTree(sm: AssistantSessionManager, req: Request) {.async.} =
  let daemon = sm.getActiveDaemon()
  if daemon.projectWorkspace.isNone:
    await respondError(req, "No active project", Http404)
    return
    
  let ws = daemon.projectWorkspace.get()
  
  var filesArr = newJArray()
  for f in ws.files:
    filesArr.add(%*{
      "path": f.relativePath,
      "kind": $f.kind,
      "allowed": f.allowed
    })
    
  let summary = renderProjectTreeSummary(ws)
  await respondJson(req, %*{
    "projectId": ws.id,
    "tree": summary,
    "files": filesArr
  })

proc handleProjectViewTool(sm: AssistantSessionManager, req: Request, toolName: string) {.async.} =
  let daemon = sm.getActiveDaemon()
  if daemon.projectWorkspace.isNone:
    await respondError(req, "No active project", Http404)
    return
    
  var payload: JsonNode
  try:
    payload = parseJson(req.body)
  except:
    await respondError(req, "Invalid JSON body")
    return
    
  var args = initTable[string, string]()
  if payload.hasKey("path") and payload["path"].kind == JString:
    args["path"] = payload["path"].getStr()
  else:
    await respondError(req, "Missing 'path' parameter")
    return
    
  if toolName == "read_raw_range":
    if not payload.hasKey("lineStart") or not payload.hasKey("lineEnd"):
      await respondError(req, "Missing 'lineStart' or 'lineEnd' parameter")
      return
    args["lineStart"] = $payload["lineStart"].getInt()
    args["lineEnd"] = $payload["lineEnd"].getInt()
    
  var ws = daemon.projectWorkspace.get()
  let res = await generateProjectContextView(ws, toolName, args)
  daemon.projectWorkspace = some(ws)
  
  if res.status != ctsOk:
    await respondError(req, res.error, Http403) # 403 Forbidden since it's a boundary block usually
    return
    
  if res.producedViews.len == 0:
    await respondError(req, "Tool executed but no view was produced")
    return
    
  let view = res.producedViews[^1]
  
  # Store last view in daemon for /project/views/last
  let viewPayload = %*{
    "id": view.id,
    "kind": $view.kind,
    "path": args["path"],
    "lossiness": $view.lossiness,
    "tokenEstimate": view.tokenEstimate,
    "content": view.content,
    "warnings": view.warnings
  }
  daemon.lastProjectViews.add(viewPayload)
  # Limit history to 10 for safety
  if daemon.lastProjectViews.len > 10:
    daemon.lastProjectViews.delete(0)
  
  await respondJson(req, viewPayload)

proc handleDebugLast(sm: AssistantSessionManager, req: Request) {.async.} =
  let daemon = sm.getActiveDaemon()
  if daemon.lastDebugSummary.isSome:
    let sum = daemon.lastDebugSummary.get()
    
    var tokenId = ""
    for t in daemon.activeTokens:
      if t.requestId == sum.approvalRequestId and not t.consumed:
        tokenId = t.tokenId
        
    let payload = %*{
      "hasPatchProposal": sum.hasPatchProposal,
      "patchProposalId": sum.patchProposalId,
      "targetPaths": sum.targetPaths,
      "hunksCount": sum.hunksCount,
      "diffPreview": sum.diffPreview,
      "patchReviewDecision": sum.patchReviewDecision,
      "patchReviewWarnings": sum.patchReviewWarnings,
      "sandboxUsed": sum.sandboxUsed,
      "sandboxApplyStatus": sum.sandboxApplyStatus,
      "testsRun": sum.testsRun,
      "testStatus": sum.testStatus,
      "testOutputPreview": sum.testOutputPreview,
      "promotionPlanStatus": sum.promotionPlanStatus,
      "approvalRequired": sum.approvalRequired,
      "approvalRequestId": sum.approvalRequestId,
      "promotionAttempted": sum.promotionAttempted,
      "warnings": sum.warnings,
      "approvalTokenId": tokenId
    }
    await respondJson(req, payload)
  else:
    await respondJson(req, %*{})

proc handleProjectViewsLast(sm: AssistantSessionManager, req: Request) {.async.} =
  let daemon = sm.getActiveDaemon()
  if daemon.lastProjectViews.len > 0:
    await respondJson(req, daemon.lastProjectViews[^1])
  else:
    await respondJson(req, %*{ "error": "No recent views" }, Http404)

proc handleProjectViewsCache(sm: AssistantSessionManager, req: Request) {.async.} =
  let daemon = sm.getActiveDaemon()
  if daemon.projectWorkspace.isNone:
    await respondJson(req, %*{ "views": [] })
    return
    
  var ws = daemon.projectWorkspace.get()
  updateFreshness(ws.contextCache, ws.rootPath)
  daemon.projectWorkspace = some(ws)
  
  let views = listCachedViews(ws.contextCache)
  var arr = newJArray()
  for v in views:
    arr.add(%*{
      "id": v.id,
      "relativePath": v.relativePath,
      "viewKind": v.viewKind,
      "lineStart": v.lineStart,
      "lineEnd": v.lineEnd,
      "stale": v.stale,
      "createdAt": v.createdAt,
      "tokenEstimate": v.tokenEstimate
    })
  await respondJson(req, %*{ "views": arr })

proc handleProjectViewsRefresh*(sm: AssistantSessionManager, req: Request) {.async.} =
  let daemon = sm.getActiveDaemon()
  if daemon.projectWorkspace.isNone:
    await respondError(req, "No active project workspace")
    return
  
  var payload: JsonNode
  try:
    payload = parseJson(req.body)
  except:
    await respondError(req, "Invalid JSON body")
    return
    
  if not payload.hasKey("viewId") or payload["viewId"].kind != JString:
    await respondError(req, "Missing 'viewId' parameter")
    return
    
  let viewId = payload["viewId"].getStr()
  var ws = daemon.projectWorkspace.get()
  let refreshRes = refreshCachedView(ws.contextCache, viewId, ws)
  daemon.projectWorkspace = some(ws)
  
  let jsonRes = %*{
    "refreshed": refreshRes.status == ccrRefreshed,
    "status": $refreshRes.status,
    "stale": refreshRes.stale,
    "warnings": refreshRes.warnings
  }
  await respondJson(req, jsonRes)

proc handleProjectViewsInvalidateStale*(sm: AssistantSessionManager, req: Request) {.async.} =
  let daemon = sm.getActiveDaemon()
  if daemon.projectWorkspace.isNone:
    await respondError(req, "No active project workspace")
    return
  
  var ws = daemon.projectWorkspace.get()
  let invalidatedIds = invalidateStaleViews(ws.contextCache, ws)
  daemon.projectWorkspace = some(ws)
  
  await respondJson(req, %*{
    "invalidatedCount": invalidatedIds.len,
    "invalidatedIds": invalidatedIds
  })

proc handleProjectViewsStale*(sm: AssistantSessionManager, req: Request) {.async.} =
  let daemon = sm.getActiveDaemon()
  if daemon.projectWorkspace.isNone:
    await respondError(req, "No active project workspace")
    return
  
  var ws = daemon.projectWorkspace.get()
  var staleViews = newSeq[JsonNode]()
  for cv in listCachedViews(ws.contextCache):
    if cv.stale:
      staleViews.add(%*{
        "id": cv.id,
        "path": cv.relativePath,
        "viewKind": cv.viewKind
      })
      
  await respondJson(req, %*{"staleViews": staleViews})

proc handlePromotionLast*(sm: AssistantSessionManager, req: Request) {.async.} =
  let daemon = sm.getActiveDaemon()
  if daemon.lastPromotionReport.isSome:
    let report = daemon.lastPromotionReport.get()
    await respondJson(req, %*{
      "finalPromotionEvaluated": report.finalPromotionEvaluated,
      "decision": report.decision,
      "promotionSucceeded": report.promotionSucceeded,
      "targetPaths": report.targetPaths,
      "backupCreated": report.backupCreated,
      "tokenConsumed": report.tokenConsumed,
      "workspaceHashChecked": report.workspaceHashChecked,
      "projectBoundaryChecked": report.projectBoundaryChecked,
      "reasons": report.reasons,
      "warnings": report.warnings
    })
  else:
    await respondJson(req, %*{
      "finalPromotionEvaluated": false,
      "reasons": ["No promotion report available."]
    })

proc handlePromotionFinalize*(sm: AssistantSessionManager, req: Request) {.async.} =
  let body = try: parseJson(req.body) except: newJNull()
  if body.kind != JObject or not body.hasKey("missionId") or not body.hasKey("approvalTokenId"):
    await respondError(req, "Missing missionId or approvalTokenId", Http400)
    return
    
  let missionId = body{"missionId"}.getStr()
  let tokenId = body{"approvalTokenId"}.getStr()
  
  if not sm.sessions.hasKey(missionId):
    await respondError(req, "Session not found", Http404)
    return
    
  let daemon = sm.sessions[missionId]
  
  if daemon.pendingPromotion.isNone or daemon.projectWorkspace.isNone:
    await respondJson(req, %*{
      "allowed": false,
      "decision": "fpdDenyPromotionPlanNotReady",
      "promotionSucceeded": false,
      "reasons": ["No pending promotion or project workspace found."]
    })
    return
    
  let ctx = daemon.pendingPromotion.get()
  let ws = daemon.projectWorkspace.get()
  let policy = ProjectWorkspacePolicy(workspace: ws)
  
  var tokenOpt = none(ApprovalToken)
  for t in daemon.activeTokens:
    if t.tokenId == tokenId:
      tokenOpt = some(t)
      break
      
  let result = evaluateFinalPromotion(
    tokenOpt, missionId, "promotePatch",
    ctx.proposal, ctx.plan, ctx.review, ctx.applyRes, ctx.testRes, policy, ws
  )
  
  var promotionSucceeded = false
  var backupCreated = false
  if result.allowed:
    # Actually promote the patch
    let promoResult = promoteSandboxPatch(ctx.plan, ws.rootPath, requireHumanApproval = true, approved = true)
    if promoResult.status == psPromoted:
      promotionSucceeded = true
      backupCreated = promoResult.backups.len > 0
      # Consume the token
      for i in 0 ..< daemon.activeTokens.len:
        if daemon.activeTokens[i].tokenId == tokenId:
          daemon.activeTokens[i].consumed = true
          break
          
  let tokenConsumed = promotionSucceeded
  let report = generatePromotionReport(result, ctx.plan, tokenConsumed, backupCreated, promotionSucceeded)
  daemon.lastPromotionReport = some(report)

  await respondJson(req, %*{
    "allowed": result.allowed,
    "decision": $result.decision,
    "promotionSucceeded": promotionSucceeded,
    "reasons": result.reasons
  })

proc handleProjectReportArchitecture*(sm: AssistantSessionManager, req: Request) {.async.} =
  let daemon = sm.getActiveDaemon()
  if daemon.projectWorkspace.isNone:
    await respondError(req, "No active project", Http404)
    return
    
  let ws = daemon.projectWorkspace.get()
  let report = await generateArchitectureReport(ws, daemon.deps)
  daemon.lastArchitectureReport = some(report)
  
  let payload = %*{
    "generated": report.generated,
    "reportId": report.reportId,
    "format": report.format,
    "targetPaths": report.targetPaths,
    "readOnly": report.readOnly,
    "patchPipelineArmed": report.patchPipelineArmed,
    "promotionAttempted": report.promotionAttempted,
    "warnings": report.warnings
  }
  await respondJson(req, payload)

proc handleProjectReportLast*(sm: AssistantSessionManager, req: Request) {.async.} =
  let daemon = sm.getActiveDaemon()
  if daemon.lastArchitectureReport.isSome:
    let report = daemon.lastArchitectureReport.get()
    let payload = %*{
      "generated": report.generated,
      "reportId": report.reportId,
      "format": report.format,
      "targetPaths": report.targetPaths,
      "readOnly": report.readOnly,
      "patchPipelineArmed": report.patchPipelineArmed,
      "promotionAttempted": report.promotionAttempted,
      "warnings": report.warnings,
      "profilesUsed": report.profilesUsed,
      "contextViewsUsed": report.contextViewsUsed,
      "markdownContent": report.markdownContent
    }
    await respondJson(req, payload)
  else:
    await respondJson(req, %*{ "generated": false }, Http404)

proc handleProjectRagBuild(sm: AssistantSessionManager, req: Request) {.async.} =
  let daemon = sm.getActiveDaemon()
  if daemon.projectWorkspace.isNone:
    await respondJson(req, %*{"error": "No project attached"}, Http400)
    return
  var ws = daemon.projectWorkspace.get()
  let index = buildRagIndex(ws)
  daemon.projectRagIndex = some(index)
  await respondJson(req, %*{"status": "built", "chunks": index.chunks.len})

proc handleProjectRagSearch(sm: AssistantSessionManager, req: Request) {.async.} =
  let daemon = sm.getActiveDaemon()
  if daemon.projectWorkspace.isNone or daemon.projectRagIndex.isNone:
    await respondJson(req, %*{"error": "No RAG index or project attached"}, Http400)
    return
  
  var q = ""
  let qSplit = req.url.query.split("q=")
  if qSplit.len == 2:
    q = qSplit[1]
  
  if q == "":
    await respondJson(req, %*{"error": "Missing q param"}, Http400)
    return
    
  var ws = daemon.projectWorkspace.get()
  var index = daemon.projectRagIndex.get()
  let results = searchRagIndex(index, ws, q)
  daemon.projectRagIndex = some(index)
  
  var jResults = newJArray()
  for r in results:
    jResults.add(%*{"chunkId": r.chunkId, "relativePath": r.relativePath, "score": r.score, "kind": $r.kind, "preview": redactSecrets(r.preview), "stale": r.stale, "nonCanonical": r.nonCanonical})
  await respondJson(req, %*{"results": jResults})

proc handleProjectRagStatus(sm: AssistantSessionManager, req: Request) {.async.} =
  let daemon = sm.getActiveDaemon()
  if daemon.projectRagIndex.isNone:
    await respondJson(req, %*{"status": "none"})
    return
  let index = daemon.projectRagIndex.get()
  await respondJson(req, %*{"status": index.status, "builtAt": index.builtAt, "chunks": index.chunks.len})

proc handleMissionLoopRun(sm: AssistantSessionManager, req: Request) {.async.} =
  var payload: JsonNode
  try:
    payload = parseJson(req.body)
  except:
    await respondError(req, "Invalid JSON body")
    return
    
  if not payload.hasKey("maxSteps") or payload["maxSteps"].kind != JInt:
    await respondError(req, "Missing or invalid 'maxSteps' field")
    return
    
  let maxSteps = payload["maxSteps"].getInt()
  let allowPromotion = if payload.hasKey("allowPromotion") and payload["allowPromotion"].kind == JBool: payload["allowPromotion"].getBool() else: false
  let executeAll = if payload.hasKey("executeAll") and payload["executeAll"].kind == JBool: payload["executeAll"].getBool() else: false
  let autoApprove = if payload.hasKey("autoApprove") and payload["autoApprove"].kind == JBool: payload["autoApprove"].getBool() else: false
  
  let daemon = sm.getActiveDaemon()
  
  if daemon == nil:
    await respondError(req, "No active session")
    return
    
  let res = await runMissionLoopDaemon(daemon, maxSteps, allowPromotion, executeAll, autoApprove)
  
  let resp = %*{
    "loopRan": true,
    "completedSteps": res.completedSteps.len,
    "stopReason": $res.stopReason,
    "blockedStep": res.blockedStep,
    "promotionAttempted": res.promotionAttempted,
    "warnings": res.warnings
  }
  await respondJson(req, resp)

proc handleMissionLoopLast(sm: AssistantSessionManager, req: Request) {.async.} =
  let daemon = sm.getActiveDaemon()
  if daemon == nil or daemon.lastMissionPlan.isNone:
    await respondJson(req, %*{"status": "none"})
    return
    
  let plan = daemon.lastMissionPlan.get()
  let audit = plan.audit
  
  let loopRan = audit.hasKey("missionLoopStepsRun")
  
  if not loopRan:
    await respondJson(req, %*{
      "missionLoopEnabled": false,
      "missionLoopMaxSteps": 0,
      "missionLoopStepsRun": 0,
      "missionLoopStopReason": "None",
      "missionLoopBlockedStep": "",
      "promotionAttempted": false,
      "approvalCreated": false
    })
    return
    
  let stepsRunStr = audit.getOrDefault("missionLoopStepsRun", "0")
  let stepsRun = try: parseInt(stepsRunStr) except: 0
  let maxStepsStr = audit.getOrDefault("missionLoopMaxStepsEffective", "0")
  let maxSteps = try: parseInt(maxStepsStr) except: 0
  
  let payload = %*{
    "missionLoopEnabled": true,
    "missionLoopMaxSteps": maxSteps,
    "missionLoopStepsRun": stepsRun,
    "missionLoopStopReason": audit.getOrDefault("missionLoopStopReason", "None"),
    "missionLoopBlockedStep": audit.getOrDefault("missionLoopBlockedStep", ""),
    "promotionAttempted": audit.getOrDefault("missionLoopPromotionAttempted", "false") == "true",
    "approvalCreated": daemon.pendingApprovals.len > 0
  }
  await respondJson(req, payload)

proc handleJobsCreate(sm: AssistantSessionManager, req: Request) {.async.}
proc handleJobsList(sm: AssistantSessionManager, req: Request) {.async.}
proc handleJobsGet(sm: AssistantSessionManager, req: Request, id: string) {.async.}
proc handleJobsCancel(sm: AssistantSessionManager, req: Request, id: string) {.async.}
proc handleJobsStart(sm: AssistantSessionManager, daemon: AssistantDaemon, req: Request, id: string) {.async.}
proc handleJobsRestart(sm: AssistantSessionManager, daemon: AssistantDaemon, req: Request, id: string) {.async.}

proc requestHandler*(srv: AssistantHttpServer, req: Request) {.async.} =
  let path = req.url.path
  
  if req.reqMethod == HttpGet and path in ["/", "/index.html", "/app.js", "/style.css"]:
    let filename = if path == "/": "index.html" else: path[1..^1]
    let filepath = "web" / filename
    if fileExists(filepath):
      let content = readFile(filepath)
      let contentType = if filename.endsWith(".html"): "text/html"
                        elif filename.endsWith(".js"): "application/javascript"
                        elif filename.endsWith(".css"): "text/css"
                        else: "text/plain"
      let headers = newHttpHeaders([("Content-Type", contentType)])
      await req.respond(Http200, content, headers)
      return
  
  if path == "/health" and req.reqMethod == HttpGet:
    await handleHealth(req)
  elif path == "/status" and req.reqMethod == HttpGet:
    await handleStatus(srv.sessionManager, req)
  elif path == "/chat" and req.reqMethod == HttpPost:
    await handleChat(srv.sessionManager, req)
  elif path == "/memory/search" and req.reqMethod == HttpGet:
    await handleMemorySearch(srv.sessionManager, req)
  elif path == "/jobs/create" and req.reqMethod == HttpPost:
    await handleJobsCreate(srv.sessionManager, req)
  elif path == "/jobs/list" and req.reqMethod == HttpGet:
    await handleJobsList(srv.sessionManager, req)
  elif path.startsWith("/jobs/") and path.endsWith("/cancel") and req.reqMethod == HttpPost:
    let id = path[6 .. ^8]
    await handleJobsCancel(srv.sessionManager, req, id)
  elif path.startsWith("/jobs/") and path.endsWith("/start") and req.reqMethod == HttpPost:
    let id = path[6 .. ^7]
    let daemon = srv.sessionManager.getActiveDaemon()
    if daemon == nil:
      await respondError(req, "No active daemon", Http400)
      return
    await handleJobsStart(srv.sessionManager, daemon, req, id)
  elif path.startsWith("/jobs/") and path.endsWith("/restart") and req.reqMethod == HttpPost:
    let id = path[6 .. ^9]
    let daemon = srv.sessionManager.getActiveDaemon()
    if daemon == nil:
      await respondError(req, "No active daemon", Http400)
      return
    await handleJobsRestart(srv.sessionManager, daemon, req, id)
  elif path.startsWith("/jobs/") and req.reqMethod == HttpGet:
    let id = path[6 .. ^1]
    await handleJobsGet(srv.sessionManager, req, id)
  elif path == "/history" and req.reqMethod == HttpGet:
    await handleHistory(srv.sessionManager, req)
  elif path == "/workspace/last" and req.reqMethod == HttpGet:
    await handleWorkspaceLast(srv.sessionManager, req)
  elif path == "/audit/last" and req.reqMethod == HttpGet:
    await handleAuditLast(srv.sessionManager, req)
  elif path == "/debug/last" and req.reqMethod == HttpGet:
    await handleDebugLast(srv.sessionManager, req)
  elif path == "/session/new" and req.reqMethod == HttpPost:
    await handleSessionNew(srv.sessionManager, req)
  elif path == "/session/list" and req.reqMethod == HttpGet:
    await handleSessionList(srv.sessionManager, req)
  elif path == "/session/select" and req.reqMethod == HttpPost:
    await handleSessionSelect(srv.sessionManager, req)
  elif path == "/plan/last" and req.reqMethod == HttpGet:
    await handlePlanLast(srv.sessionManager, req)
  elif path == "/mission/loop/run" and req.reqMethod == HttpPost:
    await handleMissionLoopRun(srv.sessionManager, req)
  elif path == "/mission/loop/last" and req.reqMethod == HttpGet:
    await handleMissionLoopLast(srv.sessionManager, req)
  elif path == "/approval/pending" and req.reqMethod == HttpGet:
    await handleApprovalPending(srv.sessionManager, req)
  elif path.startsWith("/approval/") and path.endsWith("/approve") and req.reqMethod == HttpPost:
    let id = path[10 .. ^9]
    await handleApprovalApprove(srv.sessionManager, req, id)
  elif path.startsWith("/approval/") and path.endsWith("/reject") and req.reqMethod == HttpPost:
    let id = path[10 .. ^8]
    await handleApprovalReject(srv.sessionManager, req, id)
  elif path == "/mission/current" and req.reqMethod == HttpGet:
    await handleMissionCurrent(srv.sessionManager, req)
  elif path == "/mission/resume" and req.reqMethod == HttpPost:
    await handleMissionResume(srv.sessionManager, req)
  elif path == "/mission/cancel" and req.reqMethod == HttpPost:
    await handleMissionCancel(srv.sessionManager, req)
  elif path == "/project/attach" and req.reqMethod == HttpPost:
    await handleProjectAttach(srv.sessionManager, req)
  elif path == "/project/current" and req.reqMethod == HttpGet:
    await handleProjectCurrent(srv.sessionManager, req)
  elif path == "/project/rescan" and req.reqMethod == HttpPost:
    await handleProjectRescan(srv.sessionManager, req)
  elif path == "/project/tree" and req.reqMethod == HttpGet:
    await handleProjectTree(srv.sessionManager, req)
  elif req.reqMethod == HttpGet and path == "/project/views/cache":
    await handleProjectViewsCache(srv.sessionManager, req)
  elif req.reqMethod == HttpPost and path == "/project/views/refresh":
    await handleProjectViewsRefresh(srv.sessionManager, req)
  elif req.reqMethod == HttpPost and path == "/project/views/invalidate-stale":
    await handleProjectViewsInvalidateStale(srv.sessionManager, req)
  elif req.reqMethod == HttpGet and path == "/project/views/stale":
    await handleProjectViewsStale(srv.sessionManager, req)

  elif req.reqMethod == HttpPost and path == "/project/view/skeleton":
    await handleProjectViewTool(srv.sessionManager, req, "read_skeleton")
  elif path == "/project/view/symbols" and req.reqMethod == HttpPost:
    await handleProjectViewTool(srv.sessionManager, req, "read_symbols")
  elif path == "/project/view/raw-range" and req.reqMethod == HttpPost:
    await handleProjectViewTool(srv.sessionManager, req, "read_raw_range")
  elif path == "/project/views/last" and req.reqMethod == HttpGet:
    await handleProjectViewsLast(srv.sessionManager, req)
  elif path == "/promotion/finalize" and req.reqMethod == HttpPost:
    await handlePromotionFinalize(srv.sessionManager, req)
  elif path == "/promotion/last" and req.reqMethod == HttpGet:
    await handlePromotionLast(srv.sessionManager, req)
  elif path == "/project/report/architecture" and req.reqMethod == HttpPost:
    await handleProjectReportArchitecture(srv.sessionManager, req)
  elif path == "/project/report/last" and req.reqMethod == HttpGet:
    await handleProjectReportLast(srv.sessionManager, req)
  elif path == "/project/rag/build" and req.reqMethod == HttpPost:
    await handleProjectRagBuild(srv.sessionManager, req)
  elif path == "/mission/trace/last" and req.reqMethod == HttpGet:
    # MVP
    let j = exportMissionTraceJson(srv.sessionManager, srv.sessionManager.activeSessionId)
    await respondJson(req, j)
  elif path == "/mission/trace/replay" and req.reqMethod == HttpPost:
    var payload: JsonNode
    try:
      payload = parseJson(req.body)
    except:
      await respondError(req, "Invalid JSON body")
      return
    
    if not payload.hasKey("trace"):
      await respondError(req, "Missing 'trace' key")
      return
      
    let report = replayMissionTraceJson(payload{"trace"})
    await respondJson(req, %*{
      "decision": $report.decision,
      "missionId": report.missionId,
      "findings": report.findings.len,
      "replayExecutedTools": report.replayExecutedTools,
      "replayAttemptedPromotion": report.replayAttemptedPromotion
    })
  elif path == "/mission/trace/compare" and req.reqMethod == HttpPost:
    var payload: JsonNode
    try:
      payload = parseJson(req.body)
    except:
      await respondError(req, "Invalid JSON body")
      return
      
    if not payload.hasKey("before") or not payload.hasKey("after"):
      await respondError(req, "Missing 'before' or 'after' key")
      return
      
    let report = compareMissionTracesJson(payload{"before"}, payload{"after"})
    await respondJson(req, %*{
      "decision": report.decision,
      "securityRegressionCount": report.securityRegressionCount,
      "regressionCount": report.regressionCount,
      "improvementCount": report.improvementCount,
      "findings": report.findings.len
    })
  elif path == "/mission/timeline/last" and req.reqMethod == HttpGet:
    let j = renderMissionTimelineJson(srv.sessionManager, srv.sessionManager.activeSessionId)
    await respondJson(req, j)
  elif path == "/mission/trace/matrix" and req.reqMethod == HttpPost:
    var payload: JsonNode
    try:
      payload = parseJson(req.body)
    except:
      await respondError(req, "Invalid JSON body")
      return
      
    if not payload.hasKey("traces") or payload{"traces"}.kind != JArray:
      await respondError(req, "Missing or invalid 'traces' array")
      return
      
    var inputs = newSeq[MatrixTraceInput]()
    for t in payload{"traces"}.elems:
      if t.hasKey("label") and t.hasKey("trace"):
        inputs.add(MatrixTraceInput(label: t{"label"}.getStr(), trace: t{"trace"}))
        
    let j = renderTraceMatrixJson(inputs)
    await respondJson(req, j)
  elif path == "/cockpit/status" and req.reqMethod == HttpGet:
    let j = renderCockpitStatusJson(srv.sessionManager, srv.sessionManager.activeSessionId)
    await respondJson(req, j)
  elif path == "/project/rag/status" and req.reqMethod == HttpGet:
    await handleProjectRagStatus(srv.sessionManager, req)
  else:
    await respondError(req, "Not found", Http404)

proc handleJobsCreate(sm: AssistantSessionManager, req: Request) {.async.} =
  if req.reqMethod != HttpPost:
    await respondError(req, "Method not allowed", Http405)
    return
    
  var payload: JsonNode
  try:
    payload = parseJson(req.body)
  except:
    await respondError(req, "Invalid JSON body")
    return
    
  let sId = if payload.hasKey("sessionId"): payload["sessionId"].getStr() else: sm.activeSessionId
  
  let validRes = validateBackgroundJobRequest(payload, sId)
  if not validRes.valid:
    await respondError(req, validRes.error, Http400)
    return
    
  try:
    let job = sm.jobStore.enqueueJob(validRes.kind, sId, 100, validRes.ignoredFields)
    await respondJson(req, %*{
      "ok": true,
      "jobId": job.id,
      "status": $job.status,
      "ignoredFields": validRes.ignoredFields
    })
  except ValueError as e:
    await respondError(req, e.msg, Http429)

proc handleJobsList(sm: AssistantSessionManager, req: Request) {.async.} =
  let qSplit = req.url.query.split("sessionId=")
  var sId = ""
  if qSplit.len == 2:
    sId = qSplit[1]
    
  let jobs = sm.jobStore.listJobs(sId)
  var arr = newJArray()
  for j in jobs:
    var perms = newJArray()
    for p in j.permissions: perms.add(%($p))
    arr.add(%*{
      "id": j.id,
      "kind": $j.kind,
      "status": $j.status,
      "createdAt": j.createdAt,
      "startedAt": j.startedAt,
      "finishedAt": j.finishedAt,
      "permissions": perms,
      "warnings": j.warnings,
      "resultSummary": j.resultSummary,
      "ignoredPayloadFields": j.ignoredPayloadFields,
      "modelSuitabilityChecked": j.modelSuitabilityChecked
    })
    
  await respondJson(req, %*{"jobs": arr})

proc handleJobsGet(sm: AssistantSessionManager, req: Request, id: string) {.async.} =
  let qSplit = req.url.query.split("sessionId=")
  var sId = if qSplit.len == 2: qSplit[1] else: sm.activeSessionId
  
  try:
    let j = sm.jobStore.getJob(id)
    if j.sessionId != sId:
      await respondError(req, "Forbidden", Http403)
      return
      
    var perms = newJArray()
    for p in j.permissions: perms.add(%($p))
    await respondJson(req, %*{
      "id": j.id,
      "kind": $j.kind,
      "status": $j.status,
      "createdAt": j.createdAt,
      "startedAt": j.startedAt,
      "finishedAt": j.finishedAt,
      "permissions": perms,
      "warnings": j.warnings,
      "resultSummary": j.resultSummary,
      "ignoredPayloadFields": j.ignoredPayloadFields
    })
  except ValueError:
    await respondError(req, "Job not found", Http404)

proc handleJobsCancel(sm: AssistantSessionManager, req: Request, id: string) {.async.} =
  if req.reqMethod != HttpPost:
    await respondError(req, "Method not allowed", Http405)
    return
    
  let qSplit = req.url.query.split("sessionId=")
  var sId = if qSplit.len == 2: qSplit[1] else: sm.activeSessionId
    
  try:
    let j = sm.jobStore.getJob(id)
    if j.sessionId != sId:
      await respondError(req, "Forbidden", Http403)
      return
      
    sm.jobStore.cancelJob(id)
    await respondJson(req, %*{"ok": true, "jobId": id, "status": "bjsCancelled"})
  except ValueError:
    await respondError(req, "Job not found or cannot be cancelled", Http404)

proc handleJobsStart(sm: AssistantSessionManager, daemon: AssistantDaemon, req: Request, id: string) {.async.} =
  if req.reqMethod != HttpPost:
    await respondError(req, "Method not allowed", Http405)
    return
    
  let qSplit = req.url.query.split("sessionId=")
  var sId = if qSplit.len == 2: qSplit[1] else: sm.activeSessionId
    
  try:
    let j = sm.jobStore.getJob(id)
    if j.sessionId != sId:
      await respondError(req, "Forbidden", Http403)
      return
      
    let res = await executeBackgroundJob(sm.jobStore, id, daemon)
    await respondJson(req, %*{
      "jobId": res.jobId,
      "status": $res.status,
      "resultSummary": res.resultSummary,
      "readOnly": res.readOnly,
      "promotionAttempted": res.promotionAttempted,
      "approvalCreated": res.approvalCreated,
      "runCommandAttempted": res.runCommandAttempted
    })
  except ValueError as e:
    await respondError(req, "Execution failed: " & e.msg, Http400)
  except Exception as e:
    await respondError(req, "Internal error: " & e.msg, Http500)

proc handleJobsRestart(sm: AssistantSessionManager, daemon: AssistantDaemon, req: Request, id: string) {.async.} =
  if req.reqMethod != HttpPost:
    await respondError(req, "Method not allowed", Http405)
    return
    
  let qSplit = req.url.query.split("sessionId=")
  var sId = if qSplit.len == 2: qSplit[1] else: sm.activeSessionId
    
  try:
    let j = sm.jobStore.getJob(id)
    if j.sessionId != sId:
      await respondError(req, "Forbidden", Http403)
      return
      
    let res = restartBackgroundJob(sm.jobStore, id, daemon)
    await respondJson(req, %*{
      "jobId": res.jobId,
      "previousStatus": res.previousStatus,
      "status": res.status,
      "restartAllowed": res.restartAllowed,
      "warnings": res.warnings
    })
  except ValueError as e:
    await respondError(req, "Execution failed: " & e.msg, Http400)
  except Exception as e:
    await respondError(req, "Internal error: " & e.msg, Http500)



proc serve*(srv: AssistantHttpServer) {.async.} =
  echo "Assistant HTTP API listening on http://", srv.address, ":", srv.port
  let cb = proc(req: Request): Future[void] {.gcsafe.} =
    {.cast(gcsafe).}:
      return srv.requestHandler(req)
  try:
    await srv.server.serve(Port(srv.port), cb, srv.address)
  except OSError:
    discard # Server closed
      
proc close*(srv: AssistantHttpServer) =
  srv.server.close()
