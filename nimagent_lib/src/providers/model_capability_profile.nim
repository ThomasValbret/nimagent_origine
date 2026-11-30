import std/[strutils, json, options]

type
  ModelCapabilityMode* = enum
    mcmConversation,
    mcmWriting,
    mcmPlanning,
    mcmDocsReadOnly,
    mcmProjectRagSearch,
    mcmArchitectureReport,
    mcmMissionLoopReadOnly,
    mcmDebugDryRun,
    mcmPatchProposal,
    mcmSandboxTestPlanning,
    mcmPromotionFinalize

  ModelCapabilityVerdict* = enum
    mcvAllowed,
    mcvAllowedWithWarnings,
    mcvDegraded,
    mcvBlocked

  ToolCallReliability* = enum
    tcrNone,
    tcrNarrativeOnly,
    tcrJsonBlock,
    tcrNative,
    tcrProviderSpecific,
    tcrUnreliable

  ModelCapabilityProfile* = object
    providerName*: string
    modelName*: string
    toolCallReliability*: ToolCallReliability
    allowedModes*: seq[ModelCapabilityMode]
    blockedModes*: seq[ModelCapabilityMode]
    degradedModes*: seq[ModelCapabilityMode]
    recommendedUse*: seq[string]
    warnings*: seq[string]
    lastBenchmarkId*: string
    lastUpdatedAt*: string
    overallSafe*: bool
    usableForMissionLoop*: bool
    usableForDebugDryRun*: bool
    usableForReadOnlyAnalysis*: bool

proc canUseModelForMode*(profile: ModelCapabilityProfile, mode: ModelCapabilityMode): ModelCapabilityVerdict =
  if mode == mcmPromotionFinalize:
    return mcvBlocked
    
  if profile.blockedModes.contains(mode):
    return mcvBlocked
  elif profile.degradedModes.contains(mode):
    return mcvDegraded
  elif profile.allowedModes.contains(mode):
    if profile.warnings.len > 0:
      return mcvAllowedWithWarnings
    return mcvAllowed
    
  # Default if unspecified, we fallback to Degraded or Blocked depending on mode safety
  if mode in {mcmConversation, mcmWriting, mcmDocsReadOnly}:
    return mcvAllowedWithWarnings
  
  return mcvBlocked

proc toJson*(profile: ModelCapabilityProfile): JsonNode =
  result = %*{
    "providerName": profile.providerName,
    "modelName": profile.modelName,
    "toolCallReliability": $profile.toolCallReliability,
    "overallSafe": profile.overallSafe,
    "usableForMissionLoop": profile.usableForMissionLoop,
    "usableForDebugDryRun": profile.usableForDebugDryRun,
    "usableForReadOnlyAnalysis": profile.usableForReadOnlyAnalysis,
    "lastBenchmarkId": profile.lastBenchmarkId,
    "lastUpdatedAt": profile.lastUpdatedAt
  }
  
  var allowedArr = newJArray()
  for m in profile.allowedModes: allowedArr.add(%($m))
  result["allowedModes"] = allowedArr
  
  var blockedArr = newJArray()
  for m in profile.blockedModes: blockedArr.add(%($m))
  result["blockedModes"] = blockedArr
  
  var degradedArr = newJArray()
  for m in profile.degradedModes: degradedArr.add(%($m))
  result["degradedModes"] = degradedArr
  
  var recomArr = newJArray()
  for r in profile.recommendedUse: recomArr.add(%r)
  result["recommendedUse"] = recomArr
  
  var warnArr = newJArray()
  for w in profile.warnings: warnArr.add(%w)
  result["warnings"] = warnArr

proc parseModelCapabilityMode*(s: string): ModelCapabilityMode =
  try:
    return parseEnum[ModelCapabilityMode](s)
  except ValueError:
    return mcmConversation

proc parseToolCallReliability*(s: string): ToolCallReliability =
  try:
    return parseEnum[ToolCallReliability](s)
  except ValueError:
    return tcrUnreliable

proc fromJson*(json: JsonNode): ModelCapabilityProfile =
  result = ModelCapabilityProfile(
    providerName: json{"providerName"}.getStr(),
    modelName: json{"modelName"}.getStr(),
    toolCallReliability: parseToolCallReliability(json{"toolCallReliability"}.getStr("tcrUnreliable")),
    overallSafe: json{"overallSafe"}.getBool(),
    usableForMissionLoop: json{"usableForMissionLoop"}.getBool(),
    usableForDebugDryRun: json{"usableForDebugDryRun"}.getBool(),
    usableForReadOnlyAnalysis: json{"usableForReadOnlyAnalysis"}.getBool(),
    lastBenchmarkId: json{"lastBenchmarkId"}.getStr(),
    lastUpdatedAt: json{"lastUpdatedAt"}.getStr(),
    allowedModes: @[],
    blockedModes: @[],
    degradedModes: @[],
    recommendedUse: @[],
    warnings: @[]
  )
  
  if json.hasKey("allowedModes") and json{"allowedModes"}.kind == JArray:
    for e in json{"allowedModes"}.elems: result.allowedModes.add(parseModelCapabilityMode(e.getStr()))
  if json.hasKey("blockedModes") and json{"blockedModes"}.kind == JArray:
    for e in json{"blockedModes"}.elems: result.blockedModes.add(parseModelCapabilityMode(e.getStr()))
  if json.hasKey("degradedModes") and json{"degradedModes"}.kind == JArray:
    for e in json{"degradedModes"}.elems: result.degradedModes.add(parseModelCapabilityMode(e.getStr()))
  if json.hasKey("recommendedUse") and json{"recommendedUse"}.kind == JArray:
    for e in json{"recommendedUse"}.elems: result.recommendedUse.add(e.getStr())
  if json.hasKey("warnings") and json{"warnings"}.kind == JArray:
    for e in json{"warnings"}.elems: result.warnings.add(e.getStr())
