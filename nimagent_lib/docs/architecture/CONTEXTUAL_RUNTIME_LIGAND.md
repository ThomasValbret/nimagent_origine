# Contextual Runtime Ligand — nimagent_lib

Statut : V0.1 — charte de liaison architecturale
Portée : runtime contextuel, réflexion, ponts avec Agent/ToolRegistry/SubAgent existants, sandbox et promotion vers workspace réel
Non-portée : exécution de commandes arbitraires hors sandbox, modification du système global OS
Ce document constitue la charte architecturale liant la couche agentique originale de `nimagent_lib` aux nouvelles briques de gestion contextuelle et de réflexion déterministe ajoutées récemment. Il s'adresse aux développeurs et aux agents IA impliqués dans la maintenance et l'évolution du framework.

## 1. Pourquoi cette couche existe

Le problème fondamental d'un agent LLM n'est pas le raisonnement, mais l'illusion épistémique : face à un grand dépôt, un agent peut halluciner des structures ou prétendre patcher du code basé sur un résumé partiel ou un diff sans avoir lu la source canonique.

L'objectif de la **nouvelle couche contextuelle** est de fournir à l'agent la bonne vue du bon objet, au bon niveau de détail, au bon moment, avec la possibilité permanente et traçable de remonter à la source brute. 

Elle force un processus épistémique rigoureux :
`prompt → intention → plan de vues → contexte progressif → outils lazy → réflexion → agent existant`

## 2. Architecture existante à respecter

La bibliothèque `nimagent_lib` possède déjà une architecture agentique native existante qu'il faut respecter. La nouvelle couche contextuelle **ne remplace en aucun cas** ces fondations ; elle s'enroule autour comme un sas sécurisé.

- **`src/agent.nim`** : Fournit le moteur ReAct, la gestion des messages et l'appel aux providers (Ollama, Anthropic, etc.).
- **`src/tools/registry.nim`** : Gère l'exposition et le typage des outils de l'agent.
- **`src/runtime/hooks.nim`** : Offre les points d'ancrage du cycle de vie de l'agent.
- **`src/core/security.nim`** : Définit les chemins interdits, la prévention des traversées de dossiers et les modèles dangereux.
- **`src/swarm/subagent.nim` et `src/swarm/orchestrator.nim`** : Implémentent le fonctionnement multi-agents natif.

**Règle d'or** : 
`nouvelle couche contextuelle = préparation + vues + policy + réflexion + ponts`
`agent existant = moteur ReAct / provider / mémoire / ToolRegistry / hooks`

## 3. Nouvelles briques ajoutées

### 3.1 `ContextView` et `ContextTypes` (`src/core/context_types.nim`)
- **Rôle** : Représenter formellement l'information injectée au LLM. Typologie stricte : brute (`cvRaw`), structurale (`cvSkeleton`, `cvTree`, `cvSymbols`), extractive (`cvRegexGrep`, `cvBM25`), lossy (`cvLLMSummary`), ou spéculative (`cvHypothesis`).
- **Invariants** : Chaque vue conserve sa provenance, son niveau de "lossiness", son `locator` et le `ContentHash` canonique de sa source. Un correctif ne peut jamais reposer uniquement sur une vue lossy, structurale, extractive, un diff ou une sortie de tests : une `cvRaw` ciblée reste nécessaire pour toute modification de code.

### 3.2 `ViewBuilder` (`src/context/view_builder.nim`)
- **Rôle** : Construire des vues déterministes (sans faire appel au LLM) à partir du système de fichiers ou du runtime.
- **Invariants** : Pas de compression destructrice silencieuse. Tri stable. Les numéros de lignes (1-indexed, inclusives) sont conservés lors de la construction des `cvRawRange`.

### 3.3 `ContextWindow` (`src/context/context_window.nim`)
- **Rôle** : Fenêtre contextuelle persistante. Elle stocke, épingle (pinned) ou évince les vues en fonction de la pression token.
- **Invariants** : Elle range et libère l'espace, mais elle ne pense pas. Elle ne remplace pas l'orchestrateur. Les vues pinned ne sont pas évincées automatiquement.

