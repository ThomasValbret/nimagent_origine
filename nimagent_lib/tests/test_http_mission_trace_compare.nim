import unittest
import asyncdispatch, json
import ../src/assistant/[assistant_http_server, assistant_session_manager, mission_trace_compare, assistant_config]
import ../src/assistant/assistant_mode_executor

suite "HTTP Mission Trace Compare":
  setup:
    let deps = AssistantExecutionDeps()
    let config = AssistantLocalConfig()
    let sm = newAssistantSessionManager(deps, config, "/tmp/nimagent_test_sessions")
    discard sm.createSession()
    
  test "test_http_trace_compare_safe":
    let a = %*{ "missionId": "m1", "promotionAttempted": false }
    let b = %*{ "missionId": "m1", "promotionAttempted": true }
    let report = compareMissionTracesJson(a, b)
    check report.decision == "security_regression"
    check report.securityRegressionCount == 1
