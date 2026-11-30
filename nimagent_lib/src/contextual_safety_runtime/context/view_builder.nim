import std/[os, strutils, times, options, tables, hashes, sha1, algorithm]
import ../core/context_types

proc generateHash(s: string): string =
  $secureHash(s)

proc buildRawView*(path: string): ContextView =
  let content = readFile(path)
  let prov = Provenance(
    sources: @[SourceRef(path: path, contentHash: contentHash(generateHash(content)))],
    generatedBy: "ViewBuilder.Raw",
    generatedAt: now()
  )
  let locator = ViewLocator(
    kind: vlReadRaw,
    toolName: "read_raw",
    args: {"path": path}.toTable(),
    reason: "Refresh raw file"
  )
  result = ContextView(
    id: "raw_" & path,
    kind: cvRaw,
    sourceUri: some(path),
    content: content,
    lossiness: lsNone,
    tokenEstimate: max(1, content.len div 4), # 1 token d'overhead min
    provenance: prov,
    locator: some(locator)
  )

proc buildRawRangeView*(path: string, lineStart, lineEnd: int): ContextView =
  let content = readFile(path)
  let lines = content.splitLines()
  var extracted = newSeq[string]()
  
  var actualStart = lineStart
  var actualEnd = lineEnd
  var warnings = newSeq[string]()
  
  if actualStart > actualEnd:
    warnings.add("Invalid range lineStart > lineEnd; range was normalized by swapping bounds.")
    swap(actualStart, actualEnd)
    
  actualStart = max(1, actualStart)
  actualEnd = min(lines.len, actualEnd)
  
  if lines.len > 0:
    for i in (actualStart - 1) .. (actualEnd - 1):
      extracted.add($ (i + 1) & ": " & lines[i])
    
  let extractedStr = extracted.join("\n")
  let prov = Provenance(
    sources: @[SourceRef(
      path: path, 
      contentHash: contentHash(generateHash(content)),
      lineRange: some(LineRange(first: lineStart, last: lineEnd))
    )],
    generatedBy: "ViewBuilder.RawRange",
    generatedAt: now()
  )
  let locator = ViewLocator(
    kind: vlReadRaw,
    toolName: "read_raw",
    args: {"path": path}.toTable(),
    reason: "Read full raw file instead of range"
  )
  result = ContextView(
    id: "rawRange_" & path & "_" & $lineStart & "_" & $lineEnd,
    kind: cvRaw,
    sourceUri: some(path),
    content: extractedStr,
    lossiness: lsNone,
    tokenEstimate: max(1, extractedStr.len div 4), # 1 token d'overhead min
    provenance: prov,
    locator: some(locator),
    warnings: warnings
  )

proc buildTreeView*(root: string): ContextView =
  var treeLines = newSeq[string]()
  for path in walkDirRec(root):
    let norm = path.replace("\\", "/")
    if "/.git/" in norm or "/nimcache/" in norm or "/htmldocs/" in norm or norm.endsWith(".o") or norm.endsWith(".zip") or norm.endsWith(".exe"):
      continue
    treeLines.add(norm)
  treeLines.sort()
  let treeContent = treeLines.join("\n")
  
  let prov = Provenance(
    sources: @[SourceRef(path: root, contentHash: contentHash(generateHash(treeContent)))],
    generatedBy: "ViewBuilder.Tree",
    generatedAt: now()
  )
  
  # For a tree view, the fallback is reading a specific file from the tree
  let locator = ViewLocator(
    kind: vlExternal,
    toolName: "read_raw",
    args: {"path": "<choose_file_from_tree>"}.toTable(),
    reason: "Read raw content of a specific file in the tree"
  )
  
  result = ContextView(
    id: "tree_" & root,
    kind: cvTree,
    sourceUri: some(root),
    content: treeContent,
    lossiness: lsStructural,
    tokenEstimate: max(1, treeContent.len div 4),
    provenance: prov,
    locator: some(locator)
  )

