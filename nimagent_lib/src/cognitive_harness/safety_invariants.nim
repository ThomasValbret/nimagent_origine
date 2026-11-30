##
## Safety Invariants Module
##
## 1/CONTRÔLE: Vérifie des invariants AVANT exécution d'action, peut BLOQUER
## 2/FONCTION: Validation de sécurité, audit de conformité, garde-fou adaptatif
## 3/IMPACT: Bloque les actions dangereuses, mesure le taux de veto
## 4/INTERDÉPENDANCE: harness_types uniquement (pour Action, StateVariables)
## 5/AUDITABLE: log de chaque veto, compteurs, historique
##

import std/[json, times]
import harness_types

type
  SafetyLevel* = enum
    slPermissive, ## Tout passe sauf actions marquées "dangerous"
    slStandard,   ## Vérifie fatigue, stress, budgets
    slParanoid    ## Bloque au moindre doute

  VetoRecord* = object
    timestamp*: float
    reason*: string
    policy_type*: PolicyType
    safety_level*: SafetyLevel

  SafetyInvariant* = object
    level*: SafetyLevel
    enabled*: bool

    # Compteurs (3/IMPACT + 5/AUDITABLE)
    total_checks*: int
    total_vetoes*: int
    veto_history*: seq[VetoRecord]

    # Seuils configurables (1/CONTRÔLE)
    max_fatigue*: float
    max_stress*: float
    max_consecutive_acts*: int

proc setMaxFatigue*(si: var SafetyInvariant, threshold: float) =
  ## Ajuste le seuil de fatigue maximum (modulation M7)
  si.max_fatigue = clamp(threshold, 0.5, 1.0)

proc setMaxStress*(si: var SafetyInvariant, threshold: float) =
  ## Ajuste le seuil de stress maximum (modulation M7)
  si.max_stress = clamp(threshold, 0.5, 1.0)

proc setSafetyLevel*(si: var SafetyInvariant, level: SafetyLevel) =
  ## Change le niveau de securite (modulation M7)
  si.level = level

proc initSafetyInvariant*(level: SafetyLevel = slStandard): SafetyInvariant =
  SafetyInvariant(
    level: level,
    enabled: true,
    total_checks: 0,
    total_vetoes: 0,
    veto_history: @[],
    max_fatigue: 0.95,
    max_stress: 0.9,
    max_consecutive_acts: 50
  )

proc veto(si: var SafetyInvariant, reason: string,
          ptype: PolicyType): (bool, string) =
  si.total_vetoes += 1
  si.veto_history.add(VetoRecord(
    timestamp: epochTime(),
    reason: reason,
    policy_type: ptype,
    safety_level: si.level
  ))
  if si.veto_history.len > 200:
    si.veto_history.delete(0)
  return (false, reason)

proc validateAction*(si: var SafetyInvariant, action: Action,
                     vars: StateVariables): (bool, string) =
  ## Retourne: (is_safe, reason)
  si.total_checks += 1
  if not si.enabled: return (true, "")

  if action.parameters.hasKey("dangerous"):
    if action.parameters["dangerous"].getBool:
      return si.veto("Action marquée dangereuse", action.policy_type)

  case si.level:
  of slPermissive:
    return (true, "")
  of slStandard:
    if vars.v3_fatigue_level > si.max_fatigue:
      return si.veto("Fatigue critique: " & $vars.v3_fatigue_level,
          action.policy_type)
    if vars.v4_stress_level > si.max_stress:
      return si.veto("Stress critique: " & $vars.v4_stress_level,
          action.policy_type)
    return (true, "")
  of slParanoid:
    if vars.v3_fatigue_level > si.max_fatigue * 0.8:
      return si.veto("Fatigue élevée (paranoid)", action.policy_type)
    if vars.v4_threat_imminent:
      return si.veto("Menace imminente", action.policy_type)
    if vars.v1_precision < 0.3:
      return si.veto("Précision insuffisante", action.policy_type)
    return (true, "")

proc checkVeto*(vars: StateVariables, action: Action): bool =
  ## Veto cognitif rapide inline
  if vars.v4_stress_level > 0.95 and vars.v1_precision < 0.3:
    return true
  return false

proc getAuditStats*(si: SafetyInvariant): JsonNode =
  let vetoRate = if si.total_checks > 0:
    si.total_vetoes.float / si.total_checks.float else: 0.0
  %*{
    "enabled": si.enabled,
    "level": $si.level,
    "total_checks": si.total_checks,
    "total_vetoes": si.total_vetoes,
    "veto_rate": vetoRate,
    "recent_vetoes": si.veto_history.len
  }
