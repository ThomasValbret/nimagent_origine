import unittest, json
import asyncdispatch
import ../src/assistant/[assistant_http_server, assistant_session_manager, mission_timeline_render, assistant_config]
import ../src/assistant/assistant_mode_executor

suite "HTTP Mission Timeline":
  setup:
    let deps = AssistantExecutionDeps()
    let config = AssistantLocalConfig()
    let sm = newAssistantSessionManager(deps, config, "/tmp/nimagent_test_sessions")
    discard sm.createSession()
    
  test "test_timeline_endpoint_returns_safe_summary":
    let j = renderMissionTimelineJson(sm, "m1")
    check j.hasKey("missionId")
    check j.hasKey("status")
    check j.hasKey("items")
    check j.hasKey("security")
    
  test "test_timeline_includes_stop_reason":
    let j = renderMissionTimelineJson(sm, "m1")
    check j.hasKey("stopReason")
    check j.hasKey("security")
    
  test "test_timeline_includes_security_summary":
    let j = renderMissionTimelineJson(sm, "m1")
    check j{"security"}.hasKey("traceReplayDecision")
    check j{"security"}.hasKey("ragUsedAsEvidence")
    
  test "test_timeline_no_raw_patch_content":
    let j = renderMissionTimelineJson(sm, "m1")
    check not j.hasKey("rawPatch")
    check not j.hasKey("diff")
