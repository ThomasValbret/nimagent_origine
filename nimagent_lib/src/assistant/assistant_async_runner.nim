import std/[options, strutils, asyncdispatch, tables]
import assistant_mission
import assistant_runtime_adapter
import swarm_profiles
import assistant_mode_executor
import assistant_swarm_runtime
import assistant_planner, project_aware_planner
import mission_plan, mission_plan_runtime, approval_checkpoint
import memory_context_block
import mission_workspace
import model_suitability_gate
import ../providers/model_capability_profile
import ../memory/[memory_candidate, memory_write_gate, memory_commit_adapter, personal_memory_store]

type
  AssistantRunStatus* = enum
    arsCompleted,
    arsNeedsUserApproval,
    arsBlocked,
    arsFailed

  AssistantRunResult* = object
    status*: AssistantRunStatus
    mission*: AssistantMission
    runtimePlan*: AssistantRuntimePlan
    missionPlan*: MissionPlan
    output*: string
    memoryCandidate*: Option[MemoryCandidate]
    memoryDecision*: Option[MemoryWriteGateResult]
    memoryCommit*: Option[MemoryCommitResult]
    modeResult*: Option[AssistantModeExecutionResult]
    warnings*: seq[string]
    audit*: string
    workspace*: MissionWorkspace
    approvalRequests*: seq[ApprovalRequest]
    consumedTokens*: seq[string]

proc retrieveContextBlock*(prompt: string, backends: MemoryCommitBackends, ws: var MissionWorkspace): string =
  var facts: seq[string] = @[]
  if backends.personal.isSome:
    let store = backends.personal.get()
    let records = store.searchPersonalMemory(prompt)
    for r in records:
      facts.add(r.content)
      discard ws.addWorkspaceItem(WorkspaceItem(
        kind: wikSource,
        title: "Personal Memory",
        content: r.content,
        metadata: {"source": "personal_memory", "nonCanonical": "true"}.toTable
      ))
  if facts.len > 0:
    return renderPersonalMemoryBlock(facts, purpose = "personalization")
  return ""

proc permissionsFromMode*(mode: AssistantMode): set[WorkspacePermission] =
  case mode:
  of amConversation, amWriting, amPlanning, amPersonalMemory:
    return {wpWriteNote, wpWriteArtifact}
  of amDocs:
    return {wpRead, wpWriteNote, wpWriteArtifact}
  of amCode:
    return {wpRead, wpWriteNote}
  of amDebug:
    return {wpRead, wpWriteNote, wpPatchProposal, wpSandbox}
  else:
    return {wpRead, wpWriteNote}

