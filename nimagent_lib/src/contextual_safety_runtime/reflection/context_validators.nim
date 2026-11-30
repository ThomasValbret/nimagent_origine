import ../core/context_types
import ../router/intent_router
import ../context/[context_window, lazy_tool_harness]
import ./reflection_types

proc checkRawForActionRequired*(profile: TaskProfile, cw: ContextWindow): ReflectionCheck =
  result = ReflectionCheck(kind: rckRawEvidenceRequired, passed: true, severity: rsevInfo, message: "Raw evidence present or not required.")
  if tkCode in profile.kinds or tkDebug in profile.kinds or profile.requiresRawForDecision:
    var hasRaw = false
    for v in cw.activeViews():
      if v.kind == cvRaw:
        hasRaw = true
        break
    if not hasRaw:
      result.passed = false
      result.severity = rsevCritical
      result.message = "La tâche implique du code ou du debug, mais aucune lecture brute ciblée (raw, diff, tests) n'est présente dans la fenêtre."

proc checkLossyOnlyContext*(profile: TaskProfile, cw: ContextWindow): ReflectionCheck =
  result = ReflectionCheck(kind: rckLossyDependency, passed: true, severity: rsevInfo, message: "Context contains exact or extractive views.")
  var allLossy = true
  let views = cw.activeViews()
  if views.len == 0: allLossy = false
  for v in views:
    if v.lossiness in {lsExtractive, lsNone}:
      allLossy = false
      break
  if allLossy and views.len > 0:
    result.passed = false
    result.severity = rsevWarning
    result.message = "Toutes les vues du contexte sont destructrices (lossy). Risque élevé d'hallucination."

proc checkRequiredTests*(profile: TaskProfile, policy: ContextPolicy, toolResults: seq[ContextToolResult]): ReflectionCheck =
  result = ReflectionCheck(kind: rckTestsRequired, passed: true, severity: rsevInfo, message: "Tests not required or executed successfully.")
  if profile.requiresTests:
    var testsRun = false
    for tr in toolResults:
      if tr.toolName == "run_tests" and tr.status == ctsOk:
        testsRun = true
        break
    if not testsRun:
      result.passed = false
      if not policy.allowExec:
        result.severity = rsevWarning
        result.message = "Les tests sont requis mais l'exécution (allowExec) est bloquée par la politique."
      else:
        result.severity = rsevError
        result.message = "Les tests sont requis mais n'ont pas été exécutés ou ont échoué."

proc checkToolFailures*(toolResults: seq[ContextToolResult]): seq[ReflectionCheck] =
  result = @[]
  for tr in toolResults:
    if tr.status notin {ctsOk, ctsNotFound}:
      result.add(ReflectionCheck(
        kind: rckToolFailure,
        passed: false,
        severity: if tr.status in {ctsDenied, ctsPartial, ctsTimeout}: rsevWarning else: rsevError,
        message: "Tool " & tr.toolName & " failed with status: " & $tr.status,
        relatedToolCallIds: @[tr.callId]
      ))

proc checkStaleViews*(cw: ContextWindow): seq[ReflectionCheck] =
  result = @[]
  # Stub for future implementation
  discard
