import std/[strutils, sets]

type
  AssistantMode* = enum
    amConversation
    amResearch
    amWriting
    amPlanning
    amDocs
    amAdmin
    amCode
    amDebug
    amPersonalMemory
    amProjectAssistant
    amUnknown

  AssistantIntentSignal* = enum
    aisMemoryWrite,
    aisMemoryForget,
    aisCode,
    aisDebug,
    aisDocs,
    aisWriting,
    aisPlanning,
    aisResearch,
    aisConversation

  AssistantIntentDecision* = object
    primaryMode*: AssistantMode
    signals*: set[AssistantIntentSignal]
    confidence*: float
    warnings*: seq[string]
    mixedIntent*: bool

proc analyzeAssistantIntent*(prompt: string): AssistantIntentDecision =
  let lowerPrompt = prompt.toLowerAscii()
  var signals: set[AssistantIntentSignal] = {}
  var warnings: seq[string] = @[]
  
  # Priority 1: Memory explicit
  let hasMemoryWrite = lowerPrompt.contains("rappelle-toi") or 
                       lowerPrompt.contains("souviens-toi") or 
                       lowerPrompt.contains("retiens") or 
                       lowerPrompt.contains("mémorise") or 
                       lowerPrompt.contains("note que") or
                       lowerPrompt.contains("garde en mémoire") or
                       lowerPrompt.contains("à l'avenir") or
                       lowerPrompt.contains("désormais")
                       
  let hasMemoryForget = lowerPrompt.contains("oublie que") or 
                        lowerPrompt.contains("supprime de ta mémoire") or 
                        lowerPrompt.contains("ne retiens pas")
                        
  # Priority 3: Action keywords
  let hasDebug = lowerPrompt.contains("corrige") or lowerPrompt.contains("bug") or lowerPrompt.contains("erreur")
  let hasCode = lowerPrompt.contains("code") or lowerPrompt.contains("implémente") or lowerPrompt.contains("fonction") or lowerPrompt.contains("patch")
  let hasDocs = lowerPrompt.contains("résume") or lowerPrompt.contains("document") or lowerPrompt.contains("doc") or lowerPrompt.contains("explique") or lowerPrompt.contains("compare")
  let hasWriting = lowerPrompt.contains("écris") or lowerPrompt.contains("rédige") or lowerPrompt.contains("reformule") or lowerPrompt.contains("prépare un message")
  let hasPlanning = lowerPrompt.contains("planning") or lowerPrompt.contains("organise")
  let hasResearch = lowerPrompt.contains("recherche") or lowerPrompt.contains("cherche sur")
  
  if hasMemoryWrite: signals.incl(aisMemoryWrite)
  if hasMemoryForget: signals.incl(aisMemoryForget)
  if hasDebug: 
    if lowerPrompt.contains("sans modifier") or lowerPrompt.contains("ne modifie pas"):
      signals.incl(aisDocs)
    else:
      signals.incl(aisDebug)
  if hasCode: 
    if lowerPrompt.contains("sans modifier") or lowerPrompt.contains("ne modifie pas"):
      signals.incl(aisDocs)
    else:
      signals.incl(aisCode)
  if hasDocs: signals.incl(aisDocs)
  if hasWriting: signals.incl(aisWriting)
  if hasPlanning: signals.incl(aisPlanning)
  if hasResearch: signals.incl(aisResearch)
  
  if signals.len == 0:
    signals.incl(aisConversation)

  var primaryMode = amConversation
  var mixedIntent = false

  # Decide Primary Mode based on Priority
  if aisMemoryWrite in signals or aisMemoryForget in signals:
    primaryMode = amPersonalMemory
    if (signals - {aisMemoryWrite, aisMemoryForget, aisConversation}).len > 0:
      mixedIntent = true
      warnings.add("Mixed intent detected: memory action combined with other tasks.")
  elif aisDebug in signals:
    primaryMode = amDebug
  elif aisCode in signals:
    primaryMode = amCode
  elif aisWriting in signals:
    primaryMode = amWriting
  elif aisDocs in signals:
    primaryMode = amDocs
  elif aisPlanning in signals:
    primaryMode = amPlanning
  elif aisResearch in signals:
    primaryMode = amResearch
  elif lowerPrompt.contains("projet"):
    primaryMode = amProjectAssistant
  else:
    primaryMode = amConversation
    
  result = AssistantIntentDecision(
    primaryMode: primaryMode,
    signals: signals,
    confidence: if mixedIntent: 0.6 else: 0.9,
    warnings: warnings,
    mixedIntent: mixedIntent
  )
