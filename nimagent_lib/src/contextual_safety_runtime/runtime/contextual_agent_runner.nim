import std/[options, asyncdispatch]
import ../../agent
import ../core/context_types
import ../reflection/[reflection_types, reflection_hooks]
import ./minimal_orchestrator

type
  ContextualRunMode* = enum
    crmPrepareOnly,
    crmSingleAgentRun,
    crmHookedAgentRun

  ContextualAgentConfig* = object
    mode*: ContextualRunMode
    maxAgentSteps*: int
    stopOnCriticalReflection*: bool
    injectReflectionIntoPrompt*: bool
    injectContextViewsIntoPrompt*: bool
    blockToolsOnCriticalReflection*: bool

  ContextualAgentResult* = object
    prepared*: OrchestratorResult
    agentOutput*: string
    finalReflection*: Option[Reflection]
    stoppedByReflection*: bool
    warnings*: seq[string]

proc buildContextualPrompt*(prompt: string, prepared: OrchestratorResult): string =
  var enriched = prompt & "\n\n## Contextual Runtime Context\n"
  enriched &= prepared.contextText
  
  if prepared.reflection.isSome:
    let r = prepared.reflection.get()
    enriched &= "\n\n## Runtime Reflection\n"
    enriched &= "Decision: " & $r.decision & "\n"
    enriched &= "Summary: " & r.summary & "\n"
    if r.warnings.len > 0:
      enriched &= "Warnings:\n"
      for w in r.warnings:
        enriched &= "- " & w & "\n"
        
  enriched &= "\n\n## Instructions\n"
  enriched &= "Use the context views as working views, not as canonical truth.\n"
  enriched &= "If you need raw source, ask for a tool or say what raw range is required.\n"
  enriched &= "Do not treat summaries or structural views as full source.\n"
  return enriched

proc runContextualAgent*(agent: Agent, prompt: string, root: string, policy: ContextPolicy, config: ContextualAgentConfig): Future[ContextualAgentResult] {.async.} =
  var res = ContextualAgentResult(
    agentOutput: "",
    stoppedByReflection: false,
    warnings: @[]
  )

  res.prepared = prepareContextForTask(prompt, root, policy)
  res.finalReflection = res.prepared.reflection

  if config.stopOnCriticalReflection and res.finalReflection.isSome:
    let r = res.finalReflection.get()
    var isCritical = false
    if r.decision == rdStop: isCritical = true
    for c in r.checks:
      if not c.passed and c.severity == rsevCritical:
        isCritical = true
    
    if isCritical:
      res.stoppedByReflection = true
      res.warnings.add("Agent execution stopped due to critical reflection.")
      return res

  if config.mode == crmPrepareOnly:
    return res

  let enrichedPrompt = buildContextualPrompt(prompt, res.prepared)
  res.agentOutput = await agent.run(enrichedPrompt)
  return res
