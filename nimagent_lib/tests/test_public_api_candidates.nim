# ==============================================================================
# Test: test_public_api_candidates.nim
# ==============================================================================
# Verifies that all candidates listed in PUBLIC_API_CANDIDATES.md are actually
# exported (using '*') in the corresponding source code files.
# ==============================================================================

import std/[os, strutils]

proc checkExport(filePath, symbol: string) =
  assert fileExists(filePath), "Source file missing: " & filePath
  let content = readFile(filePath)
  
  # Search for the exported symbol, like "symbol*"
  let targetExport = symbol & "*"
  assert content.contains(targetExport), "Symbol '" & symbol & "' is not exported with '*' in " & filePath

proc testPublicApiCandidates() =
  echo "--- Running test_public_api_candidates ---"
  
  let candidates = [
    # 1. src/nimagent.nim & src/agent.nim
    (src: "src/agent.nim", sym: "newAgent"),
    (src: "src/agent.nim", sym: "chat"),
    
    # 2. src/assistant/project_workspace.nim
    (src: "src/assistant/project_workspace.nim", sym: "initProjectWorkspace"),
    (src: "src/assistant/project_workspace.nim", sym: "ProjectWorkspace"),
    
    # 3. src/assistant/project_workspace_policy.nim
    (src: "src/assistant/project_workspace_policy.nim", sym: "ProjectWorkspacePolicy"),
    (src: "src/assistant/project_workspace_policy.nim", sym: "isPathInsideProject"),
    (src: "src/assistant/project_workspace_policy.nim", sym: "isProjectFileAllowed"),
    
    # 4. src/assistant/project_rag_index.nim
    (src: "src/assistant/project_rag_index.nim", sym: "buildRagIndex"),
    (src: "src/assistant/project_rag_index.nim", sym: "searchRagIndex"),
    (src: "src/assistant/project_rag_index.nim", sym: "ProjectRagSearchResult"),
    
    # 5. src/contextual_safety_runtime/patch/patch_sandbox.nim
    (src: "src/contextual_safety_runtime/patch/patch_sandbox.nim", sym: "initSandbox"),
    (src: "src/contextual_safety_runtime/patch/patch_sandbox.nim", sym: "destroySandbox"),
    
    # 6. src/contextual_safety_runtime/patch/sandbox_patch_apply.nim
    (src: "src/contextual_safety_runtime/patch/sandbox_patch_apply.nim", sym: "applyPatchToSandbox"),
    
    # 7. src/contextual_safety_runtime/patch/patch_types.nim
    (src: "src/contextual_safety_runtime/patch/patch_types.nim", sym: "PatchHunk"),
    (src: "src/contextual_safety_runtime/patch/patch_types.nim", sym: "PatchProposal")
  ]
  
  for (srcPath, symbol) in candidates:
    echo "Verifying export: ", symbol, " in ", srcPath
    checkExport(srcPath, symbol)
    
  echo "All public API candidates are verified to be exported successfully!"

when isMainModule:
  testPublicApiCandidates()
