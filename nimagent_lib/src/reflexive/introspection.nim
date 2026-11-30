# nimagent_lib/src/reflexive/introspection.nim
## Introspection Module - M7 Meta-cognition
## Self-monitoring of agent state, confidence estimation, help-seeking

import std/[math, times]
import harness_types

type
  IntrospectionState* = object
    ## M7: Meta-control and self-monitoring
    cycle_count*: int
    avg_confidence_window*: array[10, float32]  ## Rolling window
    confidence_idx*: int
    
    ## Self-assessments
    self_estimated_capability*: float32 ## 0.0-1.0
    help_needed*: bool
    help_urgency*: float32
    
    ## Mode switching
    current_mode*: AgentMode
    mode_switch_history*: seq[tuple[mode: AgentMode, time: float]]
    
  AgentMode* = enum
    amExplore,    ## Trying new strategies
    amExploit,    ## Using known good strategies
    amRest,       ## Recovery mode (fatigue > 0.8)
    amHelp        ## Seeking assistance (V1 < 0.2)
  
  IntrospectionEngine* = object
    state*: IntrospectionState
    mode_thresholds*: ModeThresholds
    
  ModeThresholds* = object
    explore_to_exploit*: float32  ## Confidence threshold
    fatigue_to_rest*: float32     ## V3 threshold
    confusion_to_help*: float32  ## V1 threshold

proc initModeThresholds*(): ModeThresholds =
  ModeThresholds(
    explore_to_exploit: 0.7,
    fatigue_to_rest: 0.8,
    confusion_to_help: 0.2
  )

proc initIntrospection*(): IntrospectionEngine =
  IntrospectionEngine(
    state: IntrospectionState(
      cycle_count: 0,
      avg_confidence_window: [0.5'f32, 0.5'f32, 0.5'f32, 0.5'f32, 0.5'f32,
                             0.5'f32, 0.5'f32, 0.5'f32, 0.5'f32, 0.5'f32],
      confidence_idx: 0,
      self_estimated_capability: 0.5,
      help_needed: false,
      help_urgency: 0.0,
      current_mode: amExplore,
      mode_switch_history: @[]
    ),
    mode_thresholds: initModeThresholds()
  )

proc updateConfidenceWindow*(introspect: var IntrospectionEngine, new_confidence: float32) =
  ## Rolling average of confidence
  introspect.state.avg_confidence_window[introspect.state.confidence_idx] = new_confidence
  introspect.state.confidence_idx = (introspect.state.confidence_idx + 1) mod 10
  introspect.state.cycle_count.inc

proc getAverageConfidence*(introspect: IntrospectionEngine): float32 =
  var sum = 0.0'f32
  for c in introspect.state.avg_confidence_window:
    sum += c
  sum / 10.0'f32

proc determineMode*(introspect: var IntrospectionEngine, vars: StateVariables): AgentMode =
  ## Neural mode switching based on V1-V5
  
  ## Priority 1: Fatigue -> Rest
  if vars.v3_fatigue_level > introspect.mode_thresholds.fatigue_to_rest:
    return amRest
  
  ## Priority 2: Low confidence -> Help
  if vars.v1_precision < introspect.mode_thresholds.confusion_to_help:
    introspect.state.help_needed = true
    introspect.state.help_urgency = 1.0 - vars.v1_precision
    return amHelp
  
  ## Priority 3: High confidence -> Exploit
  let avg_conf = introspect.getAverageConfidence()
  if avg_conf > introspect.mode_thresholds.explore_to_exploit:
    return amExploit
  
  return amExplore

proc switchMode*(introspect: var IntrospectionEngine, new_mode: AgentMode) =
  if new_mode != introspect.state.current_mode:
    introspect.state.mode_switch_history.add((new_mode, epochTime()))
    introspect.state.current_mode = new_mode

proc shouldCallLLM*(introspect: IntrospectionEngine): bool =
  ## LLM as component, not master: only when neural uncertain
  introspect.state.current_mode == amHelp and introspect.state.help_urgency > 0.7

proc shouldPauseForReflection*(introspect: IntrospectionEngine): bool =
  ## After task or failure
  introspect.state.cycle_count mod 50 == 0 or introspect.state.help_needed

proc getSelfAssessment*(introspect: IntrospectionEngine): string =
  ## Natural language summary for logging/display
  let mode_str = case introspect.state.current_mode:
    of amExplore: "exploring"
    of amExploit: "exploiting known strategies"
    of amRest: "resting/recovering"
    of amHelp: "seeking assistance"
  
  result = "Mode: " & mode_str & ", "
  result.add "Avg confidence: " & $(introspect.getAverageConfidence() * 100) & "%, "
  result.add "Cycles: " & $introspect.state.cycle_count
  
  if introspect.state.help_needed:
    result.add ", HELP NEEDED (urgency: " & $(introspect.state.help_urgency * 100) & "%)"
