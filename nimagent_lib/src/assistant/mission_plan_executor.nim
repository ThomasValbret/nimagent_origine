import std/[options, asyncdispatch, strutils]
import mission_plan, approval_checkpoint, assistant_mode_executor, mission_plan_runtime

type
  StepExecutionStatus* = enum
    sesCompleted,
    sesSkipped,
    sesBlocked,
    sesNeedsApproval,
    sesFailed

  StepExecutionResult* = object
    stepId*: string
    status*: StepExecutionStatus
    output*: string
    emittedEvents*: seq[PlanRuntimeEvent]
    approvalRequest*: Option[ApprovalRequest]
    warnings*: seq[string]

  MissionExecutionState* = object
    planId*: string
    currentStepIndex*: int
    completedStepIds*: seq[string]
    blockedStepIds*: seq[string]
    pendingApprovalIds*: seq[string]
    stopped*: bool
    stopReason*: string

proc initMissionExecutionState*(planId: string): MissionExecutionState =
  result = MissionExecutionState(
    planId: planId,
    currentStepIndex: 0,
    completedStepIds: @[],
    blockedStepIds: @[],
    pendingApprovalIds: @[],
    stopped: false,
    stopReason: ""
  )

proc nextExecutableStep*(
  plan: MissionPlan,
  state: MissionExecutionState
): Option[MissionPlanStep] =
  if state.stopped: return none(MissionPlanStep)
  if state.currentStepIndex >= plan.steps.len: return none(MissionPlanStep)
  return some(plan.steps[state.currentStepIndex])

proc checkTokenValidity*(step: MissionPlanStep, deps: AssistantExecutionDeps, expectedAction: string): (bool, string) =
  for t in deps.activeTokens:
    if checkApprovalToken(t, expectedAction, step.id):
      return (true, t.tokenId)
  return (false, "")

proc executePlanStep*(
  step: MissionPlanStep,
  plan: MissionPlan,
  state: MissionExecutionState,
  deps: AssistantExecutionDeps,
  isPromotionPlanReady: bool = false,
  workspaceHashUnchanged: bool = true
): Future[StepExecutionResult] {.async.} =
  result = StepExecutionResult(stepId: step.id, status: sesFailed, emittedEvents: @[])
  
  if step.status == pssCompleted:
    result.status = sesSkipped
    result.output = "Déjà complétée"
    return
    
  if step.status == pssSkipped:
    result.status = sesSkipped
    result.output = "Étape ignorée"
    return
    
  # Check required approval
  if step.requiresApproval:
    var kindToRequest = akUnknown
    case step.kind:
    of pskPatchProposalDryRun, pskSandboxTest:
      kindToRequest = akRunSandboxTest
    of pskAskUserApproval:
      kindToRequest = akPromotePatch
    else:
      kindToRequest = akContinuePlan
      
    let allowedAction = case kindToRequest:
                        of akRunSandboxTest: "run_sandbox_test"
                        of akPromotePatch: "promote_patch"
                        of akContinuePlan: "continue_plan"
                        else: "none"
                        
    let (hasToken, _) = checkTokenValidity(step, deps, allowedAction)
        
    if not hasToken:
      result.status = sesNeedsApproval
      result.output = "Approbation requise"
      result.approvalRequest = some(createApprovalRequest(plan, step.id, kindToRequest, "Approbation requise pour cette étape"))
      return
      
    if kindToRequest == akPromotePatch:
      if not isPromotionPlanReady:
        result.status = sesBlocked
        result.output = "Promotion refusée : PromotionPlan non prêt."
        return
      if not workspaceHashUnchanged:
        result.status = sesBlocked
        result.output = "Promotion refusée : Workspace modifié."
        return

  # Simulate or run execution
  case step.kind:
  of pskAskUserApproval:
    result.status = sesCompleted
    result.output = "Approbation validée"
    result.emittedEvents.add(PlanRuntimeEvent(kind: prekUserApprovalGranted, relatedStepId: step.id))
  of pskPatchProposalDryRun:
    result.status = sesCompleted
    result.output = "Patch proposé"
    result.emittedEvents.add(PlanRuntimeEvent(kind: prekPatchProposalPrepared, relatedStepId: step.id))
  of pskSandboxTest:
    result.status = sesCompleted
    result.output = "Sandbox executée"
    result.emittedEvents.add(PlanRuntimeEvent(kind: prekSandboxTestRun, relatedStepId: step.id))
  of pskClarify, pskMemorySearch, pskReadContext, pskSummarize, pskDraft, pskReview, pskFinalAnswer:
    result.status = sesCompleted
    result.output = "Lecture contextuelle réussie"
    result.emittedEvents.add(PlanRuntimeEvent(kind: prekActionBlocked, summary: "Lecture OK"))
  of pskDelegateSubAgent:
    result.status = sesCompleted
    result.output = "Sous-agent utilisé"
    result.emittedEvents.add(PlanRuntimeEvent(kind: prekSubAgentUsed, relatedStepId: step.id))
    
proc applyStepResult*(state: var MissionExecutionState, plan: var MissionPlan, res: StepExecutionResult) =
  let idx = state.currentStepIndex
  if res.status == sesCompleted:
    state.completedStepIds.add(res.stepId)
    plan.steps[idx].status = pssCompleted
    state.currentStepIndex += 1
  elif res.status == sesBlocked:
    state.blockedStepIds.add(res.stepId)
    state.stopped = true
    state.stopReason = res.output
    plan.steps[idx].status = pssBlocked
  elif res.status == sesNeedsApproval:
    state.stopped = true
    state.stopReason = "Approbation requise"
    plan.steps[idx].status = pssBlocked
