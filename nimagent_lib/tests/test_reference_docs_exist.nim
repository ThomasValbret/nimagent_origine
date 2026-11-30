# ==============================================================================
# Test: test_reference_docs_exist.nim
# ==============================================================================
# Verifies that all required reference and global documentation files exist.
# ==============================================================================

import std/os

proc testDocsExist() =
  echo "--- Running test_reference_docs_exist ---"
  
  let requiredDocs = [
    "docs/reference/PROJECT_WORKSPACE_API.md",
    "docs/reference/PROJECT_RAG_API.md",
    "docs/reference/ARCHITECTURE_REPORT_API.md",
    "docs/reference/PATCH_SANDBOX_API.md",
    "docs/reference/MISSION_LOOP_API.md",
    "docs/reference/BACKGROUND_JOBS_API.md",
    "docs/reference/MEMORY_API.md",
    "docs/reference/PROVIDERS_API.md",
    "docs/reference/HASHING_AND_INTEGRITY.md",
    "docs/MODULE_MAP.md",
    "docs/PUBLIC_API_CANDIDATES.md",
    "docs/release/EXAMPLES_GAPS.md"
  ]
  
  for doc in requiredDocs:
    echo "Checking: ", doc
    assert fileExists(doc), "Missing required documentation file: " & doc
    
  echo "All required documentation files exist successfully!"

when isMainModule:
  testDocsExist()
