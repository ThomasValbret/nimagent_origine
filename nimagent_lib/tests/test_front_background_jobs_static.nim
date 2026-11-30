import std/[unittest, os, strutils]

suite "Passe 100 - Front Background Jobs Static Tests":
  test "test_front_has_no_auto_run_background_button":
    # Verify we don't have forbidden auto-run or infinite loop buttons
    for file in ["web/app.js", "web/index.html"]:
      if fileExists(file):
        let content = readFile(file).toLowerAscii()
        check not content.contains("auto run")
        check not content.contains("run forever")
        check not content.contains("approve all")
        
  test "test_front_has_no_promote_job_button":
    # Ensure there are no buttons for job promotion or dangerous job execution
    for file in ["web/app.js", "web/index.html"]:
      if fileExists(file):
        let content = readFile(file).toLowerAscii()
        check not content.contains("promote patch job")
        check not content.contains("execute command job")