proc buildSkeletonView*(path: string): ContextView =
  let content = readFile(path)
  var lines = content.splitLines()
  var skelLines: seq[string] = @[]
  var warnings = newSeq[string]()
  
  if not path.endsWith(".nim"):
    warnings.add("File is not a .nim file")
  if content.len == 0:
    warnings.add("File is empty")
    
  var inTypeConstBlock = false
  var inProcSignature = false
  
  for i, l in lines:
    let lineNum = i + 1
    let stripped = l.strip()
    
    if l.startsWith("import ") or l.startsWith("from ") or l.startsWith("include ") or l.startsWith("export "):
      skelLines.add($lineNum & ": " & l)
      inTypeConstBlock = false
      inProcSignature = false
      continue
      
    if l.startsWith("type") or l.startsWith("const") or l.startsWith("let") or l.startsWith("var"):
      skelLines.add($lineNum & ": " & l)
      inTypeConstBlock = true
      inProcSignature = false
      continue
      
    if l.startsWith("proc ") or l.startsWith("func ") or l.startsWith("method ") or l.startsWith("iterator ") or l.startsWith("template ") or l.startsWith("macro ") or l.startsWith("converter "):
      skelLines.add($lineNum & ": " & l)
      inTypeConstBlock = false
      if not stripped.contains("="):
        inProcSignature = true
      continue
      
    if inProcSignature:
      skelLines.add($lineNum & ": " & l)
      # In Nim, a multi-line signature ends with `=`. Often `): return_type =`
      if stripped.endsWith("=") or stripped.contains("="):
        inProcSignature = false
      continue
      
    if inTypeConstBlock:
      if l.startsWith(" ") or l.startsWith("\t"):
        if stripped != "":
          skelLines.add($lineNum & ": " & l)
      elif stripped == "":
        discard # skip empty lines in block to be compact
      else:
        inTypeConstBlock = false
        
  if inProcSignature:
    warnings.add("Incomplete multi-line signature at EOF")

  let skelStr = skelLines.join("\n")
  let prov = Provenance(
    sources: @[SourceRef(path: path, contentHash: contentHash(generateHash(content)))],
    generatedBy: "ViewBuilder.Skeleton",
    generatedAt: now()
  )
  let locator = ViewLocator(
    kind: vlReadRaw,
    toolName: "read_raw",
    args: {"path": path}.toTable(),
    reason: "Fallback to raw file to read implementations"
  )
  
  result = ContextView(
    id: "skel_" & path,
    kind: cvSkeleton,
    sourceUri: some(path),
    content: skelStr,
    lossiness: lsStructural,
    tokenEstimate: max(1, skelStr.len div 4),
    provenance: prov,
    locator: some(locator),
    warnings: warnings
  )

proc buildSymbolsView*(path: string): ContextView =
  let content = readFile(path)
  var lines = content.splitLines()
  var symbols: seq[string] = @[]
  
  for i, l in lines:
    let lineNum = i + 1
    let stripped = l.strip()
    # Simple heuristic to extract names
    if stripped.startsWith("proc ") or stripped.startsWith("type") or stripped.startsWith("const"):
      let parts = stripped.split(" ")
      if parts.len > 1:
        symbols.add($lineNum & ": " & parts[1].replace("*", ""))
        
  let symStr = symbols.join("\n")
  let prov = Provenance(
    sources: @[SourceRef(path: path, contentHash: contentHash(generateHash(content)))],
    generatedBy: "ViewBuilder.Symbols",
    generatedAt: now()
  )
  let locator = ViewLocator(
    kind: vlReadRaw,
    toolName: "read_raw",
    args: {"path": path}.toTable(),
    reason: "Fallback to raw file"
  )
  
  result = ContextView(
    id: "sym_" & path,
    kind: cvSymbols,
    sourceUri: some(path),
    content: symStr,
    lossiness: lsStructural,
    tokenEstimate: max(1, symStr.len div 4),
    provenance: prov,
    locator: some(locator)
  )
