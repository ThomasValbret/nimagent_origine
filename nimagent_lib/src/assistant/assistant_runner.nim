import std/options
import assistant_mission
import assistant_runtime_adapter
import ../memory/[memory_candidate, memory_write_gate, memory_commit_adapter]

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
    output*: string
    memoryCandidate*: Option[MemoryCandidate]
    memoryDecision*: Option[MemoryWriteGateResult]
    memoryCommit*: Option[MemoryCommitResult]
    warnings*: seq[string]
    audit*: string

proc executeAssistantRun*(prompt: string, id: string = "run_001", backends: MemoryCommitBackends = MemoryCommitBackends()): AssistantRunResult =
  ## Compose the mission, policy, and evaluate what the assistant should do.
  
  let mission = buildAssistantMission(prompt, id)
  let policy = buildMissionPolicy(mission.mode)
  let plan = buildAssistantRuntimePlan(mission, policy)
  
  var status = arsCompleted
  var output = "Mission assembled successfully"
  var memCandidate = none(MemoryCandidate)
  var memDecision = none(MemoryWriteGateResult)
  var memCommit = none(MemoryCommitResult)
  var warnings = plan.warnings
  var audit = "Mission ID: " & id & "\nMode: " & $mission.mode & "\nRuntimeKind: " & $plan.runtimeKind
  
  # Delegate to ContextualSafetyRuntime or MemoryCandidateGate depending on mode
  if mission.mode == amPersonalMemory:
    let candidate = classifyMemoryCandidate(prompt)
    let decision = evaluateMemoryCandidate(candidate, policy)
    memCandidate = some(candidate)
    memDecision = some(decision)
    audit &= "\nGate Decision: " & $decision.decision
    
    case decision.decision:
    of mwdAllow, mwdEphemeralOnly:
      let commitRes = commitMemoryCandidate(decision, backends)
      memCommit = some(commitRes)
      audit &= "\nCommit Status: " & $commitRes.status
      
      if commitRes.status == mcsCommitted or commitRes.status == mcsEphemeralOnly:
        output = "C'est mémorisé."
      else:
        output = "Je n'ai pas pu mémoriser cette information."
        if commitRes.warnings.len > 0:
          warnings.add(commitRes.warnings)
          
    of mwdAskUser:
      output = "Demande de confirmation pour mémoriser: " & candidate.content
      status = arsNeedsUserApproval
      
    of mwdDeny:
      output = "Je ne peux pas mémoriser ce secret."
      status = arsBlocked
      
    of mwdNeedsMoreContext:
      output = "Besoin de plus de contexte pour mémoriser."
      status = arsNeedsUserApproval
      
    if decision.warnings.len > 0:
      warnings.add(decision.warnings)
      
  elif mission.mode in {amCode, amDebug}:
    audit &= "\nTriggered Contextual Safety Runtime pipeline."
    if plan.contextualConfig.allowPatchProposal:
      output = "Analyse du code et proposition de patch."
    if plan.contextualConfig.allowSandboxApply:
      output = "Analyse du code, test en bac à sable activé."
  elif mission.mode == amDocs:
    audit &= "\nTriggered document reading context."
    output = "Lecture et analyse documentaire."
  else:
    audit &= "\nStandard conversation mode."
    output = "Réponse conversationnelle standard."
    
  result = AssistantRunResult(
    status: status,
    mission: mission,
    runtimePlan: plan,
    output: output,
    memoryCandidate: memCandidate,
    memoryDecision: memDecision,
    memoryCommit: memCommit,
    warnings: warnings,
    audit: audit
  )
