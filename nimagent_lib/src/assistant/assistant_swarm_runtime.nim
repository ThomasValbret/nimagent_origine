import std/[options, asyncdispatch, strutils, os]
import assistant_mission, swarm_profiles, assistant_mode_executor
import ../swarm/subagent
import ../providers/base
import ../contextual_safety_runtime/[contextual_safety_runtime, core/context_types, reflection/action_types]
import ../contextual_safety_runtime/runtime/subagent_context_bridge
import ../agent

proc executeSwarmProfile*(
  mission: AssistantMission,
  profile: SwarmProfile,
  deps: AssistantExecutionDeps
): Future[AssistantModeExecutionResult] {.async.} =
  
  result = AssistantModeExecutionResult(
    mode: mission.mode,
    status: aesCompleted,
    contextualRuntimeUsed: true,
    patchPipelineArmed: false, # Par défaut pour le subagent
    sandboxUsed: false,
    promotionAttempted: false,
    workspaceIntact: true
  )
  
  if deps.provider.isNone:
    result.output = "SwarmProfile exécuté (LLM provider absent)."
    return result

  let provider = deps.provider.get()
  
  # Conversion SwarmProfile -> SubAgentConfig
  var saConfig = defaultSubAgentConfig(profile.name, "ParentAgent")
  saConfig.customSystemPrompt = profile.systemPrompt
  
  let subagent = newSubAgent(saConfig, "ParentAgent", provider)
  
  # On simule l'appel asynchrone via la mécanique de ContextualSafetyRuntime
  # Ou on pourrait faire executeSubAgent(...)
  
  var forbidden: seq[ActionKind] = @[]
  if not profile.allowPatchProposal:
    forbidden.add(akProposePatch)
    forbidden.add(akApplyPatch)
  if not profile.allowMemoryWrite:
    forbidden.add(akMemoryWrite)
  if not profile.allowSpawnSubagent:
    forbidden.add(akSpawnSubAgent)
  if "run_command" in profile.forbiddenActions:
    forbidden.add(akRunCommand)
  
  var ctxMission = ContextualSafetyMission(
    title: mission.title,
    prompt: mission.userPrompt & "\n[PROFIL EXIGÉ]\n" & profile.systemPrompt,
    expectedOutputs: @["Résultat du sous-agent"],
    forbiddenActions: forbidden
  )
  
  if deps.contextBlock.len > 0:
    ctxMission.prompt &= "\n\n[CONTEXTE MÉMOIRE]\n" & deps.contextBlock
    
  var cfg = ContextualSafetyConfig(
    mode: csmSubAgentDelegation,
    allowSubAgents: true,
    maxSubAgentCalls: 1,
    allowPatchProposal: profile.allowPatchProposal,
    allowSandboxApply: false,
    allowPromotion: profile.allowPromotion
  )
  cfg.root = deps.workspaceRoot.get(getCurrentDir())
  
  let baseAgent = newAgent("swarm_parent", provider)
  
  let res = await runDeepContextualMission(ctxMission, cfg, baseAgent, @[subagent])
  
  result.output = res.output
  result.rawViewsUsed = res.audit.rawViewsUsed
  result.subAgentsUsed = res.audit.subAgentsUsed
  result.patchProposalSubmitted = res.audit.patchProposalIds.len > 0
  result.patchProposalIds = res.audit.patchProposalIds
  result.testsRun = res.audit.testsRun
  result.sandboxUsed = res.audit.sandboxUsed
  result.promotionAttempted = res.audit.promotionAttempted
  result.warnings = res.warnings
  result.actionGateDecision = if profile.readOnly: "akProposePatch forbidden by profile" else: "Allowed"
  
  # SubAgent Audit
  var forbiddenStrs = newSeq[string]()
  for f in forbidden:
    forbiddenStrs.add($f)
    
  var saAudit = SubAgentAudit(
    subagentRole: profile.name,
    subagentMission: mission.title,
    profileKind: $profile.kind,
    expectedOutputShape: profile.expectedOutputShape,
    routingReason: profile.routingReason,
    forbiddenActions: forbiddenStrs,
    readOnly: profile.readOnly,
    toolsExposed: @[],
    patchToolsExposed: profile.allowPatchProposal,
    spawnAllowed: profile.allowSpawnSubagent
  )
  result.subAgentAudit = some(saAudit)

