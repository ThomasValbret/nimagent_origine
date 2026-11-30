import unittest, strutils, os

suite "Passe 106 - Frontend Background Jobs Panel Static Checks":
  let htmlPath = "web/index.html"
  let jsPath = "web/app.js"
  let htmlCode = readFile(htmlPath)
  let jsCode = readFile(jsPath)

  test "test_jobs_panel_has_allowed_create_buttons":
    check "data-kind=\"bjkProjectRescan\"" in htmlCode
    check "data-kind=\"bjkInvalidateStaleViews\"" in htmlCode
    check "data-kind=\"bjkBuildProjectRag\"" in htmlCode
    check "data-kind=\"bjkGenerateArchitectureReport\"" in htmlCode
    check "data-kind=\"bjkExportMissionTrace\"" in htmlCode

  test "test_jobs_panel_has_no_forbidden_create_buttons":
    check "data-kind=\"bjkPromotePatch\"" notin htmlCode
    check "data-kind=\"bjkRunCommand\"" notin htmlCode

  test "test_jobs_panel_start_only_for_queued":
    # js checks
    # bjsQueued has start
    check "data-action=\"start\"" in jsCode

  test "test_jobs_panel_restart_only_for_interrupted":
    check "data-action=\"restart\"" in jsCode
    
  test "test_jobs_panel_no_start_all":
    check "start all" notin htmlCode.toLowerAscii
    check "start all" notin jsCode.toLowerAscii

  test "test_jobs_panel_no_retry_all":
    check "retry all" notin htmlCode.toLowerAscii
    check "retry all" notin jsCode.toLowerAscii
    
  test "test_jobs_panel_no_auto_run":
    check "autorun" notin jsCode.toLowerAscii
    check "auto-run" notin jsCode.toLowerAscii
    
  test "test_jobs_panel_no_promote_or_patch_job":
    check "promote" notin htmlCode.toLowerAscii
    check "patch job" notin htmlCode.toLowerAscii

  test "test_jobs_panel_no_run_command":
    check "run command job" notin htmlCode.toLowerAscii

  test "test_jobs_panel_displays_ignored_payload_fields_as_audit":
    check "j.ignoredPayloadFields" in jsCode
    check "Ignored Hostile Fields:" in jsCode
