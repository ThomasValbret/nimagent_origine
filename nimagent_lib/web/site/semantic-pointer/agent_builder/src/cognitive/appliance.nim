## Cognitive Appliance
## Wraps an agent's loop with: long-horizon task decomposition, 
## structured reflection, targeted questioning, and swarm orchestration.

import ../utils/async_compat
import ../utils/json_compat
import ../agent
import questioning
import reflection
import long_term_task
import ./templates
import ../swarm/orchestrator
import ../swarm/memory_bridge
import ../swarm/bus

import std/[json, strutils, times, sequtils, tables]

type
  DecomposePolicy* = object
    ## Thresholds for automatic strategy selection.
    maxWordsForHeuristic*: int   ## ≤ this many words → heuristic (default 5)
    minScoreForTemplate*: int    ## template match score ≥ this → template (default 8)
    allowLLM*: bool              ## can auto-select LLM? (default false)
    maxWordsForLLM*: int         ## > this many words + no template match → LLM if allowLLM (default 15)

  DecomposeStrategy* = enum
    dsAuto        ## Automatic strategy selection based on objective and policy
    dsHeuristic   ## Pattern-based keyword matching (zero cost)
    dsTemplate    ## Match predefined templates, fallback to heuristic
    dsLLM         ## Delegate planning to LLM (not yet implemented)

  CognitiveAppliance* = ref object
    baseAgent*: Agent
    taskManager*: TaskManager
    reflectionLog*: ReflectionLog
    questionQueue*: QuestionQueue
    orchestrator*: Orchestrator
    memoryBridge*: MemoryBridge
    enableSwarm*: bool
    maxReflectionsPerCycle*: int
    maxQuestionsPerCycle*: int
    minAmbiguityToQuestion*: float
    decomposeStrategy*: DecomposeStrategy
    decomposePolicy*: DecomposePolicy
    templates*: seq[TaskTemplate]

proc defaultDecomposePolicy*(): DecomposePolicy =
  ## Default thresholds for automatic strategy selection.
  DecomposePolicy(
    maxWordsForHeuristic: 5,
    minScoreForTemplate: 8,
    allowLLM: false,
    maxWordsForLLM: 15
  )

proc autoDecomposeStrategy*(cap: CognitiveAppliance; objective: string): DecomposeStrategy =
  ## Automatically selects the best decomposition strategy.
  let words = objective.splitWhitespace().len
  var bestScore = 0
  for t in cap.templates:
    let s = scoreTemplateMatch(objective, t)
    if s > bestScore: bestScore = s

  if bestScore >= cap.decomposePolicy.minScoreForTemplate:
    return dsTemplate
  if words <= cap.decomposePolicy.maxWordsForHeuristic:
    return dsHeuristic
  if cap.decomposePolicy.allowLLM and words > cap.decomposePolicy.maxWordsForLLM:
    return dsLLM
  return dsHeuristic

proc newCognitiveAppliance*(agent: Agent; enableSwarm: bool = false;
                           maxReflections: int = 3;
                           maxQuestions: int = 5;
                           ambiguityThreshold: float = 0.4): CognitiveAppliance =
  let memBridge = newMemoryBridge(".nimagent_memory_bridge.json")
  memBridge.loadPersistent()
  result = CognitiveAppliance(
    baseAgent: agent,
    taskManager: newTaskManager(),
    reflectionLog: newReflectionLog(),
    questionQueue: newQuestionQueue(),
    memoryBridge: memBridge,
    enableSwarm: enableSwarm,
    maxReflectionsPerCycle: maxReflections,
    maxQuestionsPerCycle: maxQuestions,
    minAmbiguityToQuestion: ambiguityThreshold,
    decomposeStrategy: dsAuto,
    decomposePolicy: defaultDecomposePolicy(),
    templates: defaultTemplates()
  )
  if enableSwarm:
    result.orchestrator = newOrchestrator(memBridge = result.memoryBridge)

proc decompose*(cap: CognitiveAppliance; objective, context: string): LongTermTask =
  ## Break a high-level goal into task steps.
  ## Strategy is selected by `decomposeStrategy` (auto by default).
  let task = newLongTermTask(objective, context, cap.baseAgent.name)

  let strategy = if cap.decomposeStrategy == dsAuto:
                   autoDecomposeStrategy(cap, objective)
                 else:
                   cap.decomposeStrategy

  case strategy:
  of dsHeuristic:
    # --- Heuristic decomposition ---
    # Pattern-based splitting. Zero cost, no external dependencies.
    if objective.toLowerAscii.contains("build") or objective.toLowerAscii.contains("create"):
      task.addStep("Research requirements and existing code", @[])
      task.addStep("Design architecture", @[task.steps[0].id])
      task.addStep("Implement core components", @[task.steps[1].id])
      task.addStep("Write tests", @[task.steps[2].id])
      task.addStep("Review and refine", @[task.steps[3].id])
      task.addStep("Integration and validation", @[task.steps[4].id])
    elif objective.toLowerAscii.contains("review") or objective.toLowerAscii.contains("audit"):
      task.addStep("Gather code under review", @[])
      task.addStep("Identify patterns and anomalies", @[task.steps[0].id])
      task.addStep("Evaluate against standards", @[task.steps[1].id])
      task.addStep("Write findings report", @[task.steps[2].id])
    else:
      # Default: ask a question to clarify, then split into 2-4 steps
      task.addStep("Clarify objective" & (if context.len > 0: " using provided context" else: ""), @[])
      task.addStep("Execute primary task", @[task.steps[0].id])
      task.addStep("Validate result", @[task.steps[1].id])

  of dsTemplate:
    let tmpl = matchTemplate(objective, cap.templates)
    if not tmpl.isEmpty():
      for stepTmpl in tmpl.steps:
        var depIds: seq[string] = @[]
        for depIdx in stepTmpl.dependsOn:
          if depIdx >= 0 and depIdx < task.steps.len:
            depIds.add(task.steps[depIdx].id)
        task.addStep(stepTmpl.description, depIds)
    else:
      echo "[COGNITIVE] No template matched for: " & objective & ". Falling back to heuristic."
      task.addStep("Clarify objective" & (if context.len > 0: " using provided context" else: ""), @[])
      task.addStep("Execute primary task", @[task.steps[0].id])
      task.addStep("Validate result", @[task.steps[1].id])

  of dsAuto:
    ## dsAuto is resolved before the case; this branch is unreachable.
    raise newException(AssertionError, "dsAuto should have been resolved by autoDecomposeStrategy")

  of dsLLM:
    raise newException(ValueError, "LLM decomposition not yet implemented")

  task.status = Active
  cap.taskManager.registerTask(task)
  result = task

proc runStep*(cap: CognitiveAppliance; task: LongTermTask;
             stepIndex: int): Future[bool] {.async.} =
  ## Execute a single step, possibly via orchestrator if swarm enabled.
  if stepIndex < 0 or stepIndex >= task.steps.len:
    return false
  let step = task.steps[stepIndex]
  task.currentStepIndex = stepIndex
  discard cap.memoryBridge.store("Executing step: " & step.id, "cognitive", "plan",
                         tier = mtEphemeral, ttlSeconds = 60)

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
    cap.reflectionLog.add(reflection)
    discard cap.memoryBridge.store(reflection.observation, "cognitive", "step",
                          tier = mtSession)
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
  cap.reflectionLog.add(taskReflection)

  # Store in persistent memory
  discard cap.memoryBridge.store(taskReflection.observation, "cognitive", "reflection",
                         tier = mtPersistent)

  # Save bridge
  cap.memoryBridge.savePersistent()

  return task.status == Completed or task.status == Active

proc askAndAnswer*(cap: CognitiveAppliance; rawObjective: string):
                  Future[tuple[task: LongTermTask; answers: seq[tuple[q, a: string]]]] {.async.} =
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
  let task = cap.decompose(rawObjective, context)

  var answers: seq[tuple[q, a: string]]
  for q in cap.questionQueue.answered:
    if q.autoAnswered:
      answers.add((q: q.text, a: q.answer))

  result = (task, answers)

proc reflect*(cap: CognitiveAppliance; kind: ReflectionKind;
             trigger, observation, hypothesis, action: string) =
  ## Manual reflection entry.
  cap.reflectionLog.add(Reflection(
    kind: kind,
    timestamp: getTime(),
    trigger: trigger,
    observation: observation,
    hypothesis: hypothesis,
    action: action,
    confidence: 0.5,
    references: @[]
  ))

proc getCognitiveContext*(cap: CognitiveAppliance): string =
  ## Return a context blob to prepend before inference.
  var parts: seq[string] = @[]
  parts.add(cap.reflectionLog.buildContextSummary())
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
    "reflections": cap.reflectionLog.reflections.len,
    "swarmAgents": agents.len,
    "memoryEntries": cap.memoryBridge.entries.len
  }
