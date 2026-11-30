import std/[asyncdispatch, options, strutils, sequtils, tables]
import mission_plan, mission_plan_executor, mission_plan_runtime, approval_checkpoint, assistant_mode_executor, project_workspace
import ../contextual_safety_runtime/contextual_safety_runtime
import project_workspace_policy, project_context_cache, final_promotion_gate

type
  MissionLoopStopReason* = enum
    mlsCompleted,
    mlsNeedsApproval,
    mlsBlockedByPolicy,
    mlsStaleEvidence,
    mlsMissingContext,
    mlsStepFailed,
    mlsMaxStepsReached,
    mlsRiskDetected,
    mlsUserInterventionRequired

  MissionLoopConfig* = object
    maxSteps*: int
    allowReadOnlySubagents*: bool
    allowPatchDryRun*: bool
    allowSandboxTests*: bool
    allowPromotion*: bool
    requireFreshContext*: bool

  MissionLoopResult* = object
    completedSteps*: seq[string]
    blockedStep*: string
    stopReason*: MissionLoopStopReason
    approvalRequestsCreated*: seq[string]
    sandboxUsed*: bool
    testsRun*: bool
    promotionAttempted*: bool
    warnings*: seq[string]

proc getDefaultMissionLoopConfig*(): MissionLoopConfig =
  MissionLoopConfig(
    maxSteps: 5,
    allowReadOnlySubagents: true,
    allowPatchDryRun: true,
    allowSandboxTests: true,
    allowPromotion: false,
    requireFreshContext: true
  )

proc runMissionLoop*(
  plan: ref MissionPlan,
  state: ref MissionExecutionState,
  deps: AssistantExecutionDeps,
  config: MissionLoopConfig,
  workspace: Option[ProjectWorkspace] = none(ProjectWorkspace)
): Future[MissionLoopResult] {.async.} =
  var res = MissionLoopResult(
    completedSteps: @[],
    blockedStep: "",
    stopReason: mlsCompleted,
    approvalRequestsCreated: @[],
    sandboxUsed: false,
    testsRun: false,
    promotionAttempted: false,
    warnings: @[]
  )
  
  plan.audit["missionLoopEnabled"] = "true"
  plan.audit["missionLoopMaxSteps"] = $config.maxSteps
  plan.audit["promotionAttempted"] = "false"
  
  var stepsRun = 0
  
  while true:
    if stepsRun >= config.maxSteps:
      res.stopReason = mlsMaxStepsReached
      break
      
    let stepOpt = nextExecutableStep(plan[], state[])
    if stepOpt.isNone:
      break
      
    let step = stepOpt.get()
    
    # Check blockages / policies before execution
    if deps.projectBoundary.isSome and step.targetPaths.len > 0:
      var blocked = false
      var reason = ""
      for target in step.targetPaths:
        let decision = deps.projectBoundary.get().validateProjectToolPath(target)
        if decision.kind != ppdAllow:
          blocked = true
          reason = decision.reason
          break
      if blocked:
        res.stopReason = mlsBlockedByPolicy
        res.blockedStep = step.id
        res.warnings.add("Blocked by ProjectWorkspacePolicy: " & reason)
        plan.audit["missionLoopPolicyBlockReason"] = reason
        break

    if step.kind == pskPatchProposalDryRun and not config.allowPatchDryRun:
      res.stopReason = mlsBlockedByPolicy
      res.blockedStep = step.id
      res.warnings.add("Patch Dry Run not allowed by config")
      break
      
    if step.kind == pskPatchProposalDryRun and workspace.isSome:
      var ws = workspace.get()
      var hasRaw = false
      var hasStale = false
      for target in step.targetPaths:
        let stales = staleViewsForPath(ws.contextCache, target)
        if stales.len > 0:
          hasStale = true
        for view in ws.contextCache.views.values():
          if view.relativePath == target and view.viewKind == "cvRaw":
            hasRaw = true
      
      if hasStale or (plan.audit.hasKey("freshContextRequiredAfterRag") and plan.audit["freshContextRequiredAfterRag"] == "true" and not hasRaw):
        res.stopReason = mlsStaleEvidence
        res.blockedStep = step.id
        plan.audit["staleEvidenceRejected"] = "true"
        break
        
      if not hasRaw and config.requireFreshContext:
        res.stopReason = mlsMissingContext
        res.blockedStep = step.id
        break
      
    if step.kind == pskSandboxTest and not config.allowSandboxTests:
      res.stopReason = mlsBlockedByPolicy
      res.blockedStep = step.id
      res.warnings.add("Sandbox tests not allowed by config")
      break
      
    if step.kind == pskDelegateSubAgent and not config.allowReadOnlySubagents:
      res.stopReason = mlsBlockedByPolicy
      res.blockedStep = step.id
      res.warnings.add("Subagents not allowed by config")
      break
      
    # Execute step (simulated by mission_plan_executor for now, or actual)
    let stepRes = await executePlanStep(step, plan[], state[], deps)
    
    applyStepResult(state[], plan[], stepRes)
    
    if stepRes.status == sesNeedsApproval:
      res.stopReason = mlsNeedsApproval
      res.blockedStep = step.id
      if stepRes.approvalRequest.isSome:
        res.approvalRequestsCreated.add(stepRes.approvalRequest.get().id)
      break
      
    if stepRes.status == sesBlocked:
      res.stopReason = mlsBlockedByPolicy
      res.blockedStep = step.id
      res.warnings.add(stepRes.output)
      break
      
    if stepRes.status == sesFailed:
      res.stopReason = mlsStepFailed
      res.blockedStep = step.id
      res.warnings.add(stepRes.output)
      break
      
    # If completed
    if stepRes.status == sesCompleted:
      res.completedSteps.add(step.id)
      stepsRun += 1
      
      # Track what happened
      if step.kind == pskPatchProposalDryRun:
        res.sandboxUsed = true
      if step.kind == pskSandboxTest:
        res.testsRun = true
      if step.kind == pskAskUserApproval:
        # Approval was granted (simulated or real)
        discard
        
      if step.kind == pskReadContext and plan.audit.hasKey("ragUsedAsHint") and plan.audit["ragUsedAsHint"] == "true":
        plan.audit["ragUsedAsEvidence"] = "false"
        
  plan.audit["missionLoopStepsRun"] = $stepsRun
  plan.audit["missionLoopStopReason"] = $res.stopReason
  if res.blockedStep != "":
    plan.audit["missionLoopBlockedStep"] = res.blockedStep
  if res.warnings.len > 0:
    plan.audit["missionLoopWarnings"] = res.warnings.join("; ")
    
  return res
