## Mission Planner (Plan-and-Execute Architecture)
## ===============================================
## Implémente le pattern state-of-the-art "Plan-and-Execute" / "Deep Agent" (2024-2025).
## Sépare strictement la réflexion globale (Planner) de l'action (Executor).
## Intègre une boucle de replanification (Replanner) basée sur le feedback (Closed-loop)
## pour éviter la propagation d'erreurs dans les tâches à long horizon.
## Intègre le CreditTracker (EXP-003) pour choisir dynamiquement entre Heuristique, Template et LLM.

import std/[json, strutils, asyncdispatch, times, sequtils, tables, math]
import ../agent
import ../messages
import ./long_term_task
import ./templates
import ../utils/json_compat
import ../runtime/trace

# ─── Types & Configuration ───

type
  DecomposePolicy* = object
    maxWordsForHeuristic*: int
    minScoreForTemplate*: int
    allowLLM*: bool
    maxWordsForLLM*: int

  DecomposeStrategy* = enum
    dsAuto
    dsHeuristic
    dsTemplate
    dsLLM

  StrategyScore* = object
    strategy*: DecomposeStrategy
    successes*: int
    failures*: int
    totalReward*: float
    avgReward*: float

  CreditTracker* = object
    scores*: Table[DecomposeStrategy, StrategyScore]
    history*: seq[tuple[strategy: DecomposeStrategy, reward: float]]

  MissionPlanner* = ref object
    creditTracker*: CreditTracker
    decomposePolicy*: DecomposePolicy
    decomposeStrategy*: DecomposeStrategy
    templates*: seq[TaskTemplate]

# ─── Credit Tracker (EXP-003) ───

proc initCreditTracker*(): CreditTracker =
  result.scores = initTable[DecomposeStrategy, StrategyScore]()
  for s in DecomposeStrategy:
    result.scores[s] = StrategyScore(strategy: s, successes: 0, failures: 0,
                                     totalReward: 0.0, avgReward: 0.5)
  result.history = @[]

proc recordOutcome*(t: var CreditTracker; strategy: DecomposeStrategy;
                    success: bool; reward: float = 1.0) =
  var score = t.scores[strategy]
  if success:
    score.successes += 1
  else:
    score.failures += 1
  score.totalReward += reward
  let n = score.successes + score.failures
  score.avgReward = if n > 0: score.totalReward / n.float else: 0.5
  t.scores[strategy] = score
  t.history.add((strategy: strategy, reward: reward))

proc selectBestStrategy*(t: CreditTracker; objective: string): DecomposeStrategy =
  var best = dsHeuristic
  var bestScore = -Inf
  for s, score in t.scores:
    if score.avgReward > bestScore:
      bestScore = score.avgReward
      best = s
    elif score.avgReward == bestScore and s == dsTemplate:
      best = s
  if objective.toLowerAscii().contains("build") or
     objective.toLowerAscii().contains("create"):
    if t.scores[dsTemplate].avgReward >= t.scores[dsHeuristic].avgReward:
      best = dsTemplate
  result = best

proc defaultDecomposePolicy*(): DecomposePolicy =
  DecomposePolicy(
    maxWordsForHeuristic: 5,
    minScoreForTemplate: 8,
    allowLLM: true,   # We enable LLM by default now for DeepAgent!
    maxWordsForLLM: 0 # Force LLM whenever heuristic/template fails
  )

proc newMissionPlanner*(): MissionPlanner =
  MissionPlanner(
    creditTracker: initCreditTracker(),
    decomposePolicy: defaultDecomposePolicy(),
    decomposeStrategy: dsAuto,
    templates: defaultTemplates()
  )

proc autoDecomposeStrategy*(planner: MissionPlanner; objective: string): DecomposeStrategy =
  let words = objective.splitWhitespace().len
  var bestScore = 0
  for t in planner.templates:
    let s = scoreTemplateMatch(objective, t)
    if s > bestScore: bestScore = s

  if planner.creditTracker.history.len > 0:
    let best = selectBestStrategy(planner.creditTracker, objective)
    if best == dsTemplate and bestScore >= planner.decomposePolicy.minScoreForTemplate:
      return dsTemplate
    elif best == dsHeuristic:
      return dsHeuristic
    elif best == dsLLM and planner.decomposePolicy.allowLLM:
      return dsLLM

  if bestScore >= planner.decomposePolicy.minScoreForTemplate:
    return dsTemplate
  if words <= planner.decomposePolicy.maxWordsForHeuristic:
    return dsHeuristic
  if planner.decomposePolicy.allowLLM:
    return dsLLM
  return dsHeuristic

