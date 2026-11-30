## Orchestrator (Super-Subagent)
## Coordinates the entire swarm: spawns agents, routes tasks,
## monitors health, and implements reflexion orchestratrice.

import ../utils/async_compat
import ../utils/json_compat
import ../providers/base
import ../runtime/trace
import bus
import memory_bridge
import invocation
import subagent
import rights
import ../prompts/roles/prompts

import std/[json, tables, times, sequtils, strutils, random, algorithm]

type
  OrchestratorConfig* = object
    maxActiveAgents*: int
    defaultTimeoutMs*: int
    enableAutoRetry*: bool
    enableAutoScale*: bool           # Auto-spawn agents if queue > threshold
    autoScaleThreshold*: int
    healthCheckIntervalMs*: int
    taskHistoryLimit*: int
    maxSharedContextChars*: int      # Évite la saturation du contexte LLM
    strategy*: StrategyKind

  StrategyKind* = enum
    StrategyRoundRobin,
    StrategyLeastLoaded,
    StrategySpecialistMatching,
    StrategyPriorityQueue,
    StrategyAdaptive

  TaskQueueItem* = object
    id*: string
    prompt*: string
    requiredRole*: string
    priority*: int                   # 1 = highest
    timeoutMs*: int
    addedAt*: Time
    attempts*: int

  Orchestrator* = ref object
    config*: OrchestratorConfig
    rights*: RightsProfile
    eventBus*: SwarmBus             # From existing swarm/bus.nim
    memoryBridge*: MemoryBridge
    agentPool*: Table[string, SubAgent]    # All known agents (id -> agent)
    agentsByRole*: Table[string, seq[string]] # role -> agent IDs
    taskQueue*: seq[TaskQueueItem]
    activeTasks*: Table[string, string]       # taskId -> agentId
    completedTasks*: seq[TaskQueueItem]
    stats*: OrchestratorStats
    provider*: LLMProvider            # Shared LLM wired to all spawned agents
    observers*: seq[proc(msg: SwarmMessage)]  # Simple pub/sub hooks

  OrchestratorStats* = object
    totalSpawned*: int
    totalCompleted*: int
    totalFailed*: int
    totalRetried*: int
    totalDelegated*: int
    avgCompletionTimeMs*: float
    currentActiveAgents*: int

proc generateTaskQId*(): string =
  "TQ_" & $getTime().toUnix() & "_" & $rand(9999)

proc defaultOrchestratorConfig*(): OrchestratorConfig =
  OrchestratorConfig(
    maxActiveAgents: 5,
    defaultTimeoutMs: 60000,
    enableAutoRetry: true,
    enableAutoScale: true,
    autoScaleThreshold: 3,
    healthCheckIntervalMs: 15000,
    taskHistoryLimit: 100,
    maxSharedContextChars: 32000,
    strategy: StrategyAdaptive
  )

proc newOrchestrator*(config: OrchestratorConfig = defaultOrchestratorConfig();
                     bus: SwarmBus = newSwarmBus();
                     memBridge: MemoryBridge = newMemoryBridge();
                     rightsProfile: RightsProfile = defaultOrchestratorRights();
                     provider: LLMProvider = nil): Orchestrator =
  Orchestrator(
    config: config,
    rights: rightsProfile,
    eventBus: bus,
    memoryBridge: memBridge,
    agentPool: initTable[string, SubAgent](),
    agentsByRole: initTable[string, seq[string]](),
    taskQueue: @[],
    activeTasks: initTable[string, string](),
    completedTasks: @[],
    stats: OrchestratorStats(currentActiveAgents: 0),
    provider: provider
  )

proc generateRoleConfig(role: string): SubAgentConfig =
  ## Generate a SubAgentConfig appropriate for a named role.
  var cfg = defaultSubAgentConfig(role, "orchestrator")
  cfg.customSystemPrompt = prompts.getRoleSystemPrompt(role)
  cfg.rights = case role
    of "architect": makeArchitectRights()
    of "coder": makeCoderRights()
    of "reviewer": makeReviewerRights()
    of "tester": makeTesterRights()
    of "security": makeSecurityRights()
    of "optimizer": makeOptimizerRights()
    of "researcher": makeResearcherRights()
    of "librarian": makeLibrarianRights()
    of "debugger": makeDebuggerRights()
    of "orchestrator": defaultOrchestratorRights()
    else: defaultSpecialistRights()
  cfg.name = role & "_" & cfg.id
  result = cfg

proc spawnAgent*(orc: Orchestrator; role: string;
                parentId: string = "orchestrator"): SubAgent =
  ## Create and register a new subagent.
  if orc.agentPool.len >= orc.config.maxActiveAgents:
    raise newException(ValueError, "Max active agents reached")
  let cfg = generateRoleConfig(role)
  var agent = newSubAgent(cfg, parentId, orc.provider)
  orc.agentPool[agent.config.id] = agent
  if not orc.agentsByRole.hasKey(role):
    orc.agentsByRole[role] = @[]
  orc.agentsByRole[role].add(agent.config.id)
  orc.stats.totalSpawned.inc
  orc.eventBus.publish("swarm.agent.spawned", "orchestrator",
                        agent.config.id, %*{"role": role})
  result = agent

