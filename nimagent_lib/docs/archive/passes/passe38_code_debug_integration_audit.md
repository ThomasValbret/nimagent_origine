# Audit Passe 38 : Intégration Assistant Code/Debug

L'objectif de la Passe 38 était de consolider le chemin d'exécution mono-agent vers le `ContextualSafetyRuntime` avant d'y intégrer la délégation multi-agents (Swarm). Il s'agissait de s'assurer que les intentions liées au code et au débogage ne s'exécutaient plus de manière non contrôlée, mais passaient par les garanties de sécurité strictes offertes par l'architecture Sandbox / Reflection.

## Modifications effectuées

### 1. `executeContextualMission` dans l'AssistantModeExecutor
Nous avons remplacé l'exécution directe via `executeLLMMission` (LLM brut) pour les modes `amCode` et `amDebug` par une exécution intégrée avec le `ContextualSafetyRuntime`. 

- **amCode (Read-Only) / amDocs** : Bloque formellement les actions `akProposePatch` et `akRunCommand` dès la création de la `ContextualSafetyMission`. Le paramètre `patchPipelineArmed` est forcé à `false`.
- **amDebug (Actif)** : Autorise les outils de patch et la Sandbox. Force `sandboxUsed` à `true`. Cependant, `promotionAttempted` est toujours forcé à `false` car l'Assistant en mode debug n'a pas l'autorisation d'appliquer les changements sur le workspace de manière définitive sans un passage explicite par le mode Admin/Promotion (qui n'est pas activé par défaut dans la boucle conversationnelle).

### 2. Bypass de Simulation
Pour garantir l'exécution réelle des outils du Contextual Runtime via l'Assistant, nous avons forcé le mapping du mode `cfg.mode` :
- `csmPatchPipelineDryRun` → `csmMemorySandboxDryRun`
- `csmSingleAgent` → `csmMemoryContextAnswer`
Ces modes permettent d'utiliser les outils read-only et sandbox de manière réelle, sans tomber dans le fallback "Dry Run" du runtime qui simulait jusque-là l'exécution.

### 3. Remontée de l'Audit (AssistantRunResult)
L'Audit du `AssistantModeExecutionResult` a été considérablement enrichi pour exposer les métriques du ContextualSafetyRuntime vers le système appelant (Daemon/CLI). Les nouveaux champs incluent :
- `rawViewsUsed`
- `patchProposalSubmitted`
- `patchProposalIds`
- `actionGateDecision`
- `testsRun`
- `promotionAttempted`
- `workspaceIntact`

Ces informations sont désormais concaténées dans le champ `audit` global du `AssistantRunResult`.

### 4. Tests d'Intégration
Le fichier `tests/test_assistant_code_debug_integration.nim` prouve la viabilité des contraintes :
- Un prompt "Explique ce bug sans modifier les fichiers" tombe bien en `amDocs` (ou `amCode` avec readonly) : `patchPipelineArmed` est `false` et le workspace reste intact.
- Un prompt "Corrige le bug" déclenche `amDebug`, arme le pipeline, mais `promotionAttempted` reste garanti à `false`.
- Si le LLM ignore l'outil `proposePatch` et produit directement un bloc markdown, le `ProposalNudger` intervient automatiquement sans créer de patch fantôme.

## Sécurité & Contraintes vérifiées
| Capacité | `amDocs` | `amCode` (Read-only) | `amDebug` |
| --- | --- | --- | --- |
| **Workspace Intact** | ✅ Oui | ✅ Oui | ✅ Oui (Seulement Sandbox) |
| **Patch Pipeline Armed**| ❌ Non | ❌ Non | ✅ Oui |
| **Sandbox Used** | ❌ Non | ❌ Non | ✅ Oui |
| **Promotion Attempted** | ❌ Non | ❌ Non | ❌ Non |

La promotion reste le privilège du système de revue (hors d'atteinte de la boucle LLM automatique de l'AssistantRunner). 

L'agent dispose désormais d'un accès asynchrone sécurisé à ses propres outils techniques. L'architecture est officiellement prête à accueillir la délégation Swarm dans un cadre d'exécution strictement contrôlé.
