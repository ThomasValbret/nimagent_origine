##
## M5 (v2) : Apprentissage continu sur réservoir — Event-Driven TD(λ)
## ================================================================
##
## Théorie T1 : V(s) = w · x_t + b (linéaire sur l'état latent M2)
## Théorie T3 : Alpha adaptatif à la surprise et à la densité d'événements
##
## Contrainte NON déléguable à LLM :
## - Update stable, déterministe, mesurable
## - Pas de "j'ai appris" narratif
##
## Date : 2026-05-16
## Expérience : EXP-001

import std/[math, times, json]

type
  ContinuousM5* = object
    ## M5 continu : fonction de valeur linéaire sur le réservoir M2
    w*: seq[float]              ## Poids (dimension = reservoir_size)
    b*: float                   ## Biais
    learning_rate_base*: float  ## Alpha de base
    discount_factor*: float     ## Gamma
    eligibility_trace*: seq[float]  ## E_t pour TD(λ)
    lambda*: float               ## Paramètre λ

    # Spike density / event-driven
    last_event_time*: float
    event_history*: seq[float]  ## Timestamps des événements récents
    spike_window*: float        ## Fenêtre temporelle (secondes)
    surprise_sensitivity*: float## k : alpha = base * (1 + k * |surprise| * density)
    max_alpha_multiplier*: float  ## Plafond du boost (défaut 5.0) pour éviter divergence numérique

    # Historique PE
    pe_history*: seq[float]
    last_pe*: float
    experience_count*: int

    # Métadonnées
    reservoir_dim*: int
    created_at*: float

# ─────────────────────────────────────────────────────────────────────────────
# Initialisation
# ─────────────────────────────────────────────────────────────────────────────

proc initContinuousM5*(reservoirDim: int = 64;
                         alpha: float = 0.05;
                         gamma: float = 0.95;
                         lambda: float = 0.7;
                         spikeWindow: float = 5.0;
                         surpriseK: float = 2.0): ContinuousM5 =
  ## Initialise M5 avec poids nuls (zero-shot initial — généralisation par similarité)
  let now = epochTime()
  result.w = newSeq[float](reservoirDim)
  for i in 0..<reservoirDim:
    result.w[i] = 0.0
  result.b = 0.0
  result.learning_rate_base = alpha
  result.discount_factor = gamma
  result.eligibility_trace = newSeq[float](reservoirDim)
  for i in 0..<reservoirDim:
    result.eligibility_trace[i] = 0.0
  result.lambda = lambda
  result.spike_window = spikeWindow
  result.surprise_sensitivity = surpriseK
  result.max_alpha_multiplier = 5.0
  result.reservoir_dim = reservoirDim
  result.created_at = now
  result.last_event_time = now

# ─────────────────────────────────────────────────────────────────────────────
# Prédiction
# ─────────────────────────────────────────────────────────────────────────────

proc setLearningRate*(m: var ContinuousM5; alpha: float) =
  ## Met à jour le taux d'apprentissage de base (modulation M7)
  m.learning_rate_base = clamp(alpha, 0.0001, 0.5)

proc predictValue*(m: ContinuousM5; x: seq[float]): float =
  ## Prédit V(s) = w · x + b
  ## Si x est proche d'un état déjà vu, la valeur est proche (généralisation smooth)
  let n = min(x.len, m.reservoir_dim)
  var dot = 0.0
  for i in 0..<n:
    dot += m.w[i] * x[i]
  result = dot + m.b

proc calibrateZero*(m: var ContinuousM5; neutralState: seq[float]) =
  ## Ajuste le biais pour que V(neutralState) = 0.
  ## Utile après entraînement si un biais systématique s'est accumulé.
  let v0 = predictValue(m, neutralState)
  m.b -= v0

# ─────────────────────────────────────────────────────────────────────────────
# Spike density
# ─────────────────────────────────────────────────────────────────────────────

proc computeSpikeDensity*(m: var ContinuousM5; now: float): float =
  ## Densité d'événements = nombre d'événements dans [now - window, now] / window
  ## Efface les événements trop vieux (2× window)
  var i = 0
  while i < m.event_history.len:
    if now - m.event_history[i] > m.spike_window * 2.0:
      m.event_history.delete(i)
    else:
      i += 1

  var count = 0
  var j = m.event_history.len - 1
  while j >= 0:
    if now - m.event_history[j] <= m.spike_window:
      count += 1
    else:
      break
    j -= 1

  if count > 0:
    result = count.float / m.spike_window
  else:
    result = 0.0

# ─────────────────────────────────────────────────────────────────────────────
# Apprentissage event-driven TD(λ)
# ─────────────────────────────────────────────────────────────────────────────

proc updateEventDriven*(m: var ContinuousM5;
                        x_t: seq[float];
                        reward: float;
                        x_tp1: seq[float];
                        surprise: float = 0.0): float =
  ## Mise à jour TD(λ) avec alpha adaptatif.
  ## Retourne le TD error (δ).

  let now = epochTime()
  m.event_history.add(now)

  # 1. Spike density
  let spikeDensity = computeSpikeDensity(m, now)

  # 2. Alpha adaptatif (Théorie T3) — plafonné pour stabilité numérique
  let rawBoost = 1.0 + m.surprise_sensitivity * abs(surprise) * spikeDensity
  let boost = min(rawBoost, m.max_alpha_multiplier)
  let effectiveAlpha = m.learning_rate_base * boost

  # 3. Prédictions
  let v_s = predictValue(m, x_t)
  let v_sp1 = predictValue(m, x_tp1)

  # 4. TD error
  let td_error = reward + m.discount_factor * v_sp1 - v_s

  # 5. Eligibility trace (accumulative)
  let n = min(m.reservoir_dim, x_t.len)
  for i in 0..<n:
    m.eligibility_trace[i] = m.lambda * m.discount_factor * m.eligibility_trace[i] + x_t[i]

  # 6. Mise à jour des poids
  for i in 0..<n:
    m.w[i] += effectiveAlpha * td_error * m.eligibility_trace[i]

  # 7. Biais
  m.b += effectiveAlpha * td_error

  # 8. Historique
  m.pe_history.add(td_error)
  if m.pe_history.len > 1000:
    m.pe_history.delete(0)
  m.last_pe = td_error
  m.experience_count += 1
  m.last_event_time = now

  result = td_error

