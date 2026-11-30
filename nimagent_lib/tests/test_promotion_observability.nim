import std/unittest
import ../src/assistant/[promotion_observability, final_promotion_gate]
import ../src/contextual_safety_runtime/patch/[promotion_plan, patch_types]

suite "Passe 80 - Promotion Observability Summary":
  test "test_promotion_observability_success_summary":
    let gateRes = FinalPromotionGateResult(allowed: true, decision: fpdAllow, reasons: @["OK"])
    let plan = PromotionPlan(
      files: @[FilePromotionEntry(relativePath: "src/math.nim")]
    )
    
    let report = generatePromotionReport(gateRes, plan, true, true, true)
    
    check report.finalPromotionEvaluated == true
    check report.decision == "fpdAllow"
    check report.promotionSucceeded == true
    check report.backupCreated == true
    check report.tokenConsumed == true
    check report.workspaceHashChecked == true
    check report.projectBoundaryChecked == true
    check report.targetPaths == @["src/math.nim"]
    
  test "test_promotion_observability_denied_summary":
    let gateRes = FinalPromotionGateResult(allowed: false, decision: fpdDenyWorkspaceChanged, reasons: @["Workspace changed"])
    let plan = PromotionPlan(
      files: @[FilePromotionEntry(relativePath: "src/math.nim")]
    )
    
    let report = generatePromotionReport(gateRes, plan, false, false, false)
    
    check report.finalPromotionEvaluated == true
    check report.decision == "fpdDenyWorkspaceChanged"
    check report.promotionSucceeded == false
    check report.backupCreated == false
    check report.tokenConsumed == false
    check report.workspaceHashChecked == true # Evaluated and failed
    check report.projectBoundaryChecked == false
    check report.targetPaths == @["src/math.nim"]
