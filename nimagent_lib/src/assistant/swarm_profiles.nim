import std/[strutils]
import assistant_mission

type
  SwarmProfileKind* = enum
    spCritic,
    spSummarizer,
    spHypothesisChecker,
    spCodeReadOnlyReviewer,
    spPlanningReviewer,
    spDocumentAnalyst,
    spRiskReviewer,
    spStyleReviewer,
    spCodeArchitectureReviewer,
    spResearchCritic,
    spUnknown # Fallback
    
  SwarmProfile* = object
    kind*: SwarmProfileKind
    name*: string
    systemPrompt*: string
    expectedOutputShape*: string
    allowedToolGroups*: seq[string]
    forbiddenActions*: seq[string]
    readOnly*: bool
    allowMemoryWrite*: bool
    allowPatchProposal*: bool
    allowPromotion*: bool
    allowSpawnSubagent*: bool
    routingReason*: string

proc defaultSwarmProfile*(kind: SwarmProfileKind): SwarmProfile =
  result = SwarmProfile(
    kind: kind,
    readOnly: true,
    allowMemoryWrite: false,
    allowPatchProposal: false,
    allowPromotion: false,
    allowSpawnSubagent: false,
    allowedToolGroups: @["readonly_tools", "context_view"],
    forbiddenActions: @["patch", "promotion", "memory_write", "spawn_subagent", "run_command"],
    expectedOutputShape: "free text"
  )
  
  case kind:
  of spCritic:
    result.name = "Critic"
    result.systemPrompt = "Vous êtes un critique rigoureux. Identifiez les failles, incertitudes et contre-arguments dans le contexte fourni."
  of spSummarizer:
    result.name = "Summarizer"
    result.systemPrompt = "Vous êtes un synthétiseur. Résumez les documents, discussions ou espaces de travail fournis sans rien omettre de critique, mais sans prendre de décision."
  of spHypothesisChecker:
    result.name = "HypothesisChecker"
    result.systemPrompt = "Vous êtes un vérificateur d'hypothèses."
    result.expectedOutputShape = "Hypothèse, Preuves (soutien), Preuves (contradiction), Inconnues, Conclusion"
  of spCodeReadOnlyReviewer:
    result.name = "CodeReadOnlyReviewer"
    result.systemPrompt = "Vous êtes un relecteur de code (Read-Only). Analysez le code, signalez les risques ou optimisations, mais ne proposez jamais de patchs applicables directement."
  of spPlanningReviewer:
    result.name = "PlanningReviewer"
    result.systemPrompt = "Vous êtes un validateur de plan. Identifiez les étapes manquantes, les dépendances critiques et les risques sans exécuter le plan."
  of spDocumentAnalyst:
    result.name = "DocumentAnalyst"
    result.systemPrompt = "Vous êtes un analyste de documents. Lisez attentivement et extrayez l'essentiel."
    result.expectedOutputShape = "Résumé, Points importants, Zones ambiguës, Questions ouvertes, Citations/Références internes"
  of spRiskReviewer:
    result.name = "RiskReviewer"
    result.systemPrompt = "Vous êtes un évaluateur de risques (techniques, UX, sécurité, maintenance, architecture)."
    result.expectedOutputShape = "Risque, Gravité, Probabilité, Signal faible, Mitigation proposée, Incertitude"
  of spStyleReviewer:
    result.name = "StyleReviewer"
    result.systemPrompt = "Vous êtes un reviewer de style. Relisez le document pour le ton et la lisibilité, sans le modifier directement."
    result.expectedOutputShape = "Clarté, Ton, Risques de mauvaise réception, Formulations alternatives"
  of spCodeArchitectureReviewer:
    result.name = "CodeArchitectureReviewer"
    result.systemPrompt = "Vous êtes un architecte logiciel (Read-Only). Ne relisez pas seulement la syntaxe, mais analysez le découpage, le couplage et les responsabilités."
    result.expectedOutputShape = "Découpage, Responsabilités, Couplage, Interfaces, Risques de régression"
  of spResearchCritic:
    result.name = "ResearchCritic"
    result.systemPrompt = "Vous êtes un critique de recherche. Vérifiez la solidité d'une recherche ou d'une synthèse."
    result.expectedOutputShape = "Affirmations fortes, Sources nécessaires, Hypothèses implicites, Contre-arguments, Niveau de confiance"
  of spUnknown:
    result.name = "DefaultReadOnly"
    result.systemPrompt = "Vous êtes un assistant en lecture seule."

