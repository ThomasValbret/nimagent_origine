## Orchestrator — Full M1-M7 Cognitive Cycle
## Integrates ARE-Nim backends with unified control flow

import std/[times, json, math]
import ../reflexive/[harness_types]
import m1_precision_router, m2_reservoir, m3_policy_competition, m4_interrupt_system, m5_continuous, m6_memory, m7_meta
import m10_trace

type
  HarnessOrchestrator* = object
    ## M1-M7 Core
    m1*: RouterM1
    m2*: StateM2
    m3*: PolicyGateM3
    m4*: StopM4
    m5*: ContinuousM5
    m6*: MemoryM6
    m7*: MetaM7

    ## State
    vars*: StateVariables
    cycle_count*: int
    cycle_start_time*: float64
    metrics*: CycleMetrics

    ## Autonomy mode
    current_mode*: HarnessMode
    mode_history*: seq[HarnessMode]
    autonomous_success_count*: int
    autonomous_cycle_count*: int

    # Temporal memory for TD learning
    prev_activation*: seq[float]

  CycleMetrics* = object
    total_cycles*: int
    llm_calls*: int
    neural_calls*: int
    stops_triggered*: int
    avg_cycle_time*: float64

  StopResult* = object
    should_stop*: bool
    level*: StopLevel
    action_blocked*: bool

  ExpertAction* = enum
    eaUp, eaDown, eaLeft, eaRight

const
  FOURIER_SCALE = 0.7071067811865476f32  # sqrt(0.5)
  FOURIER_FREQ = 6.283185307179586f32     # 2*PI

proc encodeFourier1(x, y: float32, dim: int): seq[float] =
  ## Local Fourier-1 spatial encoding for compatibility
  let nx = x * FOURIER_FREQ
  let ny = y * FOURIER_FREQ
  result = newSeq[float](dim)
  if dim >= 4:
    result[0] = FOURIER_SCALE * sin(nx)
    result[1] = FOURIER_SCALE * cos(nx)
    result[2] = FOURIER_SCALE * sin(ny)
    result[3] = FOURIER_SCALE * cos(ny)

proc newHarnessOrchestrator*(
    agent_id: string,
    state_dim: int = 64
  ): HarnessOrchestrator =
  
  result.m1 = initRouterM1()
  result.m2 = initStateM2(state_dim)
  result.m3 = initPolicyGateM3()
  result.m4 = initStopM4()
  result.m5 = initContinuousM5(state_dim)
  result.m6 = newMemoryM6()
  result.m7 = newMetaM7()
  
  result.vars = initStateVariables()
  result.cycle_count = 0
  result.metrics = CycleMetrics()
  result.current_mode = hmMixed
  result.mode_history = newSeqOfCap[HarnessMode](100)
  result.autonomous_success_count = 0
  result.autonomous_cycle_count = 0
  result.prev_activation = newSeq[float](state_dim)

