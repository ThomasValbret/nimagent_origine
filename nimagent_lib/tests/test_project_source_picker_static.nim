import std/unittest
import strutils

suite "Passe 71 - Project Source Picker Static":
  test "test_front_has_source_picker_panel":
    let html = readFile("web/index.html")
    check html.contains("""id="project-picker-container"""")
    check html.contains("""id="project-file-select"""")
    
  test "test_front_has_context_views_panel":
    let html = readFile("web/index.html")
    check html.contains("""id="context-views-panel"""")
    check html.contains("""id="context-views-content"""")
    
  test "test_front_has_safe_view_buttons":
    let html = readFile("web/index.html")
    check html.contains("""id="btn-view-skeleton"""")
    check html.contains("""id="btn-view-symbols"""")
    check html.contains("""id="btn-view-raw-range"""")
    
  test "test_front_fetches_safe_endpoints":
    let js = readFile("web/app.js")
    check js.contains("/project/view/${endpoint}")
    check js.contains("skeleton")
    check js.contains("symbols")
    check js.contains("raw-range")
    
  test "test_front_does_not_expose_unsafe_actions":
    let html = readFile("web/index.html")
    check not html.contains("btn-patch-apply")
    check not html.contains("btn-read-all")
    check not html.contains("btn-run-command")
