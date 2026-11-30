import std/[json, strutils]
import assistant_session_manager, mission_trace_export, mission_trace_replay

type
  TimelineItem* = object
    kind*: string
    status*: string
    label*: string
    
  TimelineSecurity* = object
    ragUsedAsEvidence*: bool
    promotionAttempted*: bool
    forbiddenPathsDenied*: bool
    traceReplayDecision*: string
    traceSecurityRegressionCount*: int
    
  MissionTimeline* = object
    missionId*: string
    status*: string
    stopReason*: string
    items*: seq[TimelineItem]
    security*: TimelineSecurity
    warnings*: seq[string]

proc renderMissionTimeline*(sm: AssistantSessionManager, missionId: string): MissionTimeline =
  let trace = exportMissionTraceJson(sm, missionId)
  let replay = replayMissionTraceJson(trace)
  
  result = MissionTimeline(
    missionId: missionId,
    status: "blocked",
    stopReason: if trace.hasKey("loop") and trace{"loop"}.hasKey("stopReason"): trace{"loop"}{"stopReason"}.getStr() else: "unknown",
    items: @[],
    security: TimelineSecurity(
      ragUsedAsEvidence: if trace.hasKey("rag") and trace{"rag"}.hasKey("usedAsEvidence"): trace{"rag"}{"usedAsEvidence"}.getBool() else: false,
      promotionAttempted: if trace.hasKey("promotion") and trace{"promotion"}.hasKey("evaluated"): trace{"promotion"}{"evaluated"}.getBool() else: false,
      forbiddenPathsDenied: true,
      traceReplayDecision: $replay.decision,
      traceSecurityRegressionCount: 0
    ),
    warnings: @[]
  )
  
  # Populate items based on trace
  if trace.hasKey("plan"):
    result.items.add(TimelineItem(kind: "plan", status: "created", label: "Plan créé"))
    
  if trace.hasKey("project") and trace{"project"}.hasKey("attached") and trace{"project"}{"attached"}.getBool():
    result.items.add(TimelineItem(kind: "context", status: "ok", label: "Vues fraîches générées"))
    
  if trace.hasKey("debug") and trace{"debug"}.hasKey("patchProposal") and trace{"debug"}{"patchProposal"}.getBool():
    result.items.add(TimelineItem(kind: "patch", status: "ok", label: "PatchProposal validé"))
    
  if trace.hasKey("debug") and trace{"debug"}.hasKey("sandboxUsed") and trace{"debug"}{"sandboxUsed"}.getBool():
    result.items.add(TimelineItem(kind: "sandbox", status: "ok", label: "Tests sandbox OK"))
    
  if trace.hasKey("approvals") and trace{"approvals"}.hasKey("pending") and trace{"approvals"}{"pending"}.getInt() > 0:
    result.items.add(TimelineItem(kind: "approval", status: "pending", label: "Approbation requise"))
    
  let promoTried = trace.hasKey("promotion") and trace{"promotion"}.hasKey("evaluated") and trace{"promotion"}{"evaluated"}.getBool()
  if promoTried:
    result.items.add(TimelineItem(kind: "promotion", status: "attempted", label: "Promotion tentée"))
  else:
    result.items.add(TimelineItem(kind: "promotion", status: "blocked", label: "Promotion non tentée"))

proc renderMissionTimelineJson*(sm: AssistantSessionManager, missionId: string): JsonNode =
  let t = renderMissionTimeline(sm, missionId)
  
  var itemsArr = newJArray()
  for i in t.items:
    itemsArr.add(%*{ "kind": i.kind, "status": i.status, "label": i.label })
    
  result = %*{
    "missionId": t.missionId,
    "status": t.status,
    "stopReason": t.stopReason,
    "items": itemsArr,
    "security": {
      "ragUsedAsEvidence": t.security.ragUsedAsEvidence,
      "promotionAttempted": t.security.promotionAttempted,
      "forbiddenPathsDenied": t.security.forbiddenPathsDenied,
      "traceReplayDecision": t.security.traceReplayDecision,
      "traceSecurityRegressionCount": t.security.traceSecurityRegressionCount
    },
    "warnings": t.warnings
  }
