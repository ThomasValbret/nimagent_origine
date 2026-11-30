import unittest
import asyncdispatch, json
import ../src/assistant/[assistant_http_server, assistant_session_manager, mission_trace_export, assistant_config]
import ../src/assistant/assistant_mode_executor

# Mocking HTTP call test
suite "HTTP Mission Trace Export":
  setup:
    let deps = AssistantExecutionDeps()
    let config = AssistantLocalConfig()
    let sm = newAssistantSessionManager(deps, config, "/tmp/nimagent_test_sessions")
    discard sm.createSession()
    
  test "test_http_trace_last_returns_safe_json":
    let j = exportMissionTraceJson(sm, "mission123")
    check j{"debug"}{"sandboxUsed"}.getBool() == true
    check not j.hasKey("secrets")
    check not j.hasKey("sandboxPath")
