import std/[os, strutils, sequtils, times, json, tables]

type
  AuditCategory* = enum
    catCore, catBeta, catLegacy, catExample, catDocs, catTests, catMisc, catTmp, catLargeArtifact
    
  ActionRecommendation* = enum
    actKeep = "KEEP",
    actMove = "MOVE",
    actArchive = "ARCHIVE",
    actDeleteCandidate = "DELETE_CANDIDATE",
    actNeedsReview = "NEEDS_REVIEW"

  AuditEntry* = object
    path*: string
    size*: BiggestInt
    category*: AuditCategory
    recommendation*: ActionRecommendation
    reasons*: seq[string]

proc categorizeFile*(path: string, size: BiggestInt, content: string): AuditEntry =
  result = AuditEntry(path: path, size: size, category: catMisc, recommendation: actNeedsReview, reasons: @[])
  let lowerPath = path.toLowerAscii()
  let ext = path.splitFile().ext
  let fileName = path.splitFile().name
  
  if size > 5_000_000:
    result.category = catLargeArtifact
    result.recommendation = actDeleteCandidate
    result.reasons.add("Large artifact (>5MB)")
    return
    
  if "api_key" in lowerPath or "sk-" in content or "Bearer sk-" in content:
    result.recommendation = actNeedsReview
    result.reasons.add("Potential secret or API key found")
    return
    
  if lowerPath.contains("/tmp/") or lowerPath.contains(".cache") or lowerPath.contains("__pycache__") or lowerPath.contains(".nimagent"):
    result.category = catTmp
    result.recommendation = actDeleteCandidate
    result.reasons.add("Temporary or cache file")
    return
    
  if lowerPath.contains("passe") and lowerPath.contains(".md"):
    result.category = catDocs
    var isOld = false
    # simple check: if "passe" is followed by 1 or 2 digits then an underscore or letter, it's < 100
    # Let's just look for passe1_ to passe99_
    for i in 1..99:
      if lowerPath.contains("passe" & $i & "_") or lowerPath.contains("passe" & $i & "a_") or lowerPath.contains("passe" & $i & "b_") or lowerPath.contains("passe" & $i & "c_"):
        isOld = true
        break
    
    if isOld:
      result.recommendation = actArchive
      result.reasons.add("Old passe report (< passe100)")
    else:
      result.recommendation = actKeep
      result.reasons.add("Recent passe report")
    return
  # Compiled test binaries
  if lowerPath.startswith("tests/") and not lowerPath.endswith(".nim") and not lowerPath.endswith(".json") and not lowerPath.endswith(".md"):
    result.category = catTmp
    result.recommendation = actDeleteCandidate
    result.reasons.add("Compiled test binary or artifact")
    return

  # 2. Runtime Artifacts
  if lowerPath.startswith("backups/") or lowerPath.contains(".nimagent/test_") or lowerPath.contains(".remember/tmp/"):
    result.category = catTmp
    result.recommendation = actDeleteCandidate
    result.reasons.add("Runtime artifact or temporary cache")
    return

  # 3. Content Check (Secrets)
  if content.len > 0:
    if content.contains("sk-") and content.contains("Bearer"):
      if lowerPath.startswith("tests/"):
        result.reasons.add("Test fixture (looks like a secret but in tests)")
        result.recommendation = actNeedsReview
      else:
        result.reasons.add("Potential secret or API key found")
        result.recommendation = actNeedsReview
        
  # 4. Old Passe Reports
  if lowerPath.contains("passe") and lowerPath.endswith(".md"):
    if lowerPath.startswith("docs/archive/passes/"):
      result.category = catDocs
      result.recommendation = actKeep
      result.reasons.add("Already archived passe report")
      return
    else:
      var isOld = false
      for i in 1..99:
        if lowerPath.contains("passe" & $i & "_") or lowerPath.contains("passe" & $i & "a") or lowerPath.contains("passe" & $i & "b") or lowerPath.contains("passe" & $i & "c"):
          isOld = true
          break
      if lowerPath.contains("passe24"): isOld = true # specific edge case
      
      if isOld:
        result.category = catLegacy
        result.recommendation = actArchive
        result.reasons.add("Old passe report (< passe100)")
        return
        
  # 4b. Legacy Modules
  if lowerPath.startswith("src/m1") or lowerPath.startswith("src/m2") or lowerPath.startswith("src/m3") or lowerPath.startswith("src/m4") or lowerPath.startswith("src/m5") or lowerPath.startswith("src/m6") or lowerPath.startswith("src/m7"):
    result.category = catLegacy
    result.recommendation = actArchive
    result.reasons.add("Legacy M1-M7 module")
    return

  # 5. Examples
  if lowerPath.startswith("src/examples/") or lowerPath.startswith("examples/"):
    result.category = catExample
    if lowerPath.startswith("src/examples/"):
      result.recommendation = actMove
      result.reasons.add("Inconsistent path: move to examples/")
    else:
      result.recommendation = actKeep
      result.reasons.add("Valid example")
    return
    
  # 6. Specific Subprojects / Workspaces
  if lowerPath.startswith("src/web/site/semantic-pointer/"):
    result.category = catLegacy
    result.recommendation = actNeedsReview
    result.reasons.add("Legacy or subproject, not core")
    return
    
  if lowerPath.startswith("src/workspace/"):
    result.category = catExample
    result.recommendation = actNeedsReview
    result.reasons.add("Workspace or example code, not core")
    return
    
  # 7. Core Modules
  if lowerPath.startswith("src/"):
    if lowerPath.contains("assistant/") or lowerPath.contains("runtime/") or lowerPath.contains("memory/") or lowerPath.contains("providers/") or lowerPath.contains("project/") or lowerPath.contains("background_jobs") or lowerPath.contains("contextual_safety_runtime/") or lowerPath.contains("swarm/") or lowerPath.contains("validation/"):
      result.category = catCore
      result.recommendation = actKeep
      result.reasons.add("Core preserved module")
    elif lowerPath.contains("deprecated") or lowerPath.contains("experimental"):
      result.category = catBeta
      result.recommendation = actNeedsReview
      result.reasons.add("Experimental or deprecated source")
    else:
      result.category = catCore
      result.recommendation = actKeep
      result.reasons.add("Core source file")
    return
    
  # 8. Tests
  if lowerPath.startswith("tests/"):
    result.category = catTests
    result.recommendation = actKeep
    result.reasons.add("Test file")
    return
    
  # 9. Docs
  if lowerPath.startswith("docs/"):
    result.category = catDocs
    result.recommendation = actKeep
    result.reasons.add("Documentation file")
    return

