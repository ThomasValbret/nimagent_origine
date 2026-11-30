import std/[unittest, os, asyncdispatch, strutils]
import ../src/assistant/[project_workspace, project_rag_index, project_ingestion]

suite "Passe 83 - Project RAG Index":
  setup:
    let tempDir = getTempDir() / "nimagent_test_rag"
    createDir(tempDir)
    createDir(tempDir / "docs")
    createDir(tempDir / "src")
    createDir(tempDir / ".git")
    createDir(tempDir / "nimcache")
    writeFile(tempDir / "docs" / "architecture.md", "Architecture docs")
    writeFile(tempDir / "src" / "main.nim", "proc main() = echo \"hello\"")
    writeFile(tempDir / "src" / "math.nim", "proc add(a,b:int):int = a+b")
    writeFile(tempDir / ".env", "SECRET=123")
    writeFile(tempDir / ".git" / "config", "[core]")
    writeFile(tempDir / "nimcache" / "main.c", "void main(){}")

  teardown:
    removeDir(getTempDir() / "nimagent_test_rag")

  test "test_project_rag_ignores_env_git_nimcache":
    var ws = initProjectWorkspace("dummy", getTempDir() / "nimagent_test_rag")
    scanProjectWorkspace(ws)
    let index = buildRagIndex(ws)
    for c in index.chunks:
      check not c.relativePath.endsWith(".env")
      check not c.relativePath.contains(".git")
      check not c.relativePath.contains("nimcache")

  test "test_project_rag_indexes_allowed_docs":
    var ws = initProjectWorkspace("dummy", getTempDir() / "nimagent_test_rag")
    scanProjectWorkspace(ws)
    let index = buildRagIndex(ws)
    var foundDocs = false
    for c in index.chunks:
      if c.relativePath.endsWith(".md"): foundDocs = true
    check foundDocs

  test "test_project_rag_indexes_skeleton_not_raw_full_code":
    var ws = initProjectWorkspace("dummy", getTempDir() / "nimagent_test_rag")
    scanProjectWorkspace(ws)
    let index = buildRagIndex(ws)
    var foundSkeleton = false
    for c in index.chunks:
      if c.relativePath.endsWith(".nim") and c.kind == prcCodeSkeleton:
        foundSkeleton = true
    check foundSkeleton

  test "test_project_rag_search_returns_noncanonical_results":
    var ws = initProjectWorkspace("dummy", getTempDir() / "nimagent_test_rag")
    scanProjectWorkspace(ws)
    var index = buildRagIndex(ws)
    let results = searchRagIndex(index, ws, "math")
    check results.len > 0
    check results[0].nonCanonical == true

  test "test_project_rag_marks_stale_after_file_change":
    var ws = initProjectWorkspace("dummy", getTempDir() / "nimagent_test_rag")
    scanProjectWorkspace(ws)
    var index = buildRagIndex(ws)
    # File changes!
    sleep(1100)
    writeFile(getTempDir() / "nimagent_test_rag" / "src" / "math.nim", "proc add(a,b,c:int) = a+b+c")
    # Rescan workspace
    scanProjectWorkspace(ws)
    let results = searchRagIndex(index, ws, "math")
    check results.len > 0
    check results[0].stale == true
