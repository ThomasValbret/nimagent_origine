import std/[strutils, times]
import assistant_mission
import assistant_mode_executor
import assistant_runtime_adapter
import mission_plan
import swarm_profiles

proc shouldTriggerPlanner*(mission: AssistantMission): bool =
  if mission.mode == amPlanning: return true
  
  let p = mission.userPrompt.toLowerAscii()
  if p.contains("planifi") or p.contains("organise") or p.contains("comment procéder") or p.contains("stratégie"):
    return true
  if p.contains("analyse ce projet") or p.contains("analyse ce dossier") or p.contains("analyse l'architecture") or p.contains("analyse ce module"):
    return true
  if p.contains("risque") or p.contains("style") or p.contains("synthèse") or p.contains("sous-agent"):
    return true
    
  if mission.mode in {amCode, amDebug} and p.len > 15:
    if not (p.contains("quel est") or p.contains("où est")):
      return true
      
  return false

proc buildMissionPlan*(mission: AssistantMission, runtimePlan: AssistantRuntimePlan): MissionPlan =
  var plan = MissionPlan(
    id: "plan_" & $getTime().toUnix(),
    missionId: mission.id,
    userGoal: mission.userPrompt,
    steps: @[],
    risks: @[],
    missingInfo: @[],
    stopConditions: @["L'utilisateur refuse l'approbation", "Un test échoue de manière critique"],
    warnings: @[]
  )
  
  if not shouldTriggerPlanner(mission):
    return plan
    
  let p = mission.userPrompt.toLowerAscii()
  
  if p.contains("bug") or p.contains("corrige"):
    plan.risks.add("Régression fonctionnelle lors de la correction.")
    plan.missingInfo.add("Besoin de lire le code source et de comprendre le contexte exact.")
    plan.steps.add(MissionPlanStep(id: "ps1", kind: pskReadContext, title: "Lecture du contexte", rationale: "Lire les fichiers pertinents", requiredMode: amCode, readOnly: true))
    plan.steps.add(MissionPlanStep(id: "ps2", kind: pskPatchProposalDryRun, title: "Proposition de Patch", rationale: "Générer un patch en Dry Run", requiredMode: amDebug, readOnly: false, forbiddenActions: @["promotion", "run_command"]))
    plan.steps.add(MissionPlanStep(id: "ps3", kind: pskSandboxTest, title: "Sandbox Test", rationale: "Vérifier la validité du patch", requiredMode: amDebug, readOnly: false, forbiddenActions: @["promotion"]))
    plan.steps.add(MissionPlanStep(id: "ps4", kind: pskAskUserApproval, title: "Approbation Humaine", rationale: "Validation requise avant promotion", requiresApproval: true))
  
  elif p.contains("architecture"):
    plan.risks.add("Mauvaise interprétation de l'architecture existante.")
    plan.steps.add(MissionPlanStep(id: "ps1", kind: pskReadContext, title: "Lecture globale", rationale: "Extraire les modules clés", requiredMode: amCode, readOnly: true))
    plan.steps.add(MissionPlanStep(id: "ps2", kind: pskDelegateSubAgent, title: "Revue Architecturale", rationale: "Déléguer à CodeArchitectureReviewer", requiredMode: amDocs, suggestedSwarmProfile: "spCodeArchitectureReviewer", readOnly: true, forbiddenActions: @["patch", "promotion", "memory_write"]))
    plan.steps.add(MissionPlanStep(id: "ps3", kind: pskFinalAnswer, title: "Synthèse", rationale: "Répondre à l'utilisateur", requiredMode: amConversation, readOnly: true))
  
  elif p.contains("risque"):
    plan.risks.add("Omission de risques critiques.")
    plan.steps.add(MissionPlanStep(id: "ps1", kind: pskReadContext, title: "Recherche de contexte", rationale: "Récupérer les documents cibles", requiredMode: amDocs, readOnly: true))
    plan.steps.add(MissionPlanStep(id: "ps2", kind: pskDelegateSubAgent, title: "Revue des risques", rationale: "Déléguer à RiskReviewer", requiredMode: amDocs, suggestedSwarmProfile: "spRiskReviewer", readOnly: true, forbiddenActions: @["patch", "promotion"]))
  
  elif p.contains("style"):
    plan.risks.add("Incompréhension du ton original.")
    plan.steps.add(MissionPlanStep(id: "ps1", kind: pskDelegateSubAgent, title: "Revue de style", rationale: "Déléguer à StyleReviewer", requiredMode: amDocs, suggestedSwarmProfile: "spStyleReviewer", readOnly: true, forbiddenActions: @["patch", "promotion", "memory_write"]))
    
  elif mission.mode == amPlanning or p.contains("planifi") or p.contains("organise"):
    plan.risks.add("Le plan pourrait être irréaliste.")
    plan.steps.add(MissionPlanStep(id: "ps1", kind: pskClarify, title: "Clarification", rationale: "Vérifier l'objectif", requiredMode: amConversation, readOnly: true))
    plan.steps.add(MissionPlanStep(id: "ps2", kind: pskMemorySearch, title: "Recherche Mémoire", rationale: "Trouver des contextes similaires", requiredMode: amPersonalMemory, readOnly: true))
    plan.steps.add(MissionPlanStep(id: "ps3", kind: pskFinalAnswer, title: "Proposition de plan", rationale: "Formatage du plan", requiredMode: amPlanning, readOnly: true))
  
  else:
    # Generic plan for complex queries
    plan.risks.add("Génération incomplète.")
    plan.steps.add(MissionPlanStep(id: "ps1", kind: pskReadContext, title: "Recherche d'informations", rationale: "Collecter le savoir", requiredMode: amDocs, readOnly: true))
    plan.steps.add(MissionPlanStep(id: "ps2", kind: pskSummarize, title: "Synthèse documentaire", rationale: "Résumer l'information trouvée", requiredMode: amDocs, readOnly: true))
    plan.steps.add(MissionPlanStep(id: "ps3", kind: pskFinalAnswer, title: "Réponse à l'utilisateur", rationale: "Fournir la solution", requiredMode: amWriting, readOnly: true))
    
  return plan
