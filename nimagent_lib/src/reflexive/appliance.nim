## Cognitive Appliance
## Wraps an agent's loop with: long-horizon task decomposition, 
## structured reflection, targeted questioning, and swarm orchestration.

import ../utils/async_compat
import ../utils/json_compat
import ../agent
import ../runtime/trace
import questioning
import reflection
import ../autonomous_harness/long_term_task
import ../swarm/orchestrator
import ../swarm/memory_bridge
import ../swarm/bus

import std/[json, strutils, times, sequtils, tables, math]

type
  CognitiveAppliance* = ref object
    baseAgent*: Agent
    taskManager*: TaskManager
    reflectionLog*: ReflectionEngine
    questionQueue*: QuestionQueue
    orchestrator*: Orchestrator
    memoryBridge*: MemoryBridge
    enableSwarm*: bool
    maxReflectionsPerCycle*: int
    maxQuestionsPerCycle*: int
    minAmbiguityToQuestion*: float

proc newCognitiveAppliance*(agent: Agent; enableSwarm: bool = false;
                           maxReflections: int = 3;
                           maxQuestions: int = 5;
                           ambiguityThreshold: float = 0.4): CognitiveAppliance =
  let memBridge = newMemoryBridge(".nimagent_memory_bridge.json")
  memBridge.loadPersistent()
  result = CognitiveAppliance(
    baseAgent: agent,
    taskManager: newTaskManager(),
    reflectionLog: initReflectionEngine(),
    questionQueue: newQuestionQueue(),
    memoryBridge: memBridge,
    enableSwarm: enableSwarm,
    maxReflectionsPerCycle: maxReflections,
    maxQuestionsPerCycle: maxQuestions,
    minAmbiguityToQuestion: ambiguityThreshold,
  )
  if enableSwarm:
    result.orchestrator = newOrchestrator(memBridge = result.memoryBridge)

proc generatePostStepReflection(stepDesc, response, extra: string;
                                  success: bool; retryCount: int): Reflection =
  ## Stub pour générer une réflexion post-étape.
  Reflection(
    kind: rkPostStep,
    timestamp: epochTime(),
    hypothesis: stepDesc & ": " & response,
    confidence: if success: 0.8f32 else: 0.3f32,
    outcome: if success: 1.0f32 else: 0.0f32
  )

proc generateTaskReflection(task: LongTermTask): Reflection =
  ## Stub pour générer une réflexion post-tâche.
  Reflection(
    kind: rkPostTask,
    timestamp: epochTime(),
    hypothesis: "Task " & task.id & " reflection",
    confidence: 0.7f32,
    outcome: if task.status == Completed: 1.0f32 else: 0.0f32
  )

proc runStep*(cap: CognitiveAppliance; task: LongTermTask;
             stepIndex: int): Future[bool] {.async.} =
  ## Execute a single step, possibly via orchestrator if swarm enabled.
  if stepIndex < 0 or stepIndex >= task.steps.len:
    return false
  let step = task.steps[stepIndex]
  task.currentStepIndex = stepIndex
  let memId = cap.memoryBridge.store("Executing step: " & step.id, "cognitive", "plan",
                         tier = mtEphemeral, ttlSeconds = 60)
  if memId.len == 0:
    traceError("appliance", "memoryBridge.store failed for step: " & step.id)

  var success = true
  if cap.enableSwarm and cap.orchestrator != nil:
    # Determine best role for this step
    let roleGuess = if step.description.toLowerAscii.contains("research"): "researcher"
                    elif step.description.toLowerAscii.contains("design"): "architect"
                    elif step.description.toLowerAscii.contains("implement"): "coder"
                    elif step.description.toLowerAscii.contains("review") or
                         step.description.toLowerAscii.contains("audit"): "reviewer"
                    elif step.description.toLowerAscii.contains("test"): "tester"
                    elif step.description.toLowerAscii.contains("debug") or
                         step.description.toLowerAscii.contains("fix"): "debugger"
                    elif step.description.toLowerAscii.contains("optimize") or
                         step.description.toLowerAscii.contains("performance"): "optimizer"
                    else: "librarian"
    let taskId = cap.orchestrator.enqueueTask(step.description, roleGuess,
                                               priority = task.steps.len - stepIndex)
    # Event-driven wait for completion via orchestrator event bus
    var done = false
    proc onCompleted(msg: SwarmMessage) {.async.} =
      if msg.content == taskId:
        done = true
    proc onFailed(msg: SwarmMessage) {.async.} =
      if msg.content == taskId:
        done = true
    cap.orchestrator.eventBus.subscribe("task.completed", onCompleted)
    cap.orchestrator.eventBus.subscribe("task.failed", onFailed)
    var waited = 0
    while not done and waited < cap.orchestrator.config.defaultTimeoutMs:
      await sleepAsync(100)
      waited += 100
    cap.orchestrator.eventBus.unsubscribe("task.completed", onCompleted)
    cap.orchestrator.eventBus.unsubscribe("task.failed", onFailed)
    # Retrieve output from memory bridge
    let entries = cap.memoryBridge.retrieve("orchestrator", cap.orchestrator.rights,
                                            topicFilter = "output", maxAgeSeconds = 60)
    if entries.len > 0:
      task.updateStepStatus(step.id, Completed, entries[0].content)
    else:
      task.updateStepStatus(step.id, Failed, "No output from swarm")
      success = false
  else:
    # Non-swarm: execute directly via baseAgent's tool set
    let stepPrompt = step.description & "\n\n## Task Objective\n" & task.objective
    let response = await cap.baseAgent.run(stepPrompt)
    let reflection = generatePostStepReflection(step.description, response, "",
                                                success = true, retryCount = 0)
    cap.reflectionLog.history.add(reflection)
    let memId = cap.memoryBridge.store(reflection.hypothesis, "cognitive", "step",
                          tier = mtSession)
    if memId.len == 0:
      traceError("appliance", "memoryBridge.store failed for reflection")
    task.updateStepStatus(step.id, Completed, response)
  result = success

