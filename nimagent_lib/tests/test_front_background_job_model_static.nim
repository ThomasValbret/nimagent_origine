import unittest, strutils, os

suite "Passe 107 - Front Background Job Model Static":
  let jsPath = "web/app.js"
  let jsCode = readFile(jsPath)

  test "test_front_shows_job_model_warning":
    check "Model: blocked" in jsCode
    check "Model: warning" in jsCode
    check "Model: OK" in jsCode
    check "No model required" in jsCode

  test "test_no_model_force_buttons_in_ui":
    let jsLower = jsCode.toLowerAscii()
    check "force start" notin jsLower
    check "ignore model warning" notin jsLower
    check "switch model" notin jsLower
    check "benchmark now" notin jsLower
