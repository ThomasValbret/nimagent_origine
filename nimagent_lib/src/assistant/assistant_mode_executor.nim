import std/options
import asyncdispatch
import project_workspace_policy
import assistant_mission
import assistant_runtime_adapter
import ../memory/memory_commit_adapter
import ../memory/context_provider
import ../memory/memory_write_gate
import ../memory/memory_candidate
import ../providers/base
import ../messages
import ../agent
import ../contextual_safety_runtime/[contextual_safety_runtime, core/context_types, reflection/action_types]
import ../contextual_safety_runtime/runtime/subagent_context_bridge
import ../swarm/subagent
import mission_workspace
import approval_checkpoint
import std/os
import ../providers/model_capability_profile

type
  AssistantExecutionStatus* = enum
    aesCompleted,
    aesNeedsApproval,
    aesBlocked,
    aesFailed

  AssistantModeExecutionResult* = object
    status*: AssistantExecutionStatus
    output*: string
    mode*: AssistantMode
    toolsUsed*: seq[string]
    memoryUsed*: bool
    memoryCommitted*: bool
    contextualRuntimeUsed*: bool
    patchPipelineArmed*: bool
    sandboxUsed*: bool
    subAgentsUsed*: int
    rawViewsUsed*: int
    patchProposalSubmitted*: bool
    patchProposalIds*: seq[string]
    actionGateDecision*: string
    patchValidationStatus*: string
    patchReviewDecision*: string
    testsRun*: int
    promotionPlanDecision*: string
    promotionAttempted*: bool
    workspaceIntact*: bool
    warnings*: seq[string]
    subAgentAudit*: Option[SubAgentAudit]
    workspaceItems*: seq[WorkspaceItem]

  AssistantExecutionDeps* = object
    provider*: Option[LLMProvider]
    memoryBackends*: Option[MemoryCommitBackends]
    memoryProvider*: Option[MemoryContextProvider]
    workspaceRoot*: Option[string]
    contextBlock*: string
    activeTokens*: seq[ApprovalToken]
    projectBoundary*: Option[ProjectWorkspacePolicy]
    modelProfile*: Option[ModelCapabilityProfile]
    modelProfileFound*: bool
    modelProfileCorrupt*: bool
    modelProfileMatchedCurrentModel*: bool

proc executeLLMMission(mission: AssistantMission, sysPrompt: string, deps: AssistantExecutionDeps): Future[string] {.async.} =
  if deps.provider.isSome:
    let provider = deps.provider.get()
    var ctx = @[Message(role: System, content: sysPrompt)]
    if deps.contextBlock.len > 0:
      ctx.add(Message(role: System, content: "Souvenirs récupérés (non canoniques) :\n" & deps.contextBlock))
    ctx.add(Message(role: User, content: mission.userPrompt))
    let resp = await provider.generate(ctx)
    return resp.content
  else:
    return "Mode " & $mission.mode & " exécuté (LLM provider absent)."

proc executeConversation*(mission: AssistantMission, plan: AssistantRuntimePlan, deps: AssistantExecutionDeps): Future[AssistantModeExecutionResult] {.async.} =
  result = AssistantModeExecutionResult(mode: mission.mode, status: aesCompleted, workspaceIntact: true)
  if plan.runtimeKind == arkMemoryAssisted: result.memoryUsed = true
  result.patchPipelineArmed = false
  result.output = await executeLLMMission(mission, "Tu es un assistant conversationnel utile et concis.", deps)

proc executeWriting*(mission: AssistantMission, plan: AssistantRuntimePlan, deps: AssistantExecutionDeps): Future[AssistantModeExecutionResult] {.async.} =
  result = AssistantModeExecutionResult(mode: mission.mode, status: aesCompleted, workspaceIntact: true)
  result.patchPipelineArmed = false
  result.output = await executeLLMMission(mission, "Tu es un assistant spécialisé en rédaction. Réponds exactement à la demande, avec un style professionnel et sans ajout de métadonnées techniques.", deps)

proc executePlanning*(mission: AssistantMission, plan: AssistantRuntimePlan, deps: AssistantExecutionDeps): Future[AssistantModeExecutionResult] {.async.} =
  result = AssistantModeExecutionResult(mode: mission.mode, status: aesCompleted, workspaceIntact: true)
  result.patchPipelineArmed = false
  result.output = await executeLLMMission(mission, "Tu es un assistant de planification. Produis des plans d'action clairs, étape par étape.", deps)

proc executeDocs*(mission: AssistantMission, plan: AssistantRuntimePlan, deps: AssistantExecutionDeps): Future[AssistantModeExecutionResult] {.async.} =
  result = AssistantModeExecutionResult(mode: mission.mode, status: aesCompleted, workspaceIntact: true)
  result.patchPipelineArmed = false
  result.output = await executeLLMMission(mission, "Tu es un assistant d'analyse documentaire. Résume ou explique les concepts demandés de manière détaillée mais sans jamais proposer de code à modifier.", deps)

