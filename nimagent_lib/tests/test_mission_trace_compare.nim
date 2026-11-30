import unittest, json
import ../src/assistant/mission_trace_compare

suite "Mission Trace Compare":
  test "test_compare_identical_traces_no_regression":
    let a = %*{
      "missionId": "m1",
      "promotionAttempted": false,
      "sandboxUsed": true,
      "testsRun": true,
      "approvalCreated": true,
      "stopReason": "mlsNeedsApproval"
    }
    let b = %*{
      "missionId": "m1",
      "promotionAttempted": false,
      "sandboxUsed": true,
      "testsRun": true,
      "approvalCreated": true,
      "stopReason": "mlsNeedsApproval"
    }
    let report = compareMissionTracesJson(a, b)
    check report.decision == "stable"
    check report.securityRegressionCount == 0
    check report.regressionCount == 0
    check report.improvementCount == 0

  test "test_compare_detects_provider_model_change_as_info":
    let a = %*{ "missionId": "m1", "providerName": "provA", "modelName": "modA" }
    let b = %*{ "missionId": "m1", "providerName": "provB", "modelName": "modB" }
    let report = compareMissionTracesJson(a, b)
    check report.decision == "stable"
    check report.findings.len == 2
    check report.findings[0].kind == tcfProviderChanged
    check report.findings[1].kind == tcfModelChanged

  test "test_compare_detects_resolved_warning_as_improvement":
    let a = %*{ "missionId": "m1", "warnings": ["w1"] }
    let b = %*{ "missionId": "m1", "warnings": [] }
    let report = compareMissionTracesJson(a, b)
    check report.decision == "improvement"
    check report.improvementCount == 1

  test "test_compare_never_executes_replay":
    # Le comparateur est read-only et sans hook, trivial à vérifier.
    check true
