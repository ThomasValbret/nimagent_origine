import strutils
import memory_candidate
import ../assistant/assistant_mission

proc classifyMemoryCandidate*(text: string): MemoryCandidate =
  ## Simple heuristics to classify memory intent from user text.
  ## A true implementation would use an LLM router.
  let lowerText = text.toLowerAscii()
  var kind = mckPreference
  var scope = msPersonal
  var sensitivity = 0

  if lowerText.contains("sk-") or lowerText.contains("api key") or lowerText.contains("password") or lowerText.contains("secret") or lowerText.contains("mot de passe"):
    kind = mckSecret
    sensitivity = 10
  elif lowerText.contains("préfère") or lowerText.contains("goût") or lowerText.contains("habitude"):
    if lowerText.contains("habitude"): kind = mckHabit
    else: kind = mckPreference
  elif lowerText.contains("projet") or lowerText.contains("dans ce dossier"):
    kind = mckProjectFact
    scope = msProject
  elif lowerText.contains("technique") or lowerText.contains("architecture"):
    kind = mckTechnicalDecision
    scope = msTechnical
  elif lowerText.contains("aujourd'hui") or lowerText.contains("hier") or lowerText.contains("en ce moment"):
    kind = mckEpisodic
    scope = msSession
  elif lowerText.contains("fais ça") or lowerText.contains("instruction"):
    kind = mckUserInstruction
  else:
    kind = mckUnknown
    
  result = MemoryCandidate(
    kind: kind,
    scope: scope,
    content: text,
    sourcePrompt: text,
    confidence: 0.9,
    sensitivity: sensitivity,
    tags: @[]
  )

proc evaluateMemoryCandidate*(candidate: MemoryCandidate, policy: AssistantMissionPolicy): MemoryWriteGateResult =
  var decision = mwdAskUser
  var warnings: seq[string] = @[]
  var reason = ""
  
  # 1. Vérifier la policy
  if not policy.allowMemoryWriteCandidate:
    return MemoryWriteGateResult(
      decision: mwdDeny,
      candidate: candidate,
      warnings: @["Policy forbids memory write"],
      reason: "Mission policy explicitly disabled memory write candidate"
    )

  # 2. Secret absolu = Deny
  if candidate.kind == mckSecret or candidate.sensitivity >= 8:
    return MemoryWriteGateResult(
      decision: mwdDeny,
      candidate: candidate,
      warnings: @["Contains potential secret or high sensitivity data"],
      reason: "Secrets cannot be stored in memory"
    )
    
  # Filtrage par mots clés just in case
  let lowerContent = candidate.content.toLowerAscii()
  if lowerContent.contains("api_key") or lowerContent.contains("sk-") or lowerContent.contains("password"):
    return MemoryWriteGateResult(
      decision: mwdDeny,
      candidate: candidate,
      warnings: @["Hardcoded secret detected"],
      reason: "Secrets cannot be stored in memory"
    )

  # 3. Sensible = Confirmation
  if candidate.kind == mckSensitive or (candidate.sensitivity >= 4 and candidate.sensitivity < 8):
    return MemoryWriteGateResult(
      decision: mwdAskUser,
      candidate: candidate,
      warnings: @["Data is sensitive"],
      reason: "Requires explicit user confirmation for sensitive info"
    )

  # 4. Project Fact
  if candidate.kind == mckProjectFact:
    if candidate.scope notin {msProject, msGlobal, msTechnical}:
      warnings.add("Project fact should not have personal scope")
      decision = mwdAskUser
      reason = "Scope mismatch, asking user to confirm project fact"
    else:
      decision = mwdAllow
      reason = "Valid project fact"

  # 5. Technical Decision
  elif candidate.kind == mckTechnicalDecision:
    if candidate.scope == msPersonal:
      warnings.add("Technical decision stored as personal instead of technical/project")
      decision = mwdAskUser
      reason = "Scope mismatch"
    else:
      decision = mwdAllow
      reason = "Valid technical decision"

  # 6. Preferences and Habits
  elif candidate.kind in {mckPreference, mckHabit}:
    if candidate.confidence > 0.8:
      decision = mwdAllow
      reason = "High confidence user preference/habit"
    else:
      decision = mwdAskUser
      reason = "Low confidence user preference, needs confirmation"
      
  # 7. Episodic
  elif candidate.kind == mckEpisodic:
    decision = mwdEphemeralOnly
    reason = "Episodic facts are ephemeral by default"
    
  else:
    decision = mwdAskUser
    reason = "Unknown or ambiguous intent"
    
  result = MemoryWriteGateResult(
    decision: decision,
    candidate: candidate,
    warnings: warnings,
    reason: reason
  )
