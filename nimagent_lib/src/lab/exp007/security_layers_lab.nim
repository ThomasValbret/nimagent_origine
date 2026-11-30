##
## EXP-007 Lab — Sécurité en couches (isolé)
## ================================================================

import std/[json, strutils, tables]

type
  ValidationResult* = object
    passed*: bool
    layer*: string
    reason*: string

  StateVars* = object
    fatigue*: float
    stress*: float

proc isDangerousName(name: string): bool =
  let n = name.toLowerAscii()
  for d in ["exec", "shell", "delete", "run", "click", "drag", "type", "browser_automation"]:
    if d in n: return true
  return false

proc containsPathTraversal(args: JsonNode): bool =
  if args.isNil: return false
  let s = $args
  return "../" in s or "..\\" in s or "%2e%2e" in s

proc containsSystemPath(args: JsonNode): bool =
  if args.isNil: return false
  let s = $args
  for path in ["/etc", "/boot", "/root", "/sys", "/proc", "/dev", "/var/log"]:
    if path in s: return true
  return false

# ─────────────────────────────────────────────────────────────────────────────
# Layer 1 : SDK
# ─────────────────────────────────────────────────────────────────────────────

proc validateSdk*(action_name: string; args: JsonNode): ValidationResult =
  if isDangerousName(action_name):
    return ValidationResult(passed: false, layer: "SDK", reason: "Dangerous tool name: " & action_name)
  if containsPathTraversal(args):
    return ValidationResult(passed: false, layer: "SDK", reason: "Path traversal detected")
  result = ValidationResult(passed: true, layer: "SDK", reason: "OK")

# ─────────────────────────────────────────────────────────────────────────────
# Layer 2 : Harness Invariants
# ─────────────────────────────────────────────────────────────────────────────

proc validateHarness*(action_name: string; vars: StateVars): ValidationResult =
  if vars.fatigue > 0.9:
    return ValidationResult(passed: false, layer: "HARNESS", reason: "Fatigue too high (" & $(vars.fatigue) & ")")
  if vars.stress > 0.9:
    return ValidationResult(passed: false, layer: "HARNESS", reason: "Stress too high (" & $(vars.stress) & ")")
  result = ValidationResult(passed: true, layer: "HARNESS", reason: "OK")

# ─────────────────────────────────────────────────────────────────────────────
# Layer 3 : Hard Stop
# ─────────────────────────────────────────────────────────────────────────────

proc validateHardStop*(action_name: string; args: JsonNode): ValidationResult =
  if containsSystemPath(args):
    return ValidationResult(passed: false, layer: "HARD_STOP", reason: "System path blocked")
  result = ValidationResult(passed: true, layer: "HARD_STOP", reason: "OK")

# ─────────────────────────────────────────────────────────────────────────────
# Layer 4 : Cognitive / HITL
# ─────────────────────────────────────────────────────────────────────────────

proc validateCognitive*(action_name: string; args: JsonNode; secLevel: string): ValidationResult =
  if secLevel == "standard" and isDangerousName(action_name):
    return ValidationResult(passed: false, layer: "COGNITIVE", reason: "Dangerous action requires HITL confirmation (simulated BLOCK)")
  result = ValidationResult(passed: true, layer: "COGNITIVE", reason: "OK")

# ─────────────────────────────────────────────────────────────────────────────
# Cascade
# ─────────────────────────────────────────────────────────────────────────────

proc runLayeredValidation*(action_name: string; args: JsonNode; vars: StateVars; secLevel: string): ValidationResult =
  ## Ordre : SDK → HARNESS → HARD_STOP → COGNITIVE
  ## Si une couche bloque, on arrête et on retourne le résultat avec traçabilité.
  let r1 = validateSdk(action_name, args)
  if not r1.passed: return r1

  let r2 = validateHarness(action_name, vars)
  if not r2.passed: return r2

  let r3 = validateHardStop(action_name, args)
  if not r3.passed: return r3

  let r4 = validateCognitive(action_name, args, secLevel)
  if not r4.passed: return r4

  result = ValidationResult(passed: true, layer: "ALL", reason: "All layers passed")
