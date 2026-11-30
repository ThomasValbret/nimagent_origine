import std/[options, asyncdispatch, json, strutils]
import ../../agent
import ../core/context_types
import ../reflection/[reflection_types, reflection_hooks]
import ./minimal_orchestrator

type
  ContextualHookMode* = enum
    chmInjectOnly,
    chmInjectAndWarn,
    chmInjectAndBlockCritical

  ContextualRuntimeState* = ref object
    root*: string
    originalPrompt*: string
    policy*: ContextPolicy

    prepared*: Option[OrchestratorResult]
    lastReflection*: Option[Reflection]

    injectedOnce*: bool
    cycleCount*: int
    blockedToolCalls*: int

    mode*: ContextualHookMode
    warnings*: seq[string]
    trace*: seq[string]

proc initContextualRuntimeState*(prompt: string, root: string, policy: ContextPolicy, mode = chmInjectAndWarn): ContextualRuntimeState =
  return ContextualRuntimeState(
    root: root,
    originalPrompt: prompt,
    policy: policy,
    mode: mode,
    injectedOnce: false,
    cycleCount: 0,
    blockedToolCalls: 0,
    warnings: @[],
    trace: @[]
  )

proc prepareContextualState*(state: ContextualRuntimeState) =
  let p = prepareContextForTask(state.originalPrompt, state.root, state.policy)
  state.prepared = some(p)
  state.lastReflection = p.reflection

proc buildHookContextBlock*(state: ContextualRuntimeState): string =
  if not state.prepared.isSome: return ""
  let p = state.prepared.get()
  
  if not state.injectedOnce:
    var enriched = "## Contextual Runtime Context\n\n"
    enriched &= "The following views are working views, not canonical truth.\n"
    enriched &= "Use locators to request raw source if needed.\n\n"
    enriched &= p.contextText
    
    if state.lastReflection.isSome:
      let r = state.lastReflection.get()
      enriched &= "\n\n## Reflection\n"
      enriched &= "Decision: " & $r.decision & "\n"
      enriched &= "Summary: " & r.summary & "\n"
      if r.warnings.len > 0:
        enriched &= "Warnings:\n"
        for w in r.warnings:
          enriched &= "- " & w & "\n"
    return enriched
  else:
    return "Contextual runtime is active. Previously injected context views remain authoritative as working views. Request raw source if needed."

proc installContextualHooks*(agent: Agent, state: ContextualRuntimeState) =
  if agent.hooks.isNil:
    agent.hooks = RuntimeHooks()

  let oldBeforeInferenceEnriched = agent.hooks.beforeInferenceEnriched
  agent.hooks.beforeInferenceEnriched = proc(a: Agent, messages: seq[Message]): Future[seq[Message]] {.async.} =
    var msgs = messages
    if not state.prepared.isSome:
      prepareContextualState(state)
    
    let blockText = buildHookContextBlock(state)
    state.injectedOnce = true
    
    if msgs.len > 0 and msgs[^1].role == User:
      msgs[^1].content &= "\n\n" & blockText
    else:
      msgs.add(Message(role: System, content: blockText))
      
    if not oldBeforeInferenceEnriched.isNil:
      return await oldBeforeInferenceEnriched(a, msgs)
    return msgs

  let oldBeforeToolCall = agent.hooks.beforeToolCall
  agent.hooks.beforeToolCall = proc(a: Agent, toolName: string, args: JsonNode): Future[bool] {.async.} =
    var allow = true
    
    if not state.policy.allowExec and toolName in ["run_tests", "apply_patch"]:
      let msg = "Tool call blocked by ContextualRuntimeHooks: - tool: " & toolName & " - reason: policy.allowExec=false"
      state.warnings.add(msg)
      # TODO: distinguish ephemeral runtime messages from durable conversational memory.
      a.memory.addMessage(Message(role: System, content: msg))
      state.blockedToolCalls += 1
      allow = false
    
    if state.mode == chmInjectAndBlockCritical and state.lastReflection.isSome:
      let r = state.lastReflection.get()
      if r.decision == rdStop:
        let msg = "Tool call blocked by ContextualRuntimeHooks: - tool: " & toolName & " - reason: critical reflection (rdStop) - reflectionDecision: " & $r.decision
        state.warnings.add(msg)
        # TODO: distinguish ephemeral runtime messages from durable conversational memory.
        a.memory.addMessage(Message(role: System, content: msg))
        state.blockedToolCalls += 1
        allow = false
        
    if allow and not oldBeforeToolCall.isNil:
      allow = await oldBeforeToolCall(a, toolName, args)
    return allow

  let oldOnCycleEnd = agent.hooks.onCycleEnd
  agent.hooks.onCycleEnd = proc(a: Agent, step: int, response: string): Future[void] {.async.} =
    state.cycleCount += 1
    state.trace.add("Cycle " & $step & " ended.")
    if not oldOnCycleEnd.isNil:
      await oldOnCycleEnd(a, step, response)
