# Passe 58 - Swarm Profiles Avancés

## Objectif
L'objectif de cette passe est d'enrichir la qualité d'analyse du sous-agent (Swarm) en lui fournissant de nouveaux profils spécialisés, sans pour autant augmenter son autonomie ni créer un système multi-agent complexe avec dialogues inter-agents.

## Nouveaux Profils
Cinq profils ont été introduits dans `src/assistant/swarm_profiles.nim` :
- `spDocumentAnalyst` : Pour l'extraction d'informations (résumés, points importants, zones ambiguës) depuis des documents.
- `spRiskReviewer` : Évaluation des risques techniques, de sécurité ou d'architecture, sans décision d'exécution.
- `spStyleReviewer` : Relecteur de ton, de clarté et de lisibilité pour le contenu écrit.
- `spCodeArchitectureReviewer` : Analyste d'architecture logicielle. Diffère du `spCodeReadOnlyReviewer` par sa cible (découpage, couplage, responsabilités).
- `spResearchCritic` : Critique de fond pour tester la solidité d'une recherche ou d'une affirmation.

## Invariants de Sécurité
Tous ces profils héritent par défaut des contraintes suivantes :
- `readOnly = true`
- Pas de proposition ni d'application de patchs (`allowPatchProposal = false`, `allowPromotion = false`).
- Pas d'écriture en mémoire durable (`allowMemoryWrite = false`).
- Impossibilité de déclencher d'autres sous-agents (`allowSpawnSubagent = false`).

L'autorité de décision et d'application reste strictement centralisée dans l'agent parent (l'orchestrateur principal). Les résultats de ces profils sont formattés dans la balise `[wikSubAgentResult]` du Workspace.

## Enrichissement de l'Audit
La structure `SubAgentAudit` a été étendue pour inclure :
- `profileKind` : L'identifiant (enum) du profil assigné.
- `routingReason` : La raison pour laquelle le routeur a sélectionné ce profil.
- `expectedOutputShape` : Le format attendu défini par le profil.
- `forbiddenActions` : La liste formelle des actions interdites.

## Exemples de Routage
Les mots-clés dans la requête de l'utilisateur déterminent le routage, par exemple :
- "analyse ce document en profondeur" -> `spDocumentAnalyst`
- "quels sont les risques" -> `spRiskReviewer`
- "analyse l'architecture" -> `spCodeArchitectureReviewer`

Les commandes plus simples (ex: "prépare un message court") exécutent un cycle de rédaction classique (`amWriting`) sans recourir aux sous-agents d'analyse complexe.
