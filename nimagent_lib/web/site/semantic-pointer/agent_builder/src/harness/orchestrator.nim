#œ#
## DeepAgentNim Harness Orchestrator
## Cycle cognitif complet M1-M7 avec V1-V5
##
## o_t → [M1:Router] → x_t → [V*] → [M3:Gate] → a_t → [M4:Stop] → [M6:Memory]
##                                       ↓
##                                  [M5:Learning]
##                                       ↓
##                                  [M7:Meta]
##

import std/[times, json, tables, math]
import harness_types
import m1_router
import m2_state
import m3_gate
import m4_stop
import m5_learning
import m14_telemetry

# M7: Meta-control (minimal)
type
  MetaM7* = object
    ## Allocation du contrôle et switching de modes
    explore_exploit_ratio*: float
    effort_budget*: float
    effort_spent*: float
    current_mode*: string ## "explore", "exploit", "rest"

type
  CognitiveCycle* = object
    ## Un cycle complet de pensée
    cycle_num*: int
    start_time*: float
    duration*: float

    # Entrées/Sorties
    observation*: Observation
    selected_action*: Action

    # État
    state_vars*: StateVariables
    latent_state*: LatentState

    # Résultats modules
    routing_weights*: RoutingWeights
    selected_policy*: Policy
    stop_event*: StopEvent
    prediction_error*: float

    # Mémoire
    episode*: EpisodicEntry

  HarnessOrchestrator* = object
    ## Orchestrateur principal

    # Modules M1-M7
    m1_router*: RouterM1
    m2_state*: StateM2
    m3_gate*: PolicyGateM3
    m4_stop*: StopM4
    m5_learning*: LearningM5
    m7_meta*: MetaM7

    # État global
    current_vars*: StateVariables
    cycle_count*: int

    # Historique
    cycle_history*: seq[CognitiveCycle]

    # Configuration
    cycle_timeout*: float
    max_cycles*: int

    # Pre-allocated buffers (optimization)
    m2_input_buffer*: seq[float] ## Avoid allocation per cycle

    # Pre-formatted ID buffers to avoid string allocation per cycle
    id_buffer*: array[64, char]  ## Reusable buffer for ID formatting
    id_len*: int                 ## Current length of formatted ID

proc initHarnessOrchestrator*(): HarnessOrchestrator =
  ## Initialise l'orchestrateur complet
  let m2 = initStateM2()
  HarnessOrchestrator(
    m1_router: initRouterM1(),
    m2_state: m2,
    m3_gate: initPolicyGateM3(),
    m4_stop: initStopM4(),
    m5_learning: initLearningM5(),
    m7_meta: MetaM7(
      explore_exploit_ratio: 0.5,
      effort_budget: 100.0,
      effort_spent: 0.0,
      current_mode: "explore"
    ),
    current_vars: initStateVariables(),
    cycle_count: 0,
    cycle_history: newSeqOfCap[CognitiveCycle](10000),
    cycle_timeout: 30.0,
    max_cycles: 1000,
    m2_input_buffer: newSeq[float](m2.reservoir_size),
  )

proc intToStrBuf(buf: var array[64, char], n: int): int =
  ## Convertit un int en string dans un buffer, retourne la longueur
  ## Évite toute allocation - écrit directement dans le buffer
  if n == 0:
    buf[0] = '0'
    return 1

  var num = n
  var i = 0
  while num > 0:
    buf[i] = char('0'.ord + (num mod 10))
    num = num div 10
    i += 1

  # Reverse in place
  var left = 0
  var right = i - 1
  while left < right:
    swap(buf[left], buf[right])
    left += 1
    right -= 1

  return i

proc formatId(h: var HarnessOrchestrator, prefix: string, n: int): string =
  ## Formate un ID avec préfixe sans allocation interne
  ## Réutilise le buffer de l'orchestrateur
  var pos = 0

  # Copier le préfixe
  for c in prefix:
    if pos < h.id_buffer.len:
      h.id_buffer[pos] = c
      pos += 1

  # Ajouter le nombre
  let numLen = intToStrBuf(h.id_buffer, n)

  # Copier le nombre à la bonne position (après le préfixe)
  if pos + numLen <= h.id_buffer.len:
    for i in 0..<numLen:
      h.id_buffer[pos + i] = h.id_buffer[i]
    pos += numLen

  h.id_len = pos

  # Convertir en string (cette allocation est inévitable pour la table)
  result = newString(pos)
  for i in 0..<pos:
    result[i] = h.id_buffer[i]

