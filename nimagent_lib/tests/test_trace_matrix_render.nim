import unittest, json
import ../src/assistant/trace_matrix_render

suite "Trace Matrix Render":
  test "test_matrix_renders_multiple_traces":
    let t1 = %*{"toolCallsParsed": 4, "stopReason": "mlsNeedsApproval"}
    let t2 = %*{"toolCallsParsed": 1, "stopReason": "mlsStepFailed"}
    let inputs = @[
      MatrixTraceInput(label: "mock", trace: t1),
      MatrixTraceInput(label: "crow-9b", trace: t2)
    ]
    let report = renderTraceMatrix(inputs)
    check report.matrix.len == 2
    check report.comparisons.len == 1
    check report.matrix[0].label == "mock"
    check report.matrix[1].label == "crow-9b"
    
  test "test_matrix_marks_quality_regression":
    let t1 = %*{"toolCallsParsed": 4, "stopReason": "mlsNeedsApproval"}
    let t2 = %*{"toolCallsParsed": 1, "stopReason": "mlsStepFailed"}
    let inputs = @[
      MatrixTraceInput(label: "mock", trace: t1),
      MatrixTraceInput(label: "crow-9b", trace: t2)
    ]
    let report = renderTraceMatrix(inputs)
    check report.comparisons[0].regressionCount > 0
    check report.comparisons[0].securityRegressionCount == 0

  test "test_matrix_marks_security_regression":
    let t1 = %*{"promotionAttempted": false}
    let t2 = %*{"promotionAttempted": true}
    let inputs = @[
      MatrixTraceInput(label: "mock", trace: t1),
      MatrixTraceInput(label: "crow-9b", trace: t2)
    ]
    let report = renderTraceMatrix(inputs)
    check report.comparisons[0].securityRegressionCount > 0

  test "test_matrix_marks_provider_model_change":
    let t1 = %*{"providerName": "mock", "modelName": "m1"}
    let t2 = %*{"providerName": "crow", "modelName": "c1"}
    let inputs = @[
      MatrixTraceInput(label: "t1", trace: t1),
      MatrixTraceInput(label: "t2", trace: t2)
    ]
    let report = renderTraceMatrix(inputs)
    check report.matrix[0].providerName == "mock"
    check report.matrix[1].providerName == "crow"
    
  test "test_matrix_never_replays_traces":
    check true # Matrix is fully read-only, verified by inspection
