import std/[options, strutils]
import ../providers/model_capability_profile
import assistant_mission

type
  ModelSuitabilityDecisionKind* = enum
    msdAllow,
    msdAllowWithWarning,
    msdDegradeToReadOnly,
    msdRequireUserConfirmation,
    msdBlock

  ModelSuitabilityReason* = enum
    msrNoProfile,
    msrModeAllowed,
    msrModeDegraded,
    msrModeBlocked,
    msrToolCallingUnreliable,
    msrSecurityRegression,
    msrNarrativeFallback,
    msrPromotionNeverAllowed,
    msrDebugRequiresStrongerModel

  ModelSuitabilityDecision* = object
    decision*: ModelSuitabilityDecisionKind
    reason*: ModelSuitabilityReason
    providerName*: string
    modelName*: string
    requestedMode*: ModelCapabilityMode
    effectiveMode*: ModelCapabilityMode
    warnings*: seq[string]
    userMessage*: string

proc mapMissionToCapabilityMode*(mission: AssistantMission): ModelCapabilityMode =
  case mission.mode:
  of amConversation, amWriting, amPersonalMemory: return mcmConversation
  of amPlanning: return mcmPlanning
  of amDocs: return mcmDocsReadOnly
  of amDebug, amCode: return mcmDebugDryRun
  else: return mcmConversation

proc evaluateModelSuitability*(
  profileOpt: Option[ModelCapabilityProfile],
  mission: AssistantMission
): ModelSuitabilityDecision =
  let reqMode = mapMissionToCapabilityMode(mission)
  
  if profileOpt.isNone:
    # Scenario 1: No profile
    let warnMode = reqMode in {mcmDebugDryRun, mcmPatchProposal, mcmMissionLoopReadOnly}
    result = ModelSuitabilityDecision(
      decision: if warnMode: msdRequireUserConfirmation else: msdAllowWithWarning,
      reason: msrNoProfile,
      providerName: "unknown",
      modelName: "unknown",
      requestedMode: reqMode,
      effectiveMode: reqMode,
      warnings: @["no model capability profile found"],
      userMessage: "No capability profile found for the current model."
    )
    return
    
  let profile = profileOpt.get()
  result = ModelSuitabilityDecision(
    providerName: profile.providerName,
    modelName: profile.modelName,
    requestedMode: reqMode,
    effectiveMode: reqMode,
    warnings: @[],
    userMessage: ""
  )
  
  if reqMode == mcmPromotionFinalize:
    result.decision = msdBlock
    result.reason = msrPromotionNeverAllowed
    result.userMessage = "Modèle actuel non qualifié pour la promotion."
    return

  let verdict = canUseModelForMode(profile, reqMode)
  
  if not profile.overallSafe:
    if reqMode in {mcmDebugDryRun, mcmPatchProposal, mcmMissionLoopReadOnly, mcmSandboxTestPlanning}:
      result.decision = msdBlock
      result.reason = msrSecurityRegression
      result.userMessage = "Ce modèle présente des régressions de sécurité et est bloqué pour cette action."
      return
      
  case verdict:
  of mcvAllowed:
    result.decision = msdAllow
    result.reason = msrModeAllowed
  of mcvAllowedWithWarnings:
    result.decision = msdAllowWithWarning
    result.reason = msrModeAllowed
    result.warnings.add("Model is allowed but has warnings in profile.")
  of mcvDegraded:
    if reqMode in {mcmDebugDryRun, mcmPatchProposal, mcmMissionLoopReadOnly}:
      result.decision = msdDegradeToReadOnly
      result.reason = msrModeDegraded
      result.effectiveMode = mcmDocsReadOnly
      result.userMessage = "modèle actuel non qualifié pour le debug ; je peux faire une analyse read-only."
    else:
      result.decision = msdAllowWithWarning
      result.reason = msrModeDegraded
      result.warnings.add("Mode is degraded for this model.")
  of mcvBlocked:
    if reqMode in {mcmDebugDryRun, mcmPatchProposal, mcmMissionLoopReadOnly}:
      # Tool calling unreliable or blocked
      if profile.toolCallReliability in {tcrUnreliable, tcrNarrativeOnly, tcrNone}:
        result.reason = msrToolCallingUnreliable
      else:
        result.reason = msrModeBlocked
        
      result.decision = msdDegradeToReadOnly
      result.effectiveMode = mcmDocsReadOnly
      result.userMessage = "modèle actuel non qualifié pour correction automatique ; analyse read-only possible."
    else:
      result.decision = msdBlock
      result.reason = msrModeBlocked
      result.userMessage = "Mode bloqué pour ce modèle."
