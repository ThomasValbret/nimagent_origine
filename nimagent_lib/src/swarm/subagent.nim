## SubAgent Core
## Lightweight autonomous agent with role, memory, tools, and lifecycle.

import ../providers/base
import ../utils/async_compat
import ../utils/json_compat
import ../agent
import ../messages
import ../memory/basic_memory
import ../tools/registry
import rights
import memory_bridge
import role_prompts

import std/[json, strutils, tables, times, sequtils, random]

type
  SubAgentStatus* = enum
    saIdle,      # Waiting for assignment
    saActive,    # Currently processing
    saCompleted, # Finished successfully
    saFailed,    # Finished with error
    saPaused,    # Paused by orchestrator
    saCancelled  # Terminated before completion

  ProviderConfig* = object
    name*: string
    baseUrl*: string
    model*: string
    apiKeyEnvVar*: string
    timeoutMs*: int
    priority*: int        # Lower = preferred

  SubAgentConfig* = object
    id*: string
    name*: string
    role*: string
    provider*: ProviderConfig
    rights*: RightsProfile
    maxSteps*: int
    memoryTier*: memory_bridge.MemoryTier
    inheritsGlobalMemory*: bool
    allowedTools*: seq[string]       # If empty, inherits orchestrator tools
    customSystemPrompt*: string
    heartbeatIntervalMs*: int       # How often to report to orchestrator
    maxConsecutiveErrors*: int

  SubAgent* = ref object
    config*: SubAgentConfig
    status*: SubAgentStatus
    createdAt*: Time
    lastActivityAt*: Time
    totalExecutions*: int
    totalErrors*: int
    consecutiveErrors*: int
    memory*: MemoryHistory
    localToolRegistry*: ToolRegistry
    currentTask*: string              # Task ID or description
    currentStep*: int
    outputBuffer*: string             # Last output / current output
    errorLog*: seq[string]
    traceLog*: seq[string]
    parentId*: string               # Orchestrator that spawned this agent
    childIds*: seq[string]          # Agents this one has delegated to
    lastHeartbeat*: Time
    provider*: LLMProvider            # Wired LLM; if nil, falls back to stub mode

proc generateSubAgentId(): string =
  "SA_" & $getTime().toUnix() & "_" & $rand(99999)

proc defaultSubAgentConfig*(role, parentId: string): SubAgentConfig =
  result = SubAgentConfig(
    id: generateSubAgentId(),
    name: role & "_" & $rand(999),
    role: role,
    provider: ProviderConfig(
      name: "default",
      baseUrl: "",
      model: "",
      apiKeyEnvVar: "",
      timeoutMs: 30000,
      priority: 10
    ),
    rights: defaultWorkerRights(),
    maxSteps: 10,
    memoryTier: memory_bridge.mtSession,
    inheritsGlobalMemory: true,
    allowedTools: @[],
    customSystemPrompt: "",
    heartbeatIntervalMs: 30000,
    maxConsecutiveErrors: 3
  )

proc newSubAgent*(config: SubAgentConfig; parentId: string = ""; provider: LLMProvider = nil): SubAgent =
  SubAgent(
    config: config,
    status: saIdle,
    createdAt: getTime(),
    lastActivityAt: getTime(),
    totalExecutions: 0,
    totalErrors: 0,
    consecutiveErrors: 0,
    memory: newMemoryHistory("You are a specialized subagent.", 100),
    localToolRegistry: newToolRegistry(),
    currentTask: "",
    currentStep: 0,
    outputBuffer: "",
    errorLog: @[],
    traceLog: @[],
    parentId: parentId,
    childIds: @[],
    lastHeartbeat: getTime(),
    provider: provider
  )

proc setStatus*(agent: SubAgent; status: SubAgentStatus) =
  agent.status = status
  agent.lastActivityAt = getTime()
  if status == saFailed:
    agent.consecutiveErrors.inc
  elif status == saCompleted:
    agent.consecutiveErrors = 0

proc isHealthy*(agent: SubAgent): bool =
  case agent.status
  of saIdle, saActive, saCompleted:
    agent.consecutiveErrors < agent.config.maxConsecutiveErrors
  of saFailed:
    false
  of saPaused, saCancelled:
    false

