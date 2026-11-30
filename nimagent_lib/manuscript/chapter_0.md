# MANUEL COMPLET DE NIMAGENT

## BÂTISSONS DES ESPRITS COMPILÉS

*Un guide exhaustif, didactique et progressif pour comprendre, utiliser et améliorer la bibliothèque nimagent — 68 chapitres, 75 000+ mots, basé sur le code source réel.*

---

## TABLE DES MATIÈRES DÉTAILLÉE

### Partie 0 — Prérequis Nim (chapitres 1–5)

Si vous ne connaissez pas Nim, commencez ici.

| Chapitre | Sujet | Fichier source |
|---|---|---|
| **Chapitre 1** | Introduction à Nim pour les agents LLM | — |
| **Chapitre 2** | Syntaxe de base : variables, types et contrôle de flux | — |
| **Chapitre 3** | Procédures, objets et types composés | — |
| **Chapitre 4** | Templates, macros et métaprogrammation | `src/tools/macros.nim` |
| **Chapitre 5** | Async/await, Futures et JSON en Nim | `src/utils/async_compat.nim` |

### Partie I — Fondamentaux et cycle de vie (chapitres 6–15)

| Chapitre | Sujet | Fichier source |
|---|---|---|
| **Chapitre 6** | Introduction à nimagent | `src/nimagent.nim` |
| **Chapitre 7** | Installation et premiers pas | `nimagent_lib.nimble` |
| **Chapitre 8** | Messages : le langage des agents | `src/messages.nim` |
| **Chapitre 9** | Configuration : clés et connexions | `src/config.nim`, `src/agent.nim` |
| **Chapitre 10** | L'Agent : le cœur de nimagent — cycle ReAct | `src/agent.nim` |
| **Chapitre 11** | Hooks : instrumenter le cycle de vie | `src/runtime/hooks.nim` |
| **Chapitre 12** | Le cycle de vie complet d'un agent | `src/memory/basic_memory.nim` |
| **Chapitre 13** | Providers : connecter aux modèles | `src/providers/base.nim`, `src/providers/ollama.nim` |
| **Chapitre 14** | Fonctionnement interne des fournisseurs | `src/providers/base.nim`, `src/providers/ollama.nim` |
| **Chapitre 15** | Mémoire basique : MemoryHistory | `src/memory/basic_memory.nim` |

### Partie II — Mémoire avancée (chapitres 16–22)

| Chapitre | Sujet | Fichier source |
|---|---|---|
| **Chapitre 16** | Mémoire vectorielle : recherche sémantique | `src/memory/vector.nim` |
| **Chapitre 17** | Mémoire épisodique : souvenirs d'expériences | `src/memory/episodic.nim` |
| **Chapitre 18** | Mémoire sémantique : réseau de concepts | `src/memory/semantic.nim` |
| **Chapitre 19** | Mémoire de travail : le focus attentionnel | `src/memory/working.nim` |
| **Chapitre 20** | Mémoire procédurale : savoir-faire | `src/memory/procedural.nim` |
| **Chapitre 21** | Mémoire prospective : intentions futures | `src/memory/prospective.nim` |
| **Chapitre 22** | Mémoire Letta : l'agent qui s'édite lui-même | `src/memory/letta.nim` |

### Partie III — Outils et essaim (chapitres 23–34)

| Chapitre | Sujet | Fichier source |
|---|---|---|
| **Chapitre 23** | Système M6 : l'orchestrateur de mémoires | `src/memory/m6_memory.nim` |
| **Chapitre 24** | Registre d'outils — le cerveau exécutif | `src/tools/registry.nim` |
| **Chapitre 25** | Le macro llmTool — magie de la génération | `src/tools/registry.nim` |
| **Chapitre 26** | Permissions : le modèle de sécurité | `src/tools/permissions.nim` |
| **Chapitre 27** | Outils intégrés — Calculator, Echo, Time, Workspace | `src/tools/builtin/` |
| **Chapitre 28** | EventBus : le système nerveux du swarm | `src/swarm/bus.nim` |
| **Chapitre 29** | SwarmActor : l'agent comme acteur | `src/swarm/actor.nim` |
| **Chapitre 30** | Human-in-the-Loop : l'humain dans la boucle | `src/swarm/human_in_the_loop.nim` |
| **Chapitre 31** | SwarmNode : unité souveraine de l'essaim | `src/swarm/node.nim` |
| **Chapitre 32** | Patterns d'essaim : idées stimulantes | `src/swarm/node.nim` |
| **Chapitre 33** | Skills : injecter l'expertise dans l'agent | `src/skills/skill_manager.nim` |
| **Chapitre 34** | Tracing et gestion d'erreurs | `src/runtime/trace.nim`, `src/runtime/errors.nim` |

### Partie IV — Sécurité, réseau et tracing (chapitres 35–42)

