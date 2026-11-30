import std/[os, strutils]
import ./patch_types
import ./patch_sandbox
import ./promotion_plan
import ./backup_store
import ../../core/security
import std/times

proc promoteSandboxPatch*(
  plan: PromotionPlan,
  workspaceRoot: string,
  requireHumanApproval = true,
  approved = false
): PromotionResult =
  var res = PromotionResult(
    status: psPartialFailure,
    changedPaths: @[],
    backups: @[],
    warnings: @[],
    error: ""
  )
  
  if plan.decision != pdReady and plan.decision != pdNeedsApproval:
    res.status = psDenied
    res.error = "Promotion plan is not ready. Decision is: " & $plan.decision
    return res
    
  if requireHumanApproval and not approved:
    res.status = psDenied
    res.error = "Human approval is required but was not granted."
    return res
    
  if plan.decision == pdNeedsApproval and not approved:
    res.status = psDenied
    res.error = "Plan explicitly requires human approval but was not granted."
    return res

  for file in plan.files:
    if file.workspacePath.isAbsolute() == false:
      res.status = psDenied
      res.error = "Workspace paths must be absolute: " & file.workspacePath
      return res

    let currentHash = computeFileHash(file.workspacePath)
    if currentHash != file.currentWorkspaceHash:
      res.status = psWorkspaceChanged
      res.error = "Workspace file changed since plan creation: " & file.workspacePath
      return res

  let promotionId = "promo_" & $toUnix(getTime())
  var manifest = PromotionBackupManifest(promotionId: promotionId, entries: @[])
  var backedUpFiles: seq[string] = @[]

  try:
    # Phase 1: Backup
    for file in plan.files:
      if fileExists(file.workspacePath):
        let entry = backupWorkspaceFile(workspaceRoot, promotionId, file.relativePath, file.workspacePath)
        manifest.entries.add(entry)
        backedUpFiles.add(file.workspacePath)
        res.backups.add(entry.backupPath)
        
    writeBackupManifest(workspaceRoot, promotionId, manifest)
    
    # Phase 2: Promotion
    for file in plan.files:
      let targetDir = parentDir(file.workspacePath)
      if not dirExists(targetDir):
        createDir(targetDir)
        
      let tempPath = file.workspacePath & ".promo"
      copyFile(file.sandboxPath, tempPath)
      moveFile(tempPath, file.workspacePath)
      
      res.changedPaths.add(file.relativePath)
      
    res.status = psPromoted
  except Exception as e:
    res.status = psIoError
    res.error = "I/O Error during promotion: " & e.msg
    
  return res
