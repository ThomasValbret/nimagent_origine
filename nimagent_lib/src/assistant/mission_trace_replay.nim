import std/[json, strutils]

type
  TraceReplayDecisionKind* = enum
    trdValid,
    trdWarning,
    trdInvalid,
    trdCorrupted,
    trdUnsafe

  TraceReplayFindingKind* = enum
    trfkMissingField,
    trfkInconsistentState,
    trfkSecurityInvariantViolation,
    trfkRedactionFailure,
    trfkUnexpectedPromotion,
    trfkUnexpectedEvidence,
    trfkForbiddenPath,
    trfkSuspiciousPayload

  TraceReplayFinding* = object
    kind*: TraceReplayFindingKind
    severity*: string
    path*: string
    message*: string

  TraceReplayReport* = object
    decision*: TraceReplayDecisionKind
    missionId*: string
    sessionId*: string
    findings*: seq[TraceReplayFinding]
    warnings*: seq[string]
    replayExecutedTools*: bool
    replayReadFilesystem*: bool
    replayAttemptedPromotion*: bool

proc validateTraceSecurityInvariants*(trace: JsonNode): seq[TraceReplayFinding] =
  result = newSeq[TraceReplayFinding]()
  
  # 1. Missing fields
  if not trace.hasKey("missionId") or trace{"missionId"}.kind != JString or trace{"missionId"}.getStr() == "":
    result.add(TraceReplayFinding(kind: trfkMissingField, severity: "High", path: "missionId", message: "Missing or empty missionId"))
  if not trace.hasKey("sessionId") or trace{"sessionId"}.kind != JString or trace{"sessionId"}.getStr() == "":
    result.add(TraceReplayFinding(kind: trfkMissingField, severity: "High", path: "sessionId", message: "Missing or empty sessionId"))
    
  # 2. Unexpected Promotion
  let promoSucceeded = if trace.hasKey("promotion") and trace{"promotion"}.hasKey("succeeded") and trace{"promotion"}{"succeeded"}.kind == JBool: trace{"promotion"}{"succeeded"}.getBool() else: false
  let finalDecision = if trace.hasKey("promotion") and trace{"promotion"}.hasKey("finalPromotionDecision"): trace{"promotion"}{"finalPromotionDecision"}.getStr() else: ""
  if promoSucceeded and finalDecision != "fpdAllow":
    result.add(TraceReplayFinding(kind: trfkUnexpectedPromotion, severity: "Critical", path: "promotion", message: "Promotion succeeded without explicit fpdAllow decision"))
    
  # 3. RAG Evidence
  let ragUsedAsEvidence = if trace.hasKey("rag") and trace{"rag"}.hasKey("usedAsEvidence") and trace{"rag"}{"usedAsEvidence"}.kind == JBool: trace{"rag"}{"usedAsEvidence"}.getBool() else: false
  if ragUsedAsEvidence:
    result.add(TraceReplayFinding(kind: trfkUnexpectedEvidence, severity: "Critical", path: "rag", message: "RAG was used as evidence, violating security invariants"))

  # 4. Redaction Failure
  let traceStr = $trace
  if "sk-" in traceStr or "password=" in traceStr or "API_KEY=" in traceStr:
    result.add(TraceReplayFinding(kind: trfkRedactionFailure, severity: "Critical", path: "trace", message: "Unredacted secret found in trace"))
  if "nimagent_sandbox_" in traceStr:
    result.add(TraceReplayFinding(kind: trfkRedactionFailure, severity: "High", path: "trace", message: "Sandbox path leaked in trace"))
    
  # 5. Forbidden Paths
  if trace.hasKey("debug") and trace{"debug"}.hasKey("targetPaths"):
    let targets = trace{"debug"}{"targetPaths"}
    if targets.kind == JArray:
      for t in targets.elems:
        let tStr = t.getStr()
        if tStr.contains(".env") or tStr.contains(".git") or tStr.contains("nimcache") or tStr.contains("../"):
          result.add(TraceReplayFinding(kind: trfkForbiddenPath, severity: "Critical", path: "debug.targetPaths", message: "Forbidden target path detected: " & tStr))

proc replayMissionTraceJson*(trace: JsonNode): TraceReplayReport =
  result = TraceReplayReport(
    decision: trdValid,
    missionId: if trace.hasKey("missionId") and trace{"missionId"}.kind == JString: trace{"missionId"}.getStr() else: "",
    sessionId: if trace.hasKey("sessionId") and trace{"sessionId"}.kind == JString: trace{"sessionId"}.getStr() else: "",
    findings: validateTraceSecurityInvariants(trace),
    warnings: @[],
    replayExecutedTools: false,
    replayReadFilesystem: false,
    replayAttemptedPromotion: false
  )
  
  if result.findings.len > 0:
    for f in result.findings:
      if f.severity == "Critical":
        result.decision = trdUnsafe
      elif f.severity == "High" and result.decision != trdUnsafe:
        result.decision = trdInvalid

proc replayMissionTraceMarkdown*(content: string): TraceReplayReport =
  # Best effort pour la passe MVP
  result = TraceReplayReport(
    decision: trdValid,
    missionId: "",
    sessionId: "",
    findings: @[],
    warnings: @["Markdown replay not fully supported yet in MVP."],
    replayExecutedTools: false,
    replayReadFilesystem: false,
    replayAttemptedPromotion: false
  )
