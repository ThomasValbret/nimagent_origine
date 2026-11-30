## Questioning Engine
## Generates targeted questions to resolve ambiguity, gather missing info,
## or self-correct when confidence is low.

import std/[strutils, sequtils, random]

type
  QuestionPurpose* = enum
    ClarifyIntent,       # Understanding what the user really wants
    ResolveAmbiguity,      # Choosing between competing interpretations
    GatherContext,         # Need extra data not in current scope
    VerifyAssumption,      # Double-check before committing
    DeepenReasoning,       # Ask sub-questions to improve chain of thought
    ToolSelection          # Which tool / subagent is most appropriate

  Question* = object
    id*: string
    text*: string
    purpose*: QuestionPurpose
    priority*: int          # 1 = critical, 5 = nice-to-have
    autoAnswered*: bool     # True if the agent answered itself via reasoning
    answer*: string
    references*: seq[string] # Step IDs or tool outputs referenced

  QuestionQueue* = ref object
    pending*: seq[Question]
    answered*: seq[Question]
    maxAutoDepth*: int      # How many self-question rounds before pausing

proc newQuestionQueue*(maxAutoDepth: int = 3): QuestionQueue =
  QuestionQueue(
    pending: @[],
    answered: @[],
    maxAutoDepth: maxAutoDepth
  )

proc `$`*(q: QuestionPurpose): string =
  case q
  of ClarifyIntent: "clarify"
  of ResolveAmbiguity: "disambiguate"
  of GatherContext: "gather"
  of VerifyAssumption: "verify"
  of DeepenReasoning: "deepen"
  of ToolSelection: "tool"

proc generateQuestions*(context, objective: string; ambiguityScore: float;
                       knownFacts, missingHints: seq[string]): seq[Question] =
  ## Heuristic question generator.
  result = @[]

  # If ambiguity is high, generate disambiguation questions
  if ambiguityScore > 0.5:
    result.add(Question(
      id: "Q_disambig_" & $rand(9999),
      text: "The objective '" & objective & "' could be interpreted in multiple ways. " &
            "Should I prioritize speed, correctness, or minimal code changes?",
      purpose: ResolveAmbiguity,
      priority: 1
    ))

  # Missing known data
  for hint in missingHints:
    result.add(Question(
      id: "Q_gather_" & $rand(9999),
      text: "Information needed: " & hint,
      purpose: GatherContext,
      priority: if hint.startsWith("CRITICAL"): 1 else: 2
    ))

  # Deep reasoning check
  if objective.toLowerAscii.contains("design") or objective.toLowerAscii.contains("architecture"):
    result.add(Question(
      id: "Q_deepen_" & $rand(9999),
      text: "What constraints must the design respect (backward compatibility, dependencies, tests)?",
      purpose: DeepenReasoning,
      priority: 2
    ))

  # Tool selection heuristic
  if context.toLowerAscii.contains("file") or context.toLowerAscii.contains("code"):
    result.add(Question(
      id: "Q_tool_" & $rand(9999),
      text: "Should I use a file tool directly or delegate to a code-specialist subagent?",
      purpose: ToolSelection,
      priority: 3
    ))

proc answerQuestion*(qq: QuestionQueue; qId, answerText: string; auto: bool = false) =
  ## Record an answer.
  for i, q in qq.pending:
    if q.id == qId:
      var answeredQ = q
      answeredQ.answer = answerText
      answeredQ.autoAnswered = auto
      qq.answered.add(answeredQ)
      qq.pending.delete(i)
      break

proc buildQuestioningPrompt*(qq: QuestionQueue): string =
  ## Turn pending questions into a prompt snippet to inject before inference.
  if qq.pending.len == 0:
    return ""

  var lines: seq[string] = @["## Unresolved Questions"]
  for q in qq.pending:
    if q.priority <= 2:
      lines.add("- [P" & $q.priority & "] (" & $q.purpose & ") " & q.text)
  lines.join("\n")

proc buildSelfAnsweredSummary*(qq: QuestionQueue): string =
  ## Summary of questions the agent answered itself.
  var auto = qq.answered.filterIt(it.autoAnswered)
  if auto.len == 0:
    return ""
  var lines: seq[string] = @["## Auto-Resolved Questions"]
  for q in auto:
    lines.add("- Q: " & q.text & " \u2192 A: " & q.answer)
  lines.join("\n")