# ─── Prompts LLM ───

const PlannerSystemPrompt = """
You are the MISSION PLANNER for a highly autonomous Deep Agent system.
Your goal is to break down the user's objective into a structured, linear sequence of actionable steps.
Follow these rules strictly:
1. Keep the plan linear. Do not use complex nested branches.
2. Each step must be explicitly actionable by an AI agent using system tools.
3. Be precise but don't over-engineer. (Usually 3 to 10 steps).
4. Do NOT output Markdown. Output EXCLUSIVELY a JSON array of strings representing the descriptions of each step.
"""

const ReplannerSystemPrompt = """
You are the REPLANNER for an autonomous agent.
The agent is currently executing a long-horizon plan.
You will receive the ORIGINAL OBJECTIVE, the CURRENT PLAN (with statuses), and the OBSERVATION/RESULT of the last executed step.

Your job is to decide the next move based on the execution reality:
- If the step succeeded and the rest of the plan is valid: output "continue".
- If the step failed OR revealed new information requiring a change of strategy: output "replan" and provide the new remaining steps.
- If the objective is fundamentally complete: output "complete".

Output EXCLUSIVELY a JSON object matching this schema (no markdown, no backticks):
{
  "action": "continue" | "replan" | "complete",
  "reasoning": "Short explanation of your decision",
  "new_pending_steps": ["new step A", "new step B"] // ONLY if action == "replan"
}
"""

# ─── LLM Planners ───

proc generatePlanLLM*(agent: Agent, objective: string, context: string = ""): Future[seq[TaskStep]] {.async.} =
  traceInfo(agent.name, "Generating deep plan for objective: " & objective)
  var msgs: seq[Message] = @[
    Message(role: System, content: PlannerSystemPrompt)
  ]
  let userMsg = if context.len > 0:
    "OBJECTIVE:\n" & objective & "\n\nCONTEXT:\n" & context
  else:
    "OBJECTIVE:\n" & objective
  msgs.add(Message(role: User, content: userMsg))
  
  try:
    let response = await agent.provider.generate(msgs, forceJson = true)
    let cleanJson = response.content.replace("```json", "").replace("```", "").strip()
    let parsed = parseJson(cleanJson)
    
    var steps: seq[TaskStep] = @[]
    if parsed.kind == JArray:
      for i, node in parsed.elems:
        steps.add(TaskStep(
          id: $getTime().toUnix() & "_" & $i,
          description: node.getStr(),
          status: Idle,
          dependsOn: if i > 0: @[steps[i-1].id] else: @[],
          output: "",
          toolUsed: "",
          retriesRemaining: 3,
          createdAt: getTime(),
          tags: @["auto-planned"],
          timeoutMinutes: 0
        ))
      traceInfo(agent.name, "Generated " & $steps.len & " steps via LLM.")
      return steps
    else:
      traceError(agent.name, "Planner generated invalid JSON array format.")
      return @[]
  except CatchableError as e:
    traceError(agent.name, "Planner inference failed: " & e.msg)
    return @[]

proc replan*(agent: Agent, task: LongTermTask, lastStepIndex: int, lastObservation: string): Future[bool] {.async.} =
  traceInfo(agent.name, "Replanning evaluation for task: " & task.objective)
  var planState = "CURRENT PLAN STATE:\n"
  for i, s in task.steps:
    let flag = if i == lastStepIndex: " [JUST EXECUTED]" else: ""
    planState &= "- Step " & $i & " (" & $s.status & ")" & flag & ": " & s.description & "\n"
    
  let prompt = "OBJECTIVE:\n" & task.objective & "\n\n" &
               planState & "\n" &
               "OBSERVATION/RESULT FROM LAST STEP:\n" & lastObservation
               
  var msgs: seq[Message] = @[
    Message(role: System, content: ReplannerSystemPrompt),
    Message(role: User, content: prompt)
  ]
  try:
    let response = await agent.provider.generate(msgs, forceJson = true)
    let cleanJson = response.content.replace("```json", "").replace("```", "").strip()
    let parsed = parseJson(cleanJson)
    
    let action = parsed{"action"}.getStr("continue")
    let reasoning = parsed{"reasoning"}.getStr("No reasoning provided")
    
    traceInfo(agent.name, "Replanner decision: " & action & " (" & reasoning & ")")
    
    if action == "complete":
      task.status = Completed
      return true
    elif action == "replan":
      let newStepsNode = parsed{"new_pending_steps"}
      if newStepsNode != nil and newStepsNode.kind == JArray:
        var keptSteps: seq[TaskStep] = @[]
        for s in task.steps:
          if s.status in [Completed, Failed, Skipped]:
            keptSteps.add(s)
            
        var newSteps: seq[TaskStep] = @[]
        let baseId = $getTime().toUnix()
        for i, node in newStepsNode.elems:
          newSteps.add(TaskStep(
            id: baseId & "_replan_" & $i,
            description: node.getStr(),
            status: Idle,
            dependsOn: if newSteps.len > 0: @[newSteps[^1].id] 
                       elif keptSteps.len > 0: @[keptSteps[^1].id] 
                       else: @[],
            output: "",
            toolUsed: "",
            retriesRemaining: task.maxRetries,
            createdAt: getTime(),
            tags: @["replanned"],
            timeoutMinutes: 0
          ))
        task.steps = keptSteps & newSteps
        return true
    return false
  except CatchableError as e:
    traceError(agent.name, "Replanner inference failed: " & e.msg)
    return false

