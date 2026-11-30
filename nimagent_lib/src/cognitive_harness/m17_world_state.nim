#
## M17: État du Monde (World State) + RNN Hybride
## ================================================
##
## Module hybride combinant:
##   - État explicite du monde (facts, relations, objets)
##   - RNN pour séquentialité et prédiction temporelle
##   - Intégration avec M2 (réseau réservoir) pour mémoire à long terme
##
## Architecture:
##   World Graph (structure) + RNN (dynamique) → Hybrid State
##

import std/[tables, json, math, sequtils, hashes, sets, times, random, algorithm]
import harness_types

type
  ## ═══════════════════════════════════════════════════════════════════════════
  ## ÉTAT DU MONDE EXPLICITE (Knowledge Graph)
  ## ═══════════════════════════════════════════════════════════════════════════

  WorldEntity* = object
    ## Entité dans le monde (objet, agent, concept)
    id*: string
    etype*: EntityType
    properties*: Table[string, JsonNode]
    created_at*: float
    last_updated*: float
    confidence*: float          ## Certitude existence (0-1)

  EntityType* = enum
    etObject      ## Objet physique
    etAgent       ## Agent autonome
    etLocation    ## Lieu
    etConcept     ## Concept abstrait
    etEvent       ## Événement temporel
    etRelation    ## Relation entre entités

  WorldRelation* = object
    ## Relation entre entités (triplet)
    id*: string
    source_id*: string
    relation_type*: string
    target_id*: string
    strength*: float           ## Force relation (0-1)
    temporal*: bool            ## Relation temporelle ?
    valid_from*: float
    valid_until*: float

  WorldGraph* = object
    ## Graphe d'état du monde
    entities*: Table[string, WorldEntity]
    relations*: Table[string, WorldRelation]
    entity_by_type*: Table[EntityType, seq[string]]
    relation_index*: Table[string, seq[string]]  ## source_id → relations

  ## ═══════════════════════════════════════════════════════════════════════════
  ## RNN POUR SÉQUENTIALITÉ
  ## ═══════════════════════════════════════════════════════════════════════════

  RNNCell* = object
    ## Cellule RNN standard (Elman)
    input_dim*: int
    hidden_dim*: int
    Wh*: seq[seq[float]]       ## Poids hidden → hidden
    Wx*: seq[seq[float]]       ## Poids input → hidden
    b*: seq[float]             ## Biais

  RNNState* = object
    ## État caché RNN
    h*: seq[float]             ## État caché courant
    h_prev*: seq[float]        ## État précédent

  LSTMCell* = object
    ## Cellule LSTM (Long Short-Term Memory)
    input_dim*: int
    hidden_dim*: int
    Wi*, Wf*, Wo*, Wg*: seq[seq[float]]  ## Poids gates
    bi*, bf*, bo*, bg*: seq[float]       ## Biais gates

  LSTMState* = object
    ## État LSTM
    h*: seq[float]             ## Hidden state
    c*: seq[float]             ## Cell state (mémoire)

  ## ═══════════════════════════════════════════════════════════════════════════
  ## HYBRIDE: World + RNN + M2
  ## ═══════════════════════════════════════════════════════════════════════════

  TemporalMemory* = object
    ## Mémoire temporelle explicite
    events*: seq[tuple[timestamp: float, entity_id: string, action: string]]
    max_events*: int
    decay_factor*: float       ## Oubli temporel

  HybridState* = object
    ## État hybride complet
    world*: WorldGraph         ## État explicite du monde
    rnn*: RNNState             ## Mémoire RNN (court terme)
    lstm*: LSTMState           ## Mémoire LSTM (long terme)
    temporal*: TemporalMemory  ## Historique temporel
    m2_reservoir*: seq[float]  ## Connexion avec M2

  HybridPrediction* = object
    ## Prédiction hybride (World + RNN)
    predicted_entities*: seq[WorldEntity]
    predicted_relations*: seq[WorldRelation]
    confidence*: float
    time_horizon*: float       ## Horizon prédiction (sec)
    certainty_trajectory*: seq[float]  ## Confiance future

  M17WorldState* = object
    ## Module M17 complet
    enabled*: bool
    state*: HybridState
    rnn_cell*: RNNCell
    lstm_cell*: LSTMCell
    learning_rate*: float
    prediction_horizon*: int   ## Pas de temps prédiction

  ## ═══════════════════════════════════════════════════════════════════════════
  ## OPÉRATIONS SUR WORLD GRAPH
  ## ═══════════════════════════════════════════════════════════════════════════

  QueryPattern* = object
    ## Pattern de requête sur le monde
    entity_type*: EntityType
    property_filters*: Table[string, JsonNode]
    relation_path*: seq[string]  ## Chemin de relations
    temporal_constraint*: tuple[t_start, t_end: float]

