import std/[unittest, strutils]

suite "Passe 76 - Frontend Patch Observability Static Checks":
  test "test_front_has_debug_dryrun_panel":
    let html = readFile("web/index.html")
    check "id=\"debug-dryrun-panel\"" in html
    check "id=\"debug-dryrun-content\"" in html

  test "test_front_has_no_promote_button":
    let html = readFile("web/index.html")
    let js = readFile("web/app.js")
    # Verify no button explicitly meant to bypass approval and promote
    check "id=\"promote-btn\"" notin html
    check "id=\"btn-promote\"" notin html
    check "fetch(`${API_BASE}/patch/promote`" notin js
    
  test "test_front_has_no_apply_patch_button":
    let html = readFile("web/index.html")
    let js = readFile("web/app.js")
    check "apply patch" notin html.toLowerAscii()
    check "id=\"apply-patch" notin html
    
  test "test_front_has_no_edit_diff_feature":
    let html = readFile("web/index.html")
    let js = readFile("web/app.js")
    # We shouldn't have an editable diff textarea
    check "<textarea id=\"diff-editor\"" notin html
    
  test "test_js_debug_last_endpoint":
    let js = readFile("web/app.js")
    check "fetch(`${API_BASE}/debug/last`)" in js
