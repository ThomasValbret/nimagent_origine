import std/[unittest, strutils, os]

suite "Passe 67 - Static Frontend Verification for Resume":
  setup:
    let htmlContent = readFile("web/index.html")
    let jsContent = readFile("web/app.js")

  test "test_front_has_resume_panel":
    check htmlContent.contains("id=\"resume-panel\"")
    check htmlContent.contains("id=\"resume-content\"")
    
  test "test_front_has_no_resume_execute_all_button":
    check not htmlContent.contains("Resume and execute all")
    check not jsContent.contains("executeAll")
    
  test "test_front_has_no_promote_button":
    check not htmlContent.contains("Promote Everything")
    check not jsContent.contains("promoteEverything")
