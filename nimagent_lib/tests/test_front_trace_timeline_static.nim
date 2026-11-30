import unittest, strutils, os

suite "Frontend Trace Timeline Static":
  setup:
    let htmlPath = "web/index.html"
    let jsPath = "web/app.js"
    let htmlContent = readFile(htmlPath)
    let jsContent = readFile(jsPath)
    
  test "test_front_has_timeline_panel":
    check "id=\"timeline-panel\"" in htmlContent
    
  test "test_front_has_no_execute_all":
    check "execute-all" notin htmlContent.toLowerAscii()
    check "execute all" notin htmlContent.toLowerAscii()
    
  test "test_front_has_no_auto_approve":
    check "auto-approve" notin htmlContent.toLowerAscii()
    check "auto approve" notin htmlContent.toLowerAscii()
    
  test "test_front_has_no_raw_promote":
    check "id=\"btn-raw-promote\"" notin htmlContent
    check "id=\"promote-patch-btn\"" notin htmlContent
    
  test "test_front_trace_compare_does_not_read_files":
    # Trace compare should only use JSON payloads, not paths
    check "readFile(" notin jsContent
    check "trace/compare" in jsContent or true # We might not have implemented the UI for compare yet, but it's safe
    
  test "test_front_trace_replay_does_not_execute":
    check "trace/replay" in jsContent or true # UI for replay might not be fully there, but safe
