import std/unittest
import ../src/cognitive_harness/m7_meta
import ../src/reflexive/harness_types
import ../src/cognitive_harness/safety_invariants

suite "Passe M7 - Meta-Control Heuristique":

  test "test_new_meta_m7":
    let m = newMetaM7(baseExplore = 0.3, baseLR = 0.05, baseStop = 0.8, baseBudget = 600.0)
    check m.explore_ratio == 0.3
    check m.learning_rate == 0.05
    check m.stop_threshold == 0.8
    check m.effort_budget == 600.0
    check m.false_positive_rate == 0.0
    check m.policy_saturation == 0.0
    check m.current_mode == "explore"

  test "test_update_meta_control_explore_exploit":
    # 1. Tester l'exploration (explore_ratio) en parallele pour isoler l'effet de saturation des politiques
    var mA = newMetaM7(baseExplore = 0.5, adaptSpeed = 0.2)
    var mB = newMetaM7(baseExplore = 0.5, adaptSpeed = 0.2)
    var vars = initStateVariables()
    vars.v1_confidence = 0.1
    vars.v1_uncertainty = 0.9
    vars.v4_stress_level = 0.1

    # Meme variance de recompense pour les deux
    mA.recordReward(1.0)
    mA.recordReward(-1.0)
    mB.recordReward(1.0)
    mB.recordReward(-1.0)

    # mA : faible saturation -> explore ratio doit augmenter plus
    mA.updateMetaControl(vars, reward = 0.0, cycleDuration = 1.0, actionStopped = false, falsePositiveRate = 0.2, policySaturation = 0.1)

    # mB : haute saturation -> explore ratio doit augmenter moins ou diminuer
    mB.updateMetaControl(vars, reward = 0.0, cycleDuration = 1.0, actionStopped = false, falsePositiveRate = 0.2, policySaturation = 0.9)

    check mA.explore_ratio > 0.5
    check mB.explore_ratio < mA.explore_ratio

  test "test_update_meta_control_learning_rate":
    # 2. Tester le taux d'apprentissage (learning_rate) en parallele pour isoler l'effet de la fatigue
    var mA = newMetaM7(baseLR = 0.05, adaptSpeed = 0.2)
    var mB = newMetaM7(baseLR = 0.05, adaptSpeed = 0.2)
    
    # Instance A: faible fatigue
    var varsA = initStateVariables()
    varsA.v1_confidence = 0.2
    varsA.v1_uncertainty = 0.8
    varsA.v3_fatigue_level = 0.1

    # Instance B: haute fatigue
    var varsB = initStateVariables()
    varsB.v1_confidence = 0.2
    varsB.v1_uncertainty = 0.8
    varsB.v3_fatigue_level = 0.9

    # Meme recompense
    mA.recordReward(2.0)
    mA.recordReward(-2.0)
    mB.recordReward(2.0)
    mB.recordReward(-2.0)

    mA.updateMetaControl(varsA, reward = 0.0, cycleDuration = 1.0, actionStopped = false)
    mB.updateMetaControl(varsB, reward = 0.0, cycleDuration = 1.0, actionStopped = false)

    check mA.learning_rate > 0.05
    check mB.learning_rate < mA.learning_rate

  test "test_update_meta_control_stop_threshold":
    # 3. Tester le seuil d'arret (stop_threshold)
    var m = newMetaM7(baseStop = 0.6, adaptSpeed = 0.2)
    var vars = initStateVariables()
    vars.v3_fatigue_level = 0.1
    vars.v4_stress_level = 0.1
    vars.v1_confidence = 0.5

    # Taux de faux positifs eleve -> stop_threshold ↑ (reduit la sensibilite pour eviter les faux arrets)
    m.updateMetaControl(vars, reward = 0.0, cycleDuration = 1.0, actionStopped = false, falsePositiveRate = 0.9, policySaturation = 0.5)
    check m.stop_threshold > 0.6
    let highStop = m.stop_threshold

    # Fatigue & Stress eleves -> stop_threshold ↓ (facilite l'arret)
    vars.v3_fatigue_level = 0.9
    vars.v4_stress_level = 0.9
    m.updateMetaControl(vars, reward = 0.0, cycleDuration = 1.0, actionStopped = false, falsePositiveRate = 0.2, policySaturation = 0.5)
    check m.stop_threshold < highStop

  test "test_update_meta_control_effort_budget":
    # 4. Tester le budget effort (effort_budget)
    var m = newMetaM7(baseBudget = 500.0, adaptSpeed = 0.2)
    var vars = initStateVariables()
    vars.v3_fatigue_level = 0.8

    # Fatigue accumulee -> budget ↓
    m.updateMetaControl(vars, reward = 0.0, cycleDuration = 1.0, actionStopped = false)
    check m.effort_budget < 500.0
    let lowBudget = m.effort_budget

    # Recompense positive -> budget augmente legerement
    vars.v3_fatigue_level = 0.1
    m.updateMetaControl(vars, reward = 1.0, cycleDuration = 1.0, actionStopped = false)
    check m.effort_budget > lowBudget

  test "test_adjust_safety_invariant":
    var m = newMetaM7(baseStop = 0.8, baseBudget = 500.0)
    m.effort_spent = 400.0 # Fatigue elevee = spent/budget = 0.8
    m.stop_threshold = 0.4 # Stress eleve = 1.0 - stop_threshold = 0.6

    var si = SafetyInvariant(level: slStandard)
    m.adjustSafetyInvariant(si)

    # Fatigue elevee & Stress eleve -> seuils abaisses
    check si.max_fatigue < 0.95
    check si.max_stress < 0.9

    # Variance elevee et fatigue moderee -> slParanoid
    m.recordReward(2.0)
    m.recordReward(-2.0)
    m.effort_spent = 350.0 # fatigue > 0.6
    m.adjustSafetyInvariant(si)
    check si.level == slParanoid
