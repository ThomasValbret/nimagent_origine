# Passe 62 - Planner Aware Runner

## Objectif
Le but de la Passe 62 est d'aligner le moteur d'exécution (le Runner) avec le plan stratégique défini par l'AssistantPlanner (le MissionPlan). Le planificateur ne doit pas exécuter d'actions par lui-même, il dicte l'intention. C'est au Runner (`AssistantAsyncRunner`) de faire correspondre l'exécution réelle avec le plan, de valider la conformité des actions, et d'enregistrer la traçabilité dans le Workspace.

## Architecture & Nouveaux Composants

* **`mission_plan_runtime.nim`** : 
  - Définit les événements dynamiques de l'exécution d'un plan (`PlanRuntimeEventKind`, ex: `prekSubAgentUsed`, `prekPatchProposalPrepared`).
  - Fournit la procédure `updatePlanWithEvent` pour cocher les étapes du plan et marquer les déviations (bloquées ou complétées).
  - Implémente le garde-fou `checkActionAgainstPlan`, vérifiant formellement qu'une action sensible demandée par le code (ex: `promotion`) n'est pas bloquée par les directives stratégiques (ex: l'obligation d'attendre une validation humaine).

* **`assistant_async_runner.nim`** :
  - Évalue et construit le plan au démarrage de chaque mission.
  - S'assure que si l'étape de plan interdit une action ou nécessite une approbation (ex: `pskAskUserApproval`), les composants sous-jacents (comme le `contextualConfig.allowPromotion`) en sont informés et sont désactivés avant même l'exécution.
  - Collecte les métadonnées (`MissionPlanCreated`, `CompletedSteps`, `RequiresApprovalSteps`, etc.) et les injecte systématiquement dans l'audit de la mission.
  - Produit un `WorkspaceItem` distinct contenant l'état d'exécution du plan de la mission.

## Intégrations de sécurité

- **Pas de Promotion Implicite** : Si un plan généré (comme pour la correction de bug) insère l'étape d'approbation humaine, la tentative de promotion est bloquée en amont. L'utilisateur est forcé d'examiner le Dry-Run.
- **Transparence Absolue** : Rien n'est exécuté en secret. Tout appel à un SubAgent ou proposition de Patch est reflété comme un avancement dans le plan de mission, laissant une trace indélébile (même en cas d'erreur de la LLM).

## Validation (Tests)
Deux nouvelles suites de tests certifient ce comportement :
- **`test_mission_plan_runtime.nim`** : Vérifie l'état interne de la structure `MissionPlan` lors de l'application des `PlanRuntimeEvent`.
- **`test_planner_aware_runner.nim`** : S'assure que le contexte d'une exécution asynchrone complète (`executeAssistantRunAsync`) respecte bien l'heuristique (ex: *no plan* pour une conversation simple) et désactive le mécanisme de promotion automatique (ex: *promotionAttempted == false* pour la résolution de bug).
