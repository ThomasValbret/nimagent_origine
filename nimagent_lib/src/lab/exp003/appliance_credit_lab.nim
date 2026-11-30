##
## EXP-003 Lab — Appliance Credit Assignment (isolé)
## ================================================================
##
## Théorie T1 : Après 3 succès avec dsTemplate, son score dépasse dsHeuristic.
## Théorie T2 : Le score converge vers le taux de réussite réel.
## Théorie T3 : selectBestStrategy choisit la meilleure stratégie >80% du temps.

import std/[math, tables, strutils]

type
  DecomposeStrategy* = enum
    dsHeuristic, dsTemplate

  StrategyScore* = object
    strategy*: DecomposeStrategy
    successes*: int
    failures*: int
    totalReward*: float
    avgReward*: float

  CreditTracker* = object
    scores*: Table[DecomposeStrategy, StrategyScore]
    history*: seq[tuple[strategy: DecomposeStrategy, reward: float]]

proc initCreditTracker*(): CreditTracker =
  result.scores = initTable[DecomposeStrategy, StrategyScore]()
  for s in DecomposeStrategy:
    result.scores[s] = StrategyScore(strategy: s, successes: 0, failures: 0,
                                     totalReward: 0.0, avgReward: 0.5)
  result.history = @[]

proc recordOutcome*(t: var CreditTracker; strategy: DecomposeStrategy;
                    success: bool; reward: float = 1.0) =
  ## Met à jour le score d'une stratégie après un résultat.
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
  ## Choisit la meilleure stratégie selon les scores.
  ## Tie-break : priorité à dsTemplate si objectif contient "build" ou "create".
  var best = dsHeuristic
  var bestScore = -Inf
  for s, score in t.scores:
    if score.avgReward > bestScore:
      bestScore = score.avgReward
      best = s
    elif score.avgReward == bestScore and s == dsTemplate:
      best = s
  # Priorité sémantique : objectifs de construction favorisent template
  if objective.toLowerAscii().contains("build") or
     objective.toLowerAscii().contains("create"):
    if t.scores[dsTemplate].avgReward >= t.scores[dsHeuristic].avgReward:
      best = dsTemplate
  result = best

proc getStrategyStats*(t: CreditTracker): Table[DecomposeStrategy, tuple[successRate: float, avgReward: float]] =
  for s, score in t.scores:
    let n = score.successes + score.failures
    let sr = if n > 0: score.successes.float / n.float else: 0.0
    result[s] = (successRate: sr, avgReward: score.avgReward)
