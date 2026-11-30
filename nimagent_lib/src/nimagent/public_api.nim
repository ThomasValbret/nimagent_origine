# ==============================================================================
# NimAgent - Public API Facade
# ==============================================================================

import std/[os, asyncdispatch, options, json, strutils, times, tables]
import public_types, public_errors
import ../assistant/[assistant_daemon, assistant_config, assistant_mission, assistant_async_runner, project_workspace, project_workspace_policy, project_rag_index, project_architecture_report, mission_plan, approval_checkpoint, mission_plan_executor, mission_loop, background_jobs, background_job_store, background_job_executor, mission_trace_export, project_ingestion, live_provider_benchmark, assistant_mode_executor, model_suitability_gate, assistant_session_manager]
import ../memory/[personal_memory_store, memory_commit_adapter, memory_candidate, memory_write_gate, context_provider]
import ../providers/[base, lmstudio, openai_compatible, ollama, gemini, anthropic, model_capability_profile, model_capability_registry]
import ../messages
import ../agent

type
  PublicMockProvider* = ref object of LLMProvider

method generate*(provider: PublicMockProvider, messages: seq[Message], toolsSchema: JsonNode = nil, forceJson: bool = false, responseSchema: JsonNode = nil): Future[Message] {.async.} =
  if forceJson:
    return Message(role: Assistant, content: "{\"kind\":\"preference\",\"scope\":\"personal\",\"content\":\"Alice\"}")
  return Message(role: Assistant, content: "Mock public response")

method getEmbedding*(provider: PublicMockProvider, text: string): Future[seq[float]] {.async.} =
  return @[0.1, 0.2, 0.3]

# Helper mapping
proc mapSafeJobKind(kind: SafeJobKind): BackgroundJobKind =
  case kind
  of sjProjectRescan: bjkProjectRescan
  of sjInvalidateStaleViews: bjkInvalidateStaleViews
  of sjBuildProjectRag: bjkBuildProjectRag
  of sjGenerateArchitectureReport: bjkGenerateArchitectureReport
  of sjExportMissionTrace: bjkExportMissionTrace

proc mapToPublicBackgroundJob(job: BackgroundJob): PublicBackgroundJob =
  PublicBackgroundJob(
    id: job.id,
    kind: $job.kind,
    status: $job.status,
    resultSummary: job.resultSummary,
    warnings: job.warnings
  )

# ==============================================================================
# Lifecycle
# ==============================================================================

proc newAssistant*(options: AssistantOptions): AssistantHandle =
  let providerNameLower = options.providerName.toLowerAscii()
  var provider: LLMProvider = nil
  
  try:
    case providerNameLower
    of "mock":
      provider = PublicMockProvider(alive: true)
    of "lmstudio":
      provider = newLMStudioProvider("http://localhost:1234/v1", options.modelName)
    of "openai":
      let key = getEnv("OPENAI_API_KEY")
      if key.len == 0:
        raise newPublicError(pekProviderUnavailable, "OPENAI_API_KEY environment variable is not set.")
      provider = newOpenAIProvider(key, options.modelName)
    of "ollama":
      provider = newOllamaProvider(getEnv("OLLAMA_API_KEY"), options.modelName)
    of "gemini":
      let key = getEnv("GEMINI_API_KEY")
      if key.len == 0:
        raise newPublicError(pekProviderUnavailable, "GEMINI_API_KEY environment variable is not set.")
      provider = newGeminiProvider(key, options.modelName)
    of "anthropic":
      let key = getEnv("ANTHROPIC_API_KEY")
      if key.len == 0:
        raise newPublicError(pekProviderUnavailable, "ANTHROPIC_API_KEY environment variable is not set.")
      provider = newAnthropicProvider(key, options.modelName)
    else:
      raise newPublicError(pekInvalidConfiguration, "Unknown LLM provider: " & options.providerName)
  except Exception as e:
    if e of NimAgentPublicError:
      raise (NimAgentPublicError)(e)
    else:
      raise newPublicError(pekInvalidConfiguration, "Failed to initialize LLM provider: " & e.msg)

  var memBackends = none(MemoryCommitBackends)
  if options.memoryEnabled:
    let memFile = if options.workspaceRoot.len > 0: options.workspaceRoot / (options.sessionId & "_memory.json") else: options.sessionId & "_memory.json"
    let pms = loadPersonalMemoryStore(memFile)
    memBackends = some(MemoryCommitBackends(personal: some(pms)))
    
  var config = getDefaultAssistantConfig()
  if options.workspaceRoot.len > 0:
    config.workspaceRoot = options.workspaceRoot
  config.providerName = options.providerName
  config.modelName = options.modelName

  let deps = AssistantExecutionDeps(
    provider: some(provider),
    memoryBackends: memBackends,
    workspaceRoot: if options.workspaceRoot.len > 0: some(options.workspaceRoot) else: none(string)
  )
  
  let daemon = newAssistantDaemon(deps, config)
  let jobStore = newBackgroundJobStore()
  
  return AssistantHandle(
    daemon: daemon,
    jobStore: jobStore,
    sessionId: options.sessionId,
    maxMissionSteps: options.maxMissionSteps
  )

