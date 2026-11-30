##
## Test EXP-005 : Router M1 adaptatif
## ===================================

import std/[math, times, random, os]
import m1_adaptive_lab

randomize(epochTime().int)

# ─────────────────────────────────────────────────────────────────────────────
# Génération de 100 observations
# ─────────────────────────────────────────────────────────────────────────────

var obsSeq: seq[Observation]
for i in 0..<30:
  obsSeq.add(Observation(salience: 0.3 + rand(0.5), obs_type: otPerceptual, source: "sensor"))
for i in 0..<30:
  obsSeq.add(Observation(salience: 0.3 + rand(0.5), obs_type: otEvent, source: "event"))
for i in 0..<20:
  obsSeq.add(Observation(salience: 0.8 + rand(0.2), obs_type: otSurprise, source: "surprise_" & $i))
for i in 0..<20:
  obsSeq.add(Observation(salience: 0.4, obs_type: otCommand, source: "heartbeat"))

# ─────────────────────────────────────────────────────────────────────────────
# T1 : Allostatic calibration sous stress
# ─────────────────────────────────────────────────────────────────────────────

echo "=== Théorie T1 : Allostatic calibration ==="
var routerStress = initRouterM1Lab()
var varsStress = StateVariables(v1_precision: 0.5, v2_arousal: 0.8, v3_fatigue_level: 0.6, v4_stress_level: 0.8, v5_urgency: 0.7)
let statsStress = runBatch(routerStress, obsSeq, varsStress)
echo "Stress V4=0.8 — admis : ", statsStress.admitted, " / ", statsStress.total, " (", (statsStress.admitted.float / statsStress.total.float * 100).int, "%)"

var routerNormal = initRouterM1Lab()
var varsNormal = StateVariables(v1_precision: 0.9, v2_arousal: 0.4, v3_fatigue_level: 0.2, v4_stress_level: 0.2, v5_urgency: 0.3)
let statsNormal = runBatch(routerNormal, obsSeq, varsNormal)
echo "Normal V4=0.2 — admis : ", statsNormal.admitted, " / ", statsNormal.total, " (", (statsNormal.admitted.float / statsNormal.total.float * 100).int, "%)"

let reduction = 1.0 - (statsStress.admitted.float / statsNormal.admitted.float)
echo "Réduction admission stress vs normal : ", (reduction * 100).int, "%"
if reduction > 0.2:
  echo "  [PASS] T1 : Réduction > 20% sous stress"
else:
  echo "  [FAIL] T1 : Réduction insuffisante"

# ─────────────────────────────────────────────────────────────────────────────
# T2 : Surprise gating
# ─────────────────────────────────────────────────────────────────────────────

echo ""
echo "=== Théorie T2 : Surprise gating ==="
var routerSurprise = initRouterM1Lab()
var varsLow = StateVariables(v1_precision: 0.1, v2_arousal: 0.1, v3_fatigue_level: 0.1, v4_stress_level: 0.95, v5_urgency: 0.1)
var surprisePassed = 0
var surpriseTotal = 0
for i in 0..<20:
  let obs = Observation(salience: 0.1, obs_type: otSurprise, source: "surprise_" & $i)
  surpriseTotal += 1
  if routerSurprise.shouldAdmit(obs, varsLow):
    surprisePassed += 1
echo "Surprise passées : ", surprisePassed, " / ", surpriseTotal
if surprisePassed == surpriseTotal:
  echo "  [PASS] T2 : 100% des surprises passent (bypass du seuil)"
else:
  echo "  [FAIL] T2 : Des surprises ont été bloquées"

# ─────────────────────────────────────────────────────────────────────────────
# T3 : Habituation
# ─────────────────────────────────────────────────────────────────────────────

echo ""
echo "=== Théorie T3 : Habituation ==="
var routerHab = initRouterM1Lab()
var varsStd = StateVariables(v1_precision: 0.5, v2_arousal: 0.5, v3_fatigue_level: 0.5, v4_stress_level: 0.5, v5_urgency: 0.5)
var hbPassed = 0
var hbTotal = 10
for i in 0..<hbTotal:
  let obs = Observation(salience: 0.6, obs_type: otCommand, source: "heartbeat")
  if routerHab.shouldAdmit(obs, varsStd):
    hbPassed += 1
  sleep(500)  ## 500 ms entre chaque

echo "Heartbeat admis : ", hbPassed, " / ", hbTotal
if hbPassed <= 3:
  echo "  [PASS] T3 : Habituation — bloqué après ~3 passages"
else:
  echo "  [FAIL] T3 : Trop de passages acceptés (attendu ≤ 3)"