# ═══════════════════════════════════════════════════════════════════════════════
# CONSTRUCTEURS
# ═══════════════════════════════════════════════════════════════════════════════

proc initWorldEntity*(id: string, etype: EntityType, confidence: float = 1.0): WorldEntity =
  result.id = id
  result.etype = etype
  result.properties = initTable[string, JsonNode]()
  result.created_at = epochTime()
  result.last_updated = result.created_at
  result.confidence = confidence

proc initWorldGraph*(): WorldGraph =
  result.entities = initTable[string, WorldEntity]()
  result.relations = initTable[string, WorldRelation]()
  result.entity_by_type = initTable[EntityType, seq[string]]()
  result.relation_index = initTable[string, seq[string]]()

proc initRNNCell*(input_dim, hidden_dim: int): RNNCell =
  ## Initialise cellule RNN avec poids aléatoires
  result.input_dim = input_dim
  result.hidden_dim = hidden_dim

  # Initialisation Xavier
  let scale = sqrt(2.0 / (input_dim + hidden_dim).float)

  result.Wh = newSeq[seq[float]](hidden_dim)
  result.Wx = newSeq[seq[float]](hidden_dim)
  result.b = newSeq[float](hidden_dim)

  for i in 0..<hidden_dim:
    result.Wh[i] = newSeq[float](hidden_dim)
    result.Wx[i] = newSeq[float](input_dim)
    result.b[i] = 0.0

    for j in 0..<hidden_dim:
      result.Wh[i][j] = gauss(0.0, scale)
    for j in 0..<input_dim:
      result.Wx[i][j] = gauss(0.0, scale)

proc initRNNState*(cell: RNNCell): RNNState =
  ## Initialise état RNN
  result.h = newSeq[float](cell.hidden_dim)
  result.h_prev = newSeq[float](cell.hidden_dim)

proc initLSTMCell*(input_dim, hidden_dim: int): LSTMCell =
  ## Initialise cellule LSTM
  result.input_dim = input_dim
  result.hidden_dim = hidden_dim

  let scale = sqrt(2.0 / (input_dim + hidden_dim).float)

  # Initialiser les 4 portes
  template initGate(weights, bias: untyped) =
    weights = newSeq[seq[float]](hidden_dim)
    bias = newSeq[float](hidden_dim)
    for i in 0..<hidden_dim:
      weights[i] = newSeq[float](input_dim)
      for j in 0..<input_dim:
        weights[i][j] = gauss(0.0, scale)
      bias[i] = 0.0

  initGate(result.Wi, result.bi)  # Input gate
  initGate(result.Wf, result.bf)  # Forget gate
  initGate(result.Wo, result.bo)  # Output gate
  initGate(result.Wg, result.bg)  # Candidate gate

proc initLSTMState*(cell: LSTMCell): LSTMState =
  result.h = newSeq[float](cell.hidden_dim)
  result.c = newSeq[float](cell.hidden_dim)

proc initM17WorldState*(input_dim: int = 64, hidden_dim: int = 128,
                        enabled: bool = true): M17WorldState =
  ## Initialise module M17 complet
  result.enabled = enabled
  result.state.world = initWorldGraph()
  result.rnn_cell = initRNNCell(input_dim, hidden_dim)
  result.lstm_cell = initLSTMCell(input_dim, hidden_dim)
  result.state.rnn = initRNNState(result.rnn_cell)
  result.state.lstm = initLSTMState(result.lstm_cell)
  result.state.temporal.max_events = 1000
  result.state.temporal.decay_factor = 0.95
  result.learning_rate = 0.01
  result.prediction_horizon = 10

