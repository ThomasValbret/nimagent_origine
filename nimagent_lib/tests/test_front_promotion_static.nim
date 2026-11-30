import std/[unittest, strutils, os]

suite "Passe 80 - Frontend Static Promotion Tests":
  setup:
    let htmlPath = "web/index.html"
    let jsPath = "web/app.js"
    let htmlContent = if fileExists(htmlPath): readFile(htmlPath) else: ""
    let jsContent = if fileExists(jsPath): readFile(jsPath) else: ""
    
  test "test_front_has_no_raw_promote_button":
    check "id=\"btnPromote\"" notin htmlContent
    check "id=\"btnRawPromote\"" notin htmlContent
    check "id=\"btnPromote\"" notin jsContent
    check "id=\"btnRawPromote\"" notin jsContent
    check "btnFinalizeApprovedPatch" in jsContent
    
  test "test_front_finalize_does_not_send_patch_payload":
    # Ensure there is no fetch to /promotion/finalize with patch content
    if jsContent.len > 0:
      check "patchContent:" notin jsContent
      check "targetPath:" notin jsContent
      check "diff:" notin jsContent
      
  test "test_front_no_apply_patch_route":
    if jsContent.len > 0:
      check "/patch/apply" notin jsContent

  test "test_front_no_run_command_route":
    if jsContent.len > 0:
      check "/command/run" notin jsContent