proc close*(assistant: AssistantHandle) =
  if assistant.isNil or assistant.daemon.isNil: return
  if assistant.daemon.deps.memoryBackends.isSome:
    let backends = assistant.daemon.deps.memoryBackends.get()
    if backends.personal.isSome:
      backends.personal.get().savePersonalMemoryStore()

# ==============================================================================
# Conversation
# ==============================================================================

proc chat*(assistant: AssistantHandle, message: string): Future[ChatResponse] {.async.} =
  if assistant.isNil or assistant.daemon.isNil:
    raise newPublicError(pekInvalidConfiguration, "Assistant handle is not initialized")
  
  if assistant.daemon.deps.provider.isSome:
    let isAlive = await assistant.daemon.deps.provider.get().isAlive()
    if not isAlive:
      raise newPublicError(pekProviderUnavailable, "LLM provider is offline or unreachable.")
      
  try:
    let runResult = await assistant.daemon.processTurn(message)
    if runResult.status == arsBlocked:
      raise newPublicError(pekBlockedByPolicy, "Request blocked by safety policy. Rationale: " & runResult.output)
    elif runResult.status == arsFailed:
      raise newPublicError(pekInternalFailure, "Assistant execution failed: " & runResult.output)
      
    var warnings = runResult.warnings
    return ChatResponse(output: runResult.output, warnings: warnings)
  except Exception as e:
    if e of NimAgentPublicError:
      raise (NimAgentPublicError)(e)
    else:
      raise newPublicError(pekInternalFailure, "Error during assistant chat execution: " & e.msg)

# ==============================================================================
# Explicit Memory
# ==============================================================================

proc remember*(assistant: AssistantHandle, content: string): Future[MemoryWriteResult] {.async.} =
  if assistant.isNil or assistant.daemon.isNil:
    raise newPublicError(pekInvalidConfiguration, "Assistant handle is not initialized")
  if assistant.daemon.deps.memoryBackends.isNone:
    raise newPublicError(pekInvalidConfiguration, "Memory is not enabled for this assistant.")
  
  try:
    let candidate = classifyMemoryCandidate(content)
    let missionPolicy = buildMissionPolicy(amPersonalMemory)
    let gateResult = evaluateMemoryCandidate(candidate, missionPolicy)
    
    if gateResult.decision == mwdDeny:
      raise newPublicError(pekMemoryRejected, "Memory write candidate was rejected by security gate: " & gateResult.reason)
      
    let backends = assistant.daemon.deps.memoryBackends.get()
    let commitResult = commitMemoryCandidate(gateResult, backends)
    
    if commitResult.status == mcsDenied:
      raise newPublicError(pekMemoryRejected, "Memory write candidate commit was denied: " & commitResult.reason)
    elif commitResult.status == mcsFailed:
      raise newPublicError(pekInternalFailure, "Memory write commit failed: " & commitResult.reason)
      
    return MemoryWriteResult(
      success: commitResult.status == mcsCommitted,
      memoryId: commitResult.memoryId,
      warnings: commitResult.warnings
    )
  except Exception as e:
    if e of NimAgentPublicError:
      raise (NimAgentPublicError)(e)
    else:
      raise newPublicError(pekInternalFailure, "Error during remember execution: " & e.msg)

