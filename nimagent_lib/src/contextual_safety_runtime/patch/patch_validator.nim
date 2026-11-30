import std/[options, tables, strutils, sha1]
import ./patch_types
import ./patch_path_resolver
import ../core/context_types
import ../reflection/[action_types, action_gate, reflection_types]
import ../context/context_window
import ../router/intent_router

proc validatePatchProposal*(
  proposal: PatchProposal,
  profile: TaskProfile,
  cw: ContextWindow,
  reflection: Reflection,
  policy: ContextPolicy
): PatchValidationResult =
  var res = PatchValidationResult(
    status: ppsValidated,
    checks: @[],
    warnings: @[]
  )

  res.gate = evaluateAction(proposal.relatedAction, profile, cw, reflection, policy)
  if res.gate.decision == agNeedRaw or res.gate.decision == agNeedMoreContext:
    res.status = ppsNeedsRaw
    res.warnings.add("ActionGate requires more raw context.")
  elif res.gate.decision == agDeny:
    res.status = ppsRejected
    res.warnings.add("ActionGate denied this action.")
    return res

  if proposal.hunks.len == 0:
    res.checks.add(PatchValidationCheck(kind: pvcNoEmptyPatch, passed: false, message: "Patch contains no hunks."))
    res.status = ppsRejected
    return res
  else:
    res.checks.add(PatchValidationCheck(kind: pvcNoEmptyPatch, passed: true, message: "Patch has hunks."))

  var missingRawForHunks = false
  for h in proposal.hunks:
    var hasCoveringRaw = false
    let views = cw.activeViews()
    
    # Tenter une résolution normalisée si workspaceRoot est connu dans la policy
    var resolvedOpt: Option[ResolvedPath]
    if policy.workspaceRoot.len > 0:
      try:
        resolvedOpt = some(normalizePatchTargetPath(policy.workspaceRoot, h.targetPath))
      except PathResolveError:
        discard
    
    for v in views:
      if v.kind == cvRaw and v.sourceUri.isSome:
        let uri = v.sourceUri.get()
        # Correspondance avec normalisation (relatif ↔ absolu)
        var matches = false
        if resolvedOpt.isSome:
          matches = rawViewMatchesTarget(uri, resolvedOpt.get())
        else:
          matches = (uri == h.targetPath)
        
        if matches:
          var isStale = v.isStale
          if not isStale and v.provenance.sources.len > 0 and policy.workspaceRoot.len > 0 and resolvedOpt.isSome:
            try:
              let currentContent = readFile(resolvedOpt.get().absolute)
              let currentHash = $secureHash(currentContent)
              if currentHash != $v.provenance.sources[0].contentHash:
                isStale = true
            except IOError:
              isStale = true
              
          if isStale:
            continue
            
          if v.provenance.sources.len > 0:
            let src = v.provenance.sources[0]
            if src.lineRange.isNone:
              hasCoveringRaw = true
              break
            else:
              let lr = src.lineRange.get()
              if h.oldStart >= lr.first and h.oldEnd <= lr.last:
                hasCoveringRaw = true
                break
          else:
            hasCoveringRaw = true
            break
    if not hasCoveringRaw:
      missingRawForHunks = true
      res.checks.add(PatchValidationCheck(kind: pvcRawCoversHunkRange, passed: false, message: "Hunk for " & h.targetPath & " (" & $h.oldStart & ".." & $h.oldEnd & ") lacks covering raw view."))
  
  if missingRawForHunks:
    if res.status != ppsRejected:
      res.status = ppsNeedsRaw
  else:
    res.checks.add(PatchValidationCheck(kind: pvcRawCoversHunkRange, passed: true, message: "All hunks are covered by raw views."))

  var hashMismatch = false
  for h in proposal.hunks:
    if proposal.baseHashes.hasKey(h.targetPath):
      let expectedHash = proposal.baseHashes[h.targetPath]
      var actualHash: Option[ContentHash]
      for v in cw.activeViews():
        if v.kind == cvRaw and v.sourceUri.isSome and v.sourceUri.get() == h.targetPath:
          if v.provenance.sources.len > 0:
            actualHash = some(v.provenance.sources[0].contentHash)
            break
      if actualHash.isSome and actualHash.get() != expectedHash:
        hashMismatch = true
        res.checks.add(PatchValidationCheck(kind: pvcBaseHashMatches, passed: false, message: "Base hash mismatch for " & h.targetPath))
    else:
      res.warnings.add("Warning: base hash not checked for " & h.targetPath)
      
  if hashMismatch:
    res.status = ppsRejected

  return res
