import std/[random, times, math, strutils, json]
import ../reflexive/harness_types

type
  MemoryLevel* = enum
    mlWorking, mlEpisodic, mlSemantic, mlProcedural, mlProspective

  WMItem* = object
    content*: seq[float32]
    timestamp*: float64
    accessCount*: int
    bindingType*: int

  WorkingMemory* = object
    slots*: array[9, WMItem]
    decayRate*: float32
    rehearsalRate*: float32
    nextSlot*: int

  M6EpisodicEntry* = object
    who*: string
    what*: seq[float32]
    where*: tuple[x, y: float32]
    timestamp*: float64
    valence*: float32

  EpisodicMemory* = object
    entries*: seq[M6EpisodicEntry]
    maxEntries*: int

  SemanticNode* = object
    id*: int
    label*: string
    embedding*: seq[float32]
    activation*: float32

  SemanticMemory* = object
    nodes*: seq[SemanticNode]
    edges*: seq[(int, int, float32)]

  ProspectiveGoal* = object
    description*: string
    triggerCondition*: string
    priority*: float32
    deadline*: float64

  ProspectiveMemory* = object
    goals*: seq[ProspectiveGoal]

  MemoryM6* = object
    working*: WorkingMemory
    episodic*: EpisodicMemory
    semantic*: SemanticMemory
    procedural*: seq[proc()]
    prospective*: ProspectiveMemory
    levelsActive*: set[MemoryLevel]

proc newWorkingMemory*(): WorkingMemory =
  result.decayRate = 0.1f32
  result.rehearsalRate = 0.2f32
  result.nextSlot = 0
  for i in 0..<9:
    result.slots[i].timestamp = 0.0

proc maintain*(wm: var WorkingMemory) =
  for i in 0..<9:
    if wm.slots[i].content.len > 0:
      wm.slots[i].timestamp -= 0.1

proc newMemoryM6*(): MemoryM6 =
  result.working = newWorkingMemory()
  result.episodic = EpisodicMemory(entries: @[], maxEntries: 1000)
  result.semantic = SemanticMemory(nodes: @[], edges: @[])
  result.prospective = ProspectiveMemory(goals: @[])
  result.procedural = @[]
  result.levelsActive = {mlWorking, mlEpisodic, mlProspective}

proc storeEpisodic*(m: var MemoryM6, who: string, what: seq[float32], where: tuple[x, y: float32], valence: float32) =
  let entry = M6EpisodicEntry(
    who: who,
    what: what,
    where: where,
    timestamp: epochTime(),
    valence: valence
  )
  if m.episodic.entries.len >= m.episodic.maxEntries:
    if m.episodic.entries.len > 0:
      m.episodic.entries.delete(0)
  m.episodic.entries.add(entry)

proc initProspectiveMemory*(): ProspectiveMemory =
  result.goals = @[]

proc addGoal*(m: var ProspectiveMemory; g: ProspectiveGoal) =
  m.goals.add(g)

proc getActiveGoals*(m: ProspectiveMemory; now: float64): seq[ProspectiveGoal] =
  for g in m.goals:
    if g.deadline >= now:
      result.add(g)

proc computeTemporalGradient*(goal: ProspectiveGoal; now: float64): float =
  ## Retourne une pression négative croissante quand la deadline approche.
  let horizon = 60.0
  let remaining = goal.deadline - now
  if remaining <= 0.0:
    result = -goal.priority.float * 1.0
  else:
    let ratio = min(remaining / horizon, 1.0)
    result = -goal.priority.float * (1.0 - ratio)

proc backwardChain*(goal: ProspectiveGoal): seq[ProspectiveGoal] =
  ## Génère des sous-goals prospectifs à partir d'un triggerCondition.
  result = @[]
  let cond = goal.triggerCondition.toLowerAscii()
  if " and " in cond:
    let parts = cond.split(" and ")
    var i = 0
    for p in parts:
      let sub = p.strip()
      if sub.len == 0: continue
      result.add(ProspectiveGoal(
        description: "Prerequisite " & $i & " for: " & goal.description,
        triggerCondition: sub,
        priority: goal.priority * 0.8f32,
        deadline: goal.deadline - (10.0 * (parts.len - i).float64)
      ))
      i += 1
  elif " then " in cond:
    let parts = cond.split(" then ")
    var i = 0
    for p in parts:
      let sub = p.strip()
      if sub.len == 0: continue
      result.add(ProspectiveGoal(
        description: "Step " & $i & " for: " & goal.description,
        triggerCondition: sub,
        priority: goal.priority * (0.6f32 + 0.2f32 * i.float32),
        deadline: goal.deadline - (15.0 * (parts.len - i - 1).float64)
      ))
      i += 1
  else:
    result.add(ProspectiveGoal(
      description: "Prepare for: " & goal.description,
      triggerCondition: "check_" & cond,
      priority: goal.priority * 0.5f32,
      deadline: goal.deadline - 20.0
    ))

proc allocateBudget*(budget: float; goals: seq[ProspectiveGoal]): seq[float] =
  ## Redistribue le budget proportionnellement aux priorités des goals actifs.
  if goals.len == 0:
    return @[]
  var totalPriority = 0.0f32
  for g in goals:
    totalPriority += g.priority
  if totalPriority <= 0.0f32:
    let equal = budget / goals.len.float
    for i in 0..<goals.len:
      result.add(equal)
  else:
    for g in goals:
      result.add(budget * g.priority.float / totalPriority.float)

proc getUrgencyStats*(m: ProspectiveMemory; now: float64): JsonNode =
  var gradients: seq[float] = @[]
  for g in m.goals:
    gradients.add(computeTemporalGradient(g, now))
  var sum = 0.0
  for g in gradients:
    sum += g
  let meanGradient = if gradients.len > 0: sum / gradients.len.float else: 0.0
  result = %*{
    "goal_count": m.goals.len,
    "active_count": getActiveGoals(m, now).len,
    "mean_gradient": meanGradient
  }