proc executeAssistantRunAsync*(mission: AssistantMission, deps: AssistantExecutionDeps): Future[AssistantRunResult] {.async.} =
  var currentMission = mission
  let suitability = evaluateModelSuitability(deps.modelProfile, currentMission)
  
  if suitability.decision == msdBlock:
    var emptyWs = initMissionWorkspace(currentMission.id, "/", permissionsFromMode(currentMission.mode))
    var audit = "Mission ID: " & currentMission.id & "\nMode: " & $currentMission.mode
    audit &= "\nmodelSuitabilityChecked: true"
    audit &= "\nmodelSuitabilityDecision: " & $suitability.decision
    audit &= "\nmodelSuitabilityReason: " & $suitability.reason
    if deps.modelProfile.isSome: audit &= "\nmodelProfileFound: true"
    else: audit &= "\nmodelProfileFound: " & $deps.modelProfileFound
    audit &= "\nmodelProfileCorrupt: " & $deps.modelProfileCorrupt
    audit &= "\nmodelProfileMatchedCurrentModel: " & $deps.modelProfileMatchedCurrentModel
    
    discard emptyWs.addWorkspaceItem(WorkspaceItem(
      kind: wikAudit,
      title: "Model Suitability Blocked",
      content: audit
    ))
    return AssistantRunResult(
      status: arsBlocked,
      mission: currentMission,
      output: suitability.userMessage,
      audit: audit,
      workspace: emptyWs,
      warnings: suitability.warnings
    )
    
  if suitability.decision == msdDegradeToReadOnly:
    currentMission.mode = amDocs # Force readonly
    
  let policy = buildMissionPolicy(currentMission.mode)
  var plan = buildAssistantRuntimePlan(currentMission, policy)
  
  var missionPlan: MissionPlan
  if deps.projectBoundary.isSome:
    missionPlan = buildProjectAwarePlan(currentMission, deps.projectBoundary.get().workspace)
  else:
    missionPlan = buildMissionPlan(currentMission, plan)
  
  var status = arsCompleted
  var output = ""
  var memCandidate = none(MemoryCandidate)
  var memDecision = none(MemoryWriteGateResult)
  var memCommit = none(MemoryCommitResult)
  var warnings = plan.warnings
  for w in suitability.warnings: warnings.add(w)
  
  var audit = "Mission ID: " & currentMission.id & "\nMode: " & $currentMission.mode & "\nRuntimeKind: " & $plan.runtimeKind
  audit &= "\nmodelSuitabilityChecked: true"
  audit &= "\nmodelSuitabilityDecision: " & $suitability.decision
  audit &= "\nmodelSuitabilityReason: " & $suitability.reason
  audit &= "\nmodelProfileFound: " & $deps.modelProfileFound
  audit &= "\nmodelProfileCorrupt: " & $deps.modelProfileCorrupt
  audit &= "\nmodelProfileMatchedCurrentModel: " & $deps.modelProfileMatchedCurrentModel
  if suitability.warnings.len > 0:
    audit &= "\nmodelCapabilityWarnings: " & suitability.warnings.join(", ")
  audit &= "\nrequestedCapabilityMode: " & $suitability.requestedMode
  audit &= "\neffectiveCapabilityMode: " & $suitability.effectiveMode
  
  var ws = initMissionWorkspace(mission.id, "/", permissionsFromMode(mission.mode))
  var approvals: seq[ApprovalRequest] = @[]
  var consumedTokens: seq[string] = @[]
  
  let backends = deps.memoryBackends.get(MemoryCommitBackends())
  
  # Step 1: Memory Evaluation (if memory is involved)
  if mission.mode == amPersonalMemory:
    let candidate = classifyMemoryCandidate(mission.userPrompt)
    let decision = evaluateMemoryCandidate(candidate, policy)
    memCandidate = some(candidate)
    memDecision = some(decision)
    audit &= "\nGate Decision: " & $decision.decision
    
    discard ws.addWorkspaceItem(WorkspaceItem(
      kind: wikMemoryCandidate,
      title: "Candidat Mémoire",
      content: candidate.content
    ))
    
    discard ws.addWorkspaceItem(WorkspaceItem(
      kind: wikDecision,
      title: "Décision MemoryGate",
      content: $decision.decision
    ))
    
    case decision.decision:
    of mwdAllow, mwdEphemeralOnly:
      let commitRes = commitMemoryCandidate(decision, backends)
      memCommit = some(commitRes)
      audit &= "\nCommit Status: " & $commitRes.status
      if commitRes.status == mcsCommitted or commitRes.status == mcsEphemeralOnly:
        output = "C'est mémorisé."
      else:
        output = "Je n'ai pas pu mémoriser cette information."
        if commitRes.warnings.len > 0: warnings.add(commitRes.warnings)
    of mwdAskUser:
      output = "Demande de confirmation pour mémoriser: " & candidate.content
      status = arsNeedsUserApproval
    of mwdDeny:
      output = "Je ne peux pas mémoriser ce secret."
      status = arsBlocked
    of mwdNeedsMoreContext:
      output = "Besoin de plus de contexte pour mémoriser."
      status = arsNeedsUserApproval
      
    if decision.warnings.len > 0: warnings.add(decision.warnings)

  # Step 2: Executor Pipeline (if not fully handled by memory system)
  var modeRes = none(AssistantModeExecutionResult)
  if status == arsCompleted and mission.mode != amPersonalMemory:
    var finalDeps = deps
    let memBlock = retrieveContextBlock(mission.userPrompt, backends, ws)
    if finalDeps.contextBlock.len > 0 and memBlock.len > 0:
      finalDeps.contextBlock = finalDeps.contextBlock & "\n\n" & memBlock
    elif memBlock.len > 0:
      finalDeps.contextBlock = memBlock
    
    var res: AssistantModeExecutionResult
    
    if mission.requiresSubagents:
      let profile = profileForMission(mission)
      updatePlanWithEvent(missionPlan, PlanRuntimeEvent(kind: prekSubAgentUsed, relatedStepId: "", summary: "SubAgent " & profile.name))
      res = await executeSwarmProfile(mission, profile, finalDeps)
      audit &= "\nSubagentUsed: true"
      audit &= "\nSubagentProfile: " & $profile.kind
      audit &= "\nSubagentReadOnly: " & $profile.readOnly
      audit &= "\nPatchProposalAllowed: " & $profile.allowPatchProposal
      audit &= "\nPromotionAllowed: " & $profile.allowPromotion
      audit &= "\nMemoryWriteAllowed: " & $profile.allowMemoryWrite
      audit &= "\nSpawnAllowed: " & $profile.allowSpawnSubagent
    else:
      let promoCheck = checkActionAgainstPlan(missionPlan, "promotion")
      if promoCheck.blocked:
        var tokenMatched = ""
        for s in missionPlan.steps:
          if s.requiresApproval and s.status != pssCompleted:
            for t in finalDeps.activeTokens:
              if checkApprovalToken(t, "promote_patch", s.id):
                tokenMatched = t.tokenId
                break
                
        if tokenMatched == "":
          plan.contextualConfig.allowPromotion = false
          updatePlanWithEvent(missionPlan, PlanRuntimeEvent(kind: prekActionBlocked, summary: promoCheck.reason))
          for s in missionPlan.steps:
            if s.requiresApproval and s.status != pssCompleted:
              approvals.add(createApprovalRequest(missionPlan, s.id, akPromotePatch, promoCheck.reason))
        else:
          consumedTokens.add(tokenMatched)
            
      res = await executeAssistantMode(mission, plan, finalDeps)
      if res.patchProposalSubmitted:
        updatePlanWithEvent(missionPlan, PlanRuntimeEvent(kind: prekPatchProposalPrepared, summary: "Patch proposé"))
      if res.sandboxUsed:
        updatePlanWithEvent(missionPlan, PlanRuntimeEvent(kind: prekSandboxTestRun, summary: "Sandbox exécutée"))
      
    output = res.output
    modeRes = some(res)
    audit &= "\nPatchPipelineArmed: " & $res.patchPipelineArmed
    audit &= "\nSandboxUsed: " & $res.sandboxUsed
    audit &= "\nSubAgentsUsed: " & $res.subAgentsUsed
    audit &= "\nRawViewsUsed: " & $res.rawViewsUsed
    audit &= "\nPatchProposalSubmitted: " & $res.patchProposalSubmitted
    audit &= "\nActionGateDecision: " & res.actionGateDecision
    audit &= "\nTestsRun: " & $res.testsRun
    audit &= "\nPromotionAttempted: " & $res.promotionAttempted
    audit &= "\nWorkspaceIntact: " & $res.workspaceIntact
    
    for item in res.workspaceItems:
      discard ws.addWorkspaceItem(item)
      
    if res.subAgentAudit.isSome:
      let sa = res.subAgentAudit.get()
      audit &= "\n[SubAgent] Role: " & sa.subagentRole
      audit &= "\n[SubAgent] ExpectedOutputShape: " & sa.expectedOutputShape
      audit &= "\n[SubAgent] RoutingReason: " & sa.routingReason
      audit &= "\n[SubAgent] ReadOnly: " & $sa.readOnly
      audit &= "\n[SubAgent] ForbiddenActions: " & $sa.forbiddenActions.join(",")
      audit &= "\n[SubAgent] ToolsExposed: " & $sa.toolsExposed
      audit &= "\n[SubAgent] PatchToolsExposed: " & $sa.patchToolsExposed
      audit &= "\n[SubAgent] SpawnAllowed: " & $sa.spawnAllowed
      
      discard ws.addWorkspaceItem(WorkspaceItem(
        kind: wikSubAgentResult,
        title: "SubAgent: " & sa.subagentRole,
        content: "ReadOnly=" & $sa.readOnly & " Patch=" & $sa.patchToolsExposed
      ))
    
    if res.warnings.len > 0: warnings.add(res.warnings)
    if res.status == aesFailed: status = arsFailed
    
  # Step 3: Wrap and return
  if missionPlan.steps.len > 0:
    audit &= "\nMissionPlanCreated: true"
    audit &= "\nMissionPlanId: " & missionPlan.id
    audit &= "\nPlanStepCount: " & $missionPlan.steps.len
    var completed = 0
    var blocked = 0
    var approval = 0
    for s in missionPlan.steps:
      if s.status == pssCompleted: completed += 1
      if s.status == pssBlocked: blocked += 1
      if s.requiresApproval: approval += 1
    audit &= "\nCompletedSteps: " & $completed
    audit &= "\nBlockedSteps: " & $blocked
    audit &= "\nRequiresApprovalSteps: " & $approval
    if missionPlan.warnings.len > 0:
      audit &= "\nPlanWarnings: " & missionPlan.warnings.join(", ")

  discard ws.addWorkspaceItem(WorkspaceItem(
    kind: wikAudit,
    title: "Audit Final",
    content: audit
  ))
  
  if missionPlan.steps.len > 0:
    discard ws.addWorkspaceItem(WorkspaceItem(
      kind: wikMissionPlan,
      title: "Plan de Mission",
      content: "Plan contenant " & $missionPlan.steps.len & " étapes."
    ))
  
  result = AssistantRunResult(
    status: status,
    mission: currentMission,
    runtimePlan: plan,
    missionPlan: missionPlan,
    output: output,
    memoryCandidate: memCandidate,
    memoryDecision: memDecision,
    memoryCommit: memCommit,
    modeResult: modeRes,
    warnings: warnings,
    audit: audit,
    workspace: ws,
    approvalRequests: approvals,
    consumedTokens: consumedTokens
  )
