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
import ../reflexive/harness_types
import m1_precision_router
import m2_reservoir
import m3_policy_competition
import m4_interrupt_system
import m5_continuous
import ./m6_memory
import ./m7_meta
import ./safety_invariants
import ./action_validator
import ./hard_stop
import ./m17_world_state as m17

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
    m5_learning*: ContinuousM5
    m7_meta*: MetaM7
    prospective*: ProspectiveMemory
    m17_world*: M17WorldState

    # Sécurité (chaîne de validation en sandwich)
    safety*: SafetyInvariant
    hard_stop*: HardStop

    # Mémoire temporelle pour TD learning M5
    prev_activation*: seq[float]  ## x_t du cycle précédent (pour TD update)

    # État global
    current_vars*: StateVariables
    cycle_count*: int

    # Historique
    cycle_history*: seq[CognitiveCycle]

    # Configuration
    cycle_timeout*: float
    max_cycles*: int

    # Autonomy mode
    current_mode*: HarnessMode
    mode_history*: seq[HarnessMode]
    autonomous_success_count*: int
    autonomous_cycle_count*: int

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
    prospective: initProspectiveMemory(),
    m17_world: initM17WorldState(),
    m4_stop: initStopM4(),
    m5_learning: initContinuousM5(reservoirDim = m2.reservoir_size),
    prev_activation: newSeq[float](m2.reservoir_size),
    m7_meta: newMetaM7(
      baseExplore = 0.3,
      baseLR = 0.05,
      baseStop = 0.85,
      baseBudget = 500.0,
      adaptSpeed = 0.2
    ),
    safety: initSafetyInvariant(slStandard),
    hard_stop: newHardStop(maxChanges = 5),
    current_vars: initStateVariables(),
    cycle_count: 0,
    cycle_history: newSeqOfCap[CognitiveCycle](10000),
    cycle_timeout: 30.0,
    max_cycles: 1000,
    current_mode: hmMixed,
    mode_history: newSeqOfCap[HarnessMode](100),
    autonomous_success_count: 0,
    autonomous_cycle_count: 0,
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
  if not h.m1_router.shouldAdmit(weights, obs, h.current_vars):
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

  # === PHASE 2b: M17 World State Update ===
  h.m17_world.updateHybrid(obs)

  # === PHASE 3: M3 Policy Selection ===
  h.m3_gate.setPolicies(available_policies)
  let selected = h.m3_gate.selectPolicy(h.current_vars)
  cycle.selected_policy = selected

  # Générer action
  var action = h.m3_gate.getAction(selected, newJObject())

  # Si planification long-horizon sélectionnée, injecter la demande
  if selected.ptype == ptPlan:
    action.outcome = aoAborted
    action.policy_type = ptPlan
    action.tool_name = "appliance_plan"
    action.parameters = %*{ "objective": obs.content.getStr(), "context": "harness_cycle" }

  # Check write enable
  let canWrite = h.m3_gate.shouldWrite(weights, h.current_vars)
  if not canWrite:
    action.outcome = aoAborted # Hold WM
  
  # === PHASE 4: Chaîne de Sécurité en Sandwich ===
  ## Couche 1: Safety Invariants (cognitive_harness/safety_invariants)
  let (safeInvariant, invariantReason) = h.safety.validateAction(
    action, h.current_vars)
  if not safeInvariant:
    action.stopped = true
    action.outcome = aoAborted
    cycle.stop_event = StopEvent(
      trigger: stRiskDetected,
      level: slHard,
      timestamp: epochTime(),
      reason: invariantReason,
      context: %*{"source": "safety_invariants"}
    )
    discard h.m4_stop.applyStop(action, slHard)
    cycle.duration = epochTime() - cycle.start_time
    h.cycle_history.add(cycle)
    return (action, true)  # Cycle bloque, agent continue

  ## Couche 2: Action Validator (cognitive_harness/action_validator)
  let enhancedVal = validateActionEnhanced(action, h.current_vars)
  if enhancedVal.isBlocked:
    action.stopped = true
    action.outcome = aoAborted
    cycle.stop_event = StopEvent(
      trigger: stConstraintViolation,
      level: slHard,
      timestamp: epochTime(),
      reason: enhancedVal.reason,
      context: %*{"source": "action_validator", "category": enhancedVal.category}
    )
    discard h.m4_stop.applyStop(action, slHard)
    cycle.duration = epochTime() - cycle.start_time
    h.cycle_history.add(cycle)
    return (action, true)

  ## Couche 3: Hard Stop (cognitive_harness/hard_stop)
  let (hardOk, hardReason) = h.hard_stop.checkAction(
    $action.policy_type,
    action.tool_name
  )
  if not hardOk:
    action.stopped = true
    action.outcome = aoAborted
    cycle.stop_event = StopEvent(
      trigger: stRiskDetected,
      level: slCritical,
      timestamp: epochTime(),
      reason: hardReason,
      context: %*{"source": "hard_stop"}
    )
    discard h.m4_stop.applyStop(action, slCritical)
    cycle.duration = epochTime() - cycle.start_time
    h.cycle_history.add(cycle)
    return (action, false)  # Arret critique

  ## Couche 4: M4 Interrupt System (cognitive_harness/m4_interrupt_system)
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

  # === PHASE 5: M5 Learning (continu sur réservoir M2) ===
  # x_t = état latent avant ce cycle, x_tp1 = état après activation M2
  let x_t = h.prev_activation
  let x_tp1 = h.m2_state.internal_activation
  let v_s = h.m5_learning.predictValue(x_t)

  let now = epochTime() ## Single timestamp (réutilisé Phases 6-7)

  # Reward simulé (à remplacer par feedback réel)
  let actualReward = if action.stopped: -0.5 else: 0.1

  # Prospective pseudo-rewards from M6 (deadline pressure)
  var prospectiveReward = 0.0
  for goal in h.prospective.goals:
    let grad = computeTemporalGradient(goal, now)
    prospectiveReward += grad * 0.1
  let totalReward = actualReward + prospectiveReward

  # Surprise = magnitude de l'erreur de prédiction (modulateur alpha)
  let surprise = abs(v_s - totalReward)

  let pe = h.m5_learning.updateEventDriven(x_t, totalReward, x_tp1, surprise)
  cycle.prediction_error = pe

  # === PHASE 6: Création épisode (optimisé) ===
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

  # === PHASE 7: M7 Meta-Control (heuristique) ===
  ## Signaux d'entree : V1-V5 + recompense + duree cycle + arret force
  let cycleDuration = epochTime() - cycle.start_time

  h.m7_meta.updateMetaControl(
    vars = h.current_vars,
    reward = actualReward,
    cycleDuration = cycleDuration,
    actionStopped = action.stopped
  )

  # Application des parametres M7 aux modules M3, M4, M5
  ## M3 : modulation epsilon (explore/exploit)
  h.m3_gate.setEpsilon(h.m7_meta.getExploreRatio())

  ## M4 : modulation seuils d'arret
  h.m4_stop.setSurpriseThreshold(h.m7_meta.getStopThreshold())
  h.m4_stop.setRiskThreshold(h.m7_meta.getStopThreshold() * 0.95)

  ## M5 : modulation taux d'apprentissage
  h.m5_learning.setLearningRate(h.m7_meta.getLearningRate())

  ## Safety Invariants : modulation des seuils (Option B)
  h.m7_meta.adjustSafetyInvariant(h.safety)

  # Allocation prospective (M6 -> M7 bridge)
  let remainingBudget = h.m7_meta.getEffortBudget() - h.m7_meta.getEffortSpent()
  let activeGoals = getActiveGoals(h.prospective, now)
  if activeGoals.len > 0 and remainingBudget > 0:
    discard allocateBudget(remainingBudget, activeGoals)

  # Finalisation cycle
  cycle.selected_action = action
  cycle.duration = epochTime() - cycle.start_time
  h.cycle_history.add(cycle)

  # Mise à jour variables pour prochain cycle
  h.prev_activation = h.m2_state.internal_activation  # x_t pour le prochain TD update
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
  echo pretty(harness.getCycleStats())
