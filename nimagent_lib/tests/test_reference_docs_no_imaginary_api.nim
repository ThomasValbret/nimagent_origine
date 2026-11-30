# ==============================================================================
# Test: test_reference_docs_no_imaginary_api.nim
# ==============================================================================
# Verifies that imaginary or incorrect APIs (like filePath/snippet instead of
# relativePath/preview) are not presented as documented available API members.
# ==============================================================================

import std/[os, strutils]

proc testNoImaginaryApi() =
  echo "--- Running test_reference_docs_no_imaginary_api ---"
  
  # 1. Check PROJECT_WORKSPACE_API.md
  let workspaceDoc = "docs/reference/PROJECT_WORKSPACE_API.md"
  assert fileExists(workspaceDoc)
  let workspaceContent = readFile(workspaceDoc)
  
  # Locate the ProjectFileRef block
  let typeDefStart = workspaceContent.find("type ProjectFileRef* = object")
  assert typeDefStart != -1, "ProjectFileRef type definition block not found in " & workspaceDoc
  
  let typeDefEnd = workspaceContent.find("```", typeDefStart)
  assert typeDefEnd != -1
  
  let typeDefBlock = workspaceContent[typeDefStart .. typeDefEnd]
  assert not typeDefBlock.contains("filePath*:"), "ProjectFileRef documents 'filePath' which is imaginary/removed!"
  assert typeDefBlock.contains("relativePath*:"), "ProjectFileRef is missing 'relativePath'!"
  
  # 2. Check PROJECT_RAG_API.md
  let ragDoc = "docs/reference/PROJECT_RAG_API.md"
  assert fileExists(ragDoc)
  let ragContent = readFile(ragDoc)
  
  let ragResultStart = ragContent.find("type ProjectRagSearchResult* = object")
  assert ragResultStart != -1, "ProjectRagSearchResult block not found in " & ragDoc
  
  let ragResultEnd = ragContent.find("```", ragResultStart)
  assert ragResultEnd != -1
  
  let ragResultBlock = ragContent[ragResultStart .. ragResultEnd]
  assert not ragResultBlock.contains("filePath*:"), "ProjectRagSearchResult documents 'filePath' which is imaginary/removed!"
  assert not ragResultBlock.contains("snippet*:"), "ProjectRagSearchResult documents 'snippet' which is imaginary/removed!"
  assert ragResultBlock.contains("relativePath*:"), "ProjectRagSearchResult is missing 'relativePath'!"
  assert ragResultBlock.contains("preview*:"), "ProjectRagSearchResult is missing 'preview'!"

  echo "No imaginary APIs found in documented structures!"

when isMainModule:
  testNoImaginaryApi()
