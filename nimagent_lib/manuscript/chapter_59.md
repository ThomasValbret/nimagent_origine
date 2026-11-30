# Chapter 59 – Index des modules source

## 🎓 Guide du débutant

Ce chapitre est un **index de navigation** : il liste tous les fichiers source du projet `nimagent_lib` et renvoie vers le chapitre correspondant du manuel.

### Comment utiliser cet index ?

| Situation | Action |
|---|---|
| Vous trouvez un fichier `.nim` et voulez le comprendre | Cherchez le nom dans le tableau ci-dessous |
| Vous cherchez le code source d'un concept | Consultez le chapitre indiqué |
| Vous voulez savoir si un module est documenté | Vérifiez sa présence dans le tableau |

---

## 🔧 Index par répertoire

### `src/` — Racine

| Fichier | Description | Chapitre |
|---|---|---|
| `agent.nim` | Cycle ReAct, Agent, run(), initAgent() | **10** |
| `config.nim` | Clés API, AgentConfig | **9** |
| `messages.nim` | Message, ToolCall, Role | **8** |
| `nimagent.nim` | Point d'entrée, import principal | **6** |

### `src/core/` — Types fondamentaux

| Fichier | Description | Chapitre |
|---|---|---|
| `core/types.nim` | Types fondamentaux partagés | Couvert dans **8, 9** |
| `core/engine.nim` | Moteur d'exécution (stub) | Couvert dans **6** |

### `src/memory/` — Système de mémoires

| Fichier | Description | Chapitre |
|---|---|---|
| `memory/basic_memory.nim` | MemoryHistory, sliding window | **15** |
| `memory/vector.nim` | RAG, cosineSimilarity, InMemoryStore | **16** |
| `memory/episodic.nim` | Souvenirs autobiographiques | **17** |
| `memory/semantic.nim` | Graphe de concepts, spread activation | **18** |
| `memory/working.nim` | Focus attentionnel, 7±2 slots | **19** |
| `memory/procedural.nim` | Skill levels, Dreyfus | **20** |
| `memory/prospective.nim` | Intentions futures, déclencheurs | **21** |
| `memory/letta.nim` | Auto-édition via outils LLM | **22** |
| `memory/m6_memory.nim` | Orchestrateur de mémoires | **23** |

### `src/providers/` — Fournisseurs LLM

| Fichier | Description | Chapitre |
|---|---|---|
| `providers/base.nim` | LLMProvider abstrait, architecture polymorphe | **13, 14** |
| `providers/ollama.nim` | Fournisseur local Ollama | **13, 14** |
| `providers/openai_compatible.nim` | OpenAI, GPT-3.5/4 | **54** |
| `providers/anthropic.nim` | Claude 3 | **54** |
| `providers/gemini.nim` | Google Gemini | **54** |
| `providers/llamacpp.nim` | Serveur local llama.cpp | **54** |
| `providers/lmstudio.nim` | LM Studio, port 1234 | **54** |

### `src/tools/` — Outils et macros

| Fichier | Description | Chapitre |
|---|---|---|
| `tools/registry.nim` | ToolRegistry, callTool | **24** |
| `tools/macros.nim` | Macro llmTool, génération de schéma JSON | **25** |
| `tools/permissions.nim` | Modèle de sécurité par niveaux | **26** |
| `tools/builtin/calculator.nim` | Outil calculatrice | **27** |
| `tools/builtin/echo.nim` | Outil echo | **27** |
| `tools/builtin/time.nim` | Outil date/heure | **27** |
| `tools/builtin/workspace.nim` | Outil workspace | **27** |
| `tools/builtin.nim` | Import collectif des outils intégrés | **27** |

### `src/swarm/` — Système d'essaim

| Fichier | Description | Chapitre |
|---|---|---|
| `swarm/bus.nim` | EventBus pub/sub asynchrone | **28** |
| `swarm/actor.nim` | SwarmActor, wrapper Agent+Bus | **29** |
| `swarm/human_in_the_loop.nim` | Suspension pour validation humaine | **30** |
| `swarm/node.nim` | SwarmNode, gossip, heartbeat | **31, 32, 40** |

### `src/skills/` — Compétences

| Fichier | Description | Chapitre |
|---|---|---|
| `skills/skill_manager.nim` | Injection de compétences Markdown | **33** |

### `src/runtime/` — Cycle de vie et tracing

| Fichier | Description | Chapitre |
|---|---|---|
| `runtime/hooks.nim` | beforeInference, afterToolCall | **11** |
| `runtime/trace.nim` | traceInfo, événements structurés | **34** |
| `runtime/errors.nim` | AppError, catchAsync, ErrorKind | **34** |

### `src/security/` — Cryptographie

| Fichier | Description | Chapitre |
|---|---|---|
| `security/quantum_crypto.nim` | PQC, ML-KEM, ML-DSA, SPHINCS+ | **35** |

### `src/network/` — Réseau et distributed

| Fichier | Description | Chapitre |
|---|---|---|
| `network/dashboard.nim` | Dashboard HTTP, /status, /health | **38** |
| `network/messaging.nim` | TCP+JSON+AES, protocole swarm | **42** |
| `network/server.nim` | Serveur TCP chiffré | **42** |
| `network/swarm.nim` | Réseau mesh multi-agents | **52** |

### `src/validation/` — Validation

| Fichier | Description | Chapitre |
|---|---|---|
| `validation/json_schema.nim` | Validation JSON Schema des arguments | **43** |

### `src/resilience/` — Résilience