# ═══════════════════════════════════════════════════════════════════════════════
# OPÉRATIONS RNN
# ═══════════════════════════════════════════════════════════════════════════════

proc tanh*(x: float): float =
  ## Tangente hyperbolique
  (exp(x) - exp(-x)) / (exp(x) + exp(-x))

proc sigmoid*(x: float): float =
  ## Sigmoid
  1.0 / (1.0 + exp(-x))

proc stepRNN*(state: var RNNState, cell: RNNCell, input: seq[float]) =
  ## Un pas de RNN: h_t = tanh(Wh·h_{t-1} + Wx·x_t + b)
  assert input.len == cell.input_dim

  # Sauvegarde état précédent
  state.h_prev = state.h

  # Calcul nouveau hidden
  var new_h = newSeq[float](cell.hidden_dim)
  for i in 0..<cell.hidden_dim:
    var sum = cell.b[i]
    # Contribution état précédent
    for j in 0..<cell.hidden_dim:
      sum += cell.Wh[i][j] * state.h_prev[j]
    # Contribution input
    for j in 0..<cell.input_dim:
      sum += cell.Wx[i][j] * input[j]
    new_h[i] = tanh(sum)

  state.h = new_h

proc stepLSTM*(state: var LSTMState, cell: LSTMCell, input: seq[float]) =
  ## Un pas de LSTM
  assert input.len == cell.input_dim

  template gate(weights, bias: untyped): seq[float] =
    var g = newSeq[float](cell.hidden_dim)
    for i in 0..<cell.hidden_dim:
      var sum = bias[i]
      for j in 0..<cell.input_dim:
        sum += weights[i][j] * input[j]
      g[i] = sigmoid(sum)
    g

  # Gates
  let i_gate = gate(cell.Wi, cell.bi)  # Input
  let f_gate = gate(cell.Wf, cell.bf)  # Forget
  let o_gate = gate(cell.Wo, cell.bo)  # Output
  let g_gate = gate(cell.Wg, cell.bg)  # Candidate

  # Update cell state: c_t = f_t * c_{t-1} + i_t * g_t
  var new_c = newSeq[float](cell.hidden_dim)
  for i in 0..<cell.hidden_dim:
    new_c[i] = f_gate[i] * state.c[i] + i_gate[i] * g_gate[i]

  # Hidden state: h_t = o_t * tanh(c_t)
  var new_h = newSeq[float](cell.hidden_dim)
  for i in 0..<cell.hidden_dim:
    new_h[i] = o_gate[i] * tanh(new_c[i])

  state.c = new_c
  state.h = new_h

# ═══════════════════════════════════════════════════════════════════════════════
# OPÉRATIONS WORLD GRAPH
# ═══════════════════════════════════════════════════════════════════════════════

proc addEntity*(world: var WorldGraph, entity: WorldEntity) =
  ## Ajoute entité au monde
  world.entities[entity.id] = entity

  # Index par type
  if not world.entity_by_type.hasKey(entity.etype):
    world.entity_by_type[entity.etype] = @[]
  world.entity_by_type[entity.etype].add(entity.id)

proc addRelation*(world: var WorldGraph, rel: WorldRelation) =
  ## Ajoute relation au monde
  world.relations[rel.id] = rel

  # Index par source
  if not world.relation_index.hasKey(rel.source_id):
    world.relation_index[rel.source_id] = @[]
  world.relation_index[rel.source_id].add(rel.id)

proc queryEntities*(world: WorldGraph, pattern: QueryPattern): seq[WorldEntity] =
  ## Requête entités par pattern
  result = @[]

  # Filtrer par type
  var candidates: seq[string]
  if world.entity_by_type.hasKey(pattern.entity_type):
    candidates = world.entity_by_type[pattern.entity_type]
  else:
    return result

  # Filtrer par propriétés
  for id in candidates:
    let entity = world.entities[id]
    var match = true

    for prop, expected in pattern.property_filters:
      if not entity.properties.hasKey(prop):
        match = false
        break
      if entity.properties[prop] != expected:
        match = false
        break

    if match:
      result.add(entity)

