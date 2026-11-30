import std/unittest
import strutils

suite "Passe 63 - Front Mission Plan Static":
  test "test_front_has_plan_panel":
    let html = readFile("web/index.html")
    check html.contains("""id="plan-panel"""")
    check html.contains("""id="plan-content"""")
    
  test "test_front_fetches_plan_last":
    let js = readFile("web/app.js")
    check js.contains("fetch(`${API_BASE}/plan/last`)")
    check js.contains("missionPlanCreated")
    
  test "test_front_does_not_expose_execute_step_button":
    let html = readFile("web/index.html")
    check not html.contains("execute-step")
    let js = readFile("web/app.js")
    check not js.contains("executeStep")
    
  test "test_front_does_not_expose_approve_button_yet":
    let html = readFile("web/index.html")
    check not html.contains("approve-btn")
    
  test "test_front_does_not_expose_promote_button":
    let html = readFile("web/index.html")
    check not html.contains("promote-btn")