# ─── Orchestrateur de Planification ───

proc generatePlan*(planner: MissionPlanner; agent: Agent; objective, context: string): Future[seq[TaskStep]] {.async.} =
  ## Crée un plan en choisissant la meilleure stratégie (LLM, Template, Heuristique).
  let strategy = if planner.decomposeStrategy == dsAuto:
                   planner.autoDecomposeStrategy(objective)
                 else:
                   planner.decomposeStrategy
                   
  traceInfo(agent.name, "Planning strategy selected: " & $strategy)

  case strategy:
  of dsHeuristic:
    var steps: seq[TaskStep] = @[]
    if objective.toLowerAscii.contains("build") or objective.toLowerAscii.contains("create"):
      steps.add(TaskStep(id: "h1", description: "Research requirements and existing code", status: Idle, dependsOn: @[], retriesRemaining: 3))
      steps.add(TaskStep(id: "h2", description: "Design architecture", status: Idle, dependsOn: @["h1"], retriesRemaining: 3))
      steps.add(TaskStep(id: "h3", description: "Implement core components", status: Idle, dependsOn: @["h2"], retriesRemaining: 3))
      steps.add(TaskStep(id: "h4", description: "Write tests", status: Idle, dependsOn: @["h3"], retriesRemaining: 3))
    elif objective.toLowerAscii.contains("review") or objective.toLowerAscii.contains("audit"):
      steps.add(TaskStep(id: "h1", description: "Gather code under review", status: Idle, dependsOn: @[], retriesRemaining: 3))
      steps.add(TaskStep(id: "h2", description: "Identify patterns and anomalies", status: Idle, dependsOn: @["h1"], retriesRemaining: 3))
      steps.add(TaskStep(id: "h3", description: "Evaluate against standards", status: Idle, dependsOn: @["h2"], retriesRemaining: 3))
      steps.add(TaskStep(id: "h4", description: "Write findings report", status: Idle, dependsOn: @["h3"], retriesRemaining: 3))
    else:
      steps.add(TaskStep(id: "h1", description: "Clarify objective", status: Idle, dependsOn: @[], retriesRemaining: 3))
      steps.add(TaskStep(id: "h2", description: "Execute primary task", status: Idle, dependsOn: @["h1"], retriesRemaining: 3))
      steps.add(TaskStep(id: "h3", description: "Validate result", status: Idle, dependsOn: @["h2"], retriesRemaining: 3))
    return steps

  of dsTemplate:
    let tmpl = matchTemplate(objective, planner.templates)
    var steps: seq[TaskStep] = @[]
    if not tmpl.isEmpty():
      for i, stepTmpl in tmpl.steps:
        var depIds: seq[string] = @[]
        for depIdx in stepTmpl.dependsOn:
          if depIdx >= 0 and depIdx < i:
            depIds.add(steps[depIdx].id)
        steps.add(TaskStep(id: "t" & $i, description: stepTmpl.description, status: Idle, dependsOn: depIds, retriesRemaining: 3))
      return steps
    else:
      traceInfo(agent.name, "No template matched, falling back to LLM.")
      return await generatePlanLLM(agent, objective, context)

  of dsAuto:
    raise newException(AssertionError, "Unreachable code")

  of dsLLM:
    return await generatePlanLLM(agent, objective, context)