| Fichier | Description | Chapitre |
|---|---|---|
| `resilience/http_client.nim` | Retry, circuit breaker, dedup | **44** |

### `src/harness/` — Architecture cognitive M1–M17

| Fichier | Description | Chapitre |
|---|---|---|
| `harness/harness_types.nim` | Types fondamentaux du harness | **36** |
| `harness/orchestrator.nim` | CognitiveCycle, HarnessOrchestrator | **36** |
| `harness/m1_router.nim` | Routeur de précision M1 | **39** |
| `harness/m2_state.nim` | Réservoir écho M2 | **39** |
| `harness/m3_gate.nim` | Compétition de politiques M3 | **39** |
| `harness/m4_stop.nim` | Frein cognitif M4 | **51** |
| `harness/m5_learning.nim` | Apprentissage TD M5 | **51** |
| `harness/m8_swarm.nim` | Coordination swarm M8 | **50** |
| `harness/m9_telemetry.nim` | Télémétrie TCP M9 | **46** |
| `harness/m14_telemetry.nim` | Surveillance UDP M14 | **49** |
| `harness/m16_semantic_pointers.nim` | HRR, binding, superposition M16 | **37** |
| `harness/m17_world_state.nim` | Graphe de connaissances + RNN M17 | **47** |
| `harness/kyber_crypto.nim` | Chiffrement post-quantique | **53** |
| `harness/cognitive_crypto.nim` | Crypto adaptatif piloté par V1–V5 | **48** |
| `harness/action_validator.nim` | Validation anti-bypass | **45** |
| `harness/safety_invariants.nim` | Veto adaptatif | **57** |
| `harness/dashboard.nim` | Cockpit HTTP intégré | **56** |

### `src/utils/` — Utilitaires cross-cutting

| Fichier | Description | Chapitre |
|---|---|---|
| `utils/async_compat.nim` | Couche async (Chronos/asyncdispatch) | **58** |
| `utils/json_compat.nim` | Couche JSON (std/json/jsony) | **58** |
| `utils/error_handling.nim` | Gestion d'erreurs uniforme | **58** |
| `utils/logger.nim` | Logs et traces | **58** |
| `utils/http_compat.nim` | Couche HTTP (Chronos/asyncdispatch) | **55** |

---

## 🔬 Modules non documentés individuellement

Les fichiers suivants existent dans la base de code mais sont des **stubs**, **shims**, ou **modules très spécialisés** (< 40 lignes) qui n'ont pas de chapitre dédié. Ils sont couverts conceptuellement par les chapitres de leur module parent :

| Fichier | Module parent | Raison |
|---|---|---|
| `harness/m4_bypass_corpus.nim` | M4 (Ch. 51) | Corpus de tests M4 |
| `harness/m4_bypass_runner.nim` | M4 (Ch. 51) | Runner de tests M4 |
| `harness/dashboard_pro.nim` | Dashboard (Ch. 56) | Variante pro (stub) |
| `harness/episodic_memory.nim` | Mémoire (Ch. 17) | Interface épisodique |
| `harness/semantic_memory.nim` | Mémoire (Ch. 18) | Interface sémantique |
| `harness/policy_gate.nim` | M3 (Ch. 39) | Gate de politique abstraite |
| `harness/precision_router.nim` | M1 (Ch. 39) | Routeur de priorité |
| `harness/hard_stop.nim` | M4 (Ch. 51) | Stop dur |
| `harness/state_dynamics.nim` | M2 (Ch. 39) | Dynamique d'état |
| `harness/meta_control.nim` | M7 (Ch. 36) | Contrôle méta |
| `harness/learning_valuation.nim` | M5 (Ch. 51) | Évaluation apprentissage |
| `harness/runtime_conversation.nim` | Conversations | Gestion runtime (stub) |
| `harness/context_builder.nim` | M2 (Ch. 39) | Builder de contexte |
| `harness/contradiction_detector.nim` | M2 (Ch. 39) | Détection incohérences |
| `harness/internal_regulation.nim` | M4 (Ch. 51) | Régulation interne |
| `harness/task_model_store.nim` | Mémoire | Store de tâches |
| `harness/epistemic_policy.nim` | M7 (Ch. 36) | Politique épistémique |
| `harness/memory_binding_replay.nim` | Mémoire | Replay binding |
| `harness/preference_constraint_model.nim` | M7 (Ch. 36) | Contraintes préférences |
| `harness/uncertainty_estimator.nim` | M2 (Ch. 39) | Estimateur d'incertitude |
| `harness/encryption.nim` | Sécurité (Ch. 35) | Chiffrement interne |
| `harness/evaluation_harness.nim` | Evaluation | Évaluation (stub) |
| `Eve.nim` | Agent | Agent expérimental (stub, 34 lignes) |
| `llm/provider.nim` | Providers | Interface provider (stub, 5 lignes) |
| `utils/compat/server_compat.nim` | Compatibilité | Shim serveur (stub, 7 lignes) |
| `utils/compat/json_compat.nim` | Compatibilité | Alias de `utils/json_compat.nim` (stub, 5 lignes) |
| `utils/compat/async_compat.nim` | Compatibilité | Alias de `utils/async_compat.nim` (stub, 5 lignes) |
| `agentHELIA2.nim` | Agent | Fichier vide (0 ligne, placeholder) |

---

*Ce chapitre est le dernier de la Partie V et de ce manuel. Il sert de carte de navigation pour passer du code source aux explications détaillées.*

---

*Voir aussi : Chapitre 0 (Table des matières), Chapitre 6 (Introduction).*