# Architecture technique de nimagent

> Vue d’ensemble des flux de données et des responsabilités de chaque module, actualisée jusqu'à la Passe 88 (MissionLoop & Assistant).

## Diagramme global

```
┌─────────────────────────────────────────────────────────────┐
│                   UTILISATEUR / INTERFACE                    │
│   (Daemon HTTP / TUI / CLI / Front-end local)                │
└─────────────────────┬───────────────────────────────────────┘
                      │ createSession() / runMissionLoop()
                      ▼
┌─────────────────────────────────────────────────────────────┐
│                 ASSISTANT RUNTIME (assistant/*)              │
│ - AssistantDaemon : orchestration, sessions, config          │
│ - MissionLoop : exécution autonome itérative (E2E)           │
│ - AssistantPlanner : décomposition des tâches (MissionPlan)  │
│ - ProjectWorkspace : frontière de sécurité (chroot)          │
│ - MissionWorkspace : journalisation in-memory des actions    │
│ - ApprovalCheckpoint : arrêts de sécurité HITL               │
└──────┬────────────────────┬─────────────────┬─────────────────┘
       │                    │                 │                 │
       ▼                    ▼                 ▼                 ▼
┌──────────────┐  ┌─────────────────┐  ┌────────────────┐  ┌───────────────┐
│   PROVIDER   │  │     MEMORY      │  │ CONTEXTUAL     │  │    SWARM      │
│(providers/*) │  │  (memory/*)     │  │ SAFETY RUNTIME │  │   (swarm/*)   │
│ - OpenAI     │  │ - PersonalStore │  │ (sandboxing)   │  │ - Profiles    │
│ - Anthropic  │  │ - VectorStore   │  │ - Patch/Review │  │ - Subagents   │
│ - Ollama     │  │ - Episodic      │  │ - Promotion    │  │ - Workers     │
│ - LMStudio   │  │ - CandidateGate │  │ - Tools        │  │               │
└──────────────┘  └─────────────────┘  └────────────────┘  └───────────────┘
```

## Responsabilités par module

| Couche | Rôle | Composants clés |
|--------|------|-----------------|
| **Assistant (MissionLoop)** | Cœur de l'autonomie et de la sécurité applicative. Il définit les intentions, décompose les plans, isole le contexte de travail et boucle jusqu'à accomplissement ou besoin d'approbation. | `assistant_daemon.nim`, `mission_loop.nim`, `mission_plan_executor.nim`, `mission_workspace.nim`, `project_workspace.nim` |
| **Contextual Safety Runtime** | Le sous-système critique pour l'édition de code et les outils risqués. Assure le sandboxing, l'évaluation des diffs, les exécutions de tests isolés, et la promotion des patchs. | `contextual_safety_runtime.nim`, `patch/patch_sandbox.nim`, `context/lazy_tool_harness.nim`, `patch/promote_patch.nim` |
| **Agent / Core** | Boucle ReAct bas niveau, définitions des outils primitifs, gestion des erreurs et traces d'exécution. | `agent.nim`, `core/security.nim`, `tools/registry.nim` |
| **Memory** | Stockage persistant et court-terme (sémantique, procédural). Intègre la porte d'écriture mémoire (Write Gate) protégeant contre la fuite de secrets ou la pollution du contexte. | `memory/personal_memory_store.nim`, `memory/memory_write_gate.nim`, `memory/context_provider.nim` |
| **Providers** | Adaptateurs pour les modèles LLM. Inclut la gestion polymorphe des appels d'outils et le support des encastrements (embeddings). | `providers/base.nim`, `providers/tool_call_adapter.nim`, `providers/openai_compatible.nim` |
| **Swarm** | Délégation et orchestration multi-agents. Les sous-agents opèrent avec des `SwarmProfiles` stricts (ex: read-only) pour garantir l'absence d'escalade de privilèges. | `assistant/swarm_profiles.nim`, `swarm/subagent.nim` |
| **Web / Gateway** | Serveur HTTP asynchrone exposant les fonctions du daemon à un client local ou distant. | `assistant/assistant_http_server.nim` |

## Flux d'Exécution Complet (Exemple : Résolution de Bug)

1. **Réception** : L'utilisateur signale un bug via le Daemon HTTP. L'API déclenche `runMissionLoop`.
2. **Planification** : `AssistantPlanner` génère un `MissionPlan` découpé en étapes.
3. **Ingestion & Contexte** : Le `ProjectWorkspace` indexe le code et utilise le `ProjectRagIndex` ou le `ProjectContextCache` pour fournir une vue pertinente au LLM.
4. **Exécution ReAct (Contextual Safety Runtime)** :
   - Le LLM utilise des outils sécurisés (`LazyToolHarness`).
   - S'il propose un correctif, un `PatchProposal` est généré.
5. **Validation & Sandbox** : Le correctif est appliqué dans un environnement de test confiné (`PatchSandbox`). Des tests unitaires isolés valident le patch.
6. **Approbation** : La boucle s'arrête (`ApprovalCheckpoint`) et attend la validation humaine avant la `FinalPromotionGate`.
7. **Promotion** : Une fois approuvé, le patch modifie réellement le disque de l'utilisateur de façon atomique et auditée.

## Points d’attention de l'Architecture Zero-Trust

- **Pas d'accès illimité** : Le LLM n'a pas accès à un terminal libre. Tous les accès (recherche, modification) passent par des outils déterministes contrôlés par le `ContextualSafetyRuntime`.
- **Mémorisation explicite contrôlée** : L'agent ne sauve rien "en secret". Tout passe par le `MemoryWriteGate` qui filtre les PII (données sensibles) et limite la verbosité.
- **Harnais Cognitif Unifié (M1-M8)** : Le harnais cognitif est entièrement unifié et s'appuie exclusivement sur les modules avancés récurrents profonds : `m1_precision_router` pour le routage de précision, `m2_reservoir` (Echo State Network) pour l'état latent récurrent, `m3_policy_competition` pour la compétition de politiques candidates, `m4_interrupt_system` pour les blocages d'urgence M4, `m5_continuous` pour l'apprentissage temporel TD-lambda, `m7_meta` pour le méta-contrôle heuristique et `m8_consensus` pour le consensus Swarm avec transport réseau réel chiffré en AES-256 et signé via HMAC-SHA256.
- **Couche Cryptographique Robuste** : Toutes les opérations sensibles (checkpoints et communications Swarm) sont chiffrées (AES-256-CTR/GCM), authentifiées/signées (HMAC-SHA256) et prêtes pour la cryptographie post-quantique (Kyber768 KEM), validées par une suite dédiée `test_crypto.nim`.