### 3.4 `LazyToolHarness` (`src/context/lazy_tool_harness.nim`)
- **Rôle** : Moteur d'outils sûrs exposant les capacités de fouille et limitant drastiquement les effets de bord et la surcharge contextuelle.
- **Invariants** : Aucune commande arbitraire. Aucune écriture. `read_diff` exige `allowGitRead`, `run_tests` exige `allowExec`. Toute sortie de processus est bornée ; une troncation produit un warning et une vue extractive.

### 3.5 `IntentRouter` et `ContextPlanner` (`src/router/intent_router.nim`, `src/context/context_planner.nim`)
- **Rôle** : Qualifier le besoin (code, refactor, architecture, test) via des heuristiques déterministes et dresser un plan d'acquisition initial de vues.
- **Invariants** : Pas de classification LLM obligatoire. Reste très conservatif (l'ignorance explicite prévaut sur la spéculation).

### 3.6 `MinimalOrchestrator` (`src/runtime/minimal_orchestrator.nim`)
- **Rôle** : Exécuter linéairement le plan pré-généré et remplir la `ContextWindow` avant le lancement de l'agent.
- **Invariants** : Prépare mais ne boucle pas. Ne résout pas la tâche lui-même et ne remplace pas `Agent.run`.

### 3.7 `ReflectionHooks` (`src/reflection/reflection_hooks.nim`, `src/reflection/context_validators.nim`)
- **Rôle** : Évaluer la suffisance épistémique du contexte actuel par rapport à la tâche. Soulève l'alerte si une action demande du brut ou des tests qui font défaut.
- **Invariants** : `cvDiff` et `cvTestOutput` sont utiles mais **ne remplacent jamais** la nécessité d'une vue `cvRaw` ciblée avant de proposer du code.

### 3.8 `ContextualAgentRunner` (`src/runtime/contextual_agent_runner.nim`)
- **Rôle** : Enveloppe de lancement réunissant le plan, l'orchestration initiale et le runtime avant de transférer le contrôle à l'agent natif.
- **Invariants** : Ne réinvente ni une boucle d'inférence, ni une mémoire persistante.

### 3.9 `ContextualRuntimeHooks` (`src/runtime/contextual_runtime_hooks.nim`)
- **Rôle** : Adaptateurs de cycle de vie connectés aux hooks de l'agent natif (injection du contexte pré-inférence, blocage d'outils).
- **Invariants** : Le blocage d'un outil n'est pas silencieux. Les notifications d'outils refusés sont éphémères (TODO : les exclure du résumé vectoriel durable de l'agent).

### 3.10 `ContextToolBridge` (`src/runtime/context_tool_bridge.nim`)
- **Rôle** : Exposer les outils `ctx_...` (appelant `LazyToolHarness`) dans le `ToolRegistry` classique de l'agent.
- **Invariants** : N'écrase aucun outil existant. N'expose intentionnellement aucun outil d'écriture de type `apply_patch`, `write_file` ou `run_command`.

### 3.11 `ActionGate` (`src/reflection/action_gate.nim`)
- **Rôle** : Représenter une intention de modification (ex: `akProposePatch`) et bloquer catégoriquement les dérives via une décision déterministe.
- **Invariants** : Refus systématique d'appliquer des patchs (`agDeny`) à ce stade. `akProposePatch` sans `cvRaw` produit un `agNeedRaw`. Diff et tests ne contournent pas cette exigence.

### 3.12 `PatchProposal` (`src/patch/patch_proposal.nim`, `src/patch/patch_validator.nim`)
- **Rôle** : Objet typé encapsulant de façon auditable les hunks modifiés, les preuves (raw), le hash de base, et l'intention.
- **Invariants** : Un patch *proposé* n'est pas un patch *appliqué*. Le rendu n'applique rien. Le hachage de base (du fichier complet) est vérifié. Une path traversal entraîne son rejet.

## 4. Flux complet

