import std/options
import background_jobs
import assistant_mode_executor
import ../providers/model_capability_profile
import ../providers/base

type
  BackgroundJobSuitabilityDecisionKind* = enum
    bjsdAllow,
    bjsdAllowWithWarning,
    bjsdDegrade,
    bjsdBlock,
    bjsdNoModelRequired

  BackgroundJobSuitabilityDecision* = object
    decision*: BackgroundJobSuitabilityDecisionKind
    jobKind*: BackgroundJobKind
    requiredMode*: Option[ModelCapabilityMode]
    providerName*: string
    modelName*: string
    profileFound*: bool
    profileMatched*: bool
    warnings*: seq[string]

proc evaluateBackgroundJobSuitability*(
  job: BackgroundJob,
  deps: AssistantExecutionDeps
): BackgroundJobSuitabilityDecision =
  result = BackgroundJobSuitabilityDecision(
    jobKind: job.kind,
    profileFound: deps.modelProfileFound,
    profileMatched: deps.modelProfileMatchedCurrentModel,
    providerName: if deps.modelProfile.isSome: deps.modelProfile.get().providerName else: "unknown",
    modelName: if deps.modelProfile.isSome: deps.modelProfile.get().modelName else: "unknown"
  )

  case job.kind:
  of bjkProjectRescan, bjkInvalidateStaleViews, bjkExportMissionTrace:
    result.decision = bjsdNoModelRequired
    return
  of bjkBuildProjectRag:
    result.requiredMode = some(mcmProjectRagSearch)
    if not deps.modelProfileFound or not deps.modelProfileMatchedCurrentModel:
      result.decision = bjsdAllowWithWarning
      result.warnings.add("No valid model profile found for BuildProjectRag, degrading to lexical/local RAG only.")
      return
    
    let profile = deps.modelProfile.get()
    if mcmProjectRagSearch in profile.allowedModes:
      result.decision = bjsdAllow
    else:
      result.decision = bjsdBlock
      result.warnings.add("Model is explicitly NOT permitted to perform RAG embedding search.")
    return
  of bjkGenerateArchitectureReport:
    result.requiredMode = some(mcmArchitectureReport)
    if not deps.modelProfileFound or not deps.modelProfileMatchedCurrentModel:
      result.decision = bjsdAllowWithWarning
      result.warnings.add("No valid model profile found for GenerateArchitectureReport. Allowed with warning in local dev.")
      return
      
    let profile = deps.modelProfile.get()
    if mcmArchitectureReport in profile.allowedModes:
      result.decision = bjsdAllow
    else:
      result.decision = bjsdBlock
      result.warnings.add("Model is explicitly NOT permitted to generate Architecture Reports.")
    return
