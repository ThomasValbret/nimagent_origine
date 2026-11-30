##
## Test isolé EXP-001-T3 : Densité d'événements et surprise (Théorie T3)
## ===================================================================
##
## Protocole :
##   1. Générer une séquence fixe de 100 transitions (x_t, x_tp1) aléatoires.
##   2. Phase CALME : exécuter les 100 updates avec surprise = 0.
##   3. Phase BURST  : exécuter les mêmes 100 updates avec surprise = 1.0
##      pendant la moitié de chaque décade (burst artificiel).
##   4. Mesurer la norme de changement des poids ||w_final - 0||.
##
## Prédiction T3 : deltaBurst > deltaCalm (plasticité accrue sous surprise).
## Seuil de confirmation : deltaBurst > 1.5 × deltaCalm.

import std/[math, random, json]
import m5_continuous

const
  DIM = 64
  N = 100
  GAMMA = 0.95
  ALPHA = 0.05
  LAMBDA = 0.7

randomize(123)

proc randomState(dim: int): seq[float] =
  result = newSeq[float](dim)
  for i in 0..<dim:
    result[i] = rand(1.0) - 0.5

proc weightNorm(w: seq[float]): float =
  var s = 0.0
  for v in w:
    s += v * v
  result = sqrt(s)

# Séquence fixe de transitions
var transitions: seq[(seq[float], seq[float])]
for i in 0..<N:
  transitions.add((randomState(DIM), randomState(DIM)))

# ─────────────────────────────────────────────────────────────────────────────
# Phase CALME — surprise = 0
# ─────────────────────────────────────────────────────────────────────────────
var m5calm = initContinuousM5(reservoirDim = DIM, alpha = ALPHA,
                              gamma = GAMMA, lambda = LAMBDA)
for i in 0..<N:
  let (x_t, x_tp1) = transitions[i]
  discard m5calm.updateEventDriven(x_t, reward = 0.5, x_tp1, surprise = 0.0)
let deltaCalm = weightNorm(m5calm.w)

# ─────────────────────────────────────────────────────────────────────────────
# Phase BURST — surprise = 1.0 pendant les 5 premières updates de chaque décade
# ─────────────────────────────────────────────────────────────────────────────
var m5burst = initContinuousM5(reservoirDim = DIM, alpha = ALPHA,
                               gamma = GAMMA, lambda = LAMBDA)
for i in 0..<N:
  let (x_t, x_tp1) = transitions[i]
  let surprise = if (i mod 10) < 5: 1.0 else: 0.0
  discard m5burst.updateEventDriven(x_t, reward = 0.5, x_tp1, surprise)
let deltaBurst = weightNorm(m5burst.w)

# ─────────────────────────────────────────────────────────────────────────────
# Résultats
# ─────────────────────────────────────────────────────────────────────────────
let ratio = if deltaCalm > 0: deltaBurst / deltaCalm else: 0.0

echo "=== EXP-001-T3 : Test isolé de la surprise / spike density ==="
echo ""
echo "Phase calme  — ||w|| après 100 updates : " & $deltaCalm
echo "Phase burst  — ||w|| après 100 updates : " & $deltaBurst
echo "Ratio (burst / calme)                  : " & $ratio
if ratio > 1.5:
  echo "  [PASS] Plasticité significativement accrue sous surprise (ratio > 1.5)"
elif ratio > 1.0:
  echo "  [PARTIAL] Plasticité légèrement accrue (ratio > 1.0 mais < 1.5)"
else:
  echo "  [FAIL] Pas d'effet de surprise détecté (ratio <= 1.0)"
echo ""
echo "Stats phase calme :"
echo pretty(m5calm.getLearningStats())
echo ""
echo "Stats phase burst :"
echo pretty(m5burst.getLearningStats())
