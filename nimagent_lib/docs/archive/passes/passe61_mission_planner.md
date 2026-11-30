# Passe 61 - Mission Planner

## Objectif
Le but de la Passe 61 est de construire un planificateur stratégique (`MissionPlan`) capable d'intercepter un prompt complexe (demande d'analyse, résolution de bugs, vérification de risques) et de le décomposer en étapes typées (`PlanStepKind`).

Le plan est purement déclaratif et stratégique. Il ne s'exécute pas automatiquement, préservant ainsi la boucle de sécurité de l'assistant parent, mais il consigne la route choisie dans le `MissionWorkspace` pour l'audit et la visibilité.

## Architecture

* `mission_plan.nim` : Définit la structure de données `MissionPlan` et ses `MissionPlanStep`, avec des énumérations pour les statuts (`PlanStepStatus`) et types d'étapes (`PlanStepKind`).
* `assistant_planner.nim` : Implémente la logique de déclenchement (heuristiques) et la fonction `buildMissionPlan` qui génère le plan en identifiant :
  - **Risques** inhérents à la demande.
  - **Profils Swarm** recommandés pour déléguer les étapes d'analyse (`RiskReviewer`, `CodeArchitectureReviewer`, `StyleReviewer`).
  - **Limites de sécurité** strictes (ex. `readOnly = true` pour les sous-agents d'analyse, interdiction de `promotion` pour les tests Sandbox).
* `assistant_async_runner.nim` : Intégration du planificateur au flux asynchrone principal. Le plan généré est immédiatement ajouté à l'espace de travail en tant qu'élément `wikMissionPlan`.

## Intégrations de sécurité

- Les étapes de modification (ex. proposition de patch) sont systématiquement planifiées sous forme de `pskPatchProposalDryRun` ou test de bac à sable (`pskSandboxTest`).
- Le plan exige explicitement une approbation humaine (`requiresApproval = true`, via `pskAskUserApproval`) avant toute promotion.
- Le planner est lui-même soumis au `ContextualSafetyRuntime` ; il structure le comportement attendu mais n'a pas l'autorisation d'ignorer les règles des gardiens de sécurité en aval.

## Validation (Tests)
Une suite exhaustive (`test_assistant_planner.nim`) garantit que le Planner réagit correctement, suggère les bons profils de délégation (`CodeArchitectureReviewer` ou `RiskReviewer`) pour les requêtes de revue de code, bloque formellement la promotion automatique, et s'éteint s'il s'agit d'une simple conversation ou d'une demande de mémorisation personnelle.
