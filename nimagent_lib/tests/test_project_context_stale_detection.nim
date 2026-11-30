import std/[unittest, os, asyncdispatch, json, tables]
import ../src/assistant/project_workspace
import ../src/assistant/project_context_views_api
import ../src/assistant/project_ingestion
import ../src/assistant/project_context_cache
import ../src/contextual_safety_runtime/core/context_types
import ../src/contextual_safety_runtime/context/lazy_tool_harness

const TestRoot = "/tmp/nimagent_test_stale_api_root"

proc setupEnv() =
  removeDir(TestRoot)
  createDir(TestRoot)
  writeFile(TestRoot / "app.nim", "proc hello() = echo \"world\"")
  createDir(TestRoot / ".git")
  writeFile(TestRoot / ".env", "SECRET=test")

suite "Passe 74 - Project Context API Stale Detection":
  setup:
    setupEnv()
    
  test "test_context_view_api_reports_stale_status":
    var ws = initProjectWorkspace("sess_stale", TestRoot)
    scanProjectWorkspace(ws)
    
    # 1. Generate view
    let res1 = waitFor generateProjectContextView(ws, "read_skeleton", {"path": TestRoot / "app.nim"}.toTable())
    check res1.status == ctsOk
    check ws.contextCache.views.len == 1
    
    # Check it's fresh
    updateFreshness(ws.contextCache, ws.rootPath)
    var views = listCachedViews(ws.contextCache)
    check views[0].stale == false
    
    # 2. Modify file
    writeFile(TestRoot / "app.nim", "proc hello() = echo \"modified\"")
    
    # 3. Check it's stale
    updateFreshness(ws.contextCache, ws.rootPath)
    views = listCachedViews(ws.contextCache)
    check views[0].stale == true
    
  test "test_api_refreshes_cache_on_new_request":
    var ws = initProjectWorkspace("sess_refresh", TestRoot)
    scanProjectWorkspace(ws)
    
    let res1 = waitFor generateProjectContextView(ws, "read_skeleton", {"path": "app.nim"}.toTable())
    check res1.status == ctsOk
    
    # Modify
    writeFile(TestRoot / "app.nim", "proc hello() = echo \"modified\"")
    updateFreshness(ws.contextCache, ws.rootPath)
    var views = listCachedViews(ws.contextCache)
    check views[0].stale == true
    
    # Requesting again creates a NEW cache entry, or updates it? 
    # Since cache key is relativePath_viewKind_lineStart_lineEnd, it overwrites the entry.
    let res2 = waitFor generateProjectContextView(ws, "read_skeleton", {"path": "app.nim"}.toTable())
    check res2.status == ctsOk
    
    updateFreshness(ws.contextCache, ws.rootPath)
    views = listCachedViews(ws.contextCache)
    check views.len == 1
    check views[0].stale == false # It's fresh again
    
  teardown:
    removeDir(TestRoot)
