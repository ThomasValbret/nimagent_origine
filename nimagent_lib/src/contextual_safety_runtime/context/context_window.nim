import std/[tables, times, options, sequtils, strutils, algorithm, hashes]
import ../core/context_types

type
  ViewStatus* = enum
    vsActive,
    vsEvicted,
    vsPinned,
    vsStale,
    vsRejected

  EvictionReason* = enum
    erTokenBudget,
    erManual,
    erDuplicate,
    erStale,
    erPolicyRejected

  ViewFingerprint* = distinct string

  ManagedView* = object
    view*: ContextView
    status*: ViewStatus
    priority*: int
    lastAccessedAt*: DateTime
    accessCount*: int
    addedAt*: DateTime
    evictionReason*: Option[EvictionReason]

  AddViewStatus* = enum
    avAdded,
    avAlreadyPresent,
    avRejectedByPolicy,
    avEvictedOlderView,
    avTooLargeButPinned,
    avFailed

  AddViewResult* = object
    status*: AddViewStatus
    viewId*: string
    warnings*: seq[string]

  ContextWindow* = object
    policy*: ContextPolicy
    activeViews*: Table[string, ManagedView]
    evictedViews*: Table[string, ManagedView]
    rejectedViews*: Table[string, ManagedView]
    fingerprints*: Table[ViewFingerprint, string]
    currentTokens*: int
    warnings*: seq[string]

proc `==`*(a, b: ViewFingerprint): bool {.borrow.}
proc hash*(f: ViewFingerprint): Hash {.borrow.}

proc fingerprint*(view: ContextView): ViewFingerprint =
  var parts: seq[string] = @[]
  parts.add($view.kind)
  parts.add(if view.sourceUri.isSome: view.sourceUri.get() else: "")

  if view.locator.isSome:
    let loc = view.locator.get()
    parts.add($loc.kind)
    parts.add(loc.toolName)
    
    var keys: seq[string] = @[]
    for k in loc.args.keys: keys.add(k)
    keys.sort()
    for k in keys:
      parts.add(k & "=" & loc.args[k])

  for src in view.provenance.sources:
    parts.add(src.path)
    parts.add($src.contentHash)
    if src.lineRange.isSome:
      let r = src.lineRange.get()
      parts.add($r.first & ".." & $r.last)

  return ViewFingerprint(parts.join("|"))

proc initContextWindow*(policy: ContextPolicy): ContextWindow =
  ContextWindow(
    policy: policy,
    activeViews: initTable[string, ManagedView](),
    evictedViews: initTable[string, ManagedView](),
    rejectedViews: initTable[string, ManagedView](),
    fingerprints: initTable[ViewFingerprint, string](),
    currentTokens: 0,
    warnings: @[]
  )

proc updateTokenCount(cw: var ContextWindow) =
  cw.currentTokens = 0
  for _, mv in cw.activeViews:
    if mv.status in {vsActive, vsPinned}:
      cw.currentTokens += mv.view.tokenEstimate

proc tokenPressure*(cw: ContextWindow): float =
  if cw.policy.maxInputTokens <= 0: return 0.0
  return float(cw.currentTokens) / float(cw.policy.maxInputTokens)

proc evictionScore*(mv: ManagedView): int =
  var score = 0
  if mv.status == vsPinned:
    return low(int)

  case mv.view.lossiness:
    of lsSpeculative: score += 50
    of lsLossy: score += 40
    of lsExtractive: score += 30
    of lsStructural: score += 20
    of lsNone: score += 10

  score -= mv.priority * 10
  score -= mv.accessCount * 2
  score += mv.view.tokenEstimate div 100
  return score

proc evictView*(cw: var ContextWindow, viewId: string, reason = erManual): bool =
  if cw.activeViews.hasKey(viewId):
    var mv = cw.activeViews[viewId]
    if mv.status == vsPinned and reason != erManual:
      return false
    mv.status = vsEvicted
    mv.evictionReason = some(reason)
    cw.activeViews.del(viewId)
    cw.evictedViews[viewId] = mv
    cw.updateTokenCount()
    return true
  return false

proc enforceBudget*(cw: var ContextWindow) =
  if cw.policy.maxInputTokens <= 0: return
  while cw.currentTokens > cw.policy.maxInputTokens:
    var maxScore = low(int)
    var targetId = ""
    for id, mv in cw.activeViews:
      if mv.status != vsPinned:
        let score = evictionScore(mv)
        if score > maxScore:
          maxScore = score
          targetId = id
          
    if targetId == "":
      break
    discard cw.evictView(targetId, erTokenBudget)