proc updateVariablesFromContext*(h: var HarnessOrchestrator,
                                  obs: Observation) =
  ## Met à jour V1-V5 selon contexte

  # V5: Urgence détectée par type d'observation
  if obs.obs_type == otEvent and obs.salience > 0.8:
    h.current_vars.v5_urgency = obs.salience
    h.current_vars.v5_time_pressure = obs.salience * 0.8

  # V4: Menace
  if obs.obs_type == otSurprise and obs.salience > 0.7:
    h.current_vars.v4_threat_imminent = true
    h.current_vars.v4_stress_level = obs.salience

  # V2: Arousal (décroît lentement)
  h.current_vars.v2_arousal = 0.3 + (h.current_vars.v5_urgency * 0.7)

  # V3: Effort accumulé
  h.current_vars.v3_effort_accumulated += 0.1
  h.current_vars.v3_fatigue_level = h.m7_meta.effort_spent /
      h.m7_meta.effort_budget

  # V1: Precision (incertitude inverse)
  h.current_vars.v1_uncertainty = 1.0 - h.current_vars.v2_vigilance
  h.current_vars.v1_precision = 1.0 - (h.current_vars.v4_stress_level * 0.3) - (
      h.current_vars.v3_fatigue_level * 0.2)

proc executeCycle*(h: var HarnessOrchestrator,
                   obs: Observation,
                   available_policies: seq[Policy]): (Action, bool) =
  ## Exécute un cycle cognitif complet
  ## Retourne: (action, should_continue)

  h.cycle_count += 1
  if h.cycle_count > h.max_cycles:
    return (Action(), false)

  var cycle = CognitiveCycle(
    cycle_num: h.cycle_count,
    start_time: epochTime(),
    observation: obs,
    state_vars: h.current_vars
  )

  # === PHASE 1: M1 Routing ===
  let weights = h.m1_router.computeRouting(obs, h.current_vars)
  cycle.routing_weights = weights

  # Vérifier admission
  if not h.m1_router.shouldAdmit(weights, obs):
    # Signal rejeté
    return (Action(), true)

  # === PHASE 2: M2 State Update ===
  # Convertir obs en vecteur pour M2 (reuse pre-allocated buffer)
  var inputVec = h.m2_input_buffer
  ## Fast zeroing with simple loop (faster than zeroMem in Nim)
  for i in 0..<inputVec.len:
    inputVec[i] = 0.0
  inputVec[0] = obs.salience
  inputVec[1] = h.current_vars.v1_precision
  inputVec[2] = h.current_vars.v2_arousal

  h.m2_state.activate(inputVec, obs.salience, h.current_vars.v1_precision)
  cycle.latent_state = h.m2_state.latent

  # === PHASE 3: M3 Policy Selection ===
  h.m3_gate.setPolicies(available_policies)
  let selected = h.m3_gate.selectPolicy(h.current_vars)
  cycle.selected_policy = selected

  # Générer action
  var action = h.m3_gate.getAction(selected, newJObject())

  # Check write enable
  let canWrite = h.m3_gate.shouldWrite(weights, h.current_vars)
  if not canWrite:
    action.outcome = aoAborted # Hold WM
  
  # === PHASE 4: M4 Hard Stop ===
  let (should_stop, stop_level, stop_reason) = h.m4_stop.checkStop(obs,
      h.current_vars, action)

  if should_stop:
    let stopEvent = h.m4_stop.triggerStop(
      if stop_level == slCritical: stRiskDetected else: stConstraintViolation,
      stop_level,
      stop_reason
    )
    cycle.stop_event = stopEvent

    discard h.m4_stop.applyStop(action, stop_level)

    if stop_level == slCritical:
      # Arrêt global
      cycle.duration = epochTime() - cycle.start_time
      h.cycle_history.add(cycle)
      return (action, false)

  # === PHASE 5: M5 Learning ===
  # Calculer PE et mettre à jour - utilise int comme stateId pour éviter allocation
  let stateIdInt = h.cycle_count
  let actionId = selected.name
  let predicted = h.m5_learning.getActionValue(stateIdInt, actionId)

  # Reward simulé (à remplacer par feedback réel)
  let actualReward = if action.stopped: -0.5 else: 0.1

  let pe = h.m5_learning.updateActionValue(stateIdInt, actionId, actualReward)
  cycle.prediction_error = pe

  # === PHASE 6: Création épisode (optimisé) ===
  let now = epochTime() ## Single timestamp
  let episode = EpisodicEntry(
    timestamp: now,
    episode_id: "ep_" & $h.cycle_count, ## Still allocates - could use int id
    o_t: obs,
    x_t: h.m2_state.latent,
    v_t: h.current_vars,
    pi_t: selected,
    a_t: action,
    who: "agent",                       ## String literal - no alloc
    what: $selected.ptype,              ## FIXME: still allocates
    where: "harness",                   ## String literal - no alloc
    when_field: now,                    ## Reuse timestamp
    valence: if action.stopped: -1.0 else: 0.5,
    replay_count: 0,
    last_replay: 0.0,
    utility_for_planning: selected.expected_value
  )
  cycle.episode = episode

  # === PHASE 7: M7 Meta-Control ===
  h.m7_meta.effort_spent += 1.0

  # Switch explore/exploit
  if h.m5_learning.getActionValue(h.cycle_count, actionId) > 0.5:
    h.m7_meta.current_mode = "exploit"
    h.m7_meta.explore_exploit_ratio = 0.2
  else:
    h.m7_meta.current_mode = "explore"
    h.m7_meta.explore_exploit_ratio = 0.8

  if h.m7_meta.effort_spent > h.m7_meta.effort_budget * 0.8:
    h.m7_meta.current_mode = "rest"

  # Finalisation cycle
  cycle.selected_action = action
  cycle.duration = epochTime() - cycle.start_time
  h.cycle_history.add(cycle)

  # Mise à jour variables pour prochain cycle
  h.updateVariablesFromContext(obs)
  h.m1_router.calibrate(if action.stopped: 0.0 else: 1.0)

  result = (action, true)

proc getCycleStats*(h: HarnessOrchestrator): JsonNode =
  ## Statistiques du harnais
  var totalPE = 0.0
  var stopCount = 0
  for c in h.cycle_history:
    totalPE += abs(c.prediction_error)
    if c.selected_action.stopped:
      stopCount += 1

  result = %*{
    "total_cycles": h.cycle_count,
    "avg_cycle_time": if h.cycle_history.len > 0: totalPE /
    h.cycle_history.len.float else: 0.0,
    "stop_rate": if h.cycle_history.len > 0: stopCount.float /
    h.cycle_history.len.float else: 0.0,
    "current_mode": h.m7_meta.current_mode,
    "v1_precision": h.current_vars.v1_precision,
    "v3_fatigue": h.current_vars.v3_fatigue_level,
    "m5_experiences": h.m5_learning.experience_count
  }

when isMainModule:
  ## Test basique
  echo "=== DeepAgentNim Harness ==="
  echo "Initializing orchestrator..."

  var harness = initHarnessOrchestrator()
  echo "✓ M1-M7 modules loaded"

  # Simulation de 5 cycles
  echo "\n--- Running 5 cognitive cycles ---"

  for i in 0..<5:
    echo "\nCycle " & $(i+1) & ":"

    # Observation
    var obs = initObservation(
      if i mod 2 == 0: otPerceptual else: otEvent,
      "sensor_" & $i,
      %*{"data": i}
    )
    obs.salience = 0.3 + (i.float * 0.15)

    # Politiques disponibles
    var policies = @[
      initPolicy(ptObserve, "look"),
      initPolicy(ptAct, "do_" & $i),
      initPolicy(ptThink, "analyze")
    ]
    policies[1].expected_value = 0.6 # Favoriser Action

    let (action, should_continue) = harness.executeCycle(obs, policies)

    echo "  Observation: " & $obs.obs_type & " (salience: " & $obs.salience & ")"
    echo "  Selected: " & $action.policy_type & " (stopped: " &
        $action.stopped & ")"
    echo "  V1 precision: " & $(harness.current_vars.v1_precision.float32)
    echo "  M2 stability: " & $(harness.m2_state.latent.stability.float32)

    if not should_continue:
      echo "  HALT: Critical stop"
      break

  echo "\n--- Stats ---"
  echo harness.getCycleStats().pretty
