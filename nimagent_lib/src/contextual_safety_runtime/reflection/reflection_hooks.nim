import ../core/context_types
import ../router/intent_router
import ../context/[context_window, context_planner, lazy_tool_harness]
import ./[reflection_types, context_validators]

proc reflectPreparedContext*(prompt: string, profile: TaskProfile, plan: ContextPlan, cw: ContextWindow, toolResults: seq[ContextToolResult]): Reflection =
  var refn = Reflection(
    stage: rsPreAction,
    checks: @[],
    decision: rdContinue,
    summary: "",
    requiredTools: @[],
    warnings: @[]
  )

  refn.checks.add(checkRawForActionRequired(profile, cw))
  refn.checks.add(checkLossyOnlyContext(profile, cw))
  refn.checks.add(checkRequiredTests(profile, cw.policy, toolResults))
  
  let failures = checkToolFailures(toolResults)
  for f in failures: refn.checks.add(f)
  
  let stales = checkStaleViews(cw)
  for s in stales: refn.checks.add(s)

  var hasCritical = false
  var hasError = false

  for check in refn.checks:
    if not check.passed:
      refn.warnings.add(check.message)
      if check.severity == rsevCritical: hasCritical = true
      if check.severity == rsevError: hasError = true
        
      # Specific decision mapping
      if check.kind == rckRawEvidenceRequired:
        refn.decision = rdNeedRaw
      elif check.kind == rckTestsRequired and check.severity == rsevError:
        if refn.decision == rdContinue: refn.decision = rdNeedTests
      elif check.kind == rckLossyDependency and check.severity >= rsevWarning:
        if refn.decision == rdContinue: refn.decision = rdNeedMoreContext

  # General severity mapping if no specific decision was set
  if refn.decision == rdContinue:
    if hasCritical:
      refn.decision = rdStop
    elif hasError:
      refn.decision = rdNeedMoreContext

  if refn.decision == rdContinue:
    refn.summary = "Le contexte semble prêt et suffisant pour proposer une action."
  else:
    refn.summary = "Le contexte est incomplet ou risqué. Action recommandée : " & $refn.decision

  return refn