proc isAvailable*(agent: SubAgent): bool =
  agent.status == saIdle and agent.isHealthy()

proc registerTool*(agent: SubAgent; tool: Tool) =
  ## Register a local tool if rights permit.
  if canUseTool(agent.config.rights, tool.name):
    agent.localToolRegistry.register(tool)
  else:
    agent.errorLog.add("Denied: cannot register tool '" & tool.name & "' due to rights")

proc getSystemPrompt*(agent: SubAgent): string =
  ## Build the system prompt for this subagent.
  var lines: seq[string] = @[]
  lines.add("# Role: " & agent.config.role)
  lines.add("# Agent ID: " & agent.config.id)
  lines.add("# Parent ID: " & agent.parentId)
  lines.add("# Rights Tier: " & $agent.config.rights.tier)
  lines.add("")
  let rolePrompt = getRolePrompt(agent.config.role)
  if rolePrompt.len > 0:
    lines.add(rolePrompt)
    lines.add("")
  lines.add(agent.config.customSystemPrompt)
  lines.add("")
  lines.add("## Available Tools")
  if agent.localToolRegistry.tools.len == 0:
    lines.add("(none registered locally)")
  else:
    for name, t in agent.localToolRegistry.tools:
      lines.add("- " & name & ": " & t.description)
  lines.add("")
  lines.add("## Instructions")
  lines.add("- Stay within your role and rights.")
  lines.add("- If you need a tool you do not have, ask the orchestrator.")
  lines.add("- Report errors concisely with context.")
  lines.add("- After each step, write a single-line reflection before proceeding.")
  lines.join("\n")

proc execute*(agent: SubAgent; taskPrompt, sharedContext: string;
             maxSteps: int = -1): Future[string] {.async.} =
  ## Execute a task prompt to completion using the wired LLM provider.
  ## Falls back to stub mode if no provider is configured.
  let steps = if maxSteps > 0: maxSteps else: agent.config.maxSteps
  agent.currentTask = taskPrompt
  agent.currentStep = 0
  agent.outputBuffer = ""
  agent.setStatus(saActive)
  agent.totalExecutions.inc

  # Build context
  var systemPrompt = agent.getSystemPrompt()
  if sharedContext.len > 0:
    systemPrompt &= "\n\n## Shared Context\n" & sharedContext

  agent.memory.setSystemPrompt(systemPrompt)
  agent.memory.addMessage(Message(role: User, content: taskPrompt))

  var finalOutput = ""

  if agent.provider.isNil:
    # ---- Stub mode: no LLM wired; deterministic placeholder ----
    for i in 0 ..< steps:
      agent.currentStep = i
      let ctx = agent.memory.buildContext()
      let stepPrompt = ctx.mapIt(it.content).join("\n")
      var stepOutput = ""
      var toolUsed = false
      for toolName, _ in agent.localToolRegistry.tools:
        if stepPrompt.contains(toolName):
          toolUsed = true
          try:
            let args = newJObject()
            let toolRes = await agent.localToolRegistry.callTool(toolName, $args)
            stepOutput = toolRes.data
          except CatchableError as e:
            stepOutput = "Tool '" & toolName & "' error: " & e.msg
            agent.setStatus(saFailed)
          break
      if not toolUsed:
        stepOutput = "Step " & $(i+1) & " completed. (No tool invocation in this step — stub mode: no LLM wired.)"
      agent.memory.addMessage(Message(role: Assistant, content: stepOutput))
      agent.outputBuffer = stepOutput
      agent.traceLog.add("[Step " & $(i+1) & "] " & stepOutput[0 ..< min(200, stepOutput.len)])
      finalOutput = stepOutput
      if stepOutput.toLowerAscii.contains("done") or stepOutput.toLowerAscii.contains("final"):
        agent.setStatus(saCompleted)
        agent.traceLog.add("[Complete] Early termination at step " & $(i+1))
        break
    if agent.status == saActive:
      agent.setStatus(saCompleted)
    return finalOutput

  # ---- Live LLM mode ----
  let toolsSchema = agent.localToolRegistry.getToolsSchema()

  for i in 0 ..< steps:
    agent.currentStep = i
    let ctx = agent.memory.buildContext()

    var stepOutput = ""
    var llmMsg: Message
    try:
      llmMsg = await agent.provider.generate(ctx, toolsSchema)
    except CatchableError as e:
      stepOutput = "LLM error at step " & $(i+1) & ": " & e.msg
      agent.errorLog.add(stepOutput)
      agent.setStatus(saFailed)
      agent.memory.addMessage(Message(role: Assistant, content: stepOutput))
      agent.traceLog.add("[Step " & $(i+1) & " ERR] " & stepOutput)
      finalOutput = stepOutput
      break

    if llmMsg.toolCalls.len > 0:
      # Execute tool calls
      agent.memory.addMessage(llmMsg)
      var toolResults: seq[string]
      for tc in llmMsg.toolCalls:
        if not canUseTool(agent.config.rights, tc.name):
          let err = "Rights denied: cannot use tool '" & tc.name & "'"
          agent.errorLog.add(err)
          agent.memory.addMessage(Message(role: Tool, content: err, toolCallId: tc.id))
          toolResults.add(err)
          continue
        try:
          let toolRes = await agent.localToolRegistry.callTool(tc.name, tc.arguments)
          agent.memory.addMessage(Message(role: Tool, content: toolRes.data, toolCallId: tc.id))
          toolResults.add(toolRes.data)
        except CatchableError as e:
          let err = "Tool '" & tc.name & "' failed: " & e.msg
          agent.errorLog.add(err)
          agent.memory.addMessage(Message(role: Tool, content: err, toolCallId: tc.id))
          toolResults.add(err)
      stepOutput = toolResults.join("\n")
    else:
      stepOutput = llmMsg.content
      agent.memory.addMessage(llmMsg)

    agent.outputBuffer = stepOutput
    agent.traceLog.add("[Step " & $(i+1) & "] " & stepOutput[0 ..< min(200, stepOutput.len)])
    finalOutput = stepOutput

    if stepOutput.toLowerAscii.contains("done") or stepOutput.toLowerAscii.contains("final") or
       stepOutput.toLowerAscii.contains("complete"):
      agent.setStatus(saCompleted)
      agent.traceLog.add("[Complete] Early termination at step " & $(i+1))
      break

  if agent.status == saActive:
    agent.setStatus(saCompleted)
  return finalOutput