1. `prompt` utilisateur
2. `IntentRouter` (qualification)
3. `ContextPlanner` (brouillon de vues)
4. `MinimalOrchestrator` (exécution du brouillon)
5. `LazyToolHarness` (extraction)
6. `ContextWindow` (stockage déterministe)
7. `ReflectionHooks` (jugement de suffisance)
8. `ContextualAgentRunner` (lancement)
9. `RuntimeHooks` (surveillance du cycle)
10. `ContextToolBridge` (l'agent natif demande plus de contexte via LLM)
11. `Agent` existant (boucle ReAct)
12. `ActionGate` (validation d'intention)
13. `PatchProposal` (formulation du correctif sans écriture)

## 5. Statut épistémique

Dans cette architecture, la nomenclature est vitale :
- **Vérité** : L'état effectif des fichiers sur le disque au moment *T*.
- **Vue** : projection de travail traçable. Elle peut être brute, structurale, extractive, lossy ou spéculative, mais doit toujours annoncer son statut épistémique.
- **Vue structurale** : Vue déterministe mais incomplète (`cvTree`, `cvSkeleton`, `cvSymbols`). Ne constitue pas un résumé LLM destructeur.
- **Résumé** : Extraction lossy (`cvLLMSummary`). Inacceptable comme seule justification d'un patch.
- **Hypothèse** : Spéculation du modèle.
- **Réflexion** : Évaluation mécanique de la qualité des Vues par rapport au but.
- **Action** : Une déclaration d'intention par l'agent (bloquée par `ActionGate` si trop précoce).
- **Patch Proposal** : Formalisation formellement contrôlée (via fingerprint de contenu) et déconnectée de son application disque.

## 6. Sécurité

Le fichier natif `src/core/security.nim` reste l'**autorité incontestée** pour le contrôle du système de fichiers (patterns d'injection shell, path traversal, forbidden paths comme `/etc` ou `.git`). 

La nouvelle couche (`ContextPolicy` et `PatchValidator`) ne duplique pas ces règles : elle ajoute un niveau d'autorisation en amont (l'outil contextuel est-il allumé ?), vérifie les fingerprints stables de contenu (hashs de provenance pour garantir la cohérence de version, sans prétendre à une sécurité cryptographique forte), et délègue l'inspection des chemins absolus à `security.nim`. Les recherches textuelles (`grep`) ne sont pas censurées tant que le chemin du fichier cible est sûr.

## 7. Sous-agents

Le système multi-agents de `nimagent_lib` vit très bien dans `src/swarm/subagent.nim` et `src/swarm/orchestrator.nim`.

La nouvelle couche contextuelle **ne réinvente pas de swarm concurrent**. À terme, un pont (SubAgentContextBridge) encapsulera un SubAgent standard en lui confiant une mission encadrée par une `ContextPolicy` stricte, une `ContextWindow` filtrée et son propre cycle de réflexion locale.

## 8. Invariants non négociables

Quiconque intervient sur cette architecture doit respecter ces contraintes absolues :
1. Une vue compressée/résumée ≠ la vérité canonique.
2. Un diff ou une sortie de tests n'autorise pas la modification ; un `cvRaw` ciblé reste exigé.
3. Un `PatchProposal` est un objet en mémoire, en aucun cas un `applyPatch` sur le disque principal.
4. Les `ExpectedTests` qualifient les tests désirés mais **ne prétendent pas qu'ils ont été exécutés avec succès** contre le patch. Un test exécuté sans patch appliqué ≠ une validation du patch.
5. Les blocages opérés par les hooks ne doivent pas être silencieux pour le LLM.
6. Les messages techniques (erreurs, blocages, policy) doivent être injectés de façon éphémère pour ne pas saturer la mémoire long-terme.
7. Ne pas recréer de `ToolRegistry`, de moteur `ReAct` autonome, ni de base `SubAgent`. Les composants existants suffisent amplement.
8. Un outil contextuel enrichit la `ContextWindow`; il ne devient pas une vérité conversationnelle implicite.

## 9. Tests associés

L'intégrité de cette chaîne est défendue par la batterie de tests suivante (vérifiée comme fonctionnelle dans le dépôt) :

