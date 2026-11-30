import std/options
import ./action_types
import ./reflection_types
import ../core/context_types
import ../context/context_window
import ../router/intent_router

proc evaluateAction*(action: ActionRequest, profile: TaskProfile, cw: ContextWindow, reflection: Reflection, policy: ContextPolicy): ActionGateResult =
  var res = ActionGateResult(
    decision: agAllow,
    risk: arLow,
    checks: @[],
    warnings: @[],
    message: ""
  )
  
  case action.kind:
    of akApplyPatch:
      res.decision = agDeny
      res.risk = arCritical
      res.message = "Applying patches is currently disabled (Pass 8)."
      return res
    of akWriteFile:
      res.decision = agDeny
      res.risk = arCritical
      res.message = "Writing files directly is currently disabled (Pass 8)."
      return res
    of akRunCommand:
      res.decision = agDeny
      res.risk = arCritical
      res.message = "Arbitrary command execution is forbidden."
      return res
    of akMemoryWrite:
      res.decision = agDeny
      res.risk = arMedium
      res.message = "Memory writes are not yet allowed."
      return res
    of akSpawnSubAgent:
      res.decision = agDeny
      res.risk = arHigh
      res.message = "Spawning sub-agents is not yet allowed."
      return res
    of akRunTests:
      if not policy.allowExec:
        res.decision = agDeny
        res.risk = arHigh
        res.message = "Running tests is forbidden by policy (allowExec=false)."
        return res
      else:
        res.decision = agAllow
        res.risk = arMedium
        res.message = "Running tests is allowed."
        return res
    of akAnswerOnly, akReadMoreContext:
      res.decision = agAllow
      res.risk = arLow
      return res
    of akProposePatch:
      discard
      
  # Check if task profile is code related
  if profile.primaryKind in {tkCode, tkDebug, tkRefactor}:
    var hasTargetRaw = false
    var allLossy = true
    
    let views = cw.activeViews()
    if views.len == 0:
      res.decision = agNeedMoreContext
      res.risk = arHigh
      res.message = "Context is empty. Cannot propose patch."
      return res
      
    for v in views:
      if v.lossiness in {lsNone, lsExtractive}:
        allLossy = false
      if v.kind == cvRaw:
        if action.targetPath == "" or (v.sourceUri.isSome and v.sourceUri.get() == action.targetPath):
          hasTargetRaw = true
          
    if allLossy:
      res.decision = agNeedRaw
      res.risk = arHigh
      res.message = "Context is only lossy/speculative. Cannot propose patch without specific raw view."
      return res
      
    if not hasTargetRaw:
      res.decision = agNeedRaw
      res.risk = arHigh
      res.message = "Proposing a patch requires a raw view of the target code. cvDiff/cvTestOutput/cvSkeleton are not sufficient."
      return res
      
    res.decision = agAllow
    res.risk = arMedium
    res.message = "Action is allowed. Raw context requirement is met."
    return res

  return res
