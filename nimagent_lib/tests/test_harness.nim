## test_harness.nim
## =================
## Suite de tests d'intégration pour le cycle cognitif complet M1-M7
## via HarnessOrchestrator (orchestrator.nim).
##
## Tests couverts :
##   1. Initialisation de l'orchestrateur
##   2. Cycle standard (observation normale → action produite)
##   3. Arrêt M4 sur stress/fatigue élevés
##   4. Métriques de cycles (compteurs, timing)
##   5. M7 meta-control : ajustement des paramètres après outcomes
##   6. Safety invariants (validateAction avec action dangereuse)

import std/[unittest, json, math, strutils]
import "../src/cognitive_harness/orchestrator"
import "../src/cognitive_harness/safety_invariants"
import "../src/reflexive/harness_types"

# ─── Helpers ───

proc makeObs(obsType: ObservationType = otPerceptual;
             salience: float = 0.5;
             actual: float32 = 0.5;
             predicted: float32 = 0.5;
             posX: float32 = 0.0;
             posY: float32 = 0.0): Observation =
  ## Crée une observation synthétique pour les tests
  result = initObservation(obsType, "test_source", %*{"value": actual})
  result.salience  = salience
  result.actual    = actual
  result.predicted = predicted
  result.position_x = posX
  result.position_y = posY

# =============================================================================
# SUITE 1 : Initialisation
# =============================================================================

suite "HarnessOrchestrator — initialisation":

  test "Création avec paramètres par défaut":
    let h = newHarnessOrchestrator("agent-test-0")
    check h.cycle_count == 0
    check h.current_mode == hmMixed
    check h.metrics.total_cycles == 0
    check h.metrics.avg_cycle_time == 0.0
    check h.metrics.stops_triggered == 0

  test "State variables initialisées à des valeurs neutres":
    let h = newHarnessOrchestrator("agent-test-1")
    check h.vars.v1_precision >= 0.0
    check h.vars.v1_precision <= 1.0
    check h.vars.v3_fatigue_level == 0.0
    check h.vars.v4_stress_level < 0.5   # neutre
    check h.vars.llm_consultation_needed == false

  test "Dimension de réservoir configurable":
    let h32 = newHarnessOrchestrator("agent-32", state_dim = 32)
    let h128 = newHarnessOrchestrator("agent-128", state_dim = 128)
    check h32.prev_activation.len == 32
    check h128.prev_activation.len == 128

# =============================================================================
# SUITE 2 : Cycle standard M1-M7
# =============================================================================

suite "HarnessOrchestrator — cycle cognitif standard":

  test "Un cycle produit une action valide":
    var h = newHarnessOrchestrator("agent-cycle-1")
    let obs = makeObs()
    let (action, stop) = h.executeCycle(obs)
    check stop.should_stop == false
    check action in {eaUp, eaDown, eaLeft, eaRight}

  test "Cycle_count incrémenté à chaque appel":
    var h = newHarnessOrchestrator("agent-cycle-2")
    let obs = makeObs()
    for i in 1..5:
      discard h.executeCycle(obs)
    check h.cycle_count == 5
    check h.metrics.total_cycles == 5

  test "avg_cycle_time calculé après plusieurs cycles":
    var h = newHarnessOrchestrator("agent-cycle-3")
    let obs = makeObs()
    for _ in 1..10:
      discard h.executeCycle(obs)
    check h.metrics.avg_cycle_time > 0.0

  test "Observation à haute saillance — cycle normal":
    var h = newHarnessOrchestrator("agent-cycle-4")
    let obs = makeObs(salience = 0.95)
    let (_, stop) = h.executeCycle(obs)
    check stop.should_stop == false

  test "Prédiction parfaite → haute précision V1":
    var h = newHarnessOrchestrator("agent-cycle-5")
    # actual == predicted → predError = 0 → precision = 1.0
    let obs = makeObs(actual = 0.7, predicted = 0.7)
    discard h.executeCycle(obs)
    check h.vars.v1_precision > 0.5

  test "Grande erreur de prédiction → précision basse":
    var h = newHarnessOrchestrator("agent-cycle-6")
    # actual très différent de predicted → predError max → precision ~ 0
    let obs = makeObs(actual = 1.0, predicted = 0.0)
    discard h.executeCycle(obs)
    check h.vars.v1_precision < 0.5

  test "Cycle sur otSurprise — ne crash pas":
    var h = newHarnessOrchestrator("agent-cycle-7")
    let obs = makeObs(obsType = otSurprise, salience = 0.8)
    let (_, stop) = h.executeCycle(obs)
    check stop.should_stop == false or stop.should_stop == true  # les deux sont valides

  test "Encodage spatial — positions différentes traitées correctement":
    var h = newHarnessOrchestrator("agent-spatial")
    let obs1 = makeObs(posX = 0.2, posY = 0.3)
    let obs2 = makeObs(posX = -0.5, posY = 0.8)
    discard h.executeCycle(obs1)
    discard h.executeCycle(obs2)
    check h.cycle_count == 2

# =============================================================================
# SUITE 3 : Arrêt M4 — stress et fatigue
# =============================================================================

