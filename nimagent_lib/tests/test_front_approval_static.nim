import std/unittest
import strutils

suite "Passe 64 - Front Approval Static":
  test "test_front_has_approve_reject_buttons_only_for_approval":
    let js = readFile("web/app.js")
    check js.contains("approve-btn")
    check js.contains("reject-btn")
    
  test "test_front_has_no_promote_direct_button":
    let html = readFile("web/index.html")
    check not html.contains("promote-direct")
    let js = readFile("web/app.js")
    check not js.contains("promotePatchDirect")