# ─────────────────────────────────────────────────────────────────────────────
# Stats & persistence
# ─────────────────────────────────────────────────────────────────────────────

proc getLearningStats*(m: ContinuousM5): JsonNode =
  var sumPE = 0.0
  var sumAbsPE = 0.0
  for pe in m.pe_history:
    sumPE += pe
    sumAbsPE += abs(pe)
  let meanPE = if m.pe_history.len > 0: sumPE / m.pe_history.len.float else: 0.0
  let meanAbsPE = if m.pe_history.len > 0: sumAbsPE / m.pe_history.len.float else: 0.0

  result = %*{
    "learning_rate_base": m.learning_rate_base,
    "experience_count": m.experience_count,
    "mean_pe": meanPE,
    "mean_abs_pe": meanAbsPE,
    "last_pe": m.last_pe,
    "reservoir_dim": m.reservoir_dim,
    "spike_density_last": (if m.event_history.len > 0: m.event_history.len.float / m.spike_window else: 0.0)
  }

proc saveLearning*(m: ContinuousM5; filepath: string) =
  let j = %*{
    "w": m.w,
    "b": m.b,
    "learning_rate_base": m.learning_rate_base,
    "discount_factor": m.discount_factor,
    "lambda": m.lambda,
    "spike_window": m.spike_window,
    "surprise_sensitivity": m.surprise_sensitivity,
    "experience_count": m.experience_count,
    "pe_history": m.pe_history,
    "reservoir_dim": m.reservoir_dim,
    "created_at": m.created_at
  }
  writeFile(filepath, $j)

proc loadContinuousM5*(filepath: string): ContinuousM5 =
  result = initContinuousM5()
  try:
    let j = parseJson(readFile(filepath))
    if j.hasKey("w"):
      result.w = @[]
      for v in j["w"]: result.w.add(v.getFloat())
    if j.hasKey("b"): result.b = j["b"].getFloat()
    if j.hasKey("learning_rate_base"): result.learning_rate_base = j["learning_rate_base"].getFloat()
    if j.hasKey("discount_factor"): result.discount_factor = j["discount_factor"].getFloat()
    if j.hasKey("lambda"): result.lambda = j["lambda"].getFloat()
    if j.hasKey("spike_window"): result.spike_window = j["spike_window"].getFloat()
    if j.hasKey("surprise_sensitivity"): result.surprise_sensitivity = j["surprise_sensitivity"].getFloat()
    if j.hasKey("experience_count"): result.experience_count = j["experience_count"].getInt()
    if j.hasKey("pe_history"):
      result.pe_history = @[]
      for v in j["pe_history"]: result.pe_history.add(v.getFloat())
    if j.hasKey("reservoir_dim"): result.reservoir_dim = j["reservoir_dim"].getInt()
    if j.hasKey("created_at"): result.created_at = j["created_at"].getFloat()
    result.eligibility_trace = newSeq[float](result.reservoir_dim)
  except CatchableError as e:
    echo "[M5] Nouveau départ : fichier invalide (" & e.msg & ")"

# ─────────────────────────────────────────────────────────────────────────────
# Bridge vers l'ancienne API (LearningM5) pour compatibilité ascendante
# ─────────────────────────────────────────────────────────────────────────────

import std/tables

type
  LearningM5Bridge* = object
    ## Wrapper qui expose l'ancienne API (stateId string, actionId string)
    ## mais utilise ContinuousM5 en interne.
    core*: ContinuousM5
    stateIdToVector*: Table[string, seq[float]]  ## Cache des vecteurs par stateId

proc initLearningM5Bridge*(reservoirDim: int = 64): LearningM5Bridge =
  result.core = initContinuousM5(reservoirDim)
  result.stateIdToVector = initTable[string, seq[float]]()

proc registerStateVector*(b: var LearningM5Bridge; stateId: string; vec: seq[float]) =
  ## Associe un stateId à son vecteur latent x_t
  b.stateIdToVector[stateId] = vec

proc updateStateValue*(b: var LearningM5Bridge;
                        stateId: string;
                        actualReward: float;
                        nextStateId: string = ""): float =
  ## Compatible avec l'ancien updateStateValue
  let x_t = b.stateIdToVector.getOrDefault(stateId, newSeq[float](b.core.reservoir_dim))
  var x_tp1 = newSeq[float](b.core.reservoir_dim)
  if nextStateId != "" and b.stateIdToVector.hasKey(nextStateId):
    x_tp1 = b.stateIdToVector[nextStateId]
  let surprise = 0.0  ## Pas de surprise explicite dans l'ancienne API
  result = b.core.updateEventDriven(x_t, actualReward, x_tp1, surprise)

proc getStateValue*(b: LearningM5Bridge; stateId: string): float =
  let x = b.stateIdToVector.getOrDefault(stateId, newSeq[float](b.core.reservoir_dim))
  result = b.core.predictValue(x)

proc getLearningStats*(b: LearningM5Bridge): JsonNode =
  result = b.core.getLearningStats()
