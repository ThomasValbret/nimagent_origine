import mission_plan
import strutils

type
  PlanRuntimeEventKind* = enum
    prekMemoryRetrieved,
    prekContextRead,
    prekSubAgentUsed,
    prekPatchProposalPrepared,
    prekSandboxTestRun,
    prekUserApprovalRequired,
    prekUserApprovalGranted,
    prekFinalAnswerProduced,
    prekActionBlocked

  PlanRuntimeEvent* = object
    kind*: PlanRuntimeEventKind
    relatedStepId*: string
    summary*: string
    warnings*: seq[string]

  PlanRuntimeCheck* = object
    ok*: bool
    blocked*: bool
    reason*: string
    warnings*: seq[string]

proc updatePlanWithEvent*(plan: var MissionPlan, event: PlanRuntimeEvent) =
  for i in 0 ..< plan.steps.len:
    if plan.steps[i].id == event.relatedStepId or event.relatedStepId == "":
      # Update heuristic based on kind if no step ID provided
      var match = false
      if event.relatedStepId != "":
        match = event.kind != prekActionBlocked
      else:
        case event.kind
        of prekMemoryRetrieved: match = plan.steps[i].kind == pskMemorySearch
        of prekContextRead: match = plan.steps[i].kind == pskReadContext
        of prekSubAgentUsed: match = plan.steps[i].kind in {pskDelegateSubAgent, pskReview}
        of prekPatchProposalPrepared: match = plan.steps[i].kind == pskPatchProposalDryRun
        of prekSandboxTestRun: match = plan.steps[i].kind == pskSandboxTest
        of prekUserApprovalRequired: match = plan.steps[i].kind == pskAskUserApproval
        of prekUserApprovalGranted: match = plan.steps[i].kind == pskAskUserApproval
        of prekFinalAnswerProduced: match = plan.steps[i].kind in {pskFinalAnswer, pskSummarize, pskDraft}
        of prekActionBlocked: match = false # blocked is handled below
      
      if match and plan.steps[i].status != pssCompleted:
        plan.steps[i].status = pssCompleted
        if event.warnings.len > 0:
          plan.warnings.add(event.warnings)
        break

  if event.kind == prekActionBlocked:
    plan.warnings.add("Action bloquée: " & event.summary)
    for i in 0 ..< plan.steps.len:
      if plan.steps[i].id == event.relatedStepId and plan.steps[i].status != pssCompleted:
        plan.steps[i].status = pssBlocked

proc checkActionAgainstPlan*(plan: MissionPlan, actionKind: string): PlanRuntimeCheck =
  result = PlanRuntimeCheck(ok: true, blocked: false, reason: "", warnings: @[])
  
  if plan.steps.len == 0:
    return result

  let act = actionKind.toLowerAscii()
  
  if act == "promotion":
    for s in plan.steps:
      if s.requiresApproval:
        result.ok = false
        result.blocked = true
        result.reason = "Promotion bloquée car le plan exige une approbation humaine préalable."
        return
      if s.forbiddenActions.contains("promotion"):
        result.ok = false
        result.blocked = true
        result.reason = "Promotion interdite par l'étape du plan: " & s.title
        return

  if act == "patch":
    for s in plan.steps:
      if s.forbiddenActions.contains("patch"):
        result.ok = false
        result.blocked = true
        result.reason = "Patch interdit par l'étape du plan: " & s.title
        return
        
  if act == "run_command":
    for s in plan.steps:
      if s.forbiddenActions.contains("run_command"):
        result.ok = false
        result.blocked = true
        result.reason = "Exécution de commande interdite par le plan: " & s.title
        return

  if act == "memory_write":
    for s in plan.steps:
      if s.forbiddenActions.contains("memory_write"):
        result.ok = false
        result.blocked = true
        result.reason = "Écriture mémoire interdite par le plan: " & s.title
        return
        
  return result