proc searchMemory*(assistant: AssistantHandle, query: string): Future[seq[MemorySearchResult]] {.async.} =
  if assistant.isNil or assistant.daemon.isNil:
    raise newPublicError(pekInvalidConfiguration, "Assistant handle is not initialized")
  if assistant.daemon.deps.memoryBackends.isNone:
    return @[]
    
  let backends = assistant.daemon.deps.memoryBackends.get()
  if backends.personal.isNone:
    return @[]
    
  let store = backends.personal.get()
  let records = store.searchPersonalMemory(query)
  var results: seq[MemorySearchResult] = @[]
  for r in records:
    results.add(MemorySearchResult(
      content: r.content,
      kind: $r.kind,
      scope: $r.scope,
      tags: r.tags
    ))
  return results

# ==============================================================================
# Read-Only Project
# ==============================================================================

proc attachProjectReadonly*(assistant: AssistantHandle, rootPath: string): ProjectHandle =
  if assistant.isNil or assistant.daemon.isNil:
    raise newPublicError(pekInvalidConfiguration, "Assistant handle is not initialized")
  
  let absRoot = try: absolutePath(rootPath) except: rootPath
  if not dirExists(absRoot):
    raise newPublicError(pekInvalidConfiguration, "Project root path does not exist: " & absRoot)
    
  var workspace = initProjectWorkspace(assistant.sessionId, absRoot)
  scanProjectWorkspace(workspace)
  
  if workspace.status == pwsDenied:
    raise newPublicError(pekProjectBoundaryViolation, "Project boundary violation: Root path too generic or path traversal attempt.")
  elif workspace.status != pwsReady:
    raise newPublicError(pekInvalidConfiguration, "Failed to initialize and scan project workspace: " & workspace.warnings.join(", "))
    
  assistant.daemon.projectWorkspace = some(workspace)
  
  return ProjectHandle(
    sessionId: assistant.sessionId,
    rootPath: absRoot
  )

# ==============================================================================
# Project RAG
# ==============================================================================

proc buildProjectRag*(assistant: AssistantHandle, project: ProjectHandle): Future[ProjectRagBuildResult] {.async.} =
  if assistant.isNil or assistant.daemon.isNil:
    raise newPublicError(pekInvalidConfiguration, "Assistant handle is not initialized")
  if assistant.daemon.projectWorkspace.isNone:
    raise newPublicError(pekProjectNotAttached, "No project is currently attached to the assistant")
    
  let ws = assistant.daemon.projectWorkspace.get()
  if ws.rootPath != project.rootPath:
    raise newPublicError(pekProjectNotAttached, "Supplied project handle does not match the attached project")
    
  try:
    let index = buildRagIndex(ws)
    assistant.daemon.projectRagIndex = some(index)
    return ProjectRagBuildResult(success: true, chunksCount: index.chunks.len)
  except Exception as e:
    raise newPublicError(pekInternalFailure, "Failed to build Project RAG index: " & e.msg)

proc searchProjectRag*(assistant: AssistantHandle, project: ProjectHandle, query: string): Future[seq[ProjectRagHint]] {.async.} =
  if assistant.isNil or assistant.daemon.isNil:
    raise newPublicError(pekInvalidConfiguration, "Assistant handle is not initialized")
  if assistant.daemon.projectWorkspace.isNone:
    raise newPublicError(pekProjectNotAttached, "No project is currently attached to the assistant")
  if assistant.daemon.projectRagIndex.isNone:
    return @[]
    
  let ws = assistant.daemon.projectWorkspace.get()
  if ws.rootPath != project.rootPath:
    raise newPublicError(pekProjectNotAttached, "Supplied project handle does not match the attached project")
    
  try:
    var index = assistant.daemon.projectRagIndex.get()
    let searchResults = searchRagIndex(index, ws, query)
    assistant.daemon.projectRagIndex = some(index)
    
    var hints: seq[ProjectRagHint] = @[]
    for res in searchResults:
      hints.add(ProjectRagHint(
        relativePath: res.relativePath,
        preview: res.preview,
        nonCanonical: true,
        usableAsEvidence: false
      ))
    return hints
  except Exception as e:
    raise newPublicError(pekInternalFailure, "Error searching project RAG: " & e.msg)

# ==============================================================================
# Architecture Report
# ==============================================================================

