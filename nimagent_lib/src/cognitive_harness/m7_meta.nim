## M7: Meta-Control Heuristique
## =============================
## Ajuste dynamiquement les parametres des modules M1-M5 selon les signaux V1-V5.
##
## Regles heuristiques (pas de RL — stabilite garantie):
##   - Variance recompense haute  -> explore ↑, learning_rate ↑
##   - Confiance haute              -> explore ↓, learning_rate ↓
##   - Fatigue haute                -> effort_budget ↓, stop_threshold ↓
##   - Stress haut                  -> explore ↓, stop_threshold ↓
##   - Cycle long                   -> effort_budget ↓
##   - Faux positifs haut           -> stop_threshold ↑ (reduit la sensibilite d'arret)
##   - Saturation politiques haute  -> explore ↓ (favorise l'exploitation)
##
## Signaux d'entree : V1-V5 + historique recompenses + duree cycle + taux de faux positifs + saturation des politiques
## Parametres de sortie : explore_ratio, learning_rate, stop_threshold, effort_budget
##

import std/math
import ../reflexive/harness_types
import ./safety_invariants

type
  MetaM7* = object
    ## Meta-controleur : parametres ajustes dynamiquement

    # Parametres calcules (sortie vers M1-M5)
    explore_ratio*: float        ## [0.05, 0.95] : modulation M3 (epsilon-greedy)
    learning_rate*: float        ## [0.001, 0.1] : modulation M5 (TD alpha)
    stop_threshold*: float       ## [0.3, 0.9]   : modulation M4 (surprise/risk)
    effort_budget*: float        ## [50, 2000]   : budget V3 par cycle

    # Parametres de base (neutres)
    base_explore_ratio*: float
    base_learning_rate*: float
    base_stop_threshold*: float
    base_effort_budget*: float

    # Historique pour calculs
    reward_history*: seq[float]     ## Dernieres N recompenses
    cycle_duration_history*: seq[float]
    effort_spent*: float
    cycle_count*: int

    # Nouveaux indicateurs meta
    false_positive_rate*: float     ## Taux de faux positifs de M4
    policy_saturation*: float       ## Saturation des politiques de M3

    # Vitesse d'adaptation (pour eviter oscillations)
    adaptation_speed*: float        ## 0.1 = lent, 0.5 = rapide

    # Mode courant (retro-compatibilite avec getCycleStats)
    current_mode*: string           ## "explore", "exploit", "rest"

proc newMetaM7*(baseExplore: float = 0.3;
                baseLR: float = 0.05;
                baseStop: float = 0.85;
                baseBudget: float = 500.0;
                adaptSpeed: float = 0.2): MetaM7 =
  ## Initialise M7 avec parametres neutres
  result.explore_ratio = baseExplore
  result.learning_rate = baseLR
  result.stop_threshold = baseStop
  result.effort_budget = baseBudget

  result.base_explore_ratio = baseExplore
  result.base_learning_rate = baseLR
  result.base_stop_threshold = baseStop
  result.base_effort_budget = baseBudget

  result.reward_history = @[]
  result.cycle_duration_history = @[]
  result.effort_spent = 0.0
  result.cycle_count = 0
  result.false_positive_rate = 0.0
  result.policy_saturation = 0.0
  result.adaptation_speed = adaptSpeed
  result.current_mode = "explore"

proc recordReward*(m: var MetaM7; reward: float) =
  ## Enregistre une recompense pour calcul de variance
  m.reward_history.add(reward)
  if m.reward_history.len > 20:
    m.reward_history.delete(0)

proc recordCycleDuration*(m: var MetaM7; duration: float) =
  ## Enregistre la duree du cycle
  m.cycle_duration_history.add(duration)
  if m.cycle_duration_history.len > 10:
    m.cycle_duration_history.delete(0)

