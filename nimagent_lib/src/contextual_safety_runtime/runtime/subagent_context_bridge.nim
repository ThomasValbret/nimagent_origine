import std/[os, strutils, options, asyncdispatch]
import ../core/context_types
import ../context/context_window
import ../reflection/[action_types, reflection_types]
import ../../swarm/subagent
import ../../tools/registry
import ../../memory/basic_memory
import ../../runtime/trace

type
  SubAgentContextMode* = enum
    sacReadOnly,
    sacReviewOnly,
    sacTestPlanning

  SubAgentMission* = object
    title*: string
    prompt*: string
    allowedPaths*: seq[string]
    requiredViewIds*: seq[string]
    forbiddenActions*: seq[ActionKind]

  SubAgentContextConfig* = object
    mode*: SubAgentContextMode
    maxContextTokens*: int
    allowRawRange*: bool
    allowTests*: bool
    allowPatchProposal*: bool
    inheritGlobalMemory*: bool
    exposePromotionTools*: bool

  SubAgentAudit* = object
    subagentRole*: string
    subagentMission*: string
    profileKind*: string
    expectedOutputShape*: string
    routingReason*: string
    forbiddenActions*: seq[string]
    allowedViewIds*: seq[string]
    allowedPaths*: seq[string]
    readOnly*: bool
    toolsExposed*: seq[string]
    patchToolsExposed*: bool
    memoryWriteAllowed*: bool
    spawnAllowed*: bool
    parentAcceptedResult*: bool

  SubAgentContextResult* = object
    output*: string
    localReflection*: Reflection
    usedViewIds*: seq[string]
    warnings*: seq[string]
    audit*: SubAgentAudit

proc defaultSubAgentContextConfig*(): SubAgentContextConfig =
  SubAgentContextConfig(
    mode: sacReadOnly,
    maxContextTokens: 4000,
    allowRawRange: true,
    allowTests: false,
    allowPatchProposal: false,
    inheritGlobalMemory: false,
    exposePromotionTools: false
  )

proc createSlice*(parentCw: ContextWindow, mission: SubAgentMission, config: SubAgentContextConfig): ContextWindow =
  var childPolicy = ContextPolicy(maxInputTokens: config.maxContextTokens)
  var childCw = initContextWindow(childPolicy)
  for v in parentCw.activeViews():
    if mission.requiredViewIds.len > 0 and v.id notin mission.requiredViewIds:
      continue
    var allowed = false
    if mission.allowedPaths.len == 0:
      allowed = true
    else:
      for p in mission.allowedPaths:
        if v.sourceUri.isSome and v.sourceUri.get() == p:
          allowed = true
          break
    if allowed:
      let addRes = childCw.addView(v)
      if addRes.status == avFailed:
        traceError("subagent_context_bridge", "addView failed for view: " & v.id)
  return childCw

proc runSubAgentMission*(
  baseSubAgent: SubAgent,
  mission: SubAgentMission,
  parentCw: ContextWindow,
  config: SubAgentContextConfig
): Future[SubAgentContextResult] {.async.} =
  var audit = SubAgentAudit(
    subagentRole: baseSubAgent.config.role,
    subagentMission: mission.title,
    profileKind: "Unknown",
    expectedOutputShape: "Any",
    routingReason: "Direct ContextBridge Call",
    forbiddenActions: @[],
    allowedViewIds: mission.requiredViewIds,
    allowedPaths: mission.allowedPaths,
    readOnly: not config.allowPatchProposal,
    toolsExposed: @[],
    patchToolsExposed: config.allowPatchProposal,
    memoryWriteAllowed: false, # Subagents shouldn't write to global memory directly
    spawnAllowed: false, # Subagents cannot spawn other subagents
    parentAcceptedResult: true
  )

  var res = SubAgentContextResult(
    output: "",
    localReflection: Reflection(decision: rdContinue),
    usedViewIds: @[],
    warnings: @[],
    audit: audit
  )
  
  if config.exposePromotionTools:
    res.warnings.add("Promotion tools requested but forced off for Passe 15 safety.")
  
  if config.allowPatchProposal:
    res.warnings.add("Patch proposal requested but restricted by config mode.")
    
  let sliceCw = createSlice(parentCw, mission, config)
  
  let contextualPrompt = "Tu es un sous-agent à mission locale.\n" &
                         "Tu ne vois qu'une tranche du contexte.\n" &
                         "Tu n'as pas autorité sur l'architecture globale.\n" &
                         "Tu dois signaler les limites de ce que tu n'as pas vu.\n\n" &
                         "Mission: " & mission.prompt
                         
  var contextStr = ""
  for v in sliceCw.activeViews():
    contextStr &= "\n--- View: " & v.id & " ---\n"
    res.usedViewIds.add(v.id)
    
  # Save originals to prevent brutal mutation
  let originalMemory = baseSubAgent.memory
  let originalRegistry = baseSubAgent.localToolRegistry
  
  # Override tools to ensure only read-only
  baseSubAgent.localToolRegistry = newToolRegistry()
  # Normally we would register ctx_read_skeleton, ctx_read_symbols, etc.
  
  if not config.inheritGlobalMemory:
    # Use a fresh, temporary memory without erasing the global one
    baseSubAgent.memory = newMemoryHistory(originalMemory.systemPrompt, originalMemory.maxTokensOrMessages)
    
  # Execute the subagent in stub mode or live mode
  let finalOut = await baseSubAgent.execute(contextualPrompt, contextStr, maxSteps = 1)
  
  # Restore original state
  baseSubAgent.memory = originalMemory
  baseSubAgent.localToolRegistry = originalRegistry
  
  res.output = finalOut
  
  # Simulated local reflection extraction
  res.localReflection = Reflection(decision: rdContinue, summary: "Local reflection based on slice")
  
  return res
