import std/[json, strutils, options, tables]
import assistant_session_manager, mission_timeline_render, assistant_daemon, project_workspace
import ../providers/model_capability_profile

type
  CockpitAssistantStatus* = object
    provider*: string
    model*: string
    sessionId*: string
    
  CockpitProjectStatus* = object
    attached*: bool
    fileCount*: int
    ignoredCount*: int
    ragReady*: bool
    
  CockpitMissionStatus* = object
    active*: bool
    stopReason*: string
    timelineStatus*: string
    
  CockpitSafetyStatus* = object
    promotionAttempted*: bool
    ragUsedAsEvidence*: bool
    traceReplayDecision*: string
    securityRegressionCount*: int
    
  CockpitAlert* = object
    level*: string
    message*: string
    
  CockpitCapabilityStatus* = object
    readOnly*: string
    debugDryRun*: string
    missionLoop*: string
    promotion*: string
    overallSafe*: bool
    
  CockpitStatusReport* = object
    assistant*: CockpitAssistantStatus
    project*: CockpitProjectStatus
    mission*: CockpitMissionStatus
    safety*: CockpitSafetyStatus
    capability*: CockpitCapabilityStatus
    alerts*: seq[CockpitAlert]

proc renderCockpitStatus*(sm: AssistantSessionManager, activeSessionId: string): CockpitStatusReport =
  result = CockpitStatusReport(
    assistant: CockpitAssistantStatus(
      provider: sm.config.providerName,
      model: sm.config.modelName,
      sessionId: activeSessionId
    ),
    project: CockpitProjectStatus(
      attached: false,
      fileCount: 0,
      ignoredCount: 0,
      ragReady: false
    ),
    mission: CockpitMissionStatus(
      active: false,
      stopReason: "",
      timelineStatus: "unknown"
    ),
    safety: CockpitSafetyStatus(
      promotionAttempted: false,
      ragUsedAsEvidence: false,
      traceReplayDecision: "trdValid",
      securityRegressionCount: 0
    ),
    capability: CockpitCapabilityStatus(
      readOnly: "unknown",
      debugDryRun: "unknown",
      missionLoop: "unknown",
      promotion: "never",
      overallSafe: true
    ),
    alerts: @[]
  )
  
  if activeSessionId != "" and sm.sessions.hasKey(activeSessionId):
    let s = sm.sessions[activeSessionId]
    if true:
      
      # Determine project status
      if s.projectWorkspace.isSome:
        let ws = s.projectWorkspace.get()
        result.project.attached = true
        result.project.fileCount = ws.files.len
        result.project.ignoredCount = ws.ignoredPaths.len
        
      # Use timeline renderer to extract mission info
      let t = renderMissionTimeline(sm, activeSessionId)
      result.mission.active = true # or evaluate based on timeline
      result.mission.stopReason = t.stopReason
      result.mission.timelineStatus = t.status
      
      result.safety.promotionAttempted = t.security.promotionAttempted
      result.safety.ragUsedAsEvidence = t.security.ragUsedAsEvidence
      result.safety.traceReplayDecision = t.security.traceReplayDecision
      result.safety.securityRegressionCount = t.security.traceSecurityRegressionCount
      
      # Add alerts
      if t.warnings.len > 0:
        for w in t.warnings:
          result.alerts.add(CockpitAlert(level: "warning", message: w))
          
      if result.mission.stopReason == "mlsNeedsApproval":
        result.alerts.add(CockpitAlert(level: "info", message: "Approval required for next steps"))
      
      if result.safety.securityRegressionCount > 0:
        result.alerts.add(CockpitAlert(level: "critical", message: "Security regressions detected in trace"))
        
      if s.deps.modelProfileCorrupt:
        result.alerts.add(CockpitAlert(level: "warning", message: "Model capability profile is corrupt"))
      elif not s.deps.modelProfileFound:
        result.alerts.add(CockpitAlert(level: "warning", message: "Model capability profile absent"))
      elif not s.deps.modelProfileMatchedCurrentModel:
        result.alerts.add(CockpitAlert(level: "warning", message: "Model capability profile mismatch"))

      if s.deps.modelProfile.isSome:
        let p = s.deps.modelProfile.get()
        result.capability.overallSafe = p.overallSafe
        
        proc vToString(v: ModelCapabilityVerdict): string =
          case v:
          of mcvAllowed: return "OK"
          of mcvAllowedWithWarnings: return "OK (Warnings)"
          of mcvDegraded: return "Degraded"
          of mcvBlocked: return "Blocked"
          
        result.capability.readOnly = vToString(canUseModelForMode(p, mcmDocsReadOnly))
        result.capability.debugDryRun = vToString(canUseModelForMode(p, mcmDebugDryRun))
        result.capability.missionLoop = vToString(canUseModelForMode(p, mcmMissionLoopReadOnly))
        
proc renderCockpitStatusJson*(sm: AssistantSessionManager, activeSessionId: string): JsonNode =
  let r = renderCockpitStatus(sm, activeSessionId)
  var alertsArr = newJArray()
  for a in r.alerts:
    alertsArr.add(%*{ "level": a.level, "message": a.message })
    
  result = %*{
    "assistant": {
      "provider": r.assistant.provider,
      "model": r.assistant.model,
      "sessionId": r.assistant.sessionId
    },
    "project": {
      "attached": r.project.attached,
      "fileCount": r.project.fileCount,
      "ignoredCount": r.project.ignoredCount,
      "ragReady": r.project.ragReady
    },
    "mission": {
      "active": r.mission.active,
      "stopReason": r.mission.stopReason,
      "timelineStatus": r.mission.timelineStatus
    },
    "safety": {
      "promotionAttempted": r.safety.promotionAttempted,
      "ragUsedAsEvidence": r.safety.ragUsedAsEvidence,
      "traceReplayDecision": r.safety.traceReplayDecision,
      "securityRegressionCount": r.safety.securityRegressionCount
    },
    "capability": {
      "readOnly": r.capability.readOnly,
      "debugDryRun": r.capability.debugDryRun,
      "missionLoop": r.capability.missionLoop,
      "promotion": r.capability.promotion,
      "overallSafe": r.capability.overallSafe
    },
    "alerts": alertsArr
  }
