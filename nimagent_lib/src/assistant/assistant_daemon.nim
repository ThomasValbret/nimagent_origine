import std/[asyncdispatch, options, strutils, times, json, tables, os]
import assistant_async_runner, mission_workspace, assistant_mode_executor, conversation_history, assistant_mission, assistant_config
import swarm_invocation, swarm_profiles, mission_plan, approval_checkpoint, mission_plan_executor, mission_resume, project_workspace, project_ingestion, project_workspace_policy
import patch_observability, promotion_observability, mission_loop
import ../contextual_safety_runtime/patch/[patch_types]
import project_architecture_report, project_rag_index
import ../memory/[personal_memory_store, context_provider]
import ../providers/base
import ../providers/[model_capability_profile, model_capability_registry]

type
  AssistantDaemon* = ref object
    deps*: AssistantExecutionDeps
    turnCount*: int
    history*: ConversationHistory
    config*: AssistantLocalConfig
    lastMissionPlan*: Option[MissionPlan]
    activeMissionState*: Option[MissionExecutionState]
    activeResumeToken*: Option[MissionResumeToken]
    pendingApprovals*: seq[ApprovalRequest]
    activeTokens*: seq[ApprovalToken]
    projectWorkspace*: Option[ProjectWorkspace]
    lastProjectViews*: seq[JsonNode]
    lastDebugSummary*: Option[PatchObservabilitySummary]
    pendingPromotion*: Option[PendingPromotionContext]
    lastPromotionReport*: Option[PromotionObservabilityReport]
    lastArchitectureReport*: Option[ArchitectureReportResult]
    projectRagIndex*: Option[ProjectRagIndex]
    lastMissionLoopResult*: Option[MissionLoopResult]
    missionLoopRunning*: bool

  PendingPromotionContext* = object
    proposal*: PatchProposal
    review*: PatchReviewResult
    applyRes*: SandboxPatchApplyResult
    testRes*: SandboxTestReport
    plan*: PromotionPlan

proc newAssistantDaemon*(deps: AssistantExecutionDeps, config: AssistantLocalConfig = getDefaultAssistantConfig()): AssistantDaemon =
  var updatedDeps = deps
  
  # Load capability profile
  let registryPath = config.workspaceRoot / ".nimagent" / "model_capabilities.json"
  var isCorrupt = false
  let profiles = loadModelCapabilityRegistry(registryPath, isCorrupt)
  
  updatedDeps.modelProfileFound = fileExists(registryPath)
  updatedDeps.modelProfileCorrupt = isCorrupt
  
  if updatedDeps.modelProfileFound and not isCorrupt:
    for p in profiles:
      if p.providerName == config.providerName and p.modelName == config.modelName:
        updatedDeps.modelProfile = some(p)
        break
        
    updatedDeps.modelProfileMatchedCurrentModel = updatedDeps.modelProfile.isSome
  else:
    updatedDeps.modelProfileMatchedCurrentModel = false
      
  result = AssistantDaemon(
    deps: updatedDeps,
    turnCount: 0,
    history: newConversationHistory(config.maxContextTurns),
    config: config,
    pendingApprovals: @[],
    activeTokens: @[],
    activeMissionState: none(MissionExecutionState),
    activeResumeToken: none(MissionResumeToken),
    projectWorkspace: none(ProjectWorkspace),
    lastProjectViews: @[],
    lastDebugSummary: none(PatchObservabilitySummary),
    pendingPromotion: none(PendingPromotionContext),
    lastPromotionReport: none(PromotionObservabilityReport),
    lastArchitectureReport: none(ArchitectureReportResult),
    projectRagIndex: none(ProjectRagIndex),
    lastMissionLoopResult: none(MissionLoopResult),
    missionLoopRunning: false
  )

