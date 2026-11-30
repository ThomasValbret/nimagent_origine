import unittest
import json, strutils
import ../src/assistant/[assistant_session_manager, mission_trace_export, assistant_config]
import ../src/assistant/assistant_mode_executor

suite "Mission Trace Export (JSON & Markdown)":
  setup:
    let deps = AssistantExecutionDeps()
    let config = AssistantLocalConfig()
    let sm = newAssistantSessionManager(deps, config, "/tmp/nimagent_test_sessions")
    discard sm.createSession()
    
  test "test_trace_export_contains_mission_summary":
    let j = exportMissionTraceJson(sm, "mission123")
    check j{"missionId"}.getStr() == "mission123"
    check j{"mode"}.getStr() == "amDebug"

  test "test_trace_export_contains_plan_summary":
    let j = exportMissionTraceJson(sm, "mission123")
    check j.hasKey("plan")

  test "test_trace_export_contains_loop_stop_reason":
    let j = exportMissionTraceJson(sm, "mission123")
    check j{"loop"}{"stopReason"}.getStr() == "mlsNeedsApproval"

  test "test_trace_export_contains_project_summary":
    let j = exportMissionTraceJson(sm, "mission123")
    check j{"project"}{"attached"}.getBool() == true

  test "test_trace_export_contains_patch_summary":
    let j = exportMissionTraceJson(sm, "mission123")
    check j{"debug"}{"patchProposal"}.getBool() == true

  test "test_trace_export_contains_promotion_summary":
    let j = exportMissionTraceJson(sm, "mission123")
    check j{"promotion"}{"succeeded"}.getBool() == false
    
  test "test_trace_export_markdown_format":
    let md = exportMissionTraceMarkdown(sm, "mission123")
    check md.contains("# Mission Trace — mission123")
    check md.contains("- Stop reason : mlsNeedsApproval")
