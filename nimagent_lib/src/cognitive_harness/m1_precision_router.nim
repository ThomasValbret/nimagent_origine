##
## M1: Selective Routing / Gain Control (Weighted by Precision)
##
## Responsabilité: pondérer et router les signaux selon la précision V1
## - Gain sur admission perceptive
## - Pondération des erreurs de prédiction (pour M5)
## - Biais sur compétition de politiques (pour M3)
## - Ajustement des seuils décisionnels (pour M2)
##
## Contrainte NON déléguable à LLM:
## - Doit être réglage quantitatif continu, pas narration
## - Latence critique pour réactivité
## - Calibration V1↔performance mesurable
##

import std/[math, tables, times]
import ../reflexive/harness_types

type
  RoutingWeights* = object
    ## Poids de sortie du routeur M1
    perceptual_gain*: float    ## [0,1] Admission perceptive
    pe_weight*: float          ## Pondération erreur prédiction
    policy_bias*: float        ## Biais compétition politiques
    decision_threshold*: float ## Seuil accumulateur décision
    write_enable_gain*: float  ## Contrôle écriture WM

  RouterM1* = object
    ## M1: Contrôleur de gain/precision
    baseline_threshold*: float ## Seuil de base pour routing
    adaptation_rate*: float    ## Vitesse d'adaptation du gain

    # Cache pour calibration
    v1_history*: seq[float]    ## Historique V1 pour stabilité
    gain_history*: seq[float]  ## Historique des gains appliqués

    # EXP-005 : Adaptation contextuelle
    recent_sources*: Table[string, float]  ## Dernière admission par source (epochTime)
    allostatic_k*: float                  ## Coefficient stress (T1)
    allostatic_m*: float                  ## Coefficient precision (T1)

proc initRouterM1*(baseline: float = 0.5,
                   adaptRate: float = 0.1): RouterM1 =
  ## Initialise M1 avec paramètres par défaut
  RouterM1(
    baseline_threshold: baseline,
    adaptation_rate: adaptRate,
    v1_history: @[],
    gain_history: @[],
    recent_sources: initTable[string, float](),
    allostatic_k: 0.5,
    allostatic_m: 0.3
  )

proc computeRouting*(r: var RouterM1,
                     obs: Observation,
                     vars: StateVariables): RoutingWeights =
  ## Calcule les poids de routing M1 basés sur V1 et observation
  ##
  ## Formule: gain = f(V1_precision, salience_obs, V2_arousal)
  ## - V1 haut = gain élevé (confiance = exploitation)
  ## - V1 bas = gain réduit (incertain = plus de filtrage)
  ## - salience élevée peut override si urgent

  let v1 = vars.v1_precision
  let v2 = vars.v2_arousal
  let v5 = vars.v5_urgency

  # Gain perceptuel: modulé par V1 mais boosté par urgence
  let baseGain = v1 # Confiance = gain par défaut
  let urgencyBoost = v5 * 0.3 # Jusqu'à +30% si urgent
  let arousalMod = 0.8 + (v2 * 0.4) # 0.8-1.2 selon éveil

  result.perceptual_gain = min(1.0, (baseGain + urgencyBoost) * arousalMod)

  # Pondération erreur de prédiction: plus V1 est bas, plus on pondère PE
  # (quand incertain, on apprend davantage)
  result.pe_weight = 1.0 - (v1 * 0.5) # 0.5-1.0
  
  # Biais politiques: V1 haut = exploitation (baisse exploration)
  result.policy_bias = v1 # Biais vers politiques familières
  
  # Seuil décisionnel: V5 urgent = seuil bas (décision rapide)
  # V3 fatigué = seuil haut (évite erreurs)
  let urgencyFactor = 1.0 - (v5 * 0.5) # 0.5-1.0
  let fatigueFactor = 0.7 + (vars.v3_fatigue_level * 0.6)       # 0.7-1.3
  result.decision_threshold = 0.5 * urgencyFactor * fatigueFactor

  # Write enable: V4 menace et V2 bas = moins d'écriture (conservateur)
  let threatInhib = if vars.v4_threat_imminent: 0.5 else: 1.0
  let vigilanceBoost = v2 * 0.2 # Vigilance légèrement boost
  result.write_enable_gain = min(1.0, result.perceptual_gain * threatInhib + vigilanceBoost)

  # Mise à jour historique
  r.v1_history.add(v1)
  if r.v1_history.len > 100:
    r.v1_history.delete(0)
  r.gain_history.add(result.perceptual_gain)
  if r.gain_history.len > 100:
    r.gain_history.delete(0)

proc computeThreshold*(r: RouterM1; vars: StateVariables): float =
  ## T1 : Allostatic calibration — seuil dynamique selon contexte
  ## threshold = base + k*stress - m*precision
  result = r.baseline_threshold +
           r.allostatic_k * vars.v4_stress_level -
           r.allostatic_m * vars.v1_precision
  result = clamp(result, 0.1, 0.95)

proc shouldAdmit*(r: var RouterM1, weights: RoutingWeights,
                obs: Observation; vars: StateVariables): bool =
  ## Décision d'admission du signal
  ## T2 : Surprise gating — bypass inconditionnel pour les surprises
  if obs.obs_type == otSurprise:
    r.recent_sources[obs.source] = epochTime()
    return true

  let threshold = computeThreshold(r, vars)

  ## T3 : Habituation — si même source vue < 3s, gain *= 0.5
  var gain = weights.perceptual_gain
  let now = epochTime()
  if r.recent_sources.hasKey(obs.source):
    let lastSeen = r.recent_sources[obs.source]
    if now - lastSeen < 3.0:
      gain *= 0.5

  let weightedSalience = obs.salience * gain
  if weightedSalience >= threshold:
    r.recent_sources[obs.source] = now
    return true
  else:
    return false

proc calibrate*(r: var RouterM1, actualPerformance: float) =
  ## Auto-calibration du seuil basée sur performance
  ## Si V1 était haut mais performance basse = surconfiance
  ## Si V1 était bas mais performance haute = sous-confiance
  if r.v1_history.len == 0 or r.gain_history.len == 0:
    return

  let recentV1 = r.v1_history[^1]
  let calibrationError = recentV1 - actualPerformance # Positif = surconfiance

  # Ajustement adaptatif du seuil
  r.baseline_threshold = r.baseline_threshold +
                         (calibrationError * r.adaptation_rate)
  r.baseline_threshold = clamp(r.baseline_threshold, 0.1, 0.9)

proc getGainStats*(r: RouterM1): tuple[meanV1: float, meanGain: float,
    stability: float] =
  ## Statistiques pour monitoring et debug
  if r.v1_history.len == 0:
    return (0.5, 0.5, 0.0)

  var sumV1 = 0.0
  var sumGain = 0.0
  for v in r.v1_history:
    sumV1 += v
  for g in r.gain_history:
    sumGain += g

  let meanV1 = sumV1 / r.v1_history.len.float
  let meanGain = sumGain / r.gain_history.len.float

  # Variance des gains comme mesure de stabilité
  var varGain = 0.0
  for g in r.gain_history:
    varGain += (g - meanGain) ^ 2
  let stability = 1.0 - min(1.0, varGain / r.gain_history.len.float)

  result = (meanV1: meanV1, meanGain: meanGain, stability: stability)