proc runTask*(cap: CognitiveAppliance; task: LongTermTask;
             onStepComplete: proc(stepIndex: int, taskId: string) = nil): Future[bool] {.async.} =
  ## Run all steps of a task.
  var consecutiveFailures = 0
  while task.status == Active:
    let nextIdx = task.getNextExecutableStepIndex()
    if nextIdx < 0:
      break
    let ok = await cap.runStep(task, nextIdx)
    if onStepComplete != nil:
      onStepComplete(nextIdx, task.id)
    if not ok:
      consecutiveFailures.inc
      if consecutiveFailures >= task.maxRetries:
        task.status = Failed
        break
    else:
      consecutiveFailures = 0
    task.createCheckpoint("")

  # Post-task reflection
  let taskReflection = generateTaskReflection(task)
  cap.reflectionLog.history.add(taskReflection)

  # Store in persistent memory
  let memId = cap.memoryBridge.store(taskReflection.hypothesis, "cognitive", "reflection",
                         tier = mtPersistent)
  if memId.len == 0:
    traceError("appliance", "memoryBridge.store failed for task reflection")

  # Save bridge
  cap.memoryBridge.savePersistent()


  return task.status == Completed or task.status == Active

proc askAndAnswer*(cap: CognitiveAppliance; rawObjective: string):
                  Future[tuple[context: string; answers: seq[tuple[q, a: string]]]] {.async.} =
  ## Questioning phase: probe the objective before decomposition.
  # Ambiguity heuristic: length of objective / number of verbs
  let words = rawObjective.splitWhitespace()
  let verbs = words.filterIt(it.toLowerAscii in @["build", "create", "design", "review",
                                                  "fix", "refactor", "add", "remove",
                                                  "optimize", "test", "debug"])
  let ambiguity = if verbs.len == 0: 0.9 elif words.len > 30: 0.7 else: 0.3

  if ambiguity >= cap.minAmbiguityToQuestion:
    let questions = generateQuestions(rawObjective, rawObjective, ambiguity, @[], @[])
    for q in questions:
      # Auto-answer trivial questions
      if q.purpose == ResolveAmbiguity and rawObjective.toLowerAscii.contains("speed"):
        cap.questionQueue.answerQuestion(q.id, "User mentioned speed; assume performance priority.", auto = true)
      elif q.purpose == ToolSelection:
        cap.questionQueue.answerQuestion(q.id, "Use tools if available; else delegate to specialist.", auto = true)
      else:
        cap.questionQueue.pending.add(q)

  # Build task after answering critical questions
  let context = cap.questionQueue.buildSelfAnsweredSummary()
  
  var answers: seq[tuple[q, a: string]]
  for q in cap.questionQueue.answered:
    if q.autoAnswered:
      answers.add((q: q.text, a: q.answer))

  result = (context, answers)

proc reflect*(cap: CognitiveAppliance; kind: ReflectionKind;
             trigger, observation, hypothesis, action: string) =
  ## Manual reflection entry.
  cap.reflectionLog.history.add(Reflection(
    kind: kind,
    timestamp: epochTime(),
    hypothesis: hypothesis,
    confidence: 0.5f32,
    outcome: 0.5f32
  ))

proc getCognitiveContext*(cap: CognitiveAppliance): string =
  ## Return a context blob to prepend before inference.
  var parts: seq[string] = @[]
  parts.add(generateInsight(cap.reflectionLog))
  parts.add(cap.questionQueue.buildQuestioningPrompt())
  parts.add("## Active Tasks")
  let active = cap.taskManager.getActiveTask()
  if active != nil:
    parts.add("- " & active.objective & " [" & $active.status & "]")
  parts.join("\n\n")

proc status*(cap: CognitiveAppliance): JsonNode =
  var agents = newJArray()
  if cap.enableSwarm and cap.orchestrator != nil:
    agents = cap.orchestrator.getSwarmSummary()["agents"]
  %*{
    "swarmEnabled": cap.enableSwarm,
    "activeTask": cap.taskManager.activeTaskId,
    "totalTasks": cap.taskManager.tasks.len,
    "pendingQuestions": cap.questionQueue.pending.len,
    "reflections": cap.reflectionLog.history.len,
    "swarmAgents": agents.len,
    "memoryEntries": cap.memoryBridge.entries.len
  }
