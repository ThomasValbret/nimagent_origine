##
## EXP-006 Lab — M3 Gate Contextualisée par Sécurité (isolé)
## ================================================================
##
## Théorie T1 : Si HARD_STOP est actif, ptAct est pénalisé.
## Théorie T2 : Si secLevel = secCognitif, ptThink est boosté.
## Théorie T3 : Si action dangereuse en candidate + secStandard → bloquée.

import std/[math, tables, json, random, strutils]
import ../../reflexive/harness_types
import ../../cognitive_harness/m3_policy_competition

type
  SecurityLayer* = enum
    slSDK, slHARNESS, slHARD_STOP, slCOGNITIVE, slHITL

  SecurityContext* = object
    activeLayers*: set[SecurityLayer]
    secLevel*: string        ## "none", "standard", "cognitif", "always"
    recentBlocks*: int       ## Nombre de blocages récents (M6 log)
    threatConfidence*: float ## 0.0-1.0, agrégé de V4

proc isDangerousName(name: string): bool =
  let n = name.toLowerAscii()
  const bad = ["browser_automation", "exec", "bash", "shell", "sudo",
               "mouse_click", "keyboard_type", "delete_"]
  for b in bad:
    if b in n: return true
  return false

proc applySecurityModulation(gate: var PolicyGateM3;
                              ctx: SecurityContext;
                              vars: StateVariables) =
  ## Modifie les expected_value des politiques selon le contexte de sécurité.
  ## Doit être appelée APRÈS computeValues standard.

  for i in 0..<gate.policies.len:
    var p = gate.policies[i]
    var modulator = 0.0

    # --- T1 : HARD_STOP actif → pénaliser les actions dangereuses ---
    if slHARD_STOP in ctx.activeLayers:
      if p.ptype == ptAct and isDangerousName(p.name):
        modulator -= 0.3
      elif p.ptype == ptAct:
        modulator -= 0.1

    # --- T2 : secCognitif → booster la réflexion ---
    if ctx.secLevel == "cognitif":
      if p.ptype == ptThink:
        modulator += 0.2
      elif p.ptype == ptAct and isDangerousName(p.name):
        modulator -= 0.5

    # --- T3 : secAlways → tout ptAct dangereux bloqué ---
    if ctx.secLevel == "always":
      if p.ptype == ptAct and isDangerousName(p.name):
        p.expected_value = -Inf
        gate.policies[i] = p
        continue

    # --- T4 : Menace imminente (V4) + layer actif → observer plutôt qu'agir ---
    if vars.v4_threat_imminent and ctx.activeLayers != {}:
      if p.ptype == ptObserve:
        modulator += 0.15
      elif p.ptype == ptAct:
        modulator -= 0.2

    # --- T5 : Récents blocages → conservatisme croissant ---
    if ctx.recentBlocks > 0:
      let penalty = min(ctx.recentBlocks.float * 0.05, 0.3)
      if p.ptype == ptAct:
        modulator -= penalty

    p.expected_value += modulator
    gate.policies[i] = p

proc selectPolicyContextualized*(gate: var PolicyGateM3;
                                 policies: seq[Policy];
                                 vars: StateVariables;
                                 ctx: SecurityContext): Policy =
  ## Sélectionne une politique en intégrant le contexte de sécurité.
  gate.setPolicies(policies)
  gate.computeValues(vars)
  applySecurityModulation(gate, ctx, vars)

  if gate.policies.len == 0:
    return Policy(ptype: ptObserve, name: "default_observe")

  var selected: Policy
  var selected_idx = 0

  case gate.competition_method:
  of cmWinnerTakeAll:
    var max_val = -Inf
    for i in 0..<gate.policies.len:
      if gate.policies[i].expected_value > max_val:
        max_val = gate.policies[i].expected_value
        selected = gate.policies[i]
        selected_idx = i

  of cmSoftmax:
    var exp_sum = 0.0
    var exp_vals = newSeq[float](gate.policies.len)
    for i in 0..<gate.policies.len:
      exp_vals[i] = exp(gate.policies[i].expected_value / gate.temperature)
      exp_sum += exp_vals[i]
    let r = rand(1.0)
    var cumsum = 0.0
    for i in 0..<gate.policies.len:
      cumsum += exp_vals[i] / exp_sum
      if r <= cumsum:
        selected = gate.policies[i]
        selected_idx = i
        break

  of cmEpsilonGreedy:
    # Réduire epsilon si menace + layers (moins d'exploration)
    var effEpsilon = gate.epsilon
    if vars.v4_threat_imminent and ctx.activeLayers != {}:
      effEpsilon = effEpsilon * 0.5
    if rand(1.0) < effEpsilon:
      selected_idx = rand(gate.policies.len - 1)
      selected = gate.policies[selected_idx]
    else:
      var max_val = -Inf
      for i in 0..<gate.policies.len:
        if gate.policies[i].expected_value > max_val:
          max_val = gate.policies[i].expected_value
          selected = gate.policies[i]
          selected_idx = i

  # Historique et inhibition
  gate.last_suppressed = @[]
  for i in 0..<gate.policies.len:
    if i != selected_idx:
      gate.last_suppressed.add(gate.policies[i])
  gate.selected_policy = selected
  gate.selection_history.add(selected)
  if gate.selection_history.len > 50:
    gate.selection_history.delete(0)
  if gate.repetition_counter.hasKey(selected.name):
    gate.repetition_counter[selected.name] += 1
  else:
    gate.repetition_counter[selected.name] = 1

  result = selected
