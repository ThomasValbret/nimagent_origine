## Swarm Coordination Tools
## Tools designed for inter-agent communication, delegation, and orchestration.
##
## Usage: call `registerSwarmTools(registry)` to add all swarm tools to a ToolRegistry.

import ../utils/async_compat
import ../utils/json_compat
import ../tools/registry
import ../tools/permissions
import orchestrator
import memory_bridge
import ../agent
import std/[json, times, strutils]

var globalOrchestrator*: Orchestrator = nil



## ── Tool: Delegate a task ──

llmTool "Delegate a task to a specialized subagent. It will automatically spawn the agent if needed.":
  proc delegateTask(role: string, objective: string): string =
    if globalOrchestrator.isNil:
      return "Error: Orchestrator is offline."

    try:
      let taskId = globalOrchestrator.enqueueTask(prompt = objective,
          requiredRole = role)

      result = $ %*{
        "status": "Task enqueued successfully",
        "taskId": taskId,
        "roleAssigned": role,
        "message": "The orchestrator has taken charge of this task."
      }
    except CatchableError as e:
      result = "Failed to delegate task: " & e.msg

## ── Tool: List active subagents ──

llmTool "List all currently active subagents and their status in the Swarm.":
  proc listSubagents(): string =
    if globalOrchestrator.isNil:
      return "Error: Orchestrator is offline."

    result = $globalOrchestrator.getSwarmSummary()

## ── Tool: Send message to another agent ──

llmTool "Send a message to another agent via the memory bridge or event bus.":
  proc sendMessage(targetAgentId: string, message: string,
      topic: string = "direct"): string =
    if globalOrchestrator.isNil: return "Error: Orchestrator is offline."
    try:
      discard globalOrchestrator.memoryBridge.store(
        content = message,
        ownerId = "eve",
        topic = topic,
        sharedWith = @[targetAgentId]
      )
      result = $ %*{
        "sent": true,
        "to": targetAgentId,
        "topic": topic,
        "messageLen": message.len,
        "timestamp": getTime().toUnix
      }
    except CatchableError as e:
      result = "Failed to send message: " & e.msg

## ── Tool: Request delegation ──

llmTool "Request the orchestrator to delegate a task to another role.":
  proc requestDelegation(fromAgentId: string, toRole: string,
      task: string): string =
    if globalOrchestrator.isNil: return "Error: Orchestrator is offline."
    try:
      let taskId = globalOrchestrator.enqueueTask(prompt = task,
          requiredRole = toRole)
      result = $ %*{
        "requested": true,
        "from": fromAgentId,
        "toRole": toRole,
        "taskId": taskId
      }
    except CatchableError as e:
      result = "Failed to request delegation: " & e.msg

## ── Tool: Store shared memory ──

llmTool "Store content into the shared memory bridge under a topic.":
  proc storeSharedMemory(content: string, topic: string,
      tier: string = "session", ttlSeconds: int = 0): string =
    if globalOrchestrator.isNil: return "Error: Orchestrator is offline."
    try:
      let memTier = if tier == "persistent": mtPersistent
                    elif tier == "global": mtGlobal
                    elif tier == "ephemeral": mtEphemeral
                    else: mtSession
      let entryId = globalOrchestrator.memoryBridge.store(
        content = content,
        ownerId = "eve",
        topic = topic,
        tier = memTier,
        ttlSeconds = ttlSeconds
      )
      result = $ %*{
        "stored": true,
        "topic": topic,
        "tier": tier,
        "ttlSeconds": ttlSeconds,
        "contentLen": content.len,
        "entryId": entryId
      }
    except CatchableError as e:
      result = "Failed to store memory: " & e.msg

## ── Tool: Retrieve shared memory ──

llmTool "Retrieve content from the shared memory bridge filtered by topic and age.":
  proc retrieveSharedMemory(topic: string, maxAgeSeconds: int = 3600,
      limit: int = 10): string =
    if globalOrchestrator.isNil: return "Error: Orchestrator is offline."
    try:
      let entries = globalOrchestrator.memoryBridge.retrieve(
        readerId = "eve",
        readerRights = globalOrchestrator.rights,
        topicFilter = topic,
        maxAgeSeconds = maxAgeSeconds
      )
      var arr = newJArray()
      var count = 0
      for e in entries:
        if count >= limit: break
        arr.add(%*{
          "id": e.id,
          "content": e.content,
          "owner": e.scope.ownerAgentId,
          "timestamp": e.timestamp.toUnix
        })
        count.inc
      result = $ %*{
        "topic": topic,
        "limit": limit,
        "entries": arr
      }
    except CatchableError as e:
      result = "Failed to retrieve memory: " & e.msg

## ── Tool: Reflect on task ──

llmTool "Write a structured reflection about a task's progress.":
  proc reflectOnTask(taskId: string, observation: string, hypothesis: string,
      action: string): string =
    if globalOrchestrator.isNil: return "Error: Orchestrator is offline."
    try:
      let content = "Observation: " & observation & "\nHypothesis: " &
          hypothesis & "\nAction: " & action
      discard globalOrchestrator.memoryBridge.store(
        content = content,
        ownerId = "eve",
        topic = "reflection_" & taskId,
        tier = mtPersistent
      )
      result = $ %*{
        "reflected": true,
        "taskId": taskId,
        "nextAction": action,
        "timestamp": getTime().toUnix
      }
    except CatchableError as e:
      result = "Failed to reflect: " & e.msg

## ── Tool: Check swarm health ──

llmTool "Check the health of the entire swarm (agents, queue, failures).":
  proc checkSwarmHealth(orchestratorId: string = "default"): string =
    if globalOrchestrator.isNil: return "Error: Orchestrator is offline."
    try:
      let unhealthy = globalOrchestrator.healthCheck()
      result = $ %*{
        "orchestrator": orchestratorId,
        "overall": if unhealthy.len == 0: "healthy" else: "degraded",
        "activeAgents": globalOrchestrator.stats.currentActiveAgents,
        "unhealthyAgents": unhealthy
      }
    except CatchableError as e:
      result = "Failed to check swarm health: " & e.msg

## ── Registration helper ──

proc registerSwarmTools*(reg: ToolRegistry) =
  ## Register all swarm coordination tools into a tool registry.
  reg.register(delegateTaskTool())
  reg.register(listSubagentsTool())
  reg.register(sendMessageTool())
  reg.register(requestDelegationTool())
  reg.register(storeSharedMemoryTool())
  reg.register(retrieveSharedMemoryTool())
  reg.register(reflectOnTaskTool())
  reg.register(checkSwarmHealthTool())

proc enableSwarm*(agent: Agent, maxAgents: int = 5, autoScale: bool = true,
    provider: LLMProvider = nil) =
  ## Forme banale pour activer l'usine :
  ## instancie l'orchestrateur, lance la boucle et enregistre les outils dans l'agent.
  var config = defaultOrchestratorConfig()
  config.maxActiveAgents = maxAgents
  config.enableAutoScale = autoScale

  let finalProvider = if provider != nil: provider else: agent.provider
  globalOrchestrator = newOrchestrator(config = config,
      provider = finalProvider)

  asyncCheck globalOrchestrator.runDispatchLoop()
  registerSwarmTools(agent.tools)