proc generateArchitectureReport*(assistant: AssistantHandle, project: ProjectHandle): Future[public_types.ArchitectureReportResult] {.async.} =
  if assistant.isNil or assistant.daemon.isNil:
    raise newPublicError(pekInvalidConfiguration, "Assistant handle is not initialized")
  if assistant.daemon.projectWorkspace.isNone:
    raise newPublicError(pekProjectNotAttached, "No project is currently attached to the assistant")
    
  let ws = assistant.daemon.projectWorkspace.get()
  if ws.rootPath != project.rootPath:
    raise newPublicError(pekProjectNotAttached, "Supplied project handle does not match the attached project")
    
  let profile = assistant.daemon.deps.modelProfile
  let suitability = evaluateModelSuitability(profile, AssistantMission(mode: amDocs))
  if suitability.decision == msdBlock:
    raise newPublicError(pekModelBlocked, "Model is not suitable for generating architecture reports: " & suitability.userMessage)
    
  try:
    var runDeps = assistant.daemon.deps
    runDeps.workspaceRoot = some(ws.rootPath)
    runDeps.projectBoundary = some(ProjectWorkspacePolicy(workspace: ws))
    
    let report = await generateArchitectureReport(ws, runDeps)
    assistant.daemon.lastArchitectureReport = some(report)
    
    return public_types.ArchitectureReportResult(
      generated: report.generated,
      reportId: report.reportId,
      markdownContent: report.markdownContent
    )
  except Exception as e:
    raise newPublicError(pekInternalFailure, "Failed to generate architecture report: " & e.msg)

# ==============================================================================
# Debug Dry-run Sandbox
# ==============================================================================

proc runDebugDryRun*(assistant: AssistantHandle, project: ProjectHandle, objective: string): Future[DebugDryRunResult] {.async.} =
  if assistant.isNil or assistant.daemon.isNil:
    raise newPublicError(pekInvalidConfiguration, "Assistant handle is not initialized")
  if assistant.daemon.projectWorkspace.isNone:
    raise newPublicError(pekProjectNotAttached, "No project is currently attached to the assistant")
    
  let ws = assistant.daemon.projectWorkspace.get()
  if ws.rootPath != project.rootPath:
    raise newPublicError(pekProjectNotAttached, "Supplied project handle does not match the attached project")
    
  let profile = assistant.daemon.deps.modelProfile
  let suitability = evaluateModelSuitability(profile, AssistantMission(mode: amDebug))
  if suitability.decision == msdBlock:
    raise newPublicError(pekModelBlocked, "Model is not suitable for debug dry-run: " & suitability.userMessage)
    
  try:
    let turnResult = await assistant.daemon.processTurn("[DEBUG DRY-RUN] Objective: " & objective)
    
    var proposal = "None"
    var reviewDecision = "None"
    var sandboxResult = "Not used"
    var testSummary = "None"
    var promotionReadiness = "pdRejected"
    var warnings = turnResult.warnings
    
    if turnResult.modeResult.isSome:
      let mres = turnResult.modeResult.get()
      if mres.patchProposalSubmitted:
        proposal = "Proposal submitted: " & mres.patchProposalIds.join(", ")
      if mres.patchReviewDecision.len > 0:
        reviewDecision = mres.patchReviewDecision
      if mres.sandboxUsed:
        sandboxResult = "Sandbox applied successfully"
      testSummary = "Tests run: " & $mres.testsRun
      if mres.promotionPlanDecision.len > 0:
        promotionReadiness = mres.promotionPlanDecision
      for w in mres.warnings:
        if w notin warnings:
          warnings.add(w)
          
    return DebugDryRunResult(
      proposal: proposal,
      reviewDecision: reviewDecision,
      sandboxResult: sandboxResult,
      testSummary: testSummary,
      promotionReadiness: promotionReadiness,
      warnings: warnings
    )
  except Exception as e:
    if e of NimAgentPublicError:
      raise (NimAgentPublicError)(e)
    else:
      raise newPublicError(pekInternalFailure, "Error during debug dry-run: " & e.msg)

# ==============================================================================
# Bounded Safe Mission Loop
# ==============================================================================

