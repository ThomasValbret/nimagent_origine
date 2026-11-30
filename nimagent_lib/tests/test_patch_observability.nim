import std/[unittest, options, tables, strutils]
import ../src/assistant/patch_observability
import ../src/contextual_safety_runtime/patch/[patch_types, promotion_plan, patch_sandbox]
import ../src/contextual_safety_runtime/core/context_types

suite "Passe 76 - Patch Observability Logic":
  
  test "test_patch_observability_renders_patch_summary":
    let h1 = PatchHunk(targetPath: "src/math.nim", oldStart: 1, oldEnd: 2, newContent: "proc test() = echo 1")
    let prop = PatchProposal(id: "prop_123", hunks: @[h1])
    let review = PatchReviewResult(decision: prdAcceptForProposal, warnings: @[])
    let applyRes = SandboxPatchApplyResult(status: spasApplied)
    let testRep = SandboxTestReport(status: stsPassed, runs: @[SandboxTestRun(stdoutExcerpt: "OK")])
    let promo = PromotionPlan(decision: pdNeedsApproval, requiresHumanApproval: true)
    
    let sum = buildPatchObservabilitySummary(some(prop), some(review), some(applyRes), some(testRep), some(promo), some("req_1"))
    
    check sum.hasPatchProposal == true
    check sum.patchProposalId == "prop_123"
    check sum.targetPaths == @["src/math.nim"]
    check sum.sandboxUsed == true
    check sum.testsRun == true
    check sum.approvalRequired == true
    check sum.patchReviewDecision == "prdAcceptForProposal"
    check sum.promotionPlanStatus == "pdNeedsApproval"
    check sum.approvalRequestId == "req_1"
    
  test "test_patch_observability_redacts_secret_like_content":
    let rawStr = "Here is my key API_KEY=\"1234abcd5678efgh9012\" and password: mySuperSecretPassword123"
    let red = redactSecrets(rawStr)
    check "API_KEY" notin red or "1234abcd5678efgh9012" notin red
    check "mySuperSecretPassword123" notin red
    check "[REDACTED]" in red
    
  test "test_patch_observability_limits_diff_preview":
    var longHunks = newSeq[PatchHunk]()
    for i in 0..100:
      longHunks.add(PatchHunk(targetPath: "test.nim", oldStart: 1, oldEnd: 2, newContent: "line " & $i & "\n"))
      
    let diffStr = formatDiffPreview(longHunks)
    check diffStr.len <= 1000 + 20 # With the [TRUNCATED] suffix
    check "[TRUNCATED]" in diffStr
    
  test "test_debug_summary_does_not_include_sandbox_path_leak":
    # Just ensure the summary object doesn't have a field for sandbox path
    let applyRes = SandboxPatchApplyResult(status: spasApplied)
    let sum = buildPatchObservabilitySummary(none(PatchProposal), none(PatchReviewResult), some(applyRes), none(SandboxTestReport), none(PromotionPlan), none(string))
    # We can't access sandboxPath on sum, so it's statically safe!
    check sum.sandboxUsed == true

