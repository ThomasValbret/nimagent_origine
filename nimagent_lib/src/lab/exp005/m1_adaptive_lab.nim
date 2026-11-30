##
## EXP-005 Lab — M1 Router Adaptatif (isolé)
## ================================================================

import std/[math, times, tables, strutils]

type
  ObservationType* = enum
    otPerceptual, otEvent, otSurprise, otCommand

  Observation* = object
    salience*: float
    obs_type*: ObservationType
    source*: string

  StateVariables* = object
    v1_precision*: float
    v2_arousal*: float
    v3_fatigue_level*: float
    v4_stress_level*: float
    v5_urgency*: float

  RouterM1Lab* = object
    baseline_threshold*: float
    recent_sources*: Table[string, float]
    allostatic_k*: float
    allostatic_m*: float

proc initRouterM1Lab*(): RouterM1Lab =
  result.baseline_threshold = 0.5
  result.recent_sources = initTable[string, float]()
  result.allostatic_k = 0.5
  result.allostatic_m = 0.3

# ─────────────────────────────────────────────────────────────────────────────
# T1 : Allostatic calibration
# ─────────────────────────────────────────────────────────────────────────────

proc computeThreshold*(r: RouterM1Lab; vars: StateVariables): float =
  ## threshold = base + k*stress - m*precision
  result = r.baseline_threshold +
           r.allostatic_k * vars.v4_stress_level -
           r.allostatic_m * vars.v1_precision
  result = clamp(result, 0.1, 0.95)

# ─────────────────────────────────────────────────────────────────────────────
# T2 : Surprise gating
# T3 : Habituation
# ─────────────────────────────────────────────────────────────────────────────

proc shouldAdmit*(r: var RouterM1Lab; obs: Observation; vars: StateVariables): bool =
  ## T2 : Surprise bypass
  if obs.obs_type == otSurprise:
    r.recent_sources[obs.source] = epochTime()
    return true

  let threshold = computeThreshold(r, vars)

  ## T3 : Habituation — si même source vue < 3s, gain *= 0.5
  var gain = obs.salience
  let now = epochTime()
  if r.recent_sources.hasKey(obs.source):
    let lastSeen = r.recent_sources[obs.source]
    if now - lastSeen < 3.0:
      gain *= 0.5

  ## Admission
  if gain >= threshold:
    r.recent_sources[obs.source] = now
    return true
  else:
    return false

# ─────────────────────────────────────────────────────────────────────────────
# Stats
# ─────────────────────────────────────────────────────────────────────────────

type AdmissionStats* = object
  total*: int
  admitted*: int
  stress_context*: int
  normal_context*: int
  surprise_count*: int
  habituation_blocked*: int

proc initAdmissionStats*(): AdmissionStats =
  result = AdmissionStats()

proc runBatch*(r: var RouterM1Lab;
               observations: seq[Observation];
               vars: StateVariables): AdmissionStats =
  result.total = observations.len
  for obs in observations:
    let admitted = r.shouldAdmit(obs, vars)
    if admitted:
      result.admitted += 1
      if vars.v4_stress_level > 0.7:
        result.stress_context += 1
      else:
        result.normal_context += 1
      if obs.obs_type == otSurprise:
        result.surprise_count += 1
    else:
      if r.recent_sources.hasKey(obs.source) and
         (epochTime() - r.recent_sources[obs.source]) < 3.0:
        result.habituation_blocked += 1
