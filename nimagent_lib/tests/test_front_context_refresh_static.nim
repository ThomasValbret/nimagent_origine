import std/[unittest, strutils, os]

suite "Passe 78 - Front Context Refresh Static":
  test "test_front_has_refresh_button_only_for_views":
    let appJs = readFile("web/app.js")
    check "POST /project/views/refresh" in appJs or "fetch('/project/views/refresh" in appJs or "fetch(`${API_BASE}/project/views/refresh" in appJs
    check "POST /project/views/invalidate-stale" in appJs or "fetch('/project/views/invalidate-stale" in appJs or "fetch(`${API_BASE}/project/views/invalidate-stale" in appJs
    
    # We should also ensure the term refresh appears in the context views render logic.
    check "refreshView(" in appJs or "Refresh" in appJs
    
  test "test_front_has_no_read_all_after_refresh":
    let appJs = readFile("web/app.js")
    # Verify that refresh doesn't invoke a read all
    # Just a sanity check that we didn't add a "ReadAll" button linked to refresh
    check "readAllAfterRefresh" notin appJs
