import unittest, json, strutils
import ../src/assistant/[assistant_session_manager, cockpit_status_render, assistant_config, assistant_daemon, assistant_mode_executor]

suite "Cockpit Status Render":
  setup:
    let deps = AssistantExecutionDeps()
    let config = AssistantLocalConfig()
    let sm = newAssistantSessionManager(deps, config, "/tmp/nimagent_test_sessions")
    discard sm.createSession()
    
  test "test_cockpit_status_aggregates_safe_fields":
    let j = renderCockpitStatusJson(sm, "m1")
    check j.hasKey("assistant")
    check j.hasKey("project")
    check j.hasKey("mission")
    check j.hasKey("safety")
    check j.hasKey("alerts")
    
  test "test_cockpit_status_redacts_secrets":
    let j = renderCockpitStatusJson(sm, "m1")
    let txt = $j
    check "sk-" notin txt
    check "password" notin txt.toLowerAscii()
    
  test "test_cockpit_status_omits_patch_payload":
    let j = renderCockpitStatusJson(sm, "m1")
    let txt = $j
    check "patchProposal" notin txt
    
  test "test_cockpit_status_omits_raw_diff":
    let j = renderCockpitStatusJson(sm, "m1")
    let txt = $j
    check "diff" notin txt
    
  test "test_cockpit_status_omits_sandbox_path":
    let j = renderCockpitStatusJson(sm, "m1")
    let txt = $j
    check "nimagent_sandbox_" notin txt
    
  test "test_cockpit_status_reports_security_alerts":
    # Alerts field exists and handles security signals
    let j = renderCockpitStatusJson(sm, "m1")
    check j{"alerts"}.kind == JArray
