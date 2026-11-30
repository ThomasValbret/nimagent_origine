---
id: INDEX
type: index
last_updated: "2026-05-14"
---
# Codebase Wiki — nimagent SDK

> Base de connaissances enrichie pour le SDK nimagent. Dernière mise à jour : 2026-05-14.

## Entités (Modules)
- [[agent]] — Moteur ReAct détaillé, hooks, compaction configurable, cfgProvider/cfgModel, tokenCounter
- [[core]] — Types fondamentaux, shims, validation sécurité (SecurityLevel, GenericValidator)
- [[cognitive]] — Décomposition hybride (dsAuto/DecomposePolicy), réflexion, swarm
- [[harness]] — Harnais cognitif M1-M7 + M16 SPA (⚠️ prototype)
- [[llm]] — Types conversationnels
- [[logs]] — Logging
- [[memory]] — M6 hiérarchie, sliding window orphan prevention, Letta, RAG
- [[nimagent]] — Façade SDK, patterns construction
- [[providers]] — Connecteurs LLM polymorphes, runtime config, introspection
- [[runtime]] — Erreurs unifiées, tracing, hooks types
- [[security]] — Validation Phase 1, modèle dual, crypto placeholder/Kyber
- [[skills]] — Gestionnaire de skills extensibles
- [[swarm]] — Multi-agents, orchestrateur, bus
- [[tools]] — Macro llmTool (enum/Option support), permissions, builtins
- [[utils]] — Compatibilité async/json/http, token counter
- [[validation]] — JSON Schema subset validation

## Concepts clés
- [[react_cycle]] — Cycle ReAct : machine à états, transitions, maxSteps, erreurs
- [[hooks_system]] — Hooks AOP-style, chaînage, ordre d'activation
- [[agent_patterns]] — 6 patterns de construction d'agents
- [[m6_memory]] — Hiérarchie mémoire M6
- [[letta_memory]] — Auto-édition mémoire
- [[m1m7_harness]] — Cycle cognitif M1-M7
- [[m16_spa]] — Semantic Pointer Architecture
- [[swarm_architecture]] — Délégation multi-agents
- [[compilation_guide]] — Guide de compilation détaillé (flags, backends, tailles)
- [[improvements]] — **15 propositions d'amélioration** avec pourquoi, comment, complexité

## Décisions d'architecture (ADR)
- [[sdk-status]] — Matrice de maturité Stable/Alpha/Stub
- [[harness_prototype_separation]] — Harnais comme prototype
- [[crypto_dual_protection_design]] — Double protection AES-256 + code cipher
- [[showcase_v0_1_1]] — Github showcase : exclusion sélective
- [[configfeature_redesign]] — Suppression cfgHarness, cfgProvider/cfgModel
- [[runtime_config_refactor]] — AgentConfig : suppression model, ajout compactThreshold/keepCount

## Logs d'ingestion
- 2026-05-13 — Audit complet + enrichissement manuel initial
- 2026-05-14 — Phase 1 sécurité + cfgProvider + tests + showcase clone + gateway PoC
- 2026-05-14 — Enrichissement massif wiki (théorie, exemples, improvements.md)

---
*Last updated: 2026-05-14*