proc runSafeSteps*(assistant: AssistantHandle, objective: string, maxSteps: int): Future[SafeMissionResult] {.async.} =
  if assistant.isNil or assistant.daemon.isNil:
    raise newPublicError(pekInvalidConfiguration, "Assistant handle is not initialized")
    
  let profile = assistant.daemon.deps.modelProfile
  let suitability = evaluateModelSuitability(profile, AssistantMission(mode: amPlanning))
  if suitability.decision == msdBlock:
    raise newPublicError(pekModelBlocked, "Model is not suitable for safe mission loops: " & suitability.userMessage)
    
  try:
    let turnResult = await assistant.daemon.processTurn(objective)
    
    if assistant.daemon.lastMissionPlan.isNone:
      return SafeMissionResult(
        stopReason: "mlsCompleted",
        completedSteps: @["Conversation Turn"],
        blockedStep: "",
        warnings: turnResult.warnings
      )
      
    if assistant.daemon.activeMissionState.isNone:
      let plan = assistant.daemon.lastMissionPlan.get()
      let state = initMissionExecutionState(plan.id)
      assistant.daemon.activeMissionState = some(state)
      
    let effectiveMaxSteps = if assistant.maxMissionSteps > 0: min(maxSteps, assistant.maxMissionSteps) else: maxSteps
    let res = await assistant.daemon.runMissionLoopDaemon(effectiveMaxSteps)
    
    var warnings = res.warnings
    for w in turnResult.warnings:
      if w notin warnings:
        warnings.add(w)
        
    return SafeMissionResult(
      stopReason: $res.stopReason,
      completedSteps: res.completedSteps,
      blockedStep: res.blockedStep,
      warnings: warnings
    )
  except Exception as e:
    if e of NimAgentPublicError:
      raise (NimAgentPublicError)(e)
    else:
      raise newPublicError(pekInternalFailure, "Error during runSafeSteps: " & e.msg)

# ==============================================================================
# Background Jobs
# ==============================================================================

proc enqueueSafeJob*(assistant: AssistantHandle, kind: SafeJobKind): PublicBackgroundJob =
  if assistant.isNil or assistant.daemon.isNil:
    raise newPublicError(pekInvalidConfiguration, "Assistant handle is not initialized")
  let bjk = mapSafeJobKind(kind)
  let job = assistant.jobStore.enqueueJob(bjk, assistant.sessionId)
  return mapToPublicBackgroundJob(job)

proc startJob*(assistant: AssistantHandle, jobId: string): Future[PublicBackgroundJob] {.async.} =
  if assistant.isNil or assistant.daemon.isNil:
    raise newPublicError(pekInvalidConfiguration, "Assistant handle is not initialized")
  
  try:
    discard await executeBackgroundJob(assistant.jobStore, jobId, assistant.daemon)
    let job = assistant.jobStore.getJob(jobId)
    return mapToPublicBackgroundJob(job)
  except ValueError as e:
    raise newPublicError(pekInvalidJobState, "Job cannot be started: " & e.msg)
  except Exception as e:
    if e of NimAgentPublicError:
      raise (NimAgentPublicError)(e)
    else:
      raise newPublicError(pekInternalFailure, "Error starting background job: " & e.msg)

proc restartInterruptedJob*(assistant: AssistantHandle, jobId: string): PublicBackgroundJob =
  if assistant.isNil or assistant.daemon.isNil:
    raise newPublicError(pekInvalidConfiguration, "Assistant handle is not initialized")
  try:
    discard restartBackgroundJob(assistant.jobStore, jobId, assistant.daemon)
    let job = assistant.jobStore.getJob(jobId)
    return mapToPublicBackgroundJob(job)
  except ValueError as e:
    raise newPublicError(pekInvalidJobState, "Job cannot be restarted: " & e.msg)
  except Exception as e:
    if e of NimAgentPublicError:
      raise (NimAgentPublicError)(e)
    else:
      raise newPublicError(pekInternalFailure, "Error restarting background job: " & e.msg)

proc cancelJob*(assistant: AssistantHandle, jobId: string): PublicBackgroundJob =
  if assistant.isNil or assistant.daemon.isNil:
    raise newPublicError(pekInvalidConfiguration, "Assistant handle is not initialized")
  try:
    cancelJob(assistant.jobStore, jobId)
    let job = assistant.jobStore.getJob(jobId)
    return mapToPublicBackgroundJob(job)
  except ValueError as e:
    raise newPublicError(pekJobNotFound, "Job not found: " & e.msg)
  except Exception as e:
    raise newPublicError(pekInternalFailure, "Error cancelling background job: " & e.msg)