proc computeRewardVariance*(m: MetaM7): float =
  ## Variance des recompenses sur la fenetre glissante
  if m.reward_history.len < 2:
    return 0.5  ## Defaut : incertitude moderee

  var sum = 0.0
  var sqSum = 0.0
  for r in m.reward_history:
    sum += r
    sqSum += r * r

  let n = m.reward_history.len.float
  let mean = sum / n
  let variance = (sqSum / n) - (mean * mean)

  ## Normalise [0, 1] avec tanh
  return tanh(abs(variance) * 4.0)

proc computeMeanCycleDuration*(m: MetaM7): float =
  ## Duree moyenne des cycles recents
  if m.cycle_duration_history.len == 0:
    return 0.0
  var sum = 0.0
  for d in m.cycle_duration_history:
    sum += d
  return sum / m.cycle_duration_history.len.float

proc clamp01*(v: float): float =
  ## Clamp dans [0, 1]
  if v < 0.0: return 0.0
  if v > 1.0: return 1.0
  return v

proc updateMetaControl*(m: var MetaM7;
                        vars: StateVariables;
                        reward: float;
                        cycleDuration: float;
                        actionStopped: bool;
                        falsePositiveRate: float = 0.0;
                        policySaturation: float = 0.0) =
  ## Met a jour tous les parametres meta selon les signaux V1-V5.
  ## C'est le cœur de l'heuristique M7.

  m.cycle_count += 1
  m.effort_spent += 1.0
  m.false_positive_rate = falsePositiveRate
  m.policy_saturation = policySaturation

  # Enregistrer historique
  m.recordReward(reward)
  m.recordCycleDuration(cycleDuration)

  let alpha = m.adaptation_speed

  # --- Signaux normalises ---
  let confidence = clamp01(vars.v1_confidence)
  let uncertainty = clamp01(vars.v1_uncertainty)
  let fatigue = clamp01(vars.v3_fatigue_level)
  let stress = clamp01(vars.v4_stress_level)
  let urgency = clamp01(vars.v5_urgency)
  let rewardVar = m.computeRewardVariance()
  let meanCycleDur = m.computeMeanCycleDuration()

  # 1. EXPLORE/EXPLOIT RATIO (modulation M3)
  ## Variance haute -> on ne sait pas, il faut explorer
  ## Confiance haute -> on sait deja, exploiter
  ## Stress haut -> se concentrer, moins d'exploration
  ## Saturation des politiques haute -> exploiter plus (reduire l'exploration)
  let saturationAdjustment = (0.5 - policySaturation) * 0.3
  let exploreDelta = (rewardVar * 0.5) + (uncertainty * 0.3) - (confidence * 0.3) - (stress * 0.2) + saturationAdjustment
  m.explore_ratio = clamp01(m.explore_ratio + exploreDelta * alpha)
  ## Borne min pour eviter blocage total
  if m.explore_ratio < 0.05: m.explore_ratio = 0.05
  if m.explore_ratio > 0.95: m.explore_ratio = 0.95

  # 2. LEARNING RATE (modulation M5)
  ## Variance haute -> besoin d'apprendre vite
  ## Confiance haute -> convergence, pas besoin de bouger
  ## Fatigue haute -> apprentissage instable, ralentir
  let lrDelta = (rewardVar * 0.4) + (uncertainty * 0.2) - (confidence * 0.3) - (fatigue * 0.4)
  m.learning_rate = m.learning_rate + lrDelta * alpha
  if m.learning_rate < 0.001: m.learning_rate = 0.001
  if m.learning_rate > 0.1: m.learning_rate = 0.1

  # 3. STOP THRESHOLD (modulation M4)
  ## Fatigue haute -> arret plus facile (baisser le seuil)
  ## Stress haut -> arret plus facile
  ## Confiance haute -> on peut continuer (augmenter le seuil)
  ## Taux de faux positifs haut -> augmenter stop_threshold pour reduire la sensibilite d'arret
  let fpAdjustment = (falsePositiveRate - 0.2) * 0.3 # 0.2 est la cible FP neutre
  let stopDelta = -(fatigue * 0.4) - (stress * 0.3) + (confidence * 0.2) - (urgency * 0.1) + fpAdjustment
  m.stop_threshold = clamp01(m.stop_threshold + stopDelta * alpha)
  if m.stop_threshold < 0.3: m.stop_threshold = 0.3
  if m.stop_threshold > 0.9: m.stop_threshold = 0.9

  # 4. EFFORT BUDGET (modulation V3)
  ## Fatigue accumulee -> budget reduit
  ## Cycle long -> budget reduit
  ## Succes recent (reward positif) -> budget augmente legerement
  var budgetDelta = -(fatigue * 100.0)
  if meanCycleDur > 2.0:  ## Cycle lent
    budgetDelta -= (meanCycleDur * 20.0)
  if reward > 0.0:
    budgetDelta += (reward * 30.0)
  if actionStopped:
    budgetDelta -= 50.0  ## Penalite si arret force

  m.effort_budget = m.effort_budget + budgetDelta * alpha
  if m.effort_budget < 50.0: m.effort_budget = 50.0
  if m.effort_budget > 2000.0: m.effort_budget = 2000.0

  # 5. Mise a jour du mode courant (retro-compatibilite)
  if fatigue > 0.8 and m.cycle_count > 10:
    m.current_mode = "rest"
    ## Recuperation progressive du budget en mode repos
    m.effort_budget += 5.0 * alpha
  elif m.explore_ratio < 0.2:
    m.current_mode = "exploit"
  elif m.explore_ratio > 0.6:
    m.current_mode = "explore"
  else:
    m.current_mode = "mixed"