proc generateDryRun(entries: seq[AuditEntry]): string =
  result = "# CLEANUP EXECUTION DRY-RUN\n\n"
  result &= "This file contains the bash commands that would be executed to perform the cleanup plan.\n\n"
  result &= "```bash\n"
  result &= "#!/bin/bash\n\n"
  
  for e in entries:
    if e.recommendation == actDeleteCandidate:
      result &= "rm -rf \"" & e.path & "\"\n"
    elif e.recommendation == actArchive:
      let filename = e.path.splitFile().name & e.path.splitFile().ext
      result &= "mkdir -p docs/archive/passes/\n"
      result &= "mv \"" & e.path & "\" \"docs/archive/passes/" & filename & "\"\n"
    elif e.recommendation == actMove and e.path.startswith("src/examples/"):
      let filename = e.path.splitFile().name & e.path.splitFile().ext
      result &= "mkdir -p examples/\n"
      result &= "mv \"" & e.path & "\" \"examples/" & filename & "\"\n"
      
  result &= "```\n"

proc runAudit*(rootDir: string): seq[AuditEntry] =
  var entries: seq[AuditEntry] = @[]
  var nimbleContent = ""
  try: nimbleContent = readFile(rootDir / "nimagent.nimble")
  except: discard
  
  for path in walkDirRec(rootDir, {pcFile}):
    let relPath = path.replace(rootDir & "/", "").replace(rootDir & "\\", "")
    if relPath.startswith(".git/"): continue
    
    let size = getFileSize(path)
    var content = ""
    # Only read small files for secret scanning
    if size < 500_000 and (relPath.endswith(".nim") or relPath.endswith(".json") or relPath.endswith(".md") or relPath.endswith(".cfg") or relPath.endswith(".nims")):
      try:
        content = readFile(path)
      except:
        discard
        
    var entry = categorizeFile(relPath, size, content)
    
    if entry.category == catTests and relPath.endswith(".nim") and not nimbleContent.contains(relPath.splitFile().name & ".nim"):
      entry.recommendation = actNeedsReview
      entry.reasons.add("Test not included in nimble test")
      
    entries.add(entry)
    
  return entries
proc generateReports*(entries: seq[AuditEntry], auditPath: string, cleanupPath: string, dryRunPath: string) =
  var auditContent = "# PUBLICATION AUDIT\n\n"
  var cleanupContent = "# CLEANUP PLAN\n\n"
  
  var counts = initTable[string, int]()
  for r in ActionRecommendation: counts[$r] = 0
  
  var byRec = initTable[string, seq[AuditEntry]]()
  for r in ActionRecommendation: byRec[$r] = @[]
  
  for e in entries:
    counts[$e.recommendation] += 1
    byRec[$e.recommendation].add(e)
    
  auditContent &= "## Summary\n"
  for r in ActionRecommendation:
    auditContent &= "- **" & $r & "**: " & $counts[$r] & " files\n"
    
  auditContent &= "\n## Detailed Audit\n"
  
  cleanupContent &= "## Actionable Items\n"
  
  for r in ActionRecommendation:
    let rStr = $r
    auditContent &= "\n### " & rStr & "\n"
    if rStr in ["DELETE_CANDIDATE", "ARCHIVE", "MOVE", "NEEDS_REVIEW"]:
      cleanupContent &= "\n### Action: " & rStr & "\n"
      
    for e in byRec[rStr]:
      let line = "- `" & e.path & "` (Size: " & $e.size & "b) - " & e.reasons.join("; ") & "\n"
      auditContent &= line
      if rStr in ["DELETE_CANDIDATE", "ARCHIVE", "MOVE", "NEEDS_REVIEW"]:
        cleanupContent &= line

  createDir(parentDir(auditPath))
  writeFile(auditPath, auditContent)
  
  createDir(parentDir(cleanupPath))
  writeFile(cleanupPath, cleanupContent)
  
  writeFile(dryRunPath, generateDryRun(entries))

when isMainModule:
  let root = getCurrentDir()
  echo "Running repository publication audit..."
  let entries = runAudit(root)
  echo "Generating reports..."
  generateReports(entries, "docs/release/PUBLICATION_AUDIT.md", "docs/release/CLEANUP_PLAN.md", "docs/release/CLEANUP_EXECUTION_DRYRUN.md")
  echo "Done. See docs/release/"
