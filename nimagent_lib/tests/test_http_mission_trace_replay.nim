import unittest
import asyncdispatch, json
import ../src/assistant/[assistant_http_server, assistant_session_manager, mission_trace_export, mission_trace_replay, assistant_config]
import ../src/assistant/assistant_mode_executor

suite "HTTP Mission Trace Replay":
  setup:
    let deps = AssistantExecutionDeps()
    let config = AssistantLocalConfig()
    let sm = newAssistantSessionManager(deps, config, "/tmp/nimagent_test_sessions")
    discard sm.createSession()
    
  test "test_http_trace_replay_safe":
    let j = exportMissionTraceJson(sm, "m1")
    let report = replayMissionTraceJson(j)
    check report.decision == trdValid
    check report.replayExecutedTools == false