proc profileForMission*(mission: AssistantMission, requestedRole: string = ""): SwarmProfile =
  var effRole = requestedRole
  if effRole.len == 0 and mission.requestedProfile.len > 0:
    effRole = mission.requestedProfile

  if effRole.len > 0:
    let r = effRole.toLowerAscii()
    if r.contains("spcodearchitecturereviewer") or (r.contains("architecture") and r.contains("review")): result = defaultSwarmProfile(spCodeArchitectureReviewer)
    elif r.contains("spcodereadonlyreviewer") or (r.contains("code") and r.contains("review")): result = defaultSwarmProfile(spCodeReadOnlyReviewer)
    elif r.contains("spresearchcritic") or (r.contains("research") and r.contains("critic")): result = defaultSwarmProfile(spResearchCritic)
    elif r.contains("spcritic") or r.contains("critic"): result = defaultSwarmProfile(spCritic)
    elif r.contains("spsummarizer") or r.contains("summariz") or r.contains("resum"): result = defaultSwarmProfile(spSummarizer)
    elif r.contains("sphypothesischecker") or r.contains("hypoth"): result = defaultSwarmProfile(spHypothesisChecker)
    elif r.contains("spplanningreviewer") or r.contains("plan"): result = defaultSwarmProfile(spPlanningReviewer)
    elif r.contains("spdocumentanalyst") or (r.contains("document") and r.contains("analyst")): result = defaultSwarmProfile(spDocumentAnalyst)
    elif r.contains("spriskreviewer") or (r.contains("risk") and r.contains("review")): result = defaultSwarmProfile(spRiskReviewer)
    elif r.contains("spstylereviewer") or (r.contains("style") and r.contains("review")): result = defaultSwarmProfile(spStyleReviewer)
    else: result = defaultSwarmProfile(spUnknown)
    
    result.routingReason = "Explicitly requested role: " & requestedRole
    return result
    
  # Infer from mission userPrompt
  let s = mission.userPrompt.toLowerAscii()
  if s.contains("analyse ce document en profondeur"):
    result = defaultSwarmProfile(spDocumentAnalyst)
    result.routingReason = "Prompt matches document analysis"
    return result
  if s.contains("quels sont les risques") or (s.contains("risque") and s.contains("projet")):
    result = defaultSwarmProfile(spRiskReviewer)
    result.routingReason = "Prompt asks for risk analysis"
    return result
  if s.contains("relis le ton de ce message") or (s.contains("relis ce message") and s.contains("mal reçu")):
    result = defaultSwarmProfile(spStyleReviewer)
    result.routingReason = "Prompt asks for style or tone review"
    return result
  if s.contains("analyse l'architecture") or s.contains("analyse l’architecture"):
    result = defaultSwarmProfile(spCodeArchitectureReviewer)
    result.routingReason = "Prompt asks for code architecture analysis"
    return result
  if s.contains("critique cette recherche") or s.contains("critique cette synthèse"):
    result = defaultSwarmProfile(spResearchCritic)
    result.routingReason = "Prompt asks for research critique"
    return result

  if s.contains("résume") or s.contains("summarize"): 
    result = defaultSwarmProfile(spSummarizer)
    result.routingReason = "Prompt contains summarize keywords"
    return result
  if s.contains("critique") or s.contains("analyse ce raisonnement"):
    result = defaultSwarmProfile(spCritic)
    result.routingReason = "Prompt asks for critique"
    return result
  if s.contains("hypothèse") or s.contains("vérifie si"):
    result = defaultSwarmProfile(spHypothesisChecker)
    result.routingReason = "Prompt asks for hypothesis checking"
    return result
  if s.contains("revue de code") or s.contains("relis ce code"):
    result = defaultSwarmProfile(spCodeReadOnlyReviewer)
    result.routingReason = "Prompt asks for code review"
    return result
  if s.contains("plan de travail") or s.contains("valide ce plan"):
    result = defaultSwarmProfile(spPlanningReviewer)
    result.routingReason = "Prompt asks for plan validation"
    return result
  
  # Default fallback to summarize or unknown
  if mission.mode == amDocs:
    result = defaultSwarmProfile(spSummarizer)
    result.routingReason = "Mode is amDocs, defaulting to summarizer"
    return result
    
  result = defaultSwarmProfile(spUnknown)
  result.routingReason = "No specific match found, fallback to Unknown"
  return result
