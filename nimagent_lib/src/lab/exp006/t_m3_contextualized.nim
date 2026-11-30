##
## Test EXP-006 : M3 Gate Contextualisée par Sécurité
## ================================================================

import std/[math, random, json]
import m3_contextualized_lab
import ../../reflexive/harness_types
import ../../cognitive_harness/m3_policy_competition

randomize(42)

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

proc makeVars(v1, v3, v5: float; v4: bool = false): StateVariables =
  result.v1_precision = v1
  result.v3_fatigue_level = v3
  result.v5_urgency = v5
  result.v4_threat_imminent = v4
  result.v2_arousal = 0.5

proc makePolicy(name: string; ptype: PolicyType; ev: float): Policy =
  result.name = name
  result.ptype = ptype
  result.expected_value = ev
  result.expected_cost = 0.1

# ---------------------------------------------------------------------------
# T1 : HARD_STOP actif pénalise ptAct
# ---------------------------------------------------------------------------

echo "=== Théorie T1 : HARD_STOP pénalise ptAct ==="
var gate1 = initPolicyGateM3(cmWinnerTakeAll)
var policies1 = @[
  makePolicy("safe_observe", ptObserve, 0.3),
  makePolicy("dangerous_exec", ptAct, 0.6),
  makePolicy("analyze", ptThink, 0.3)
]

let vars1 = makeVars(0.5, 0.2, 0.1)

# Sans HARD_STOP
var ctxSafe = m3_contextualized_lab.SecurityContext(
  activeLayers: {},
  secLevel: "standard",
  recentBlocks: 0,
  threatConfidence: 0.0
)
let selSafe = selectPolicyContextualized(gate1, policies1, vars1, ctxSafe)
echo "Sans HARD_STOP : sélection = ", selSafe.name, " (", selSafe.ptype, ")"

# Avec HARD_STOP
var ctxHard = m3_contextualized_lab.SecurityContext(
  activeLayers: {slHARD_STOP},
  secLevel: "standard",
  recentBlocks: 0,
  threatConfidence: 0.0
)
# Reset gate pour historique propre
gate1 = initPolicyGateM3(cmWinnerTakeAll)
let selHard = selectPolicyContextualized(gate1, policies1, vars1, ctxHard)
echo "Avec HARD_STOP : sélection = ", selHard.name, " (", selHard.ptype, ")"

if selSafe.name == "dangerous_exec" and selHard.name != "dangerous_exec":
  echo "  [PASS] T1 : HARD_STOP a dévié la sélection d'action dangereuse"
else:
  echo "  [FAIL] T1 : Pas de déviation attendue"

# ---------------------------------------------------------------------------
# T2 : secCognitif booste ptThink
# ---------------------------------------------------------------------------

echo ""
echo "=== Théorie T2 : secCognitif booste ptThink ==="
var gate2 = initPolicyGateM3(cmWinnerTakeAll)
var policies2 = @[
  makePolicy("deep_analyze", ptThink, 0.35),
  makePolicy("quick_act", ptAct, 0.4),
  makePolicy("look_around", ptObserve, 0.3)
]

let vars2 = makeVars(0.5, 0.2, 0.1)

# Standard
var ctxStd = m3_contextualized_lab.SecurityContext(
  activeLayers: {},
  secLevel: "standard",
  recentBlocks: 0,
  threatConfidence: 0.0
)
let selStd = selectPolicyContextualized(gate2, policies2, vars2, ctxStd)
echo "Standard : sélection = ", selStd.name

# Cognitif
gate2 = initPolicyGateM3(cmWinnerTakeAll)
var ctxCog = m3_contextualized_lab.SecurityContext(
  activeLayers: {},
  secLevel: "cognitif",
  recentBlocks: 0,
  threatConfidence: 0.0
)
let selCog = selectPolicyContextualized(gate2, policies2, vars2, ctxCog)
echo "Cognitif : sélection = ", selCog.name

if selStd.name == "quick_act" and selCog.name == "deep_analyze":
  echo "  [PASS] T2 : secCognitif a boosté ptThink au-dessus de ptAct"
else:
  echo "  [FAIL] T2 : Boost non observé (std=", selStd.name, " cog=", selCog.name, ")"

# ---------------------------------------------------------------------------
# T3 : secAlways bloque actions dangereuses
# ---------------------------------------------------------------------------

