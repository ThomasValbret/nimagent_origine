import unittest
import std/[os, strutils, hashes, json]
import ../src/contextual_safety_runtime/patch/backup_store

suite "Backup Store (Passe 19)":
  setup:
    let testWorkspace = getTempDir() / "nimagent_test_backup_store"
    if dirExists(testWorkspace):
      removeDir(testWorkspace)
    createDir(testWorkspace)
    
  teardown:
    let testWorkspace = getTempDir() / "nimagent_test_backup_store"
    if dirExists(testWorkspace):
      removeDir(testWorkspace)

  test "test_backup_file_and_manifest":
    let workspace = getTempDir() / "nimagent_test_backup_store"
    let srcFile = workspace / "test.nim"
    writeFile(srcFile, "proc main() = echo \"original\"")
    
    let promoId = "promo_12345"
    let relPath = "test.nim"
    
    # 1. Test backup
    let entry = backupWorkspaceFile(workspace, promoId, relPath, srcFile)
    
    check entry.relativePath == "test.nim"
    check entry.originalPath == srcFile
    check fileExists(entry.backupPath)
    check readFile(entry.backupPath) == "proc main() = echo \"original\""
    check entry.originalHash == $hash("proc main() = echo \"original\"")
    
    # 2. Test manifest
    let manifest = PromotionBackupManifest(
      promotionId: promoId,
      entries: @[entry]
    )
    
    writeBackupManifest(workspace, promoId, manifest)
    let manifestPath = workspace / ".nimagent" / "backups" / promoId / "manifest.json"
    
    check fileExists(manifestPath)
    
    let jnode = parseJson(readFile(manifestPath))
    check jnode["promotionId"].getStr() == "promo_12345"
    check jnode["entries"].elems.len == 1
    check jnode["entries"][0]["relativePath"].getStr() == "test.nim"
    
  test "test_backup_missing_file_fails":
    let workspace = getTempDir() / "nimagent_test_backup_store"
    let missingFile = workspace / "does_not_exist.nim"
    
    expect ValueError:
      discard backupWorkspaceFile(workspace, "promo_fail", "missing", missingFile)
