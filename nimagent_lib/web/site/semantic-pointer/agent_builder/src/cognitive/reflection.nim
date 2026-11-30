## Reflection Engine
## Structured self-reflection for agents. Evaluates previous actions,
## detects failure modes, and generates improvement hypotheses.

import ../utils/json_compat
import long_term_task
import std/[json, strutils, times, sequtils]

type
  ReflectionKind* = enum
    PostStep,     # After each step completes
    PostTask,     # After task completes or fails
    Periodic,     # Every N steps or time interval
    OnFailure,    # Immediately after a step fails
    OnAmbiguity   # When reasoning confidence is low

  Reflection* = object
    kind*: ReflectionKind
    timestamp*: Time
    trigger*: string              # What triggered this reflection
    observation*: string          # What the agent noticed
    hypothesis*: string           # Why it happened
    action*: string               # What to do next / what to try
    confidence*: float            # 0.0 - 1.0
    references*: seq[string]      # Step IDs or tool names referenced

  ReflectionLog* = ref object
    reflections*: seq[Reflection]
    maxSize*: int                 # Max reflections kept; older are pruned

proc newReflectionLog*(maxSize: int = 100): ReflectionLog =
  ReflectionLog(reflections: @[], maxSize: maxSize)

proc add*(log: ReflectionLog; r: Reflection) =
  log.reflections.add(r)
  if log.reflections.len > log.maxSize:
    log.reflections = log.reflections[^log.maxSize .. ^1]

proc generatePostStepReflection*(stepDesc, stepOutput, toolUsed: string;
                                  success: bool; retryCount: int): Reflection =
  ## Build a reflection after a step completed.
  let trigger = "Step completed: " & stepDesc
  let observation = if success: "Step succeeded with output length " & $stepOutput.len
                    else: "Step failed after " & $retryCount & " retries"
  let hypothesis = if success: "The approach was correct."
                   elif retryCount > 1: "The approach may be flawed or the tool insufficient."
                   else: "Temporary failure; retry may succeed."
  let action = if success: "Proceed to next dependent step."
               elif retryCount > 1: "Consider replanning or delegating to specialist."
               else: "Retry with same parameters."
  Reflection(
    kind: PostStep,
    timestamp: getTime(),
    trigger: trigger,
    observation: observation,
    hypothesis: hypothesis,
    action: action,
    confidence: if success: 1.0 else: max(0.0, 1.0 - float(retryCount) * 0.3),
    references: @[toolUsed]
  )

proc generateTaskReflection*(task: LongTermTask): Reflection =
  ## Build a reflection after a full task completes or fails.
  let stepsDone = task.steps.filterIt(it.status == Completed).len
  let stepsFailed = task.steps.filterIt(it.status == Failed).len
  let successRate = if task.steps.len > 0: float(stepsDone) / float(task.steps.len)
                    else: 0.0
  Reflection(
    kind: PostTask,
    timestamp: getTime(),
    trigger: "Task " & task.id & " ended with status " & $task.status,
    observation: "Completed " & $stepsDone & "/" & $task.steps.len &
                 " steps; " & $stepsFailed & " failed",
    hypothesis: if successRate >= 0.8: "Execution was smooth."
                elif successRate >= 0.5: "Some steps required retries or replanning."
                else: "The approach may need fundamental redesign.",
    action: if successRate >= 0.8: "Record pattern for reuse."
            else: "Review failed steps and refine decomposition." ,
    confidence: successRate,
    references: task.steps.filterIt(it.status == Completed).mapIt(it.id)
  )

proc buildContextSummary*(log: ReflectionLog): string =
  ## Returns a compact summary of recent reflections for prompt injection.
  if log.reflections.len == 0:
    return ""
  var lines: seq[string] = @["## Recent Reflections"]
  for i in max(0, log.reflections.len - 5) ..< log.reflections.len:
    let r = log.reflections[i]
    lines.add("- [" & $r.kind & "] " & r.trigger & ": " & r.hypothesis)
  lines.join("\n")

proc reflectionsToJson*(log: ReflectionLog): JsonNode =
  var arr = newJArray()
  for r in log.reflections:
    arr.add(%*{
      "kind": $r.kind,
      "timestamp": $r.timestamp,
      "trigger": r.trigger,
      "observation": r.observation,
      "hypothesis": r.hypothesis,
      "action": r.action,
      "confidence": r.confidence
    })
  arr
