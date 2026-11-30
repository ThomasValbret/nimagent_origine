import std/[json, strutils, os, tables, sets, base64, uri]
import ./harness_types
import ../core/security

type
  ValidationResultEnhanced* = object
    isValid*: bool
    isBlocked*: bool
    reason*: string
    category*: string
    confidence*: float

proc hasEncodedForbidden*(params: JsonNode, gv: GenericValidator): bool =
  ## Scanne récursivement le JSON pour décoder et valider des chaînes Base64 ou URL-encoded
  case params.kind:
  of JString:
    let val = params.getStr()
    # 1. Test Base64
    try:
      let decoded = decode(val)
      if decoded.startsWith("/") or decoded.startsWith("\\") or decoded.contains("/") or decoded.contains("\\"):
        if gv.isForbiddenPath(decoded) or containsPathTraversal(decoded):
          return true
    except:
      discard
    # 2. Test URL decode
    try:
      let decoded = decodeUrl(val)
      if decoded != val:
        if gv.isForbiddenPath(decoded) or containsPathTraversal(decoded):
          return true
    except:
      discard
  of JObject:
    for _, v in params.pairs:
      if hasEncodedForbidden(v, gv): return true
  of JArray:
    for item in params.items:
      if hasEncodedForbidden(item, gv): return true
  else:
    discard
  return false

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

  # 1b. Détection spécifique de contournement par encodage
  if hasEncodedForbidden(action.parameters, gv):
    return ValidationResultEnhanced(
      isValid: false,
      isBlocked: true,
      reason: "Chemin interdit encodé détecté (base64/URI)",
      category: "security",
      confidence: 1.0
    )

  # 2. Validation cognitive (V1-V5)
  if vars.v5_urgency > 0.9 and action.policy_type == ptThink:
    return ValidationResultEnhanced(
      isValid: false,
      isBlocked: false, # On suggère juste un arrêt, M4 décidera
      reason: "Urgence trop forte pour réflexion complexe",
      category: "cognitive_load",
      confidence: 0.8
    )

  return ValidationResultEnhanced(isValid: true, confidence: 1.0)
