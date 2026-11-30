##
## Test synthétique EXP-001 : Généralisation zero-shot de M5 continu
## =================================================================
##
## Protocole :
##   1. Générer 10 états aléatoires (vecteurs 64D, simulation de x_t M2)
##   2. Assigner une valeur "vraie" à chaque état (fonction linéaire cachée)
##   3. Entraîner M5 continu sur ces 10 états avec rewards
##   4. Tester sur 5 états intermédiaires (moyenne de 2 états voisins)
##   5. Mesurer corrélation entre valeur prédite et valeur théorique
##
## Succès attendu : corrélation > 0.7

import std/[math, random, stats, times, json]
import m5_continuous

const
  DIM = 64
  TRAIN_N = 10
  TEST_N = 5
  GAMMA = 0.95

# ─────────────────────────────────────────────────────────────────────────────
# 1. Génération des données
# ─────────────────────────────────────────────────────────────────────────────

randomize(42)

# Vecteurs d'entraînement
var trainStates: seq[seq[float]] = @[]
for i in 0..<TRAIN_N:
  var v = newSeq[float](DIM)
  for j in 0..<DIM:
    v[j] = rand(1.0) - 0.5
  trainStates.add(v)

# Fonction de valeur "vraie" cachée (linéaire + bruit)
var trueW = newSeq[float](DIM)
for j in 0..<DIM:
  trueW[j] = rand(1.0) - 0.5
let trueB = 0.3

proc trueValue(x: seq[float]): float =
  var s = 0.0
  for i in 0..<DIM:
    s += trueW[i] * x[i]
  result = s + trueB

# Valeurs vraies d'entraînement
var trainValues: seq[float] = @[]
for s in trainStates:
  trainValues.add(trueValue(s))

# États test = moyenne de deux états d'entraînement consécutifs (interpolation)
var testStates: seq[seq[float]] = @[]
for i in 0..<TEST_N:
  let a = i
  let b = (i + 1) mod TRAIN_N
  var v = newSeq[float](DIM)
  for j in 0..<DIM:
    v[j] = (trainStates[a][j] + trainStates[b][j]) / 2.0
  testStates.add(v)

var testValuesTrue: seq[float] = @[]
for s in testStates:
  testValuesTrue.add(trueValue(s))

# ─────────────────────────────────────────────────────────────────────────────
# 2. Entraînement M5 continu
# ─────────────────────────────────────────────────────────────────────────────

var m5 = initContinuousM5(reservoirDim = DIM, alpha = 0.05, gamma = GAMMA, lambda = 0.7)

# Apprentissage : on fait 200 épisodes sur les états d'entraînement
for episode in 0..<200:
  for i in 0..<TRAIN_N:
    let x_t = trainStates[i]
    let reward = trainValues[i]
    let x_tp1 = trainStates[(i + 1) mod TRAIN_N]
    let surprise = 0.0
    discard m5.updateEventDriven(x_t, reward, x_tp1, surprise)

# ─────────────────────────────────────────────────────────────────────────────
# 3. Évaluation sur états test (jamais vus, proches en espace latent)
# ─────────────────────────────────────────────────────────────────────────────

var testValuesPred: seq[float] = @[]
for s in testStates:
  testValuesPred.add(m5.predictValue(s))

# ─────────────────────────────────────────────────────────────────────────────
# 4. Statistiques
# ─────────────────────────────────────────────────────────────────────────────

# Corrélation Pearson
proc mean(v: seq[float]): float =
  var s = 0.0
  for x in v: s += x
  result = s / v.len.float

proc stddev(v: seq[float]): float =
  let m = mean(v)
  var s = 0.0
  for x in v: s += (x - m) * (x - m)
  result = sqrt(s / v.len.float)

proc correlation(a, b: seq[float]): float =
  let ma = mean(a)
  let mb = mean(b)
  let sa = stddev(a)
  let sb = stddev(b)
  var cov = 0.0
  for i in 0..<a.len:
    cov += (a[i] - ma) * (b[i] - mb)
  cov /= a.len.float
  if sa > 0 and sb > 0:
    result = cov / (sa * sb)
  else:
    result = 0.0

let corr = correlation(testValuesTrue, testValuesPred)

# Erreur MSE
var mse = 0.0
for i in 0..<TEST_N:
  let diff = testValuesTrue[i] - testValuesPred[i]
  mse += diff * diff
mse /= TEST_N.float

# ─────────────────────────────────────────────────────────────────────────────
# 5. Résultats
# ─────────────────────────────────────────────────────────────────────────────

echo "=== EXP-001 : M5 Continu — Test de généralisation zero-shot ==="
echo ""
echo "Entraînement : " & $TRAIN_N & " états, 200 épisodes"
echo "Test         : " & $TEST_N & " états intermédiaires (jamais vus)"
echo ""
echo "Corrélation (prédit vs vrai) : " & $corr
if corr > 0.7:
  echo "  [PASS] Corrélation > 0.7 — Généralisation confirmée"
else:
  echo "  [FAIL] Corrélation <= 0.7 — Généralisation insuffisante"
echo ""
echo "MSE (Mean Squared Error)     : " & $mse
echo ""
echo "Détails (test) :"
for i in 0..<TEST_N:
  echo "  État " & $i & " | Vrai: " & $(testValuesTrue[i]) & " | Prédit: " & $(testValuesPred[i])
echo ""
echo "Stats M5 :"
echo m5.getLearningStats().pretty
