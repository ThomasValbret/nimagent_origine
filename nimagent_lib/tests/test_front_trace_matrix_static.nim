import unittest, strutils

suite "Frontend Trace Matrix Static":
  setup:
    let htmlPath = "web/index.html"
    let jsPath = "web/app.js"
    let htmlContent = readFile(htmlPath)
    let jsContent = readFile(jsPath)
    
  test "test_front_has_trace_matrix_panel":
    check "id=\"trace-matrix-panel\"" in htmlContent
    
  test "test_front_has_no_run_benchmark_button":
    check "run benchmark" notin htmlContent.toLowerAscii()
    check "run-benchmark" notin htmlContent.toLowerAscii()
    
  test "test_front_has_no_auto_execute_provider":
    check "auto-execute" notin htmlContent.toLowerAscii()
    
  test "test_front_has_no_promote_or_apply_routes":
    check "id=\"btn-apply\"" notin htmlContent
    check "id=\"btn-promote-all\"" notin htmlContent
