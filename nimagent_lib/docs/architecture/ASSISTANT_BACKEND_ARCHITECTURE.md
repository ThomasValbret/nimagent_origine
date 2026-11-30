# Architecture du Backend d'Intelligence (Assistant Personnel)

## 1. Objectif Produit
`nimagent_lib` vise à fournir le socle d'un **assistant personnel multi-tâche à mémoire**. 
Bien que l'assistant possède de fortes capacités d'ingénierie logicielle (édition de code, débogage), **le code/debug est une capacité spécialisée, et non l'identité centrale du système**. L'assistant est avant tout un compagnon capable de converser, planifier, synthétiser des documents, déléguer à des sous-agents, et gérer une mémoire personnelle persistante de manière hautement sécurisée.

---

## 2. Couches Principales

L'architecture s'organise autour d'un pipeline clair qui sépare la qualification de l'intention, l'exécution et l'audit :

- **IntentPriorityMatrix (`intent_priority.nim`)** : Analyse brute du prompt pour détecter l'intention principale de l'utilisateur (Memory, Debug, Planning, etc.) et lever les ambiguïtés.
- **AssistantMission (`assistant_mission.nim`)** : Structure de données fondamentale (Mission + Mode).
- **AssistantRuntimeAdapter (`assistant_runtime_adapter.nim`)** : Pont de sécurité. Convertit le mode de la mission en politique concrète (`ContextualSafetyConfig`), en limitant les outils exposés.
- **MissionWorkspace (`mission_workspace.nim`)** : "Bureau virtuel" de la mission. Trace toutes les sources, notes, décisions et rapports, garantissant que l'agent ne modifie pas le système de manière occulte.
- **ModeExecutors (`assistant_mode_executor.nim`)** : Sous-pipelines d'exécution spécialisés (ex: LLMMission, Conversation pure, etc.).
- **Memory Subsystem (`memory_write_gate.nim`, `memory_commit_adapter.nim`)** : Gestion stricte des mémorisations explicites, filtrage des secrets, et injection des connaissances non-canoniques.
- **ContextualSafetyRuntime** : Le moteur de patching, de sandboxing et d'exécution sécurisée pour la modification de code sur disque.
- **AssistantAsyncRunner (`assistant_async_runner.nim`)** : La boucle asynchrone centrale qui orchestre toutes ces couches pour une requête utilisateur.

---

## 3. Flux général d'une mission

1. `executeAssistantRunAsync` reçoit un prompt.
2. Déduction de la mission (`buildAssistantMission`) et du plan d'exécution (`buildAssistantRuntimePlan`).
3. Création du `MissionWorkspace` instancié pour la mission courante, muni des **permissions strictes** (ex: pas de `wpPatchProposal` en mode `amDocs`).
4. Si la mission le requiert (ou implicitement via les souvenirs persistants), récupération du contexte et ajout au Workspace (`wikSource`).
5. L'`AssistantModeExecutor` invoque le LLM (via `Provider`).
6. Les décisions (mémoire), les brouillons, et les rapports (sous-agents) sont consignés dans le Workspace.
7. Génération d'un `AssistantRunResult` contenant la réponse textuelle, les traces, l'audit final et le journal du Workspace.

---

## 4. Flux de Mémoire Personnelle

Lorsqu'une demande de mémorisation explicite est détectée :
1. Extraction via un LLM en tant que `MemoryCandidate`.
2. Passage par la **MemoryWriteGate** qui évalue le risque (Refus automatique pour un secret, Autorisation pour une préférence, etc.).
3. Si autorisé, le `MemoryCommitAdapter` orchestre l'insertion dans le `PersonalMemoryStore` (base persistante).
4. **Attention :** Le Gate et le Commit ne sont jamais bypassés. Même les sous-agents n'ont pas de permission d'écriture directe à la mémoire globale.

---

## 5. Flux Code/Debug Sécurisé

Lorsque la mission est qualifiée en `amDebug` ou édition de code :
1. Le runtime `ContextualSafetyRuntime` est armé avec `patchPipelineArmed = true`.
2. Le LLM propose un correctif via `PatchProposal`.
3. Validation du diff en **Sandbox** (tests, exécution isolée sans réseau/IO dangereux).
4. La **Promotion** (écriture réelle sur disque) requiert par défaut l'approbation de l'utilisateur ou de l'ActionGate (le Runner ne promeut rien unilatéralement).

---

## 6. Flux Subagents (Multi-Agents)

Le système intègre le framework `Swarm` :
1. Une mission complexe (ex: "Fais une revue critique") lève le flag `requiresSubagents`.
2. L'`AssistantAsyncRunner` invoque le `SubAgentContextBridge`.
3. Un sous-agent (Worker) est spawné avec des droits stricts (généralement en **ReadOnly** total, sans droits de mémorisation).
4. Le sous-agent rend son analyse, qui est consignée comme `wikSubAgentResult` dans le Workspace de la mission.
5. **Règle d'or :** Un sous-agent n'élargit jamais ses droits par rapport à la mission parent.