proc selectAgentForTask*(orc: Orchestrator; item: TaskQueueItem): SubAgent =
  ## Choose the best available agent for this task.
  let available = orc.agentsByRole.getOrDefault(item.requiredRole, @[])

  # Try exact role match first
  for aid in available:
    let agent = orc.agentPool[aid]
    if agent.isAvailable():
      return agent

  # If no available agent, spawn if allowed
  if orc.config.enableAutoScale and
     orc.agentPool.len < orc.config.maxActiveAgents:
    return orc.spawnAgent(item.requiredRole)

  # Fallback: any available specialist with closest role
  for role, agents in orc.agentsByRole:
    for aid in agents:
      let agent = orc.agentPool[aid]
      if agent.isAvailable() and agent.config.rights.tier >= TierSpecialist:
        return agent

  return nil

proc enqueueTask*(orc: Orchestrator; prompt, requiredRole: string;
                 priority: int = 3; timeoutMs: int = -1): string =
  ## Add a task to the queue.
  let item = TaskQueueItem(
    id: generateTaskQId(),
    prompt: prompt,
    requiredRole: requiredRole,
    priority: priority,
    timeoutMs: if timeoutMs > 0: timeoutMs else: orc.config.defaultTimeoutMs,
    addedAt: getTime(),
    attempts: 0
  )
  orc.taskQueue.add(item)
  orc.taskQueue.sort(proc(a, b: TaskQueueItem): int =
    cmp(a.priority, b.priority) * -1  # Higher priority first
  )
  orc.eventBus.publish("swarm.task.enqueued", "orchestrator",
                        item.id, %*{"role": requiredRole, "priority": priority})
  result = item.id

proc dispatchNext*(orc: Orchestrator) {.async.} =
  ## Attempt to dispatch one task from the queue.
  if orc.taskQueue.len == 0:
    return
  let item = orc.taskQueue[0]
  let agent = orc.selectAgentForTask(item)
  if agent.isNil:
    return  # No agent available, wait for next dispatch cycle

  # Dispatch
  orc.taskQueue.delete(0)
  orc.activeTasks[item.id] = agent.config.id
  orc.stats.currentActiveAgents.inc

  var ctx = InvocationContext(
    callerId: "orchestrator",
    taskId: item.id,
    mode: imSync,
    timeoutMs: item.timeoutMs,
    priority: item.priority,
    sharedContext: ""
  )

  # 🛠️ Optimisation : Tronquage intelligent du contexte partagé (Sliding Window)
  let rawMemories = orc.memoryBridge.retrieve(
    "orchestrator", orc.rights,
    topicFilter = "context", maxAgeSeconds = 3600
  )
  
  var contextParts: seq[string] = @[]
  var currentChars = 0
  # On parcourt à l'envers pour garder les infos les plus récentes
  for i in countdown(rawMemories.len - 1, 0):
    let content = rawMemories[i].content
    if currentChars + content.len > orc.config.maxSharedContextChars:
      break
    contextParts.insert(content, 0) # On remet dans le bon ordre
    currentChars += content.len
    
  ctx.sharedContext = contextParts.join("\n")

  try:
    let output = await invokeSync(agent, item.prompt, ctx)
    let memId = orc.memoryBridge.store(output, agent.config.id, "output",
                           tier = mtSession, sharedWith = @["orchestrator"])
    if memId.len == 0:
      traceError("orchestrator", "memoryBridge.store failed for agent " & agent.config.id)
    orc.stats.totalCompleted.inc
  except CatchableError as e:
    orc.stats.totalFailed.inc
    agent.errorLog.add("Orchestrator dispatch error: " & e.msg)
    orc.eventBus.publish("task.failed", agent.config.id, item.id,
                         %*{"error": e.msg, "willRetry": orc.config.enableAutoRetry and item.attempts < 2})
    if orc.config.enableAutoRetry and item.attempts < 2:
      var retry = item
      retry.attempts.inc
      orc.taskQueue.add(retry)
      orc.stats.totalRetried.inc
    else:
      orc.completedTasks.add(item)
  finally:
    if agent.status in {saCompleted}:
      agent.setStatus(saIdle)
    orc.stats.currentActiveAgents.dec
    orc.activeTasks.del(item.id)

proc healthCheck*(orc: Orchestrator): seq[string]
proc retireAgent*(orc: Orchestrator; agentId: string)

proc runDispatchLoop*(orc: Orchestrator) {.async.} =
  ## Continuously dispatch tasks. Call this in a background fiber.
  ## Includes periodic health checks, auto-scale, and retiring stale agents.
  var loopCount = 0
  while true:
    # ---- Dispatch tasks ----
    if orc.taskQueue.len > 0:
      await orc.dispatchNext()
    else:
      await sleepAsync(100)

    loopCount.inc
    let checkInterval = max(orc.config.healthCheckIntervalMs div 100, 1)
    if loopCount mod checkInterval == 0:
      # ---- Health checks ----
      let unhealthy = orc.healthCheck()
      for uid in unhealthy:
        if orc.agentPool[uid].status == saFailed:
          orc.retireAgent(uid)
        else:
          # Attempt restart (not implemented: retire for now)
          orc.retireAgent(uid)

      # ---- Auto-retire stale saCompleted agents ----
      var toRetire: seq[string] = @[]
      for id, agent in orc.agentPool:
        if agent.status == saCompleted and
           getTime() - agent.lastActivityAt > initDuration(seconds = 60):
          toRetire.add(id)
      for id in toRetire:
        orc.retireAgent(id)

      # ---- Auto-scale: if queue deep but no available agents ----
      if orc.config.enableAutoScale and
         orc.taskQueue.len > orc.config.autoScaleThreshold and
         orc.agentPool.len < orc.config.maxActiveAgents:
        # Find most-needed role
        var roleCounts = initCountTable[string]()
        for t in orc.taskQueue:
          roleCounts.inc(t.requiredRole)
        if roleCounts.len > 0:
          let role = roleCounts.largest.key
          let available = orc.agentsByRole.getOrDefault(role).filterIt(
            orc.agentPool.hasKey(it) and orc.agentPool[it].isAvailable()
          )
          if available.len == 0:
            let spawned = orc.spawnAgent(role)
            if spawned.config.id.len == 0:
              traceError("orchestrator", "spawnAgent failed for role: " & role)


proc healthCheck*(orc: Orchestrator): seq[string] =
  ## Return IDs of unhealthy agents to be restarted or retired.
  result = @[]
  for id, agent in orc.agentPool:
    if not agent.isHealthy():
      result.add(id)
      orc.eventBus.publish("swarm.agent.unhealthy", "orchestrator",
                            id, %*{"consecutiveErrors": agent.consecutiveErrors})

proc retireAgent*(orc: Orchestrator; agentId: string) =
  ## Remove an agent from the pool.
  if orc.agentPool.hasKey(agentId):
    let agent = orc.agentPool[agentId]
    agent.setStatus(saCancelled)
    orc.agentsByRole[agent.config.role] = orc.agentsByRole[agent.config.role].filterIt(it != agentId)
    orc.agentPool.del(agentId)
    orc.eventBus.publish("swarm.agent.retired", "orchestrator",
                          agentId, %*{"role": agent.config.role})

proc reflectOnSwarmState*(orc: Orchestrator): string =
  ## Orchestrator self-reflection on current swarm state.
  var lines: seq[string] = @[]
  lines.add("## Swarm Reflection Report")
  lines.add("- Active agents: " & $orc.agentPool.len & "/" & $orc.config.maxActiveAgents)
  lines.add("- Queue depth: " & $orc.taskQueue.len)
  lines.add("- Tasks in flight: " & $orc.activeTasks.len)
  lines.add("- Total completed: " & $orc.stats.totalCompleted)
  lines.add("- Total failed: " & $orc.stats.totalFailed)
  lines.add("- Total retried: " & $orc.stats.totalRetried)
  lines.add("- Unhealthy agents: " & $orc.healthCheck().len)
  lines.add("")
  lines.add("### Bottlenecks")
  if orc.taskQueue.len > orc.config.autoScaleThreshold:
    lines.add("- QUEUE_TOO_DEEP. Auto-scaling active roles would help.")
  var roleUnavailability: seq[string]
  for role in orc.agentsByRole.keys:
    let available = orc.agentsByRole[role].filterIt(orc.agentPool[it].isAvailable()).len
    if available == 0:
      roleUnavailability.add(role)
  if roleUnavailability.len > 0:
    lines.add("- NO_AVAILABLE_AGENTS for roles: " & roleUnavailability.join(", ") &
              ". Pre-warming recommended.")
  if orc.stats.totalFailed > orc.stats.totalCompleted div 2:
    lines.add("- HIGH_FAILURE_RATE. Consider more restrictive prompt decomposition or better rights calibration.")
  lines.add("")
  lines.add("### Observations")
  lines.add("- Strategy: " & $orc.config.strategy)
  lines.join("\n")

proc getSwarmSummary*(orc: Orchestrator): JsonNode =
  var agentsArr = newJArray()
  for id, agent in orc.agentPool:
    agentsArr.add(%*{
      "id": id,
      "name": agent.config.name,
      "role": agent.config.role,
      "status": $agent.status,
      "healthy": agent.isHealthy(),
      "task": agent.currentTask
    })
  var queueArr = newJArray()
  for t in orc.taskQueue:
    queueArr.add(%*{"id": t.id, "role": t.requiredRole, "priority": t.priority, "attempts": t.attempts})
  %*{
    "agents": agentsArr,
    "queue": queueArr,
    "activeTasks": orc.activeTasks.len,
    "stats": {
      "spawned": orc.stats.totalSpawned,
      "completed": orc.stats.totalCompleted,
      "failed": orc.stats.totalFailed,
      "retried": orc.stats.totalRetried
    },
    "reflection": orc.reflectOnSwarmState()
  }

