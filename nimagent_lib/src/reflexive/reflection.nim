# nimagent_lib/src/reflexive/reflection.nim
## Reflection Module - Post-step/task/failure introspection
## Adapts LLM-dependent reflection to V1-V5 based neural reflection

import std/[times, math]
import harness_types

type
  ReflectionKind* = enum
    rkPostStep      ## After each action
    rkPostTask      ## Task completion
    rkOnFailure     ## Action failure
    rkOnAmbiguity   ## Low confidence
    rkPeriodic      ## Regular interval
  
  Reflection* = object
    kind*: ReflectionKind
    timestamp*: float
    v1_precision_before*: float32
    v1_confidence_after*: float32
    surprise_detected*: float32
    hypothesis*: string  ## For LLM: natural language, for neural: encoded
    confidence*: float32
    action_taken*: int
    outcome*: float32  ## Success metric
  
  ReflectionEngine* = object
    history*: seq[Reflection]
    min_confidence_threshold*: float32  ## Trigger reflection when V1 < threshold
    hypothesis_bank*: seq[string]  ## Generated explanations

proc initReflectionEngine*(confidence_threshold: float32 = 0.3): ReflectionEngine =
  ReflectionEngine(
    history: @[],
    min_confidence_threshold: confidence_threshold,
    hypothesis_bank: @[]
  )

proc shouldReflect*(engine: ReflectionEngine, vars: StateVariables, 
                  performance: float32): ReflectionKind =
  ## Neural-only reflection triggering (no LLM)
  
  if vars.v1_precision < engine.min_confidence_threshold:
    return rkOnAmbiguity
  
  if performance < 0.3:
    return rkOnFailure
  
  if vars.v1_uncertainty > 0.7:
    return rkPostStep
  
  return rkPostStep  ## Default: always minimal reflection

proc reflectNeural*(engine: var ReflectionEngine, 
                   vars: StateVariables,
                   performance: float32,
                   action: int): Reflection =
  ## Neural reflection: updates V1-V5 and generates encoded hypothesis
  
  var reflection = Reflection(
    kind: shouldReflect(engine, vars, performance),
    timestamp: epochTime(),
    v1_precision_before: vars.v1_precision,
    v1_confidence_after: max(vars.v1_confidence, performance * 0.8),
    surprise_detected: vars.v1_uncertainty,
    hypothesis: "",  ## Neural: encoded as vector
    confidence: vars.v1_precision,
    action_taken: action,
    outcome: performance
  )
  
  ## Update hypothesis bank with simple rule-based generation
  case reflection.kind:
  of rkOnAmbiguity:
    reflection.hypothesis = "Low confidence: need more data"
  of rkOnFailure:
    reflection.hypothesis = "Action failed: explore alternative"
  else:
    reflection.hypothesis = "Step completed"
  
  engine.history.add(reflection)
  
  ## Maintain limited history (working memory constraint)
  if engine.history.len > 100:
    engine.history = engine.history[^100..^1]
  
  reflection

proc generateInsight*(engine: ReflectionEngine): string =
  ## Generate summary from reflection history (for LLM consumption)
  if engine.history.len == 0:
    return "No reflections yet"
  
  let recent = engine.history[^min(10, engine.history.len)..^1]
  var avg_confidence = 0.0'f32
  var failures = 0
  
  for r in recent:
    avg_confidence += r.confidence
    if r.outcome < 0.3:
      failures.inc
  
  avg_confidence /= float32(recent.len)
  
  result = "Recent performance: " & $(avg_confidence * 100) & "% confidence, " &
      $failures & " failures. Recommend HITL review under secCognitif."