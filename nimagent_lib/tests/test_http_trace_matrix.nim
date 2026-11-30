import unittest, json
import asyncdispatch
import ../src/assistant/[assistant_http_server, assistant_session_manager, trace_matrix_render, assistant_config]
import ../src/assistant/assistant_mode_executor

suite "HTTP Trace Matrix":
  setup:
    let deps = AssistantExecutionDeps()
    let config = AssistantLocalConfig()
    let sm = newAssistantSessionManager(deps, config, "/tmp/nimagent_test_sessions")
    discard sm.createSession()
    
  test "test_http_trace_matrix_safe":
    let t1 = %*{"toolCallsParsed": 4, "stopReason": "mlsNeedsApproval"}
    let t2 = %*{"toolCallsParsed": 1, "stopReason": "mlsStepFailed"}
    let inputs = @[
      MatrixTraceInput(label: "mock", trace: t1),
      MatrixTraceInput(label: "crow", trace: t2)
    ]
    let j = renderTraceMatrixJson(inputs)
    check j.hasKey("matrix")
    check j.hasKey("comparisons")
    check j{"matrix"}.elems.len == 2
    check j{"comparisons"}.elems.len == 1
    check j{"comparisons"}.elems[0]{"regressionCount"}.getInt() > 0