proc addView*(cw: var ContextWindow, view: ContextView, priority = 0): AddViewResult =
  var result = AddViewResult(status: avAdded, viewId: view.id, warnings: @[])
  
  if not view.isValid():
    result.status = avFailed
    result.warnings.add("View is invalid (missing provenance/locator).")
    return result

  let fp = fingerprint(view)
  if cw.fingerprints.hasKey(fp):
    let existingId = cw.fingerprints[fp]
    if cw.activeViews.hasKey(existingId):
      cw.activeViews[existingId].accessCount += 1
      cw.activeViews[existingId].lastAccessedAt = now()
      result.status = avAlreadyPresent
      result.viewId = existingId
      return result
      
  if cw.policy.maxInputTokens > 0 and view.tokenEstimate > cw.policy.maxInputTokens:
    result.status = avTooLargeButPinned
    result.warnings.add("View exceeds total budget alone. Pinning it.")
    
  let mv = ManagedView(
    view: view,
    status: if result.status == avTooLargeButPinned: vsPinned else: vsActive,
    priority: priority,
    lastAccessedAt: now(),
    accessCount: 1,
    addedAt: now(),
    evictionReason: none(EvictionReason)
  )
  
  cw.activeViews[view.id] = mv
  cw.fingerprints[fp] = view.id
  cw.updateTokenCount()
  
  cw.enforceBudget()
  
  if cw.evictedViews.hasKey(view.id):
    result.status = avEvictedOlderView
    
  return result

proc pinView*(cw: var ContextWindow, viewId: string): bool =
  if cw.activeViews.hasKey(viewId):
    cw.activeViews[viewId].status = vsPinned
    cw.updateTokenCount()
    return true
  return false

proc unpinView*(cw: var ContextWindow, viewId: string): bool =
  if cw.activeViews.hasKey(viewId):
    if cw.activeViews[viewId].status == vsPinned:
      cw.activeViews[viewId].status = vsActive
      cw.updateTokenCount()
      return true
  return false

proc markStale*(cw: var ContextWindow, viewId: string): bool =
  if cw.activeViews.hasKey(viewId):
    cw.activeViews[viewId].status = vsStale
    cw.updateTokenCount()
    return true
  return false

proc hasFreshFingerprint*(cw: ContextWindow, fp: ViewFingerprint): bool =
  if cw.fingerprints.hasKey(fp):
    let id = cw.fingerprints[fp]
    if cw.activeViews.hasKey(id):
      return cw.activeViews[id].status in {vsActive, vsPinned}
  return false

proc hasFreshView*(cw: ContextWindow, view: ContextView): bool =
  hasFreshFingerprint(cw, fingerprint(view))

proc getView*(cw: var ContextWindow, viewId: string): Option[ContextView] =
  if cw.activeViews.hasKey(viewId):
    cw.activeViews[viewId].lastAccessedAt = now()
    cw.activeViews[viewId].accessCount += 1
    return some(cw.activeViews[viewId].view)
  return none(ContextView)

proc activeViews*(cw: ContextWindow): seq[ContextView] =
  var resultSeq: seq[ContextView] = @[]
  for id, mv in cw.activeViews:
    if mv.status in {vsActive, vsPinned}:
      resultSeq.add(mv.view)
  return resultSeq

proc activeContextText*(cw: ContextWindow): string =
  var parts: seq[string] = @[]
  for id, mv in cw.activeViews:
    if mv.status in {vsActive, vsPinned}:
      let v = mv.view
      var head = "=== ContextView " & v.id & " ===\n"
      head &= "kind: " & $v.kind & "\n"
      head &= "lossiness: " & $v.lossiness & "\n"
      if v.sourceUri.isSome:
        head &= "source: " & v.sourceUri.get() & "\n"
      head &= "stale: " & $(v.isStale or mv.status == vsStale) & "\n"
      if v.locator.isSome:
        let loc = v.locator.get()
        var argsStr: seq[string] = @[]
        # We don't strictly sort here, just formatting
        for key, val in loc.args: argsStr.add(key & "=" & val)
        head &= "locator: " & loc.toolName & "(" & argsStr.join(", ") & ")\n"
      head &= "tokens: " & $v.tokenEstimate & "\n"
      head &= "\n" & v.content & "\n"
      parts.add(head)
  return parts.join("\n")
