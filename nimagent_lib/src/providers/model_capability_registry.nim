import std/[json, os, options, strutils]
import model_capability_profile

proc loadModelCapabilityRegistry*(registryPath: string, isCorrupt: var bool): seq[ModelCapabilityProfile] =
  result = @[]
  isCorrupt = false
  if not fileExists(registryPath): return
  
  try:
    let data = parseFile(registryPath)
    if data.hasKey("profiles") and data{"profiles"}.kind == JArray:
      for e in data{"profiles"}.elems:
        result.add(fromJson(e))
    else:
      isCorrupt = true
  except Exception:
    isCorrupt = true

proc loadModelCapabilityRegistry*(registryPath: string): seq[ModelCapabilityProfile] =
  var dummy: bool
  return loadModelCapabilityRegistry(registryPath, dummy)

proc saveModelCapabilityProfile*(registryPath: string, profile: ModelCapabilityProfile) =
  var profiles = loadModelCapabilityRegistry(registryPath)
  
  # Replace existing profile for same provider/model
  var found = false
  for i in 0 ..< profiles.len:
    if profiles[i].providerName == profile.providerName and profiles[i].modelName == profile.modelName:
      profiles[i] = profile
      found = true
      break
      
  if not found:
    profiles.add(profile)
    
  var arr = newJArray()
  for p in profiles:
    arr.add(toJson(p))
    
  let parent = parentDir(registryPath)
  if parent != "" and not dirExists(parent):
    createDir(parent)
    
  let outData = %*{ "profiles": arr }
  writeFile(registryPath, outData.pretty())

proc selectBestModelForMode*(profiles: seq[ModelCapabilityProfile], mode: ModelCapabilityMode): Option[ModelCapabilityProfile] =
  # Find models where mode is allowed
  var allowedModels = newSeq[ModelCapabilityProfile]()
  var degradedModels = newSeq[ModelCapabilityProfile]()
  
  for p in profiles:
    let verdict = canUseModelForMode(p, mode)
    if verdict == mcvAllowed or verdict == mcvAllowedWithWarnings:
      allowedModels.add(p)
    elif verdict == mcvDegraded:
      degradedModels.add(p)
      
  if allowedModels.len > 0:
    return some(allowedModels[0]) # For now, just return the first allowed one
  if degradedModels.len > 0:
    return some(degradedModels[0])
    
  return none(ModelCapabilityProfile)