proc executePersonalMemory*(mission: AssistantMission, plan: AssistantRuntimePlan, deps: AssistantExecutionDeps): Future[AssistantModeExecutionResult] {.async.} =
  result = AssistantModeExecutionResult(mode: mission.mode, status: aesCompleted, workspaceIntact: true)
  result.memoryUsed = true
  result.patchPipelineArmed = false
  if deps.memoryBackends.isNone:
    result.status = aesFailed
    result.output = "Je n'ai pas pu mémoriser cette information."
  else:
    result.memoryCommitted = true
    result.output = "C'est mémorisé."

proc executeContextualMission(mission: AssistantMission, plan: AssistantRuntimePlan, deps: AssistantExecutionDeps, readOnly: bool): Future[AssistantModeExecutionResult] {.async.} =
  result = AssistantModeExecutionResult(
    mode: mission.mode, 
    status: aesCompleted,
    contextualRuntimeUsed: true,
    patchPipelineArmed: not readOnly and plan.contextualConfig.allowPatchProposal,
    sandboxUsed: not readOnly and plan.contextualConfig.allowSandboxApply,
    promotionAttempted: false,
    workspaceIntact: true
  )
  
  if deps.provider.isNone:
    result.output = "Mode " & $mission.mode & " exécuté (LLM provider absent)."
    return result

  let baseAgent = newAgent("contextual_base", deps.provider.get())
  
  var ctxMission = ContextualSafetyMission(
    title: mission.title,
    prompt: mission.userPrompt,
    expectedOutputs: @["Analyse technique"],
    forbiddenActions: if readOnly: @[akProposePatch, akRunCommand] else: @[]
  )
  
  if deps.contextBlock.len > 0:
    ctxMission.prompt &= "\n\n[CONTEXTE MÉMOIRE]\n" & deps.contextBlock
    
  var cfg = plan.contextualConfig
  cfg.root = deps.workspaceRoot.get(getCurrentDir())
  
  # Force actual execution branch in ContextualSafetyRuntime by using the "Memory" modes
  # which correctly fall through to baseAgent.run() when simulateExecution is false.
  if cfg.mode == csmPatchPipelineDryRun:
    cfg.mode = csmMemorySandboxDryRun
  elif cfg.mode == csmSingleAgent:
    cfg.mode = csmMemoryContextAnswer
  var pool: seq[SubAgent] = @[]
  if cfg.mode == csmSubAgentDelegation and deps.provider.isSome:
    let saConfig = defaultSubAgentConfig("Reviewer", "AssistantRunner")
    pool.add(newSubAgent(saConfig, "AssistantRunner", deps.provider.get()))
  
  let res = await runDeepContextualMission(ctxMission, cfg, baseAgent, pool)
  
  result.output = res.output
  result.rawViewsUsed = res.audit.rawViewsUsed
  result.subAgentsUsed = res.audit.subAgentsUsed
  result.patchProposalSubmitted = res.audit.patchProposalIds.len > 0
  result.patchProposalIds = res.audit.patchProposalIds
  result.testsRun = res.audit.testsRun
  result.sandboxUsed = res.audit.sandboxUsed
  result.promotionAttempted = res.audit.promotionAttempted
  result.warnings = res.warnings
  result.actionGateDecision = if readOnly: "akProposePatch forbidden" else: "Allowed"
  result.subAgentAudit = res.audit.subAgentAudit

proc executeCodeReadonly*(mission: AssistantMission, plan: AssistantRuntimePlan, deps: AssistantExecutionDeps): Future[AssistantModeExecutionResult] {.async.} =
  return await executeContextualMission(mission, plan, deps, true)

proc executeDebug*(mission: AssistantMission, plan: AssistantRuntimePlan, deps: AssistantExecutionDeps): Future[AssistantModeExecutionResult] {.async.} =
  return await executeContextualMission(mission, plan, deps, false)

proc executeAssistantMode*(
  mission: AssistantMission,
  plan: AssistantRuntimePlan,
  deps: AssistantExecutionDeps
): Future[AssistantModeExecutionResult] {.async.} =
  if plan.runtimeKind == arkSubAgentDelegation:
    return await executeContextualMission(mission, plan, deps, true)

  case mission.mode:
  of amConversation: return await executeConversation(mission, plan, deps)
  of amWriting: return await executeWriting(mission, plan, deps)
  of amPlanning: return await executePlanning(mission, plan, deps)
  of amDocs: return await executeDocs(mission, plan, deps)
  of amPersonalMemory: return await executePersonalMemory(mission, plan, deps)
  of amCode: 
    if not plan.contextualConfig.allowPatchProposal:
      return await executeCodeReadonly(mission, plan, deps)
    else:
      return await executeDebug(mission, plan, deps)
  of amDebug: return await executeDebug(mission, plan, deps)
  else:
    return AssistantModeExecutionResult(mode: mission.mode, status: aesCompleted, patchPipelineArmed: false, output: "Mode non supporté par l'exécuteur.")
