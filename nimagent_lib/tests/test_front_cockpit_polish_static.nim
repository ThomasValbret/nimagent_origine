import unittest, strutils

suite "Frontend Cockpit Polish Static":
  setup:
    let htmlPath = "web/index.html"
    let jsPath = "web/app.js"
    let htmlContent = readFile(htmlPath)
    let jsContent = readFile(jsPath)
    
  test "test_front_has_top_status_bar":
    check "id=\"top-status-bar\"" in htmlContent
    check "sb-provider" in htmlContent
    check "sb-alerts" in htmlContent
    
  test "test_front_sections_are_grouped":
    check "cockpit-zone" in htmlContent
    check "zone-mission" in htmlContent
    check "zone-project" in htmlContent
    check "zone-advanced" in htmlContent
    
  test "test_front_advanced_sections_are_collapsible":
    check "collapsible-section" in htmlContent
    check "collapsible-btn" in htmlContent
    check "collapsible-content" in htmlContent
    
  test "test_front_no_execute_all":
    check "execute-all" notin htmlContent.toLowerAscii()
    
  test "test_front_no_auto_approve":
    check "auto-approve" notin htmlContent.toLowerAscii()
    
  test "test_front_no_raw_promote":
    check "id=\"btn-raw-promote\"" notin htmlContent
    
  test "test_front_no_apply_patch_route":
    check "patch/apply" notin jsContent
    
  test "test_front_no_run_command_route":
    check "command/run" notin jsContent
    
  test "test_front_finalize_still_sends_only_ids":
    check "approval/pending" in jsContent