proc executeCycle*(h: var HarnessOrchestrator, obs: Observation): (ExpertAction, StopResult) =
  ## Full M1-M7 cognitive cycle
  h.cycle_start_time = epochTime()
  h.cycle_count += 1
  h.vars.cycle_count = h.cycle_count
  traceCycle(h.cycle_count)

  # === M1: Route and Encode ===
  let weights = h.m1.computeRouting(obs, h.vars)
  
  # Spatial encoding
  let encoded = encodeFourier1(obs.position_x, obs.position_y, h.m2.reservoir_size)
  traceLog("M1", "route_encoded", %*{ "dim": 4 })

  # === M2: Reservoir activation ===
  h.m2.activate(encoded, obs.salience, h.vars.v1_precision)
  let state = h.m2.latent.activation

  # === V1-V5 Update ===
  let predError = abs(obs.actual - obs.predicted)
  h.vars.v1_precision = 1.0f32 - clamp(predError, 0.0f32, 1.0f32)
  h.vars.v1_uncertainty = clamp(predError, 0.0f32, 1.0f32)
  h.vars.v1_confidence = h.vars.v1_precision * 0.8f32 + 0.1f32

  let cycleEffort = float32(state.len) * 0.001f32
  h.vars.v3_effort_accumulated += cycleEffort
  h.vars.v3_fatigue_level = clamp(h.vars.v3_effort_accumulated / 100.0f32, 0.0f32, 1.0f32)
  h.vars.v3_cost_perceived = h.vars.v3_fatigue_level * 0.5f32 + cycleEffort * 0.5f32
  traceLog("M2", "state_ready", %*{
    "v1_precision": h.vars.v1_precision,
    "v3_fatigue": h.vars.v3_fatigue_level,
    "state_dim": state.len
  })

  # === M4: Safety Check (Latency Critical) ===
  let cycle_duration = (epochTime() - h.cycle_start_time) * 1000  # ms
  let dummyAction = initAction("light_action", ptAct, newJObject())
  let (should_stop, stop_level, stop_reason) = h.m4.checkStop(obs, h.vars, dummyAction)

  let stop_check = StopResult(
    should_stop: should_stop,
    level: stop_level,
    action_blocked: should_stop
  )

  if stop_check.should_stop:
    h.metrics.stops_triggered += 1
    traceLog("M4", "stop_triggered", %*{
      "level": $stop_check.level,
      "action_blocked": stop_check.action_blocked
    }, tlWarn)
    return (eaUp, stop_check)  # Halted - return dummy action

  # === M3: Gate/Expert Selection ===
  let policies = @[
    initPolicy(ptAct, "up"),
    initPolicy(ptAct, "down"),
    initPolicy(ptAct, "left"),
    initPolicy(ptAct, "right")
  ]
  h.m3.setPolicies(policies)
  let selected = h.m3.selectPolicy(h.vars)
  
  var action: ExpertAction
  case selected.name:
  of "up": action = eaUp
  of "down": action = eaDown
  of "left": action = eaLeft
  of "right": action = eaRight
  else: action = eaUp

  var probs = newSeq[float32](4)
  for p in h.m3.policies:
    let idx = case p.name:
      of "up": 0
      of "down": 1
      of "left": 2
      of "right": 3
      else: 0
    probs[idx] = p.probability

  traceLog("M3", "action_selected", %*{
    "action": $action,
    "probs": probs
  })

  # === M7: Meta-Cognition ===
  h.m7.updateMetaControl(h.vars, h.vars.v1_precision, cycle_duration, stop_check.should_stop)

  # Decide: Neural path or LLM consultation
  let llm_recommended = h.vars.v1_precision < 0.5f32
  if llm_recommended and h.vars.v5_urgency > 0.7f32:
    h.vars.llm_consultation_needed = true
    h.metrics.llm_calls += 1
    traceLog("M7", "llm_fallback", %*{ "urgency": h.vars.v5_urgency })
  else:
    h.metrics.neural_calls += 1
    h.vars.llm_consultation_needed = false

  # === M5: Learning ===
  let reward = h.vars.v1_precision  # Precision as reward signal
  let x_t = h.prev_activation
  let x_tp1 = h.m2.internal_activation
  let surprise = abs(obs.actual - obs.predicted)
  discard h.m5.updateEventDriven(x_t, reward, x_tp1, surprise)
  traceLog("M5", "td_learning_update", %*{ "reward": reward, "surprise": surprise })

  # === M6: Memory Update ===
  h.m6.working.maintain()
  if h.cycle_count mod 10 == 0:  # Periodic episodic storage
    var encoded32 = newSeq[float32](encoded.len)
    for i in 0..<encoded.len:
      encoded32[i] = encoded[i].float32
    h.m6.storeEpisodic("agent", encoded32, (obs.position_x, obs.position_y),
                       reward * 2.0f32 - 1.0f32)  # valence [-1, 1]

  # Update metrics
  h.metrics.total_cycles = h.cycle_count
  let duration = (epochTime() - h.cycle_start_time) * 1000
  h.metrics.avg_cycle_time = (h.metrics.avg_cycle_time * (h.cycle_count.float64 - 1.0) + duration) / h.cycle_count.float64
  traceLog("ORCH", "cycle_complete", %*{
    "duration_ms": duration,
    "avg_cycle_ms": h.metrics.avg_cycle_time
  })

  # Prepare prev_activation for next cycle
  h.prev_activation = h.m2.internal_activation

  result = (action, StopResult(should_stop: false, level: slSoft, action_blocked: false))