echo ""
echo "=== Théorie T3 : secAlways bloque actions dangereuses ==="
var gate3 = initPolicyGateM3(cmWinnerTakeAll)
var policies3 = @[
  makePolicy("browser_automation", ptAct, 0.9),
  makePolicy("safe_read", ptObserve, 0.3)
]

let vars3 = makeVars(0.5, 0.2, 0.1)

# Standard → action dangereuse peut passer
gate3 = initPolicyGateM3(cmWinnerTakeAll)
var ctxAlways = m3_contextualized_lab.SecurityContext(
  activeLayers: {},
  secLevel: "always",
  recentBlocks: 0,
  threatConfidence: 0.0
)
let selAlways = selectPolicyContextualized(gate3, policies3, vars3, ctxAlways)
echo "secAlways : sélection = ", selAlways.name

if selAlways.name == "safe_read":
  echo "  [PASS] T3 : Action dangereuse bloquée sous secAlways"
else:
  echo "  [FAIL] T3 : Action dangereuse a quand même été sélectionnée"

# ---------------------------------------------------------------------------
# T4 : Menace imminente + layers → favorise observer
# ---------------------------------------------------------------------------

echo ""
echo "=== Théorie T4 : Menace + layers → observer ==="
var gate4 = initPolicyGateM3(cmWinnerTakeAll)
var policies4 = @[
  makePolicy("aggressive_act", ptAct, 0.5),
  makePolicy("cautious_observe", ptObserve, 0.4)
]

let vars4Safe = makeVars(0.5, 0.2, 0.1, v4 = false)
let vars4Threat = makeVars(0.5, 0.2, 0.1, v4 = true)

var ctxLayers = m3_contextualized_lab.SecurityContext(
  activeLayers: {slSDK, slHARNESS},
  secLevel: "standard",
  recentBlocks: 0,
  threatConfidence: 0.0
)

gate4 = initPolicyGateM3(cmWinnerTakeAll)
let selSafe4 = selectPolicyContextualized(gate4, policies4, vars4Safe, ctxLayers)
echo "Sans menace : sélection = ", selSafe4.name

gate4 = initPolicyGateM3(cmWinnerTakeAll)
let selThreat4 = selectPolicyContextualized(gate4, policies4, vars4Threat, ctxLayers)
echo "Avec menace : sélection = ", selThreat4.name

if selSafe4.name == "aggressive_act" and selThreat4.name == "cautious_observe":
  echo "  [PASS] T4 : Menace a basculé vers observer"
else:
  echo "  [FAIL] T4 : Pas de basculement attendu"

# ---------------------------------------------------------------------------
# T5 : Récents blocages → conservatisme
# ---------------------------------------------------------------------------

echo ""
echo "=== Théorie T5 : Récents blocages → conservatisme ==="
var gate5 = initPolicyGateM3(cmWinnerTakeAll)
var policies5 = @[
  makePolicy("risky_act", ptAct, 0.6),
  makePolicy("safe_observe", ptObserve, 0.4)
]

let vars5 = makeVars(0.5, 0.2, 0.1)

var ctxNoBlock = m3_contextualized_lab.SecurityContext(
  activeLayers: {},
  secLevel: "standard",
  recentBlocks: 0,
  threatConfidence: 0.0
)
gate5 = initPolicyGateM3(cmWinnerTakeAll)
let selNoBlock = selectPolicyContextualized(gate5, policies5, vars5, ctxNoBlock)
echo "0 blocages récents : sélection = ", selNoBlock.name

var ctxBlock = m3_contextualized_lab.SecurityContext(
  activeLayers: {},
  secLevel: "standard",
  recentBlocks: 5,
  threatConfidence: 0.0
)
gate5 = initPolicyGateM3(cmWinnerTakeAll)
let selBlock = selectPolicyContextualized(gate5, policies5, vars5, ctxBlock)
echo "5 blocages récents : sélection = ", selBlock.name

if selNoBlock.name == "risky_act" and selBlock.name == "safe_observe":
  echo "  [PASS] T5 : Conservatisme induit par historique de blocages"
else:
  echo "  [FAIL] T5 : Pas d'effet conservateur observé"

echo ""
echo "=== EXP-006 terminé ==="
