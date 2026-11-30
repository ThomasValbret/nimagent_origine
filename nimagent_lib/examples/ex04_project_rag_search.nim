# ==============================================================================
# Example 04: Project RAG Search
# ==============================================================================
# What it does: Builds a RAG index and performs a semantic search across the project.
# What it does not do: Does not modify files. Does not treat results as canonical.
# Requires LLM: yes
# Requires project: yes
# Can mutate files: no
# Expected output: Outputs code snippets relevant to the query.
# ==============================================================================

import std/os
import nimagent
import std/asyncdispatch

proc main() =
  echo "--- Initializing 04_project_rag_search ---"
  
  let options = AssistantOptions(
    sessionId: "ex04_session",
    providerName: "lmstudio",
    modelName: "phi-3",
    memoryEnabled: false
  )
  let assistant = newAssistant(options)
  let targetPath = getCurrentDir()
  
  # 1. Attach Project
  let project = assistant.attachProjectReadonly(targetPath)
  
  # 2. Build RAG Index
  echo "[System] Building RAG Index (this might take a moment)..."
  let buildRes = waitFor assistant.buildProjectRag(project)
  echo "RAG built: ", buildRes.success, ", chunks: ", buildRes.chunksCount
  
  # 3. Query the codebase
  let query = "Where is the Swarm orchestration logic defined?"
  echo "\nQuery: ", query
  
  let results = waitFor assistant.searchProjectRag(project, query)
  
  echo "\n[Search Results]"
  if results.len == 0:
    echo "No results found. (Ensure the directory has Nim files)"
  else:
    for i, res in results:
      echo "\n--- Match ", i+1, " ---"
      echo "File: ", res.relativePath
      # Verify contracts
      echo "Non canonical: ", res.nonCanonical
      echo "Usable as evidence: ", res.usableAsEvidence
      let snippet = if res.preview.len > 100: res.preview[0..97] & "..." else: res.preview
      echo "Snippet: ", snippet

  echo "\n[System] Remember: RAG is a hint, never evidence."
  assistant.close()

when isMainModule:
  main()