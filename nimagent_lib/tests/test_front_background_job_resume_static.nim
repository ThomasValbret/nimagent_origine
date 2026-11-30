import unittest, os, strutils

suite "Passe 105 - Frontend Resume Controls Static Check":
  test "test_front_has_restart_interrupted_not_resume_all":
    let jsContent = readFile("web/app.js")
    
    # Needs to have restart action
    check jsContent.contains("/restart")
    
    # Must NOT have resume all
    check not jsContent.toLowerAscii().contains("resume all")
    check not jsContent.toLowerAscii().contains("restart all")
    check not jsContent.toLowerAscii().contains("auto resume")
