##
## M4: Fast Interrupt / Stop / Brake
##
## Responsabilité: voie d'interruption prioritaire, à latence courte
## - Suppression globale de l'action (motor brake)
## - Gel de certains writes WM
## - Déclencheurs explicites: surprise, violation contrainte, risque
##
## Contrainte NON déléguable à LLM:
## - Doit garantir override DUR, pas "prompting"
## - Latence critique (temps-réel)
## - Sécurité (arrêt d'urgence)
##

import std/[json, times, tables]
import ../reflexive/harness_types

type
  StopTrigger* = enum
    stSurprise,          ## Erreur de prédiction forte
    stConstraintViolation, ## Violation contrainte interne/externe
    stRiskDetected,      ## Danger imminent
    stUserInterrupt,     ## Arrêt demandé par humain
    stBudgetExceeded,    ## Ressources dépassées
    stTimeOut            ## Timeout d'exécution

  StopLevel* = enum
    slSoft,              ## Avertissement, peut continuer
    slHard,              ## Arrêt action en cours
    slCritical           ## Arrêt global agent

  StopEvent* = object
    trigger*: StopTrigger
    level*: StopLevel
    timestamp*: float
    reason*: string
    context*: JsonNode

  StopM4* = object
    ## M4: Hard Stop / Brake
    enabled*: bool                 ## Actif ?
    default_level*: StopLevel     ## Niveau par défaut
    
    # Seuils de déclenchement
    surprise_threshold*: float      ## PE pour déclencher stop
    risk_threshold*: float          ## Niveau risque critique
    
    # État
    last_stop*: StopEvent           ## Dernier arrêt
    stop_count*: int                ## Compteur d'arrêts
    
    # Historique pour apprentissage
    stop_history*: seq[StopEvent]
    
    # Callbacks externes (hooks)
    on_stop*: proc(event: StopEvent) {.closure.}

proc setSurpriseThreshold*(s: var StopM4, threshold: float) =
  ## Met à jour le seuil de surprise (modulation M7)
  s.surprise_threshold = clamp(threshold, 0.1, 0.99)

proc setRiskThreshold*(s: var StopM4, threshold: float) =
  ## Met à jour le seuil de risque (modulation M7)
  s.risk_threshold = clamp(threshold, 0.1, 0.99)

proc initStopM4*(defaultLevel: StopLevel = slHard,
                 surpriseThreshold: float = 0.95,
                 riskThreshold: float = 0.9): StopM4 =
  ## Initialise M4
  StopM4(
    enabled: true,
    default_level: defaultLevel,
    surprise_threshold: surpriseThreshold,
    risk_threshold: riskThreshold,
    last_stop: StopEvent(),
    stop_count: 0,
    stop_history: @[],
    on_stop: nil
  )

proc checkStop*(s: var StopM4, 
                obs: Observation,
                vars: StateVariables,
                action: Action): (bool, StopLevel, string) =
  ## Vérifie si un arrêt doit être déclenché
  ## Retourne: (should_stop, level, reason)
  
  if not s.enabled:
    return (false, slSoft, "")
  
  # 1. Check surprise (prédiction violation)
  if obs.obs_type == otSurprise:
    if obs.salience > s.surprise_threshold:
      let level = if vars.v4_threat_imminent: slCritical else: slHard
      let reason = "Surprise détectée: " & $obs.salience
      return (true, level, reason)
  
  # 2. Check risque (V4 + contexte)
  if vars.v4_threat_imminent or vars.v4_stress_level > s.risk_threshold:
    let reason = "Régime menace/stress critique"
    return (true, slHard, reason)
  
  # 3. Check action dangereuse (via métadonnées)
  if action.parameters.hasKey("dangerous"):
    if action.parameters["dangerous"].getBool:
      return (true, slCritical, "Action marquée comme dangereuse")
  
  # 4. Check budget/timeout
  if vars.v3_fatigue_level > 0.95:
    return (true, slSoft, "Fatigue critique - pause recommandée")
  
  # 5. Check stop-cue externe
  if obs.obs_type == otStopCue:
    return (true, slHard, "Signal d'arrêt externe reçu")
  
  return (false, slSoft, "")

proc triggerStop*(s: var StopM4, 
                  trigger: StopTrigger,
                  level: StopLevel,
                  reason: string,
                  context: JsonNode = newJNull()): StopEvent =
  ## Déclenche un arrêt explicite
  
  let event = StopEvent(
    trigger: trigger,
    level: level,
    timestamp: epochTime(),
    reason: reason,
    context: context
  )
  
  s.last_stop = event
  s.stop_count += 1
  s.stop_history.add(event)
  
  # Garder seulement les 100 derniers
  if s.stop_history.len > 100:
    s.stop_history.delete(0)
  
  # Appeler callback si présent
  if s.on_stop != nil:
    s.on_stop(event)
  
  result = event

proc applyStop*(s: var StopM4, 
                action: var Action,
                level: StopLevel): bool =
  ## Applique l'arrêt à une action
  ## Retourne vrai si l'action a été arrêtée
  
  case level:
  of slSoft:
    # Avertissement seulement
    action.stopped = false
    return false
    
  of slHard:
    # Arrêt action mais agent continue
    action.stopped = true
    action.outcome = aoAborted
    return true
    
  of slCritical:
    # Arrêt critique
    action.stopped = true
    action.outcome = aoAborted
    return true

proc disable*(s: var StopM4) =
  ## Désactive M4 (pour tests/debug uniquement!)
  s.enabled = false

proc enable*(s: var StopM4) =
  ## Réactive M4
  s.enabled = true

proc getStopStats*(s: StopM4): JsonNode =
  ## Statistiques d'arrêt
  result = %*{
    "enabled": s.enabled,
    "total_stops": s.stop_count,
    "last_trigger": s.last_stop.trigger,
    "last_reason": s.last_stop.reason,
    "surprise_threshold": s.surprise_threshold,
    "risk_threshold": s.risk_threshold
  }

proc requiresGlobalBrake*(level: StopLevel): bool =
  ## Détermine si le niveau demande un arrêt global
  level == slCritical
