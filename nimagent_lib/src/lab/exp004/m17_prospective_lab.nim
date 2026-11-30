## STATUS: PROTOTYPE — Implémentation incomplète / stub
##
## EXP-004 Lab — M17 Prospective World Model (isolé)
## ================================================================
##
## Théorie T1 : Trajectoire vers goal valide → valeur prédite > 0.5.
## Théorie T2 : Trajectoire vers obstacle → valeur prédite < 0.
## Théorie T3 : Erreur de simulation N-pas < 0.1 vs réalité.

import std/[math, tables, json, sequtils, random]

type
  WorldNode* = object
    id*: string
    reward*: float
    obstacle*: bool

  WorldEdge* = object
    fromId*: string
    toId*: string
    prob*: float

  WorldGraph* = object
    nodes*: Table[string, WorldNode]
    edges*: seq[WorldEdge]

  Trajectory* = object
    nodes*: seq[string]
    totalReward*: float
    length*: int

  M5Stub* = object
    ## Stub minimal de M5 pour évaluation de trajectoires
    weights*: seq[float]

proc initWorldGraph*(): WorldGraph =
  result.nodes = initTable[string, WorldNode]()
  result.edges = @[]

proc addNode*(g: var WorldGraph; id: string; reward: float; obstacle: bool = false) =
  g.nodes[id] = WorldNode(id: id, reward: reward, obstacle: obstacle)

proc addEdge*(g: var WorldGraph; fromId, toId: string; prob: float = 1.0) =
  g.edges.add(WorldEdge(fromId: fromId, toId: toId, prob: prob))

proc simulateTrajectory*(g: WorldGraph; startId: string; maxSteps: int = 5): Trajectory =
  ## Simule une trajectoire aléatoire dans le graphe (prospectif).
  result.nodes = @[startId]
  result.totalReward = g.nodes[startId].reward
  var current = startId
  for _ in 1..<maxSteps:
    var candidates: seq[string] = @[]
    var probs: seq[float] = @[]
    for e in g.edges:
      if e.fromId == current:
        candidates.add(e.toId)
        probs.add(e.prob)
    if candidates.len == 0:
      break
    # Choix pondéré par probabilité
    var r = rand(1.0)
    var cumsum = 0.0
    var chosen = candidates[0]
    for i in 0..<candidates.len:
      cumsum += probs[i]
      if r <= cumsum:
        chosen = candidates[i]
        break
    result.nodes.add(chosen)
    result.totalReward += g.nodes[chosen].reward
    if g.nodes[chosen].obstacle:
      break
    current = chosen
  result.length = result.nodes.len

proc evaluateTrajectory*(m5: M5Stub; g: WorldGraph; traj: Trajectory): float =
  ## Évalue une trajectoire simulée (stub M5).
  ## Formule simplifiée : valeur = reward cumulé / horizon, moins pénalité obstacle.
  let horizon = 10.0
  let raw = traj.totalReward / horizon
  var obstaclePenalty = 0.0
  for nid in traj.nodes:
    if g.nodes.hasKey(nid) and g.nodes[nid].obstacle:
      obstaclePenalty = -0.5
      break
  result = tanh(raw + obstaclePenalty)  # Normalisé [-1, 1]

proc initM5Stub*(dim: int = 4): M5Stub =
  result.weights = newSeq[float](dim)
  for i in 0..<dim:
    result.weights[i] = rand(1.0) - 0.5
