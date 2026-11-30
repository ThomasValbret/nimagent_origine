import std/[unittest, os, options, tables, times]
import ../src/assistant/[project_workspace, project_workspace_policy, project_context_cache, project_context_views_api]
import ../src/contextual_safety_runtime/context/view_builder

suite "Passe 78 - Project Context Cache Hardening":
  setup:
    let testProject = "test_cache_hardening"
    createDir(testProject)
    createDir(testProject / "src")
    writeFile(testProject / "src/math.nim", "proc add(a, b: int): int = a + b\n")
    writeFile(testProject / "src/forbidden.nim", "proc secret(): int = 42\n")
    
    var ws = initProjectWorkspace("sess_1", absolutePath(testProject))
    # mock a simple scan
    ws.files.add(ProjectFileRef(relativePath: "src/math.nim", allowed: true))
    ws.files.add(ProjectFileRef(relativePath: "src/forbidden.nim", allowed: false))
    ws.status = pwsReady
    
  teardown:
    removeDir("test_cache_hardening")
    
  test "test_refresh_fresh_view_noop_or_updates_timestamp":
    let path = "src/math.nim"
    let content = readFile("test_cache_hardening" / path)
    let viewId = cacheContextView(ws.contextCache, ws.id, ws.rootPath, path, "cvSkeleton", 0, 0, content, 10)
    
    let res = refreshCachedView(ws.contextCache, viewId, ws)
    check res.status == ccrRefreshed
    check res.stale == false
    
    let decision = requireFreshView(ws.contextCache, path, "cvSkeleton")
    check decision.kind == ccdHitFresh
    
  test "test_refresh_stale_skeleton_regenerates_view":
    let path = "src/math.nim"
    let content = readFile("test_cache_hardening" / path)
    let viewId = cacheContextView(ws.contextCache, ws.id, ws.rootPath, path, "cvSkeleton", 0, 0, content, 10)
    
    # Make it stale
    writeFile("test_cache_hardening" / path, "proc add(a, b: int): int = a + b + 1\n")
    updateFreshness(ws.contextCache, ws.rootPath)
    
    let decisionBefore = requireFreshView(ws.contextCache, path, "cvSkeleton")
    check decisionBefore.kind == ccdHitStale
    
    let res = refreshCachedView(ws.contextCache, viewId, ws)
    check res.status == ccrRefreshed
    check res.stale == false
    
    let decisionAfter = requireFreshView(ws.contextCache, path, "cvSkeleton")
    check decisionAfter.kind == ccdHitFresh
    
  test "test_refresh_raw_range_keeps_same_bounds":
    let path = "src/math.nim"
    let content = readFile("test_cache_hardening" / path)
    let viewId = cacheContextView(ws.contextCache, ws.id, ws.rootPath, path, "cvRaw", 1, 40, content, 10)
    
    writeFile("test_cache_hardening" / path, "proc add(a, b: int): int = a + b + 1\n# line 2\n")
    updateFreshness(ws.contextCache, ws.rootPath)
    
    let res = refreshCachedView(ws.contextCache, viewId, ws)
    check res.status == ccrRefreshed
    check res.stale == false
    
    let decision = requireFreshView(ws.contextCache, path, "cvRaw")
    check decision.kind == ccdHitFresh
    check decision.view.get().lineStart == 1
    check decision.view.get().lineEnd == 40
    
  test "test_refresh_denies_if_file_now_forbidden":
    let path = "src/math.nim"
    let content = readFile("test_cache_hardening" / path)
    let viewId = cacheContextView(ws.contextCache, ws.id, ws.rootPath, path, "cvRaw", 0, 0, content, 10)
    
    # Change workspace policy (mock)
    ws.files[0].allowed = false
    
    let res = refreshCachedView(ws.contextCache, viewId, ws)
    check res.status == ccrForbiddenPath
    check res.stale == true
    
  test "test_refresh_denies_if_file_removed":
    let path = "src/math.nim"
    let content = readFile("test_cache_hardening" / path)
    let viewId = cacheContextView(ws.contextCache, ws.id, ws.rootPath, path, "cvRaw", 0, 0, content, 10)
    
    removeFile("test_cache_hardening" / path)
    
    let res = refreshCachedView(ws.contextCache, viewId, ws)
    check res.status == ccrDenied
    check res.stale == true
    
  test "test_invalidate_stale_views_marks_all_changed_files":
    let path = "src/math.nim"
    let content = readFile("test_cache_hardening" / path)
    let viewId = cacheContextView(ws.contextCache, ws.id, ws.rootPath, path, "cvRaw", 0, 0, content, 10)
    
    writeFile("test_cache_hardening" / path, "proc add(a, b: int): int = a + b + 1\n")
    
    let invalidates = invalidateStaleViews(ws.contextCache, ws)
    check invalidates.len == 1
    check invalidates[0] == viewId
    
  test "test_require_fresh_view_rejects_stale":
    let path = "src/math.nim"
    let content = readFile("test_cache_hardening" / path)
    discard cacheContextView(ws.contextCache, ws.id, ws.rootPath, path, "cvRaw", 0, 0, content, 10)
    
    writeFile("test_cache_hardening" / path, "proc add(a, b: int): int = a + b + 1\n")
    updateFreshness(ws.contextCache, ws.rootPath)
    
    let decision = requireFreshView(ws.contextCache, path, "cvRaw")
    check decision.kind == ccdHitStale
    check "Cached view is stale." in decision.warnings
