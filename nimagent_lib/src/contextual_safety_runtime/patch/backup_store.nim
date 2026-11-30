import std/[os, times, strutils, json, hashes]
import ./patch_types
import ../core/context_types
import ../../core/security

type
  PromotionBackupEntry* = object
    relativePath*: string
    originalPath*: string
    backupPath*: string
    originalHash*: string
    createdAt*: int64

  PromotionBackupManifest* = object
    promotionId*: string
    entries*: seq[PromotionBackupEntry]

proc getBackupDir*(workspaceRoot: string, promotionId: string): string =
  result = workspaceRoot / ".nimagent" / "backups" / promotionId

proc initBackupStore*(workspaceRoot: string, promotionId: string): string =
  let backupDir = getBackupDir(workspaceRoot, promotionId)
  createDir(backupDir)
  return backupDir

proc backupWorkspaceFile*(workspaceRoot: string, promotionId: string, relPath: string, absPath: string): PromotionBackupEntry =
  let backupDir = initBackupStore(workspaceRoot, promotionId)
  
  if not fileExists(absPath):
    raise newException(ValueError, "Cannot backup missing file: " & absPath)
    
  let fileHash = $hash(readFile(absPath))
  
  # Flatten path to avoid directory structure issues in backup dir
  let safeName = relPath.replace(DirSep, '_').replace(AltSep, '_')
  let destPath = backupDir / safeName
  
  copyFile(absPath, destPath)
  
  return PromotionBackupEntry(
    relativePath: relPath,
    originalPath: absPath,
    backupPath: destPath,
    originalHash: fileHash,
    createdAt: toUnix(getTime())
  )

proc writeBackupManifest*(workspaceRoot: string, promotionId: string, manifest: PromotionBackupManifest) =
  let backupDir = initBackupStore(workspaceRoot, promotionId)
  let manifestPath = backupDir / "manifest.json"
  
  let jnode = %* {
    "promotionId": manifest.promotionId,
    "entries": []
  }
  
  for entry in manifest.entries:
    jnode["entries"].add(%*{
      "relativePath": entry.relativePath,
      "originalPath": entry.originalPath,
      "backupPath": entry.backupPath,
      "originalHash": entry.originalHash,
      "createdAt": entry.createdAt
    })
    
  writeFile(manifestPath, jnode.pretty())