proc getExploreRatio*(m: MetaM7): float =
  ## Retourne le ratio explore/exploit pour M3
  m.explore_ratio

proc getLearningRate*(m: MetaM7): float =
  ## Retourne le taux d'apprentissage pour M5
  m.learning_rate

proc getStopThreshold*(m: MetaM7): float =
  ## Retourne le seuil d'arret pour M4
  m.stop_threshold

proc getEffortBudget*(m: MetaM7): float =
  ## Retourne le budget effort pour V3
  m.effort_budget

proc getEffortSpent*(m: MetaM7): float =
  ## Retourne l'effort depense
  m.effort_spent

proc adjustSafetyInvariant*(m: MetaM7; si: var SafetyInvariant) =
  ## Ajuste les seuils de SafetyInvariant selon les signaux V1-V5.
  ## Appeler APRES updateMetaControl pour que les parametres soient coherents.

  let fatigue = clamp01(m.effort_spent / m.effort_budget)
  let stress = clamp01(1.0 - m.stop_threshold)  ## inverse du seuil d'arret

  # Fatigue haute -> baisser le seuil de fatigue (arret plus facile)
  let newMaxFatigue = 0.95 - (fatigue * 0.2)
  si.setMaxFatigue(newMaxFatigue)

  # Stress haut -> baisser le seuil de stress
  let newMaxStress = 0.9 - (stress * 0.15)
  si.setMaxStress(newMaxStress)

  # Variance de recompense tres instable -> passer en mode Paranoid
  let rewardVar = computeRewardVariance(m)
  if rewardVar > 0.7 and fatigue > 0.6:
    si.setSafetyLevel(slParanoid)
  elif rewardVar < 0.3 and fatigue < 0.4:
    si.setSafetyLevel(slStandard)
  else:
    si.setSafetyLevel(si.level)  ## pas de changement

proc getMetaStats*(m: MetaM7): string =
  ## Resume textuel des parametres meta pour injection dans contexte LLM
  result = "[M7 Meta-Control] "
  result.add("explore=" & $(int(m.explore_ratio * 100)) & "%")
  result.add(" lr=" & $m.learning_rate)
  result.add(" stop_thr=" & $m.stop_threshold)
  result.add(" budget=" & $(m.effort_budget.int))
  result.add(" cycles=" & $m.cycle_count)