proc getRelated*(world: WorldGraph, entity_id: string,
                 rel_type: string = ""): seq[WorldEntity] =
  ## Récupère entités liées
  result = @[]

  if not world.relation_index.hasKey(entity_id):
    return result

  for rel_id in world.relation_index[entity_id]:
    let rel = world.relations[rel_id]
    if rel_type.len == 0 or rel.relation_type == rel_type:
      if world.entities.hasKey(rel.target_id):
        result.add(world.entities[rel.target_id])

proc toVector*(entity: WorldEntity, dim: int): seq[float] =
  ## Convertit entité en vecteur (pour RNN)
  result = newSeq[float](dim)
  var h = cast[uint64](hash(entity.id))
  for i in 0..<dim:
    h = h * 31'u64 + uint64(i)
    result[i] = float(h mod 1000'u64) / 1000.0

# ═══════════════════════════════════════════════════════════════════════════════
# HYBRIDE: World + RNN
# ═══════════════════════════════════════════════════════════════════════════════

proc encodeObservationToWorld*(m17: var M17WorldState,
                               obs: Observation): seq[float] =
  ## Encode observation dans world state et retourne vecteur pour RNN

  if not m17.enabled:
    return newSeq[float](m17.rnn_cell.input_dim)

  # Créer/maj entité selon observation
  let entity_id = "obs_" & $obs.timestamp
  var entity = initWorldEntity(entity_id, etEvent)
  entity.properties["type"] = %($obs.obs_type)
  entity.properties["source"] = %obs.source
  entity.properties["salience"] = %obs.salience
  entity.properties["content"] = obs.content

  m17.state.world.addEntity(entity)

  # Mettre à jour mémoire temporelle
  m17.state.temporal.events.add((
    timestamp: obs.timestamp,
    entity_id: entity_id,
    action: $obs.obs_type
  ))

  # Limiter taille mémoire temporelle
  if m17.state.temporal.events.len > m17.state.temporal.max_events:
    m17.state.temporal.events = m17.state.temporal.events[^(m17.state.temporal.max_events div 2)..^1]

  # Retourner vecteur pour RNN
  result = entity.toVector(m17.rnn_cell.input_dim)

proc updateHybrid*(m17: var M17WorldState, obs: Observation) =
  ## Mise à jour complète hybride

  # 1. Mettre à jour world graph
  let input_vec = m17.encodeObservationToWorld(obs)

  # 2. Un pas RNN
  stepRNN(m17.state.rnn, m17.rnn_cell, input_vec)

  # 3. Un pas LSTM
  stepLSTM(m17.state.lstm, m17.lstm_cell, input_vec)

proc predictFuture*(m17: M17WorldState,
                   steps: int = 10): HybridPrediction =
  ## Prédit état futur (World + RNN)
  result.predicted_entities = @[]
  result.predicted_relations = @[]
  result.time_horizon = steps.float * 0.1  # 100ms par pas

  # Simuler RNN forward
  var h_sim = m17.state.rnn.h
  for step in 0..<steps:
    # Prochaine état RNN
    var h_next = newSeq[float](h_sim.len)
    for i in 0..<h_sim.len:
      var sum = 0.0
      for j in 0..<h_sim.len:
        sum += m17.rnn_cell.Wh[i][j] * h_sim[j]
      h_next[i] = tanh(sum)
    h_sim = h_next

    # Confiance décroissante avec horizon
    result.certainty_trajectory.add(exp(-0.1 * step.float))

  result.confidence = result.certainty_trajectory[^1]

proc getWorldContextForLLM*(m17: M17WorldState): string =
  ## Génère contexte pour LLM à partir de world state
  result = "[État du monde]:\n"

  # Entités récentes
  var recent_entities: seq[WorldEntity] = @[]
  for id, entity in m17.state.world.entities:
    if epochTime() - entity.last_updated < 60:  # 60 secondes
      recent_entities.add(entity)

  recent_entities.sort(proc (a, b: WorldEntity): int =
    cmp(b.last_updated, a.last_updated))

  result.add("- Entités actives: " & $recent_entities.len & "\n")
  for i in 0..<min(5, recent_entities.len):
    result.add("  • " & recent_entities[i].id & " (" & $recent_entities[i].etype & ")\n")

  # État RNN (abstrait)
  result.add("- Mémoire temporelle RNN: " & $m17.state.rnn.h.len & " dimensions\n")

  # Prédiction
  let pred = m17.predictFuture(5)
  result.add("- Confiance prédiction: " & $(pred.confidence * 100).int & "%\n")

# ═══════════════════════════════════════════════════════════════════════════════
# INTEGRATION AVEC HARNET M1-M7
# ═══════════════════════════════════════════════════════════════════════════════

proc computeWorldUncertainty*(m17: M17WorldState): float =
  ## Incertitude basée sur world state
  var total_confidence = 0.0
  var count = 0
  for id, entity in m17.state.world.entities:
    total_confidence += entity.confidence
    count += 1

  if count == 0:
    return 1.0  # Max incertitude

  return 1.0 - (total_confidence / count.float)

proc computeTemporalComplexity*(m17: M17WorldState): float =
  ## Complexité temporelle (pour V5_urgency)
  let n_events = m17.state.temporal.events.len
  if n_events < 10:
    return 0.0

  # Taux de changement récent
  let recent = m17.state.temporal.events.filterIt(
    epochTime() - it.timestamp < 10.0  # 10 secondes
  )
  return min(recent.len.float / 100.0, 1.0)

proc updateVarsFromWorld*(m17: M17WorldState, vars: var StateVariables) =
  ## Met à jour V1-V5 depuis world state

  # V1: Precision (1 - incertitude monde)
  vars.v1_precision = 1.0 - computeWorldUncertainty(m17)

  # V2: Arousal (complexité temporelle)
  vars.v2_arousal = computeTemporalComplexity(m17)

  # V3: Fatigue (taille mémoire)
  let mem_load = m17.state.world.entities.len.float / 10000.0
  vars.v3_fatigue_level = min(mem_load, 1.0)

proc getStats*(m17: M17WorldState): JsonNode =
  ## Statistiques module M17
  result = %*{
    "enabled": m17.enabled,
    "world_entities": m17.state.world.entities.len,
    "world_relations": m17.state.world.relations.len,
    "rnn_hidden_dim": m17.rnn_cell.hidden_dim,
    "lstm_hidden_dim": m17.lstm_cell.hidden_dim,
    "temporal_events": m17.state.temporal.events.len,
    "uncertainty": computeWorldUncertainty(m17)
  }

## ═══════════════════════════════════════════════════════════════════════════════
## PROSPECTIVE TRAJECTORY SIMULATION (EXP-004)
## ═══════════════════════════════════════════════════════════════════════════════

type
  ProspectiveNode* = object
    id*: string
    reward*: float
    obstacle*: bool

  ProspectiveEdge* = object
    fromId*: string
    toId*: string
    prob*: float

  ProspectiveGraph* = object
    nodes*: Table[string, ProspectiveNode]
    edges*: seq[ProspectiveEdge]

  Trajectory* = object
    nodes*: seq[string]
    totalReward*: float
    length*: int

proc initProspectiveGraph*(): ProspectiveGraph =
  result.nodes = initTable[string, ProspectiveNode]()
  result.edges = @[]

proc addNode*(g: var ProspectiveGraph; id: string; reward: float; obstacle: bool = false) =
  g.nodes[id] = ProspectiveNode(id: id, reward: reward, obstacle: obstacle)

proc addEdge*(g: var ProspectiveGraph; fromId, toId: string; prob: float = 1.0) =
  g.edges.add(ProspectiveEdge(fromId: fromId, toId: toId, prob: prob))

proc simulateTrajectory*(g: ProspectiveGraph; startId: string; maxSteps: int = 5): Trajectory =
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

proc evaluateTrajectory*(m17: M17WorldState; g: ProspectiveGraph; traj: Trajectory): float =
  ## Évalue une trajectoire simulée (stub M5 intégré à M17).
  ## Formule : valeur = reward cumulé / horizon, moins pénalité obstacle.
  let horizon = 10.0
  let raw = traj.totalReward / horizon
  var obstaclePenalty = 0.0
  for nid in traj.nodes:
    if g.nodes.hasKey(nid) and g.nodes[nid].obstacle:
      obstaclePenalty = -0.5
      break
  result = tanh(raw + obstaclePenalty)