proc pause*(agent: SubAgent) =
  if agent.status == saActive:
    agent.setStatus(saPaused)
    agent.traceLog.add("[Paused] By orchestrator at step " & $agent.currentStep)

proc resume*(agent: SubAgent) =
  if agent.status == saPaused:
    agent.setStatus(saActive)
    agent.traceLog.add("[Resumed] From step " & $agent.currentStep)

proc cancel*(agent: SubAgent) =
  agent.setStatus(saCancelled)
  agent.traceLog.add("[Cancelled] Task aborted")

proc getDiagnostics*(agent: SubAgent): JsonNode =
  ## Return full diagnostic JSON.
  %*{
    "agentId": agent.config.id,
    "name": agent.config.name,
    "role": agent.config.role,
    "status": $agent.status,
    "healthy": agent.isHealthy(),
    "available": agent.isAvailable(),
    "totalExecutions": agent.totalExecutions,
    "totalErrors": agent.totalErrors,
    "consecutiveErrors": agent.consecutiveErrors,
    "currentTask": agent.currentTask,
    "currentStep": agent.currentStep,
    "uptimeSec": (getTime() - agent.createdAt).inSeconds,
    "lastActivitySec": (getTime() - agent.lastActivityAt).inSeconds,
    "errorLog": agent.errorLog,
    "traceLogLen": agent.traceLog.len,
    "memoryMessages": agent.memory.messages.len,
    "localToolCount": agent.localToolRegistry.tools.len
  }

proc toJson*(agent: SubAgent; includeMemory: bool = false): JsonNode =
  var obj = agent.getDiagnostics()
  if includeMemory:
    var msgs = newJArray()
    for m in agent.memory.messages:
      msgs.add(%*{
        "role": $m.role,
        "contentLen": m.content.len
      })
    obj["memory"] = msgs
  obj