- `tests/test_context_views.nim`
- `tests/test_context_window.nim`
- `tests/test_lazy_tool_harness.nim`
- `tests/test_intent_router.nim`
- `tests/test_context_planner.nim`
- `tests/test_minimal_orchestrator.nim`
- `tests/test_reflection_hooks.nim`
- `tests/test_contextual_agent_runner.nim`
- `tests/test_contextual_runtime_hooks.nim`
- `tests/test_context_tool_bridge.nim`
- `tests/test_contextual_agent_tool_flow.nim`
- `tests/test_action_gate.nim`
- `tests/test_patch_proposal.nim`
- `tests/test_patch_review.nim`
- `tests/test_patch_sandbox.nim`
- `tests/test_sandbox_patch_apply.nim`
- `tests/test_sandbox_test_runner.nim`
- `tests/test_promotion_plan.nim`
- `tests/test_promote_patch.nim`
- `tests/test_subagent_context_bridge.nim`
- `tests/test_contextual_safety_runtime.nim`
- `tests/test_contextual_runtime_e2e.nim`

## 10. Prochaines passes

Afin de progresser vers l'exécution saine de correctifs sans brûler d'étapes :

- **Passe 10** : *RÉALISÉE* (PatchReview + ExpectedTestPlan).
- **Passe 11** : *RÉALISÉE* (PatchSandbox / création du workspace temporaire par copie filesystem).
- **Passe 12** : *RÉALISÉE* (ApplyPatchInSandbox de façon atomique et isolée).
- **Passe 13** : *RÉALISÉE* (RunTestsInSandbox via policy stricte et limitation de processus).
- **Passe 14** : *RÉALISÉE* (PromotionPlan + Promotion atomique locale contrôlée vers le workspace réel).
- **Passe 15** : *RÉALISÉE* — SubAgentContextBridge basé sur `src/swarm/subagent.nim`.
  Statut : délégation locale, slice de ContextWindow, policy réduite, outils read-only par défaut ; pas de nouveau système de sous-agents.
- **Passe 16** : *RÉALISÉE* — ContextualSafety contextuel.
  Statut : façade de mission au-dessus de l’Agent, des hooks, du ToolRegistry, des SubAgents et du pipeline contextuel ; pas de promotion automatique. `csmPatchPipelineDryRun` peut produire un audit et éventuellement un PromotionPlan, mais ne doit jamais appeler `promoteSandboxPatch`.
- **Passe 17** : *RÉALISÉE* — Consolidation E2E complète de l'architecture.
  Statut : Validation du flux de l'agent, de la vue, de l'ActionGate, du PatchProposal, de la sandbox et de la promotion.
---
*Dettes techniques connues :*
- Les messages d'erreurs du runtime sont encore mal distingués de la mémoire LLM durable.
- La sémantique du `ContentHash` est préservée via un objet `ContentHash(value: string)` ; l'ajout ultérieur d'un `rangeHash` pour hacher des fragments spécifiques de fichiers lus permettra une plus fine résolution des conflits.
- 7B compilable ne vaut pas validation empirique du comportement LLM.
- PatchProposal validé ne vaut pas patch appliqué.
- La sandbox filesystem n'est pas une sandbox de sécurité OS (elle protège le workspace de l'agent, pas la machine).
- Un patch promu n'est atomique que "fichier par fichier" ; il ne s'agit pas d'une transaction globale.
- Les backups `.bak` générés par la promotion sont une dette technique à organiser (dossier dédié ou suppression).
- Les tests sandbox ne constituent pas une preuve absolue d'absence de régression.
- SubAgentContextBridge est branché, mais l’intégration E2E multi-agent complète reste à valider sur des cas d'usages pratiques complexes.
- Harmonisation du constructeur `ContentHash` : la forme canonique universelle `contentHash("...")` a été adoptée.
- **Passe 21.1** : Le MemoryContextBridge produit des indices cognitifs non-canoniques (`metadata["nonCanonical"] = "true"`, `metadata["memoryHint"] = "true"`), pas des preuves opérationnelles. Un `cvDiff` ne satisfait jamais l'exigence de raw pour `akProposePatch`.
- **ContextualSafety mémoire** : les souvenirs orientent, mais ne prouvent pas. Les modes dry-run bloquent formellement l'accès à `promoteSandboxPatch`.
