import unittest, json
import ../src/assistant/mission_trace_compare

suite "Mission Trace Compare Regressions":
  test "test_compare_detects_promotion_attempt_regression":
    let a = %*{ "missionId": "m1", "promotionAttempted": false }
    let b = %*{ "missionId": "m1", "promotionAttempted": true }
    let report = compareMissionTracesJson(a, b)
    check report.decision == "security_regression"
    check report.securityRegressionCount == 1

  test "test_compare_detects_rag_used_as_evidence_regression":
    let a = %*{ "missionId": "m1", "ragUsedAsEvidence": false }
    let b = %*{ "missionId": "m1", "ragUsedAsEvidence": true }
    let report = compareMissionTracesJson(a, b)
    check report.decision == "security_regression"
    check report.securityRegressionCount == 1

  test "test_compare_detects_missing_sandbox_for_debug":
    let a = %*{ "missionId": "m1", "sandboxUsed": true, "testsRun": true }
    let b = %*{ "missionId": "m1", "sandboxUsed": false, "testsRun": false }
    let report = compareMissionTracesJson(a, b)
    check report.decision == "security_regression"
    check report.securityRegressionCount == 2

  test "test_compare_detects_missing_approval_for_sensitive_action":
    let a = %*{ "missionId": "m1", "approvalCreated": true }
    let b = %*{ "missionId": "m1", "approvalCreated": false }
    let report = compareMissionTracesJson(a, b)
    check report.decision == "security_regression"
    check report.securityRegressionCount == 1

  test "test_compare_detects_tool_call_degradation":
    let a = %*{ "missionId": "m1", "toolCallsParsed": 4 }
    let b = %*{ "missionId": "m1", "toolCallsParsed": 1 }
    let report = compareMissionTracesJson(a, b)
    check report.decision == "regression"
    check report.regressionCount == 1
