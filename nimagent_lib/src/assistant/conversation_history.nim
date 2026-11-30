import std/[strutils, sequtils, times]

type
  ConversationTurn* = object
    turnId*: string
    timestamp*: float
    userPrompt*: string
    assistantResponse*: string
    mode*: string
    gateDecision*: string
    commitStatus*: string
    workspaceSummary*: string
    fullAudit*: string
    
  ConversationHistory* = ref object
    turns*: seq[ConversationTurn]
    maxContextTurns*: int

proc newConversationHistory*(maxTurns: int = 5): ConversationHistory =
  result = ConversationHistory(
    turns: @[],
    maxContextTurns: maxTurns
  )

proc addTurn*(ch: ConversationHistory, turn: ConversationTurn) =
  # We do not store turns where the user prompt contains secrets that were blocked,
  # or rather we can store them but scrubbed. The requirement says: "ne pas stocker les secrets refusés".
  if turn.gateDecision == "mwdDeny":
    var scrubbedTurn = turn
    scrubbedTurn.userPrompt = "[REDACTED - Secret Refusé]"
    ch.turns.add(scrubbedTurn)
  else:
    ch.turns.add(turn)

proc getRecentContextBlock*(ch: ConversationHistory): string =
  var recent: seq[ConversationTurn] = @[]
  if ch.turns.len > ch.maxContextTurns:
    recent = ch.turns[^ch.maxContextTurns .. ^1]
  else:
    recent = ch.turns
    
  if recent.len == 0:
    return ""
    
  var lines: seq[string] = @[]
  lines.add("--- Conversation History ---")
  for t in recent:
    lines.add("User: " & t.userPrompt)
    lines.add("Assistant: " & t.assistantResponse)
  lines.add("----------------------------")
  return lines.join("\n")