---

## 7. MissionWorkspace

C'est l'espace de travail en mémoire. Il n'écrit rien sur le système de fichiers hôte.
Ses rôles :
- Assurer la traçabilité de tout ce qui a été lu ou déduit.
- Interdire (via `WorkspacePermission`) la conception de patchs dans les modes non-techniques.
- Centraliser les audits de fin de mission (`wikAudit`).

| Mode | Permissions Types | Outils Autorisés / Comportement |
|------|-------------------|----------------------------------|
| `amConversation` | `wpWriteNote`, `wpWriteArtifact` | Dialog, simple analyse |
| `amDocs` | `wpRead`, `wpWriteNote`, `wpWriteArtifact` | Lecture documentaire (aucune modification de code) |
| `amPersonalMemory` | `wpWriteNote` | Écriture mémoire restreinte via Gate |
| `amCode` (readonly) | `wpRead`, `wpWriteNote` | Analyse statique et critique |
| `amDebug` | `wpRead`, `wpWriteNote`, `wpPatchProposal`, `wpSandbox` | Création de patch, tests isolés. Promotion protégée. |

---

## 8. Provider / ToolCallAdapter

La couche `ToolCallAdapter` fait le pont entre le `ContextualSafetyRuntime` (fonctions Nim internes) et le format standard des appels d'outils JSON attendu par les LLM (OpenAI, Anthropic, Ollama). Elle s'assure que :
- Les schémas JSON soient correctement transmis au Provider.
- Les arguments des `toolCalls` soient castés en objets typés (ex: `ActionType`).

---

## 9. Invariants de Sécurité

1. **L'assistant n'est pas un codeur par défaut.** Une demande floue n'engendre pas un pipeline de patch.
2. **Le système est Read-Only par défaut.** Si l'utilisateur n'ordonne pas de correction (mode Debug actif), les propositions de modification (`wpPatchProposal`) sont rejetées par le Workspace.
3. **Aucune persistance sauvage.** L'assistant ne peut pas lire des fichiers globaux sur l'ordinateur, il est confiné à la base de contexte de sa mission.
4. **Mémoire Sanitaire.** Les secrets utilisateur (mots de passe, tokens) sont détectés et refusés en persistance de manière déterministe (MemoryGate).

---

## 10. Limites Connues

- Les sous-agents ne gèrent pas encore de hiérarchies complexes ou de communication cross-workers asynchrone persistante (pas de Swarm réseau long-terme).
- Le backend attend une configuration d'intégration pour exécuter une boucle conversationnelle infinie ("Daemon"). Actuellement, la mémoire vive des conversations doit être réinjectée par appel externe.

---

## 11. Évolutions Récentes (jusqu'à Passe 88)

L'architecture a considérablement évolué pour soutenir la notion de **Projet** et d'**Autonomie Contrôlée** :

- **ProjectWorkspace & Policy (`project_workspace.nim`, `project_workspace_policy.nim`)** : Définit une frontière sécurisée (chroot virtuel) pour les actions liées au projet. Maintient la fraîcheur via le **ProjectContextCache** (invalidation basée sur hash SHA1).
- **Project RAG Layer (`project_rag_index.nim`)** : Couche sémantique permettant de fragmenter et de chercher du code ou de la documentation pertinente sans saturer la fenêtre de contexte (`ContextWindow`). Protégé contre l'exfiltration via une politique stricte.
- **MissionPlan & Executor (`mission_plan_executor.nim`)** : Le cœur de l'autonomie. L'agent ne s'exécute plus en "One-Shot" mais suit un `MissionPlan` découpé en étapes (`PlanStep`). Le `MissionPlanExecutor` exécute l'agent itérativement jusqu'à blocage, complétion, ou demande d'approbation.
- **MissionLoop (`mission_loop.nim`)** : Le moteur autonome (`E2E Acceptance`). Il boucle sur l'executor, met à jour le contexte en temps réel et gère l'arrêt (`MissionLoopStopReason`) en appliquant strictement les contraintes Zero-Trust (ex: rejet de la promotion auto, isolement HTTP).
- **Approval Checkpoints (`approval_checkpoint.nim`)** : Porte d'approbation cryptographique interrompant la boucle asynchrone lorsque le `ActionGate` ou la `FinalPromotionGate` exige un consentement humain (HITL).
- **Daemon & Session Manager (`assistant_http_server.nim`, `assistant_session_manager.nim`)** : Un démon persistant qui gère plusieurs sessions parallèles, conservant leurs propres `ConversationHistory` et `MissionWorkspace`, et répondant à une API HTTP REST.

---

## 12. Prochaines Étapes

- Finalisation de l'intégration Live Provider (LM Studio, OpenAI, etc.) dans la boucle d'Acceptance E2E.
- Déploiement d'un client riche Front-end pour exploiter le Démon HTTP.
- Consolidation de l'observabilité et exports de logs de missions.