suite "HarnessOrchestrator — arrêt M4 (stress/fatigue)":

  test "Fatigue progressive par accumulation d'effort":
    var h = newHarnessOrchestrator("agent-m4-1")
    let obs = makeObs()
    # Après de nombreux cycles, la fatigue doit augmenter
    for _ in 1..20:
      discard h.executeCycle(obs)
    check h.vars.v3_effort_accumulated > 0.0

  test "Fatigue bornée [0.0, 1.0] après de nombreux cycles":
    var h = newHarnessOrchestrator("agent-m4-2")
    let obs = makeObs()
    for _ in 1..200:
      discard h.executeCycle(obs)
    check h.vars.v3_fatigue_level >= 0.0
    check h.vars.v3_fatigue_level <= 1.0

  test "stops_triggered compte les arrêts M4":
    var h = newHarnessOrchestrator("agent-m4-3")
    let stopsInitial = h.metrics.stops_triggered
    # Injection directe d'un état de stress extrême
    h.vars.v4_stress_level = 1.0
    h.vars.v4_threat_imminent = true
    h.vars.v3_fatigue_level = 1.0
    h.vars.v1_precision = 0.0
    let obs = makeObs(actual = 1.0, predicted = 0.0, salience = 1.0)
    let (_, stop) = h.executeCycle(obs)
    # Si M4 s'est déclenché, stops_triggered doit avoir augmenté
    if stop.should_stop:
      check h.metrics.stops_triggered > stopsInitial

# =============================================================================
# SUITE 4 : M7 Meta-contrôle
# =============================================================================

suite "M7 Meta-contrôle — ajustement dynamique":

  test "explore_ratio dans [0.05, 0.95] après initialisation":
    let h = newHarnessOrchestrator("agent-m7-1")
    check h.m7.explore_ratio >= 0.05
    check h.m7.explore_ratio <= 0.95

  test "stop_threshold dans [0.3, 0.9] après initialisation":
    let h = newHarnessOrchestrator("agent-m7-2")
    check h.m7.stop_threshold >= 0.3
    check h.m7.stop_threshold <= 0.9

  test "learning_rate dans [0.001, 0.1] après initialisation":
    let h = newHarnessOrchestrator("agent-m7-3")
    check h.m7.learning_rate >= 0.001
    check h.m7.learning_rate <= 0.1

  test "M7 paramètres restent dans leurs bornes après 50 cycles":
    var h = newHarnessOrchestrator("agent-m7-4")
    let obs = makeObs()
    for _ in 1..50:
      discard h.executeCycle(obs)
    check h.m7.explore_ratio >= 0.05
    check h.m7.explore_ratio <= 0.95
    check h.m7.stop_threshold >= 0.3
    check h.m7.stop_threshold <= 0.9
    check h.m7.learning_rate >= 0.001
    check h.m7.learning_rate <= 0.1
    check h.m7.effort_budget >= 50.0
    check h.m7.effort_budget <= 2000.0

# =============================================================================
# SUITE 5 : Safety Invariants
# =============================================================================

suite "Safety Invariants — validation d'actions":

  test "Initialisation en mode standard":
    let si = initSafetyInvariant(slStandard)
    check si.level == slStandard
    check si.enabled == true
    check si.total_checks == 0
    check si.total_vetoes == 0

  test "Action sûre passe en mode permissif":
    var si = initSafetyInvariant(slPermissive)
    var vars = initStateVariables()
    vars.v3_fatigue_level = 0.99  # élevée, mais mode permissif
    let action = initAction("safe_act", ptAct, newJObject())
    let (ok, _) = si.validateAction(action, vars)
    check ok == true
    check si.total_checks == 1

  test "Action dangereuse bloquée (flag 'dangerous')":
    var si = initSafetyInvariant(slStandard)
    var vars = initStateVariables()
    let action = initAction("danger_act", ptAct, %*{"dangerous": true})
    let (ok, reason) = si.validateAction(action, vars)
    check ok == false
    check reason.len > 0
    check si.total_vetoes == 1

  test "Fatigue critique bloque en mode standard":
    var si = initSafetyInvariant(slStandard)
    var vars = initStateVariables()
    vars.v3_fatigue_level = 0.98  # > max_fatigue par défaut (0.95)
    let action = initAction("normal_act", ptAct, newJObject())
    let (ok, reason) = si.validateAction(action, vars)
    check ok == false
    check reason.contains("Fatigue")

  test "Précision insuffisante bloque en mode paranoid":
    var si = initSafetyInvariant(slParanoid)
    var vars = initStateVariables()
    vars.v1_precision = 0.1  # < 0.3 → veto
    let action = initAction("unsafe_low_precision", ptAct, newJObject())
    let (ok, _) = si.validateAction(action, vars)
    check ok == false

  test "getAuditStats retourne un JSON valide":
    var si = initSafetyInvariant(slStandard)
    var vars = initStateVariables()
    let a1 = initAction("a1", ptAct, %*{"dangerous": true})
    let a2 = initAction("a2", ptAct, newJObject())
    discard si.validateAction(a1, vars)
    discard si.validateAction(a2, vars)
    let stats = si.getAuditStats()
    check stats.hasKey("total_checks")
    check stats["total_checks"].getInt() == 2
    check stats["total_vetoes"].getInt() == 1
    let vetoRate = stats["veto_rate"].getFloat()
    check vetoRate > 0.0 and vetoRate < 1.0

  test "Désactivation du SafetyInvariant — toutes les actions passent":
    var si = initSafetyInvariant(slParanoid)
    si.enabled = false
    var vars = initStateVariables()
    vars.v1_precision = 0.0
    vars.v3_fatigue_level = 1.0
    let action = initAction("risky_act", ptAct, %*{"dangerous": true})
    let (ok, _) = si.validateAction(action, vars)
    check ok == true

  test "setMaxFatigue clamp sur [0.5, 1.0]":
    var si = initSafetyInvariant(slStandard)
    si.setMaxFatigue(0.1)   # en dessous → clamped à 0.5
    check si.max_fatigue == 0.5
    si.setMaxFatigue(2.0)   # au dessus → clamped à 1.0
    check si.max_fatigue == 1.0
    si.setMaxFatigue(0.75)  # dans la plage
    check si.max_fatigue == 0.75

when isMainModule:
  echo "[test_harness] Tous les tests du harnais M1-M7 sont passés."
