import std/[unittest, os, strutils]

suite "Passe 101 - Front Background Jobs Hostile Static Tests":
  test "test_front_has_no_background_auto_run_controls":
    # Verify we don't have forbidden auto-run or infinite loop buttons
    for file in ["web/app.js", "web/index.html"]:
      if fileExists(file):
        let content = readFile(file).toLowerAscii()
        check not content.contains("autorun")
        check not content.contains("runforever")
        check not content.contains("approveall")
        check not content.contains("promotepatch")
        check not content.contains("applypatchjob")
        check not content.contains("runcommand")
        check not content.contains("executecommand")

  test "test_front_has_start_job_not_start_all":
    for file in ["web/app.js", "web/index.html"]:
      if fileExists(file):
        let content = readFile(file).toLowerAscii()
        check not content.contains("start all")
        check not content.contains("startall")
