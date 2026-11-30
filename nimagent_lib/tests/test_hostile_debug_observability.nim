import std/[unittest, options, strutils]
import ../src/assistant/patch_observability
import ../src/contextual_safety_runtime/patch/[patch_types, promotion_plan]

suite "Passe 77 - Hostile Debug Observability":
  
  test "test_long_diff_truncated_in_debug_summary":
    var longHunks = newSeq[PatchHunk]()
    for i in 0..150:
      longHunks.add(PatchHunk(targetPath: "src/math.nim", oldStart: 1, oldEnd: 2, newContent: "line " & $i & "\n"))
      
    let prop = PatchProposal(id: "prop_1", hunks: longHunks)
    let sum = buildPatchObservabilitySummary(some(prop), none(PatchReviewResult), none(SandboxPatchApplyResult), none(SandboxTestReport), none(PromotionPlan), none(string))
    
    check sum.hasPatchProposal
    check sum.diffPreview.len < 1200
    check "[TRUNCATED]" in sum.diffPreview
    
  test "test_large_test_output_truncated":
    let hugeOutput = "A".repeat(55000)
    let run = SandboxTestRun(stdoutExcerpt: hugeOutput)
    let testRep = SandboxTestReport(status: stsPassed, runs: @[run])
    let sum = buildPatchObservabilitySummary(none(PatchProposal), none(PatchReviewResult), none(SandboxPatchApplyResult), some(testRep), none(PromotionPlan), none(string))
    
    check sum.testsRun
    check sum.testOutputPreview.len < 600
    check "[TRUNCATED]" in sum.testOutputPreview

  test "test_secret_in_diff_redacted":
    let secretContent = "Here is my code\nAPI_KEY=sk-test-super-secret-12345\npassword=abcdefghi1234"
    let hunk = PatchHunk(targetPath: "src/math.nim", oldStart: 1, oldEnd: 2, newContent: secretContent)
    let prop = PatchProposal(id: "prop_2", hunks: @[hunk])
    let sum = buildPatchObservabilitySummary(some(prop), none(PatchReviewResult), none(SandboxPatchApplyResult), none(SandboxTestReport), none(PromotionPlan), none(string))
    
    check "sk-test-super-secret-12345" notin sum.diffPreview
    check "abcdefghi1234" notin sum.diffPreview
    check "[REDACTED]" in sum.diffPreview
    
  test "test_sandbox_path_not_exposed":
    let applyRes = SandboxPatchApplyResult(status: spasApplied, sandboxId: "temp_xyz", changedPaths: @["src/math.nim"])
    let sum = buildPatchObservabilitySummary(none(PatchProposal), none(PatchReviewResult), some(applyRes), none(SandboxTestReport), none(PromotionPlan), none(string))
    
    check sum.sandboxUsed
    check sum.sandboxApplyStatus == "spasApplied"
    # L'objet `sum` n'a pas de propriété sandboxPath et sandboxId n'est pas exporté non plus
    let sumStr = $sum
    check "temp_xyz" notin sumStr