| Chapitre | Sujet | Fichier source |
|---|---|---|
| **Chapitre 35** | Sécurité et cryptographie — PQC | `src/security/quantum_crypto.nim` |
| **Chapitre 36** | Le Harness : architecture cognitive artificielle | `src/harness/harness_types.nim`, `src/harness/orchestrator.nim` |
| **Chapitre 37** | SemanticPointers : penser en vecteurs | `src/harness/m16_semantic_pointers.nim` |
| **Chapitre 38** | Dashboard et telemetry temps réel | `src/network/dashboard.nim` |
| **Chapitre 39** | Advanced Harness — inférence active en profondeur | `src/harness/m1_router.nim`, `src/harness/m2_state.nim`, `src/harness/m3_gate.nim` |
| **Chapitre 40** | Swarm patterns : de la théorie à la production | `src/swarm/node.nim` |
| **Chapitre 41** | Testing et benchmarking | `tests/` |
| **Chapitre 42** | Network architecture — server, messaging, distributed swarm | `src/network/` |

### Partie V — Modules avancés (chapitres 43–68)

| Chapitre | Sujet | Fichier source |
|---|---|---|
| **Chapitre 43** | Validation JSON Schema des arguments d'outils | `src/validation/json_schema.nim` |
| **Chapitre 44** | Résilience HTTP : retry, circuit breaker, dedup | `src/resilience/http_client.nim` |
| **Chapitre 45** | Action Validation : sécurité anti-bypass | `src/harness/action_validator.nim` |
| **Chapitre 46** | Télémétrie M9 : observation bas niveau | `src/harness/m9_telemetry.nim` |
| **Chapitre 47** | État du Monde M17 : graphe de connaissances + RNN hybride | `src/harness/m17_world_state.nim` |
| **Chapitre 48** | Crypto cognitif : chiffrement adaptatif | `src/harness/cognitive_crypto.nim` |
| **Chapitre 49** | Télémétrie M14 : surveillance du harness | `src/harness/m14_telemetry.nim` |
| **Chapitre 50** | M8 Coordination Swarm : consensus distribué | `src/harness/m8_swarm.nim` |
| **Chapitre 51** | M4/M5 : Arrêt d'urgence et apprentissage par renforcement | `src/harness/m4_stop.nim`, `src/harness/m5_learning.nim` |
| **Chapitre 52** | Réseau Swarm : routage mesh multi-agents | `src/network/swarm.nim` |
| **Chapitre 53** | Kyber Crypto : chiffrement post-quantique | `src/harness/kyber_crypto.nim` |
| **Chapitre 54** | Implémentations de providers : Anthropic, Gemini, Llama.cpp, LM Studio, OpenAI | `src/providers/` |
| **Chapitre 55** | Couche HTTP compatible : Chronos et asyncdispatch | `src/utils/http_compat.nim` |
| **Chapitre 56** | Harness Dashboard : cockpit HTTP intégré | `src/harness/dashboard.nim` |
| **Chapitre 57** | Invariants de sécurité : veto adaptatif | `src/harness/safety_invariants.nim` |
| **Chapitre 58** | Compatibilité cross-cutting : Async, JSON, erreurs et logs | `src/utils/async_compat.nim`, `src/utils/json_compat.nim` |
| **Chapitre 59** | Index des modules source | — |
| **Chapitre 60** | Glossaire technique | — |
| **Chapitre 61** | Quick Reference Card | — |
| **Chapitre 62** | Démarrage en 5 minutes | — |
| **Chapitre 63** | Troubleshooting FAQ | — |
| **Chapitre 64** | Vue d'ensemble architecturale | — |
| **Chapitre 65** | Migration depuis Python et LangChain | — |
| **Chapitre 66** | Déploiement et production | — |
| **Chapitre 67** | Guide de test | — |
| **Chapitre 68** | Feuille de route et directions futures | — |

---

## COMMENT LIRE CE MANUEL

| Profil | Parcours recommandé |
|---|---|
| **Débutant en Nim** | Partie 0 (ch. 1–5) → Partie I (ch. 6–15) |
| **Connaisseur de Nim** | Partie I (ch. 6–15) directement |
| **Développeur d'agents** | Partie I–III (ch. 6–34) selon vos besoins |
| **Ops / Production** | Partie IV (ch. 35–42) pour le déploiement |
| **Chercheur en IA** | Partie IV–V (ch. 36–50) pour l'architecture cognitive, ch. 51–53 pour l'apprentissage, réseau et crypto |

---

*Chaque chapitre contient trois niveaux :*
- *🎓 Guide du débutant* — Concepts et exemples progressifs
- *🔧 Référence du développeur* — Signatures, API, patterns d'utilisation
- *🔬 Expert Corner* — Code source réel, design rationale, idées futures

*Les sections « Idées d'amélioration » indiquent des fonctionnalités non encore implémentées dans la bibliothèque, proposées comme contributions ouvertes.*
