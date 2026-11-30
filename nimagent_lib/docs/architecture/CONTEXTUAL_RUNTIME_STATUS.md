# Synthèse de Statut du Runtime Contextuel (Passe 17)

## 1. Modules Existants (Réutilisés ou Adaptés)
- `src/swarm/subagent.nim` : Réutilisé pour le bridge contextuel (sans création d'un nouveau système).
- `src/agent.nim` : Réutilisé comme moteur d'inférence principal.
- `src/tools/registry.nim` : Réutilisé pour l'injection des outils contextuels et la purge (SubAgent).
- `src/contextual_safety_runtime/contextual_safety_runtime.nim` : Augmenté par la nouvelle façade contextuelle.

## 2. Modules Ajoutés (Couche Contextuelle & Patch Pipeline)
**Core & Types**
- `src/core/context_types.nim`
- `src/reflection/action_types.nim`
- `src/reflection/reflection_types.nim`

**Contexte & Vue**
- `src/context/context_window.nim`
- `src/context/view_builder.nim`
- `src/context/lazy_tool_harness.nim`

**Runtime & Orchestration**
- `src/runtime/contextual_agent_runner.nim`
- `src/runtime/context_tool_bridge.nim`
- `src/runtime/contextual_runtime_hooks.nim`
- `src/runtime/minimal_orchestrator.nim`
- `src/runtime/subagent_context_bridge.nim`

**Patch & Promotion**
- `src/patch/patch_types.nim`
- `src/patch/patch_proposal.nim`
- `src/patch/patch_review.nim`
- `src/patch/patch_sandbox.nim`
- `src/patch/sandbox_patch_apply.nim`
- `src/patch/sandbox_test_runner.nim`
- `src/patch/promotion_plan.nim`
- `src/patch/promote_patch.nim`

**Deep Harness Contextuel**
- `src/contextual_safety_runtime/contextual_safety_runtime.nim`

## 3. Tests Implémentés
- `tests/test_context_window.nim`
- `tests/test_context_views.nim`
- `tests/test_lazy_tool_harness.nim`
- `tests/test_action_gate.nim`
- `tests/test_context_tool_bridge.nim`
- `tests/test_contextual_runtime_hooks.nim`
- `tests/test_contextual_agent_runner.nim`
- `tests/test_minimal_orchestrator.nim`
- `tests/test_patch_proposal.nim`
- `tests/test_patch_review.nim`
- `tests/test_patch_sandbox.nim`
- `tests/test_sandbox_patch_apply.nim`
- `tests/test_sandbox_test_runner.nim`
- `tests/test_promotion_plan.nim`
- `tests/test_promote_patch.nim`
- `tests/test_subagent_context_bridge.nim`
- `tests/test_contextual_safety_runtime.nim`
- `tests/test_contextual_runtime_e2e.nim` (Passe 17)

## 4. Passes Réalisées (Numérotation Historique Consolidée)
*Note : La numérotation des passes reflète l'historique exact de construction du pipeline, désormais consolidé de bout en bout.*
- **Passe 1** : Types & ContextWindow
- **Passe 2** : Vues Déterministes (`cvTree`, `cvSkeleton`, `cvSymbols`)
- **Passe 3** : Outils Lazy & Stratégies Extractives
- **Passe 4** : ActionGate (Sécurité pré-exécution)
- **Passe 5** : Tool Bridge Contextuel
- **Passe 6** : Hooks Contextuels (Pre/Post agent)
- **Passe 7** : Agent Runner Contextuel
- **Passe 8** : Minimal Orchestrator
- **Passe 9** : PatchProposal formel
- **Passe 10** : PatchReview & Test Plan
- **Passe 11** : Patch Sandbox (Isolation FS temporaire)
- **Passe 12** : ApplyPatchInSandbox (Application atomique restreinte)
- **Passe 13** : RunTestsInSandbox (Validation sécurisée)
- **Passe 14** : PromotionPlan & PromotePatch (Promotion atomique contrôlée avec backup `.bak`)
- **Passe 15** : SubAgentContextBridge (Délégation en slice, sans altération mémoire globale)
- **Passe 16** : ContextualSafety Contextuel (Façade orchestrant la mission, sans substitution des moteurs)
- **Passe 17** : Consolidation E2E (Validation intégrale de la chaîne Agent -> Context -> Patch -> Promotion)
- **Passe 18** : Synchronisation et Durcissement (Harmonisation des constructeurs `ContentHash`, clarification de la portée documentaire, et script de test global)
- **Passe 19** : Refactorisation `ToolRegistry` (Découplage strict des descripteurs JSON et implémentations)
- **Passe 20** : Pont `ActionGate` <-> `ToolRegistry` (Soumission de correctifs par `ctx_submit_patch_proposal` interceptés)
- **Passe 21** : `MemoryContextBridge` (RAG comme aide cognitive read-only avec marqueurs non-canoniques)
- **Passe 22** : Validation runtime LLM (Empirisme confirmant la séparation `souvenir != preuve`)
- **Passe 23** : Intégration MemoryContextBridge dans ContextualSafety (Modes csmMemory... avec Audit contractuel)
- **Passe 24** : Normalisation et durcissement des cibles de patch (`normalizePatchTargetPath`) & Proposal Nudger pour aider les petits modèles. Renommage en `Contextual Safety Runtime`.
- **Passe 25** : Adaptateur `ProviderToolCallAdapter` pour extraire nativement les JSON ou tags custom (ex: Cogito).
- **Passe 26** : Abstraction `MemoryContextProvider` pour décorréler le runtime de l'implémentation `SemanticMemory`.

## 5. Passes Non Réalisées
- Aucune passe critique manquante de la feuille de route actuelle (1 à 17 validées). Les évolutions futures concernent des fonctionnalités (RAG proactif, etc.).

## 6. Dettes Techniques
- **Backups de promotion** : Les fichiers `.bak` ne sont ni nettoyés automatiquement ni centralisés, ce qui peut polluer le dépôt.
- **Transactions globales** : La promotion s'effectue fichier par fichier. Une interruption de programme peut laisser l'état partiellement promu (manque de rollback multi-fichiers).
- **Messages LLM** : Distinction encore faible entre l'historique conversationnel LLM et les "erreurs système" retournées par le runtime.

## 7. Risques
- **Stabilité de Git** : The sandbox ignore actuellement l'index `git`. Si un patch dépend d'une arborescence très modifiée (untracked) non synchronisée, il pourrait y avoir des décalages imprévus.
- **Timeout des Tests** : Le bac à sable de tests (`RunTestsInSandbox`) possède des limites strictes. Sur de gros projets, le mock des tests ou l'exécution rapide pourrait déclencher de faux positifs de timeout.

## 8. Prochaines Priorités
- **Nettoyage et harmonisation** : Adresser les dettes identifiées (`ContentHash`, backups `.bak`).
- **Fiabilisation E2E empirique** : Mener des campagnes de tests avec de VRAIS LLMs pour observer les comportements émergents autour de `PatchProposal`.
- **Réorganisation** : Migrer/Refactoriser l'architecture "deep agent" proprement dans le sous-dossier `contextual_safety_runtime` avec ses spécificités, en évitant l'éparpillement de la dette technique.
- **Passe 21.1** : Intégration MemoryContextBridge. Rappel critique : MemoryContextBridge produit des indices cognitifs, pas des preuves opérationnelles.
