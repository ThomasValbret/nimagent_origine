##
## EXP-002 Lab — M6 Prospective Active (isolé)
## ================================================================

import std/[math, times, json, tables, strutils]

type
  ProspectiveGoal* = object
    description*: string
    triggerCondition*: string
    priority*: float
    deadline*: float      ## epochTime cible

  ProspectiveMemory* = object
    goals*: seq[ProspectiveGoal]

  MetaM7Lab* = object
    effortBudget*: float
    exploreExploitRatio*: float

# ─────────────────────────────────────────────────────────────────────────────
# Théorie T1 : Deadline pressure
# ─────────────────────────────────────────────────────────────────────────────

proc computeTemporalGradient*(goal: ProspectiveGoal; now: float): float =
  ## Retourne une pression négative croissante quand la deadline approche.
  ## Formule : -priority * max(0, 1 - (deadline - now) / horizon)
  ## horizon = 60s par défaut
  let horizon = 60.0
  let remaining = goal.deadline - now
  if remaining <= 0.0:
    result = -goal.priority * 1.0
  else:
    let ratio = min(remaining / horizon, 1.0)
    result = -goal.priority * (1.0 - ratio)

# ─────────────────────────────────────────────────────────────────────────────
# Théorie T2 : Backward chaining
# ─────────────────────────────────────────────────────────────────────────────

proc backwardChain*(goal: ProspectiveGoal): seq[ProspectiveGoal] =
  ## Génère des sous-goals prospectifs à partir d'un triggerCondition.
  ## Stratégie heuristique : parser la condition comme une séquence d'actions.
  result = @[]
  let cond = goal.triggerCondition.toLowerAscii()
  if "and" in cond:
    let parts = cond.split("and")
    var i = 0
    for p in parts:
      let sub = p.strip()
      if sub.len == 0: continue
      result.add(ProspectiveGoal(
        description: "Prerequisite " & $i & " for: " & goal.description,
        triggerCondition: sub,
        priority: goal.priority * 0.8,
        deadline: goal.deadline - (10.0 * (parts.len - i).float)
      ))
      i += 1
  elif "then" in cond:
    let parts = cond.split("then")
    var i = 0
    for p in parts:
      let sub = p.strip()
      if sub.len == 0: continue
      result.add(ProspectiveGoal(
        description: "Step " & $i & " for: " & goal.description,
        triggerCondition: sub,
        priority: goal.priority * (0.6 + 0.2 * i.float),
        deadline: goal.deadline - (15.0 * (parts.len - i - 1).float)
      ))
      i += 1
  else:
    ## Condition atomique → un seul sous-goal de préparation
    result.add(ProspectiveGoal(
      description: "Prepare for: " & goal.description,
      triggerCondition: "check_" & cond,
      priority: goal.priority * 0.5,
      deadline: goal.deadline - 20.0
    ))

# ─────────────────────────────────────────────────────────────────────────────
# Théorie T3 : Effort budget allocation
# ─────────────────────────────────────────────────────────────────────────────

proc allocateBudget*(budget: float; goals: seq[ProspectiveGoal]): seq[float] =
  ## Redistribue le budget proportionnellement aux priorités des goals actifs.
  ## Retourne une séquence de allocations, même indice que goals.
  if goals.len == 0:
    return @[]
  var totalPriority = 0.0
  for g in goals:
    totalPriority += g.priority
  if totalPriority <= 0.0:
    ## Répartition égale si aucune priorité
    let equal = budget / goals.len.float
    for i in 0..<goals.len:
      result.add(equal)
  else:
    for g in goals:
      result.add(budget * g.priority / totalPriority)

# ─────────────────────────────────────────────────────────────────────────────
# Helpers
# ─────────────────────────────────────────────────────────────────────────────

proc initProspectiveMemory*(): ProspectiveMemory =
  result.goals = @[]

proc addGoal*(m: var ProspectiveMemory; g: ProspectiveGoal) =
  m.goals.add(g)

proc getActiveGoals*(m: ProspectiveMemory; now: float): seq[ProspectiveGoal] =
  ## Retourne les goals dont la deadline n'est pas encore passée
  for g in m.goals:
    if g.deadline >= now:
      result.add(g)

proc mean(v: seq[float]): float =
  if v.len == 0: return 0.0
  var s = 0.0
  for x in v: s += x
  result = s / v.len.float

proc split*(s, sep: string): seq[string] =
  var i = 0
  var start = 0
  while i < s.len:
    if i + sep.len <= s.len and s[i..<i+sep.len] == sep:
      result.add(s[start..<i])
      i += sep.len
      start = i
    else:
      i += 1
  if start < s.len:
    result.add(s[start..^1])

proc getUrgencyStats*(m: ProspectiveMemory; now: float): JsonNode =
  var gradients: seq[float] = @[]
  for g in m.goals:
    gradients.add(computeTemporalGradient(g, now))
  result = %*{
    "goal_count": m.goals.len,
    "active_count": getActiveGoals(m, now).len,
    "mean_gradient": if gradients.len > 0: mean(gradients) else: 0.0
  }