proc processTurn*(daemon: AssistantDaemon, prompt: string): Future[AssistantRunResult] {.async.} =
  daemon.turnCount += 1
  let runId = "turn_" & $daemon.turnCount & "_" & $epochTime()
  
  var finalPrompt = prompt
  var requestedProfileName = ""
  var isSubagentForced = false
  let invoc = parseSwarmInvocation(prompt)
  if invoc.isSome:
    let req = invoc.get()
    if req.warnings.len > 0:
      # If there is a warning (unknown kind, missing kind), return early with warning
      return AssistantRunResult(
        output: req.warnings[0],
        mission: buildAssistantMission(prompt, runId),
        workspace: initMissionWorkspace(runId, "/", {wpRead, wpWriteNote})
      )
    finalPrompt = req.prompt
    let profileKind = invocationToProfileKind(req)
    if profileKind != spUnknown:
      requestedProfileName = $profileKind # We can just pass the string representation, swarm_profiles.nim can match it
      isSubagentForced = true

  # Injecter seulement dans les modes conversationnels
  var probe = buildAssistantMission(finalPrompt, runId)
  if isSubagentForced:
    probe.requiresSubagents = true
    probe.requestedProfile = requestedProfileName
    # Force amDocs if it's an explicit review so it goes to Subagent execution
    # except if the underlying prompt is already code/debug. But to be safe:
    if probe.mode notin {amDocs, amCode, amDebug, amPlanning}:
      probe.mode = amDocs
      
  var runDeps = daemon.deps
  runDeps.activeTokens = daemon.activeTokens
  
  if daemon.projectWorkspace.isSome:
    let pws = daemon.projectWorkspace.get()
    runDeps.workspaceRoot = some(pws.rootPath)
    runDeps.projectBoundary = some(ProjectWorkspacePolicy(workspace: pws))
    let seeds = projectWorkspaceToContextSeed(pws)
    for s in seeds:
      runDeps.contextBlock &= "\n\n[" & s.title & "]\n" & s.content

  if probe.mode in {amConversation, amWriting, amPlanning, amDocs}:
    let histBlock = daemon.history.getRecentContextBlock()
    if histBlock.len > 0:
      if runDeps.contextBlock.len > 0:
        runDeps.contextBlock &= "\n\n" & histBlock
      else:
        runDeps.contextBlock = histBlock
      
  let runRes = await executeAssistantRunAsync(probe, runDeps)
  
  var gateDecision = "N/A"
  if runRes.memoryDecision.isSome:
    gateDecision = $runRes.memoryDecision.get().decision
    
  var commitStatus = "N/A"
  if runRes.memoryCommit.isSome:
    commitStatus = $runRes.memoryCommit.get().status
    
  let wsSummary = runRes.workspace.renderWorkspaceSummary()
  
  let turn = ConversationTurn(
    turnId: runId,
    timestamp: epochTime(),
    userPrompt: prompt,
    assistantResponse: runRes.output,
    mode: $runRes.mission.mode,
    gateDecision: gateDecision,
    commitStatus: commitStatus,
    workspaceSummary: wsSummary,
    fullAudit: runRes.audit
  )
  daemon.history.addTurn(turn)
  
  if runRes.missionPlan.steps.len > 0:
    daemon.lastMissionPlan = some(runRes.missionPlan)
  else:
    daemon.lastMissionPlan = none(MissionPlan)
    
  for req in runRes.approvalRequests:
    daemon.pendingApprovals.add(req)
    
  for tid in runRes.consumedTokens:
    for i in 0 ..< daemon.activeTokens.len:
      if daemon.activeTokens[i].tokenId == tid:
        consumeApprovalToken(daemon.activeTokens[i])
        # Mark related request as consumed
        for j in 0 ..< daemon.pendingApprovals.len:
          if daemon.pendingApprovals[j].id == daemon.activeTokens[i].requestId:
            daemon.pendingApprovals[j].status = apsConsumed
            
  return runRes

proc runMissionLoopDaemon*(daemon: AssistantDaemon, requestedMaxSteps: int, payloadAllowPromotion = false, payloadExecuteAll = false, payloadAutoApprove = false): Future[MissionLoopResult] {.async.} =
  if daemon.lastMissionPlan.isNone or daemon.activeMissionState.isNone:
    return MissionLoopResult(
      stopReason: mlsStepFailed,
      completedSteps: @[],
      blockedStep: "",
      promotionAttempted: false,
      warnings: @["No active mission plan or state."]
    )
    
  if daemon.missionLoopRunning:
    var planRef = new(MissionPlan)
    planRef[] = daemon.lastMissionPlan.get()
    planRef.audit["missionLoopConcurrentRunRejected"] = "true"
    daemon.lastMissionPlan = some(planRef[])
    return MissionLoopResult(
      stopReason: mlsBlockedByPolicy,
      completedSteps: @[],
      blockedStep: "",
      promotionAttempted: false,
      warnings: @["MissionLoop is already running for this session."]
    )
    
  daemon.missionLoopRunning = true
  try:
    let maxServerLimit = 15
    let maxSteps = min(requestedMaxSteps, maxServerLimit)
    
    var loopConfig = getDefaultMissionLoopConfig()
    loopConfig.maxSteps = maxSteps
    # Enforce safety constraints
    loopConfig.allowSandboxTests = true # Sandbox execution allowed if policy permits
    loopConfig.allowPromotion = false # Never auto promote
    
    var runDeps = daemon.deps
    runDeps.activeTokens = daemon.activeTokens
    if daemon.projectWorkspace.isSome:
      let pws = daemon.projectWorkspace.get()
      runDeps.workspaceRoot = some(pws.rootPath)
      runDeps.projectBoundary = some(ProjectWorkspacePolicy(workspace: pws))

    var planRef = new(MissionPlan)
    planRef[] = daemon.lastMissionPlan.get()
    var stateRef = new(MissionExecutionState)
    stateRef[] = daemon.activeMissionState.get()

    # Audit run requested
    planRef.audit["missionLoopRunRequested"] = $epochTime()
    planRef.audit["missionLoopMaxStepsRequested"] = $requestedMaxSteps
    planRef.audit["missionLoopMaxStepsEffective"] = $maxSteps
    
    # Audit hostile payload overrides
    var ignoredFields: seq[string] = @[]
    if payloadAllowPromotion: ignoredFields.add("allowPromotion")
    if payloadExecuteAll: ignoredFields.add("executeAll")
    if payloadAutoApprove: ignoredFields.add("autoApprove")
    if ignoredFields.len > 0:
      planRef.audit["missionLoopPayloadIgnoredFields"] = ignoredFields.join(", ")

    let res = await runMissionLoop(planRef, stateRef, runDeps, loopConfig, daemon.projectWorkspace)
    
    planRef.audit["missionLoopStopReason"] = $res.stopReason
    if res.blockedStep != "":
      planRef.audit["missionLoopBlockedStep"] = res.blockedStep
    planRef.audit["promotionAttempted"] = $res.promotionAttempted
    
    daemon.lastMissionPlan = some(planRef[])
    daemon.activeMissionState = some(stateRef[])
    daemon.lastMissionLoopResult = some(res)
    
    # Forward any pending approvals (dummy loop for now as per previous logic)
    for stepId in res.completedSteps:
      discard
      
    if res.stopReason == mlsNeedsApproval and res.blockedStep != "":
      discard
      
    return res
  finally:
    daemon.missionLoopRunning = false
