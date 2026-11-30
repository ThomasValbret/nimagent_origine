import std/[strutils, options, sequtils]
import ../contextual_safety_runtime/patch/[patch_types, promotion_plan]

type
  PatchObservabilitySummary* = object
    hasPatchProposal*: bool
    patchProposalId*: string
    targetPaths*: seq[string]
    hunksCount*: int
    diffPreview*: string
    patchReviewDecision*: string
    patchReviewWarnings*: seq[string]
    sandboxUsed*: bool
    sandboxApplyStatus*: string
    testsRun*: bool
    testStatus*: string
    testOutputPreview*: string
    promotionPlanStatus*: string
    approvalRequired*: bool
    approvalRequestId*: string
    promotionAttempted*: bool
    warnings*: seq[string]

const 
  MaxDiffPreviewLength = 1000
  MaxTestOutputLength = 500

proc isAlphaNumeric(c: char): bool =
  c in {'a'..'z', 'A'..'Z', '0'..'9'}

proc isSecretChar(c: char): bool =
  c notin {'"', '\'', ' ', '\t', '\n', '\r'}

proc redactSecrets*(text: string): string =
  var res = ""
  var i = 0
  let n = text.len
  while i < n:
    # 1. Match sk-[a-zA-Z0-9]{20,}
    if i + 3 < n and text[i] == 's' and text[i+1] == 'k' and text[i+2] == '-':
      var j = i + 3
      while j < n and isAlphaNumeric(text[j]):
        inc j
      if j - i >= 23:
        res.add("[REDACTED]")
        i = j
        continue
    
    # 2. Check for api_key / password / secret
    var foundKey = false
    var keyLen = 0
    let keywords = ["api_key", "password", "secret"]
    for kw in keywords:
      if i + kw.len <= n and text[i ..< i + kw.len].toLowerAscii() == kw:
        foundKey = true
        keyLen = kw.len
        break
        
    if foundKey:
      # Scan ahead for spaces, '=' or ':'
      var j = i + keyLen
      while j < n and text[j] in {' ', '\t'}:
        inc j
      if j < n and text[j] in {'=', ':'}:
        inc j
        while j < n and text[j] in {' ', '\t'}:
          inc j
        # Now we might have a quote
        var quoteChar = '\0'
        if j < n and text[j] in {'"', '\''}:
          quoteChar = text[j]
          inc j
        
        let valueStart = j
        if quoteChar != '\0':
          while j < n and text[j] != quoteChar:
            inc j
          if j < n: # found closing quote
            let val = text[valueStart ..< j]
            # Replace it if it's long enough or looks like a secret
            if val.len >= 8:
              res.add(text[i ..< valueStart])
              res.add("[REDACTED]")
              res.add($quoteChar)
              i = j + 1
              continue
        else:
          while j < n and isSecretChar(text[j]):
            inc j
          let val = text[valueStart ..< j]
          if val.len >= 8:
            res.add(text[i ..< valueStart])
            res.add("[REDACTED]")
            i = j
            continue
            
    res.add(text[i])
    inc i
  return res

proc formatDiffPreview*(hunks: seq[PatchHunk]): string =
  var lines = newSeq[string]()
  for h in hunks:
    lines.add("--- " & h.targetPath & " (lines " & $h.oldStart & ".." & $h.oldEnd & ")")
    lines.add("+++ " & h.targetPath)
    for line in h.newContent.splitLines():
      lines.add("+ " & line)
  
  let joined = lines.join("\n")
  let redacted = redactSecrets(joined)
  
  if redacted.len > MaxDiffPreviewLength:
    return redacted.substr(0, MaxDiffPreviewLength) & "\n... [TRUNCATED]"
  return redacted

proc formatTestOutputPreview*(output: string): string =
  let redacted = redactSecrets(output)
  if redacted.len > MaxTestOutputLength:
    return redacted.substr(0, MaxTestOutputLength) & "\n... [TRUNCATED]"
  return redacted

proc buildPatchObservabilitySummary*(
  proposalOpt: Option[PatchProposal],
  reviewOpt: Option[PatchReviewResult],
  applyOpt: Option[SandboxPatchApplyResult],
  testOpt: Option[SandboxTestReport],
  promoOpt: Option[PromotionPlan],
  approvalIdOpt: Option[string]
): PatchObservabilitySummary =
  
  var summary = PatchObservabilitySummary(
    hasPatchProposal: false,
    patchProposalId: "",
    targetPaths: @[],
    hunksCount: 0,
    diffPreview: "",
    patchReviewDecision: "none",
    patchReviewWarnings: @[],
    sandboxUsed: false,
    sandboxApplyStatus: "none",
    testsRun: false,
    testStatus: "none",
    testOutputPreview: "",
    promotionPlanStatus: "none",
    approvalRequired: false,
    approvalRequestId: "",
    promotionAttempted: false,
    warnings: @[]
  )
  
  if proposalOpt.isSome:
    let prop = proposalOpt.get()
    summary.hasPatchProposal = true
    summary.patchProposalId = prop.id
    summary.hunksCount = prop.hunks.len
    for h in prop.hunks:
      if h.targetPath notin summary.targetPaths:
        summary.targetPaths.add(h.targetPath)
    summary.diffPreview = formatDiffPreview(prop.hunks)
    
  if reviewOpt.isSome:
    let review = reviewOpt.get()
    summary.patchReviewDecision = $review.decision
    summary.patchReviewWarnings = review.warnings
    
  if applyOpt.isSome:
    let applyRes = applyOpt.get()
    summary.sandboxUsed = true
    summary.sandboxApplyStatus = $applyRes.status
      
  if testOpt.isSome:
    let t = testOpt.get()
    summary.testsRun = t.runs.len > 0
    summary.testStatus = $t.status
    if t.runs.len > 0:
      summary.testOutputPreview = formatTestOutputPreview(t.runs[0].stdoutExcerpt)
      
  if promoOpt.isSome:
    let p = promoOpt.get()
    summary.promotionPlanStatus = $p.decision
    summary.approvalRequired = p.requiresHumanApproval
    if p.warnings.len > 0:
      summary.warnings.add(p.warnings)
      
  if approvalIdOpt.isSome:
    summary.approvalRequestId = approvalIdOpt.get()
    
  return summary
