import std/[strutils, options, json, tables, times]
import project_workspace, project_rag_index
import ../contextual_safety_runtime/core/context_types

proc redactSecrets*(text: string): string =
  var lines = text.splitLines()
  for i in 0 ..< lines.len:
    let l = lines[i].toLowerAscii()
    if "api_key=" in l or "password=" in l or "secret=" in l or "sk-" in l:
      lines[i] = "[REDACTED SECRET]"
  return lines.join("\n")

proc getRagHypothesisView*(ws: ProjectWorkspace, index: var ProjectRagIndex, query: string): ContextView =
  let results = searchRagIndex(index, ws, query)
  var content = "RAG Search Results for: " & query & "\n\n"
  var staleCount = 0
  for r in results:
    content &= "- File: " & r.relativePath & (if r.stale: " [STALE]" else: "") & "\n"
    content &= "  Score: " & $r.score & "\n"
    content &= redactSecrets(r.preview) & "\n\n"
    if r.stale: staleCount += 1
  
  if results.len == 0:
    content &= "(No results found)\n"
    
  var metadata = initTable[string, string]()
  metadata["projectRagEnabled"] = "true"
  metadata["ragQuery"] = query
  metadata["ragResultsCount"] = $results.len
  metadata["ragResultsStaleCount"] = $staleCount
  metadata["ragUsedAsHint"] = "true"
  metadata["ragUsedAsEvidence"] = "false"
  metadata["nonCanonical"] = "true"

  let prov = Provenance(
    sources: @[],
    generatedBy: "ProjectRagProvider",
    generatedAt: now(),
    dependsOnViews: @[],
    viewVersion: 1
  )

  return ContextView(
    id: "rag_" & $epochTime(),
    kind: cvHypothesis,
    sourceUri: none(string),
    content: content,
    lossiness: lsLossy,
    isStale: (staleCount > 0),
    tokenEstimate: content.len div 4,
    provenance: prov,
    locator: none(ViewLocator),
    generatedBy: "ProjectRagProvider",
    metadata: metadata,
    warnings: if staleCount > 0: @["Some RAG results are based on stale index"] else: @[]
  )
