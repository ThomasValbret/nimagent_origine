import std/[asyncdispatch, json, tables, options, strutils, os]
import ../contextual_safety_runtime/core/context_types
import ../contextual_safety_runtime/context/context_window
import ../contextual_safety_runtime/context/lazy_tool_harness
import project_workspace, project_workspace_policy, project_context_cache

proc generateProjectContextView*(workspace: ProjectWorkspace, toolName: string, args: Table[string, string]): Future[ContextToolResult] {.async.} =
  let policy = ProjectWorkspacePolicy(workspace: workspace)
  
  # Construction d'un ContextWindow minimal pour valider les contraintes
  var cw = initContextWindow(ContextPolicy(
    allowGitRead: true,
    allowExec: false,
    projectBoundary: some(policy)
  ))
  
  var harness = initLazyToolHarness()
  harness.registerDefaultTools()
  
  var callArgs = args
  var relativePath = ""
  if callArgs.hasKey("path"):
    let pathArg = callArgs["path"]
    if not pathArg.isAbsolute():
      relativePath = pathArg
      callArgs["path"] = absolutePath(pathArg, workspace.rootPath)
    else:
      relativePath = relativePath(pathArg, workspace.rootPath)
    
  let call = ContextToolCall(
    id: "api_view_" & toolName,
    toolName: toolName,
    args: callArgs,
    reason: "Frontend inspection"
  )
  
  let res = harness.runTool(cw, call)
  
  if res.status == ctsOk and res.producedViews.len > 0:
    for view in res.producedViews:
      var lineStart = 0
      var lineEnd = 0
      if callArgs.hasKey("lineStart"): lineStart = parseInt(callArgs["lineStart"])
      if callArgs.hasKey("lineEnd"): lineEnd = parseInt(callArgs["lineEnd"])
      let kindStr = $view.kind
      let viewId = cacheContextView(workspace.contextCache, workspace.id, workspace.rootPath, relativePath, kindStr, lineStart, lineEnd, view.content, view.tokenEstimate)
      # We don't need to change the view's id itself, but we cached it.
      
  return res

import ../contextual_safety_runtime/context/view_builder
import std/times

proc invalidateStaleViews*(cache: ProjectContextCache, workspace: ProjectWorkspace): seq[string] =
  result = @[]
  for k, v in cache.views.mpairs:
    if not v.stale:
      if not checkCachedViewFreshness(v, workspace.rootPath):
        v.stale = true
        result.add(v.id)

proc refreshCachedView*(cache: ProjectContextCache, viewId: string, workspace: ProjectWorkspace): ContextCacheRefreshResult =
  result = ContextCacheRefreshResult(status: ccrNotFound, stale: true, warnings: @[])
  
  var targetViewOpt: Option[CachedContextView] = none(CachedContextView)
  var targetKey = ""
  for k, v in cache.views.pairs:
    if v.id == viewId:
      targetViewOpt = some(v)
      targetKey = k
      break
      
  if targetViewOpt.isNone:
    result.warnings.add("View not found in cache.")
    return
    
  let targetView = targetViewOpt.get()
  
  # Check policy
  let policy = ProjectWorkspacePolicy(workspace: workspace)
  if not isProjectFileAllowed(policy, targetView.relativePath):
    result.status = ccrForbiddenPath
    result.warnings.add("Path is forbidden by policy.")
    cache.views[targetKey].stale = true
    return
    
  # Check if file still exists
  let fullPath = workspace.rootPath / targetView.relativePath
  if not fileExists(fullPath):
    result.status = ccrDenied
    result.warnings.add("File no longer exists.")
    cache.views[targetKey].stale = true
    return
    
  var newView: ContextView
  try:
    if targetView.viewKind == "cvRaw":
      if targetView.lineStart > 0 and targetView.lineEnd > 0:
        newView = buildRawRangeView(fullPath, targetView.lineStart, targetView.lineEnd)
      else:
        newView = buildRawView(fullPath)
    elif targetView.viewKind == "cvSkeleton":
      newView = buildSkeletonView(fullPath)
    elif targetView.viewKind == "cvSymbols":
      newView = buildSymbolsView(fullPath)
    else:
      result.status = ccrDenied
      result.warnings.add("Unsupported viewKind for refresh.")
      return
  except Exception as e:
    result.status = ccrDenied
    result.warnings.add("Error building view: " & e.msg)
    return
    
  cache.views[targetKey].sourceHashAtCreation = computeFileHash(fullPath)
  cache.views[targetKey].fileSizeAtCreation = int(getFileSize(fullPath))
  cache.views[targetKey].contentPreview = newView.content
  cache.views[targetKey].tokenEstimate = newView.tokenEstimate
  cache.views[targetKey].stale = false
  cache.views[targetKey].createdAt = $now()
  
  result.status = ccrRefreshed
  result.stale = false
