# Passe 42 : Workspace-aware AssistantAsyncRunner

La Passe 42 intègre le `MissionWorkspace` au cœur du pipeline d'exécution de l'assistant (`AssistantAsyncRunner`). Cette intégration garantit que toutes les actions, décisions, souvenirs et artefacts générés au cours d'une mission sont consignés dans un journal structuré (le workspace) avant toute validation ou promotion finale.

## Objectif

L'`AssistantAsyncRunner` ne doit pas être un monolithe centralisant la prise de décision. Il orchestre plutôt le cycle de vie de la mission. Son rôle est de **préparer le terrain** et de **centraliser les traces**, sans pour autant bypasser les règles de sécurité, de persistance mémoire ou de patching établies par les autres modules (comme le `MemoryCommitAdapter` ou le `ContextualSafetyRuntime`).

Le `MissionWorkspace` est donc le **journal structuré de la mission**.

## Architecture du Pipeline

L'exécution asynchrone (`executeAssistantRunAsync`) suit désormais ce workflow :

1. **Analyse Initiale**
   - `buildAssistantMission` : Qualification de la demande (ex. `amDocs`, `amDebug`).
   - `buildMissionPolicy` / `buildAssistantRuntimePlan` : Définition de la politique et des outils associés.

2. **Création du MissionWorkspace**
   - Le Runner initialise le workspace via `initMissionWorkspace` avec un ensemble strict de permissions dérivées du mode de la mission (ex. `wpPatchProposal` est exclus par défaut, sauf en mode `amDebug`).

3. **Évaluation Mémoire (Si applicable)**
   - Si la mission est de type `amPersonalMemory`, le candidat mémoire (`MemoryCandidate`) et la décision du gatekeeper (`MemoryWriteGateResult`) sont directement insérés dans le workspace (respectivement `wikMemoryCandidate` et `wikDecision`).
   - La persistance réelle n'est effectuée qu'après (via `MemoryCommitAdapter`).

4. **Pipeline d'Exécution (Executors)**
   - Le Runner récupère le bloc de contexte mémoire (`retrieveContextBlock`). Si une mémoire personnelle est mobilisée, elle est consignée dans le workspace comme `wikSource` avec les attributs `source: personal_memory` et `nonCanonical: true`.
   - L'`AssistantModeExecutor` exécute la mission.
   - Les artefacts produits par l'executor (`workspaceItems`) sont ajoutés au workspace par le Runner.
   - Si un *SubAgent* a été invoqué, son rapport d'audit est ajouté sous la forme d'un item `wikSubAgentResult` garantissant que le parent a trace des droits restreints utilisés par son délégué.

5. **Audit Final**
   - Une synthèse de l'exécution (temps, permissions utilisées, sandbox, pipeline de patch armé ou non) est ajoutée au workspace sous forme d'item `wikAudit`.
   - L'`AssistantRunResult` retourne enfin son état, sa sortie et le `MissionWorkspace` complet.

## Le Modèle de Permissions en Action

Les permissions attribuées au workspace agissent comme des garde-fous :
- **`amConversation` / `amWriting` / `amPlanning`** : `wpWriteNote`, `wpWriteArtifact`
- **`amDocs` / `amCode` (readonly)** : `wpRead`, `wpWriteNote`, `wpWriteArtifact` (Pas de `wpPatchProposal`)
- **`amDebug`** : `wpRead`, `wpWriteNote`, `wpPatchProposal`, `wpSandbox` (Pas de `wpPromote` par défaut)

Ces restrictions assurent qu'une mission de lecture documentaire (`amDocs`) ne puisse **jamais** accepter un item de patch hallucinant (bloqué par l'absence de `wpPatchProposal`).

## Tests et Validation

La suite de tests `test_assistant_async_runner_workspace.nim` valide que :
- Le workspace est bien créé de manière unique par run.
- Les souvenirs récupérés sont marqués comme non canoniques.
- L'analyse d'un candidat à la mémoire n'ignore jamais le `MemoryCandidateGate`.
- Un rapport de sous-agent trace bien son environnement restreint (`ReadOnly`, `SpawnAllowed`, etc.).
- Les modes "readonly" interdisent l'ajout d'objets potentiellement dangereux s'ils n'en ont pas la permission.
