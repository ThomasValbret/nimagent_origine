# État des modules — nimagent

> Tableau de bord de maturité par module. Mis à jour manuellement lors des audits.

| Module | Fichier(s) clé | Statut | Notes |
|--------|----------------|--------|-------|
| **Facade** | `src/nimagent.nim` | ✅ Stable | Point d’entrée public ; exporte tout |
| **Agent** | `src/agent.nim` | ✅ Stable | Cœur ReAct, hooks, config, profils |
| **Messages** | `src/messages.nim` | ✅ Stable | Types unifiés ; source de vérité |
| **Config** | `src/config.nim` | ✅ Stable | Env vars uniquement ; pas de vault |
| **Core (shims)** | `src/core/types.nim`, `core/engine.nim` | ✅ Stable | Compatibilité rétroactive |
| **Core Security** | `src/core/security.nim` | 🟡 Alpha | Blacklist basique ; besoin de hardening |
| **Providers / Base** | `src/providers/base.nim` | ✅ Stable | Abstraction propre avec introspection |
| **Providers / OpenAI** | `src/providers/openai_compatible.nim` | ✅ Stable | Pas de retry/timeout intégré |
| **Providers / Anthropic** | `src/providers/anthropic.nim` | 🟡 Alpha | À vérifier (non audité en détail) |
| **Providers / Ollama** | `src/providers/ollama.nim` | 🟡 Alpha | À vérifier (non audité en détail) |
| **Providers / Gemini** | `src/providers/gemini.nim` | 🟡 Alpha | À vérifier (non audité en détail) |
| **Providers / LMStudio** | `src/providers/lmstudio.nim` | 🟡 Alpha | À vérifier (non audité en détail) |
| **Providers / llama.cpp** | `src/providers/llamacpp.nim` | 🟡 Alpha | À vérifier (non audité en détail) |
| **Memory / Basic** | `src/memory/basic_memory.nim` | ✅ Stable | Sliding window, persistance JSON |
| **Memory / Vector** | `src/memory/vector.nim` | 🟡 Alpha | InMemoryStore uniquement ; pas de DB externe |
| **Memory / Episodic** | `src/memory/episodic.nim` | 🟡 Alpha | Structure OK, pas de consolidation automatique |
| **Memory / Semantic** | `src/memory/semantic.nim` | 🟡 Alpha | Graphe de concepts ; spreading activation |
| **Memory / Working** | `src/memory/working.nim` | 🟡 Alpha | Slots attentionnels |
| **Memory / Procedural** | `src/memory/procedural.nim` | 🟡 Alpha | Apprentissage de routines |
| **Memory / Prospective** | `src/memory/prospective.nim` | 🟡 Alpha | Intentions futures |
| **Memory / Letta** | `src/memory/letta.nim` | 🟡 Alpha | MemGPT-like ; auto-édition mémoire |
| **Memory / M6** | `src/memory/m6_memory.nim` | 🟡 Alpha | Orchestrateur multi-mémoires |
| **Tools / Registry** | `src/tools/registry.nim` | ✅ Stable | Macro `llmTool` ; typage `ToolResult` ; génération JSON Schema |
| **Tools / Permissions** | `src/tools/permissions.nim` | ✅ Stable | Flags de sécurité par outil |
| **Tools / Builtins** | `src/tools/builtin.nim` | ✅ Stable | Calculator, Time, Workspace, WebSearch, OCR, Browser Automation, Obsidian, DocReader, Voice, Audio, Gmail, MissionTool. |
| **Swarm / Bus** | `src/swarm/bus.nim` | 🟡 Alpha | Pub/sub interne |
| **Swarm / Orchestrator** | `src/swarm/orchestrator.nim` | 🟡 Alpha | Gestion file de tâches, rôles, autoscale |
| **Swarm / SubAgent** | `src/swarm/subagent.nim` | 🟡 Alpha | Agent léger délégué |
| **Swarm / Rights** | `src/swarm/rights.nim` | 🟡 Alpha | Profils de droits par rôle |
| **Swarm / Roles** | `src/prompts/roles/*.nim` | 🟡 Alpha | Prompts et identités cognitives spécialisées |
| **Harness / Types** | `src/cognitive_harness/harness_types.nim` | 🟡 Alpha | Types M1-M7 + V1-V5 bien structurés |
| **Harness / Orchestrator** | `src/cognitive_harness/orchestrator.nim` | 🟡 Alpha | Cycle cognitif ; buffers pré-alloués ; logique ML heuristique |
| **Harness / Integration** | `src/cognitive_harness/integration.nim` | 🟡 Alpha | Remplace les hooks de l’agent ; risque de conflits |
| **Harness / M1-M7** | `src/cognitive_harness/m1_router.nim` … `m9_telemetry.nim` | 🟡 Alpha | Modules individuels non audités en détail |
| **Cognitive / Appliance** | `src/reflexive/appliance.nim` | 🟡 Alpha | Décomposition heuristique (mots-clés) |
| **Cognitive / Reflection** | `src/reflexive/reflection.nim` | 🟡 Alpha | Génération de réflexions textuelles |
| **Cognitive / SecurityCheck** | `src/reflexive/security_check.nim` | 🟡 Alpha | Réflexion LLM avant action |
| **Runtime / Errors** | `src/runtime/errors.nim` | ✅ Stable | `AppError`, `wrapException` |
| **Runtime / Trace** | `src/runtime/trace.nim` | 🟡 Alpha | Traçage ; non audité en détail |
| **Runtime / Hooks** | `src/runtime/hooks.nim` | 🟡 Alpha | Non audité en détail |
| **Validation / JSON Schema** | `src/validation/json_schema.nim` | ✅ Stable | Sous-ensemble suffisant pour outils |
| **Security / Quantum** | `src/security/quantum_crypto.nim` | ❌ **Stub / Unsafe** | Génération pseudo-aléatoire ; **NE PAS UTILISER** |
| **Network / Server** | `src/network/server.nim` | ❌ **Stub** | Types uniquement ; implémentation vide |
| **UI / Human Interface** | `src/ui/human_interface.nim` | ❌ **Stub** | Boucle CLI basique ; pas connectée au harness |
| **Utils / Compat** | `src/utils/async_compat.nim`, `json_compat.nim`, `http_compat.nim` | ✅ Stable | Couches de compatibilité chronos/asyncdispatch |

## Légende

- ✅ **Stable** — API et implémentation cohérentes, utilisables en production avec précautions standard.
- 🟡 **Alpha** — Structure OK, mais logique partielle, manque de tests, ou API susceptible d’évoluer.
- ❌ **Stub / Unsafe** — Non fonctionnel ou dangereux si utilisé tel quel.

## Actions recommandées

1. Stabiliser les providers avec des tests d’intégration (mock HTTP).
2. Remplacer ou marquer clairement `quantum_crypto.nim` et `network/server.nim`.
3. Écrire des tests unitaires pour `tools/registry.nim`, `memory/basic_memory.nim`, `runtime/errors.nim`.
4. Documenter les dépendances entre hooks (ordre d’activation Swarm → Letta → Harness → Sécurité).
