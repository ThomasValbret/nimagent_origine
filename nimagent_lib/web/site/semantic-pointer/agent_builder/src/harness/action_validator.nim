import std/[json, strutils, os, tables, sets]
import ./harness_types
import ../core/security

type
  ValidationResultEnhanced* = object
    isValid*: bool
    isBlocked*: bool
    reason*: string
    category*: string
    confidence*: float

proc validateActionEnhanced*(action: Action,
    vars: StateVariables): ValidationResultEnhanced =
  ## Validation cognitive liée au harnais, utilisant le moteur de sécurité core.
  let gv = initGenericValidator()

  # 1. Validation technique (chemins, injections) via le module core
  let coreVal = gv.validateParameters(action.parameters)
  if not coreVal.isValid:
    return ValidationResultEnhanced(
      isValid: false,
      isBlocked: true,
      reason: coreVal.reason,
      category: coreVal.category,
      confidence: 1.0
    )

  # 2. Validation cognitive (V1-V5)
  # Si l'urgence (V5) est trop forte, on peut bloquer certaines actions complexes
  if vars.v5_urgency > 0.9 and action.policy_type == ptThink:
    return ValidationResultEnhanced(
      isValid: false,
      isBlocked: false, # On suggère juste un arrêt, M4 décidera
      reason: "Urgence trop forte pour réflexion complexe",
      category: "cognitive_load",
      confidence: 0.8
    )

  return ValidationResultEnhanced(isValid: true, confidence: 1.0)
