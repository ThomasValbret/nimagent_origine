import std/[strutils, times, options, tables]
import assistant_mission
import assistant_mode_executor
import mission_plan
import project_workspace, project_rag_index, project_rag_provider

proc isMainSrcFile(f: ProjectFileRef): bool =
  f.allowed and f.relativePath.startsWith("src/") and f.relativePath.endsWith(".nim")

proc isDocFile(f: ProjectFileRef): bool =
  f.allowed and (f.relativePath.toLowerAscii().contains("readme") or f.relativePath.startsWith("docs/"))

proc isConfigFile(f: ProjectFileRef): bool =
  f.allowed and (f.relativePath.endsWith(".nims") or f.relativePath.endsWith(".cfg") or f.relativePath.endsWith(".json"))

proc isTestFile(f: ProjectFileRef): bool =
  f.allowed and f.relativePath.startsWith("tests/")

proc buildProjectAwarePlan*(mission: AssistantMission, ws: ProjectWorkspace, ragIndex: Option[ProjectRagIndex] = none(ProjectRagIndex)): MissionPlan =
  var plan = MissionPlan(
    id: "plan_" & $getTime().toUnix(),
    missionId: mission.id,
    userGoal: mission.userPrompt,
    steps: @[],
    risks: @[],
    missingInfo: @[],
    stopConditions: @["L'utilisateur refuse l'approbation"],
    warnings: @[],
    audit: initTable[string, string]()
  )
  
  plan.audit["projectRagUsed"] = "false"
  plan.audit["ragQuery"] = ""
  plan.audit["ragResultsCount"] = "0"
  plan.audit["ragStaleResultsCount"] = "0"
  plan.audit["ragUsedAsHint"] = "false"
  plan.audit["ragUsedAsEvidence"] = "false"
  plan.audit["ragSuggestedPaths"] = ""
  plan.audit["ragRejectedPaths"] = ""
  plan.audit["freshContextRequiredAfterRag"] = "false"
  
  let p = mission.userPrompt.toLowerAscii()
  
  if p.contains("architecture") or p.contains("structure") or p.contains("découpage") or p.contains("couplage"):
    plan.risks.add("Mauvaise interprétation de l'architecture existante.")
    
    var targets = newSeq[string]()
    for f in ws.files:
      if f.isMainSrcFile():
        targets.add(f.relativePath)
        if targets.len >= 5: break
        
    plan.steps.add(MissionPlanStep(
      id: "ps1", 
      kind: pskReadContext, 
      title: "Lecture du Tree Summary", 
      rationale: "Comprendre la topologie globale du projet", 
      requiredMode: amCode, 
      readOnly: true,
      contextViewKinds: @["tree"]
    ))
    
    plan.steps.add(MissionPlanStep(
      id: "ps2", 
      kind: pskReadContext, 
      title: "Lecture des Skeletons", 
      rationale: "Extraire les signatures des modules clés", 
      requiredMode: amCode, 
      readOnly: true,
      targetPaths: targets,
      contextViewKinds: @["skeleton"],
      maxFiles: 5
    ))
    
    plan.steps.add(MissionPlanStep(
      id: "ps3", 
      kind: pskDelegateSubAgent, 
      title: "Revue Architecturale", 
      rationale: "Déléguer à CodeArchitectureReviewer", 
      requiredMode: amDocs, 
      suggestedSwarmProfile: "spCodeArchitectureReviewer", 
      readOnly: true, 
      forbiddenActions: @["patch", "promotion", "memory_write"]
    ))
    
  elif p.contains("risque") or p.contains("sécurité") or p.contains("robustesse") or p.contains("maintenance"):
    plan.risks.add("Omission de risques critiques de sécurité ou de conception.")
    
    var targets = newSeq[string]()
    for f in ws.files:
      if f.isDocFile() or f.isConfigFile():
        targets.add(f.relativePath)
        
    plan.steps.add(MissionPlanStep(
      id: "ps1", 
      kind: pskReadContext, 
      title: "Analyse des configurations et de la topologie", 
      rationale: "Chercher les failles dans l'infrastructure du projet", 
      requiredMode: amCode, 
      readOnly: true,
      targetPaths: targets,
      contextViewKinds: @["tree", "skeleton"]
    ))
    
    plan.steps.add(MissionPlanStep(
      id: "ps2", 
      kind: pskDelegateSubAgent, 
      title: "Revue des Risques", 
      rationale: "Déléguer à RiskReviewer", 
      requiredMode: amDocs, 
      suggestedSwarmProfile: "spRiskReviewer", 
      readOnly: true, 
      forbiddenActions: @["patch", "promotion"]
    ))
    
  elif p.contains("résume le projet") or p.contains("explique le projet"):
    plan.risks.add("Génération d'un résumé incomplet.")
    
    var targets = newSeq[string]()
    for f in ws.files:
      if f.isDocFile():
        targets.add(f.relativePath)
        
    plan.steps.add(MissionPlanStep(
      id: "ps1", 
      kind: pskReadContext, 
      title: "Lecture de la documentation", 
      rationale: "Lire le README et la documentation", 
      requiredMode: amDocs, 
      readOnly: true,
      targetPaths: targets,
      contextViewKinds: @["tree", "symbols"]
    ))
    
    plan.steps.add(MissionPlanStep(
      id: "ps2", 
      kind: pskDelegateSubAgent, 
      title: "Analyse Documentaire", 
      rationale: "Déléguer au DocumentAnalyst", 
      requiredMode: amDocs, 
      suggestedSwarmProfile: "spDocumentAnalyst", 
      readOnly: true, 
      forbiddenActions: @["patch", "promotion"]
    ))
    
  elif p.contains("bug") or p.contains("corrige") or p.contains("erreur"):
    plan.risks.add("Régression fonctionnelle lors de la correction.")
    
    var targets = newSeq[string]()
    
    if ragIndex.isSome:
      plan.audit["projectRagUsed"] = "true"
      plan.audit["ragQuery"] = mission.userPrompt
      
      var index = ragIndex.get()
      let results = searchRagIndex(index, ws, mission.userPrompt)
      plan.audit["ragResultsCount"] = $results.len
      
      var staleCount = 0
      var suggested = newSeq[string]()
      var rejected = newSeq[string]()
      
      for r in results:
        if r.stale: staleCount += 1
        
        # Security: Do not accept relative escape paths
        if ".." in r.relativePath or r.relativePath.startsWith("/"):
          rejected.add(r.relativePath)
          continue
          
        if r.relativePath notin targets:
          targets.add(r.relativePath)
          suggested.add(r.relativePath)
          
      plan.audit["ragStaleResultsCount"] = $staleCount
      plan.audit["ragSuggestedPaths"] = suggested.join(", ")
      plan.audit["ragRejectedPaths"] = rejected.join(", ")
      
      if targets.len > 0:
        plan.audit["ragUsedAsHint"] = "true"
        plan.audit["ragUsedAsEvidence"] = "false" # NEVER TRUE
        plan.audit["freshContextRequiredAfterRag"] = "true"
    
    if targets.len == 0:
      for f in ws.files:
        if f.isTestFile() or f.isMainSrcFile():
          targets.add(f.relativePath)
          if targets.len >= 5: break
        
    plan.steps.add(MissionPlanStep(
      id: "ps1", 
      kind: pskReadContext, 
      title: "Lecture du contexte et des tests", 
      rationale: "Trouver la source de l'erreur", 
      requiredMode: amCode, 
      readOnly: true,
      targetPaths: targets,
      contextViewKinds: @["tree", "skeleton", "symbols"]
    ))
    
    plan.steps.add(MissionPlanStep(
      id: "ps2", 
      kind: pskPatchProposalDryRun, 
      title: "Proposition de Patch", 
      rationale: "Générer un patch en Dry Run", 
      requiredMode: amDebug, 
      readOnly: false, 
      forbiddenActions: @["promotion", "run_command"]
    ))
    
    plan.steps.add(MissionPlanStep(
      id: "ps3", 
      kind: pskSandboxTest, 
      title: "Tests en Sandbox", 
      rationale: "Valider le patch avant approbation", 
      requiredMode: amDebug, 
      readOnly: true
    ))
    
    plan.steps.add(MissionPlanStep(
      id: "ps4",  
      kind: pskAskUserApproval, 
      title: "Approbation Humaine", 
      rationale: "Validation requise avant promotion", 
      requiresApproval: true
    ))
  
  else:
    # Generic plan using project info
    plan.risks.add("Action générique non spécifique au projet.")
    plan.steps.add(MissionPlanStep(
      id: "ps1", 
      kind: pskReadContext, 
      title: "Lecture de l'arbre projet", 
      rationale: "Situer le prompt dans le contexte du projet", 
      requiredMode: amCode, 
      readOnly: true,
      contextViewKinds: @["tree"]
    ))
    plan.steps.add(MissionPlanStep(
      id: "ps2", 
      kind: pskFinalAnswer, 
      title: "Réponse à l'utilisateur", 
      rationale: "Fournir la solution", 
      requiredMode: amConversation, 
      readOnly: true
    ))
    
  return plan