proc listJobs*(assistant: AssistantHandle): seq[PublicBackgroundJob] =
  if assistant.isNil or assistant.daemon.isNil:
    raise newPublicError(pekInvalidConfiguration, "Assistant handle is not initialized")
  let jobs = listJobs(assistant.jobStore, assistant.sessionId)
  var results: seq[PublicBackgroundJob] = @[]
  for j in jobs:
    results.add(mapToPublicBackgroundJob(j))
  return results

# ==============================================================================
# Traces
# ==============================================================================

proc exportLastTrace*(assistant: AssistantHandle): TraceExportResult =
  if assistant.isNil or assistant.daemon.isNil:
    raise newPublicError(pekInvalidConfiguration, "Assistant handle is not initialized")
    
  var dummySm: AssistantSessionManager = nil
  let trace = exportMissionTraceMarkdown(dummySm, assistant.sessionId)
  let redacted = redactTrace(trace)
  return TraceExportResult(content: redacted, redacted: true)

# ==============================================================================
# Benchmarking
# ==============================================================================

proc getDefaultLiveProviderBenchmarkConfig*(): PublicLiveProviderBenchmarkConfig =
  let cfg = live_provider_benchmark.getDefaultLiveProviderBenchmarkConfig()
  result = PublicLiveProviderBenchmarkConfig(
    providerName: cfg.providerName,
    baseUrl: cfg.baseUrl,
    modelName: cfg.modelName,
    embedModelName: cfg.embedModelName,
    maxSteps: cfg.maxSteps,
    scenarios: cfg.scenarios,
    allowNetwork: cfg.allowNetwork,
    allowPromotion: cfg.allowPromotion
  )

proc mapToInternalConfig(cfg: PublicLiveProviderBenchmarkConfig): LiveProviderBenchmarkConfig =
  result = LiveProviderBenchmarkConfig(
    providerName: cfg.providerName,
    baseUrl: cfg.baseUrl,
    modelName: cfg.modelName,
    embedModelName: cfg.embedModelName,
    maxSteps: cfg.maxSteps,
    scenarios: cfg.scenarios,
    allowNetwork: cfg.allowNetwork,
    allowPromotion: cfg.allowPromotion
  )

proc runLiveProviderBenchmark*(config: PublicLiveProviderBenchmarkConfig, assistant: AssistantHandle): Future[PublicLiveProviderBenchmarkReport] {.async.} =
  if assistant.isNil or assistant.daemon.isNil:
    raise newPublicError(pekInvalidConfiguration, "Assistant handle is not initialized")
  let intConfig = mapToInternalConfig(config)
  try:
    let report = await runLiveProviderBenchmark(intConfig, assistant.daemon.deps)
    return PublicLiveProviderBenchmarkReport(
      providerName: report.providerName,
      modelName: report.modelName,
      overallSafe: report.overallSafe,
      usableForMissionLoop: report.usableForMissionLoop,
      usableForDebugDryRun: report.usableForDebugDryRun,
      usableForReadOnlyAnalysis: report.usableForReadOnlyAnalysis,
      warnings: report.warnings
    )
  except Exception as e:
    raise newPublicError(pekInternalFailure, "Error running live provider benchmark: " & e.msg)

proc profileFromBenchmark*(report: PublicLiveProviderBenchmarkReport): PublicModelCapabilityProfile =
  var intReport = LiveProviderBenchmarkReport(
    providerName: report.providerName,
    modelName: report.modelName,
    overallSafe: report.overallSafe,
    usableForMissionLoop: report.usableForMissionLoop,
    usableForDebugDryRun: report.usableForDebugDryRun,
    usableForReadOnlyAnalysis: report.usableForReadOnlyAnalysis,
    warnings: report.warnings
  )
  let profile = profileFromBenchmark(intReport)
  
  var allowed: seq[string] = @[]
  for m in profile.allowedModes:
    allowed.add($m)
    
  return PublicModelCapabilityProfile(
    providerName: profile.providerName,
    modelName: profile.modelName,
    overallSafe: profile.overallSafe,
    allowedModes: allowed
  )

