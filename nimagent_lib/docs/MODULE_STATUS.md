# Module Status Registry

Central registry of module maturity levels for `nimagent_lib`.

## Status Definitions

| Status | Meaning |
|--------|---------|
| **PRODUCTION** | Actively used, maintained, tested. Safe to depend on. |
| **BETA** | Functional but still stabilizing. API may change slightly. |
| **PROTOTYPE** | Compiles and runs, but implementation is incomplete or stubbed. Not for production use. |
| **MOCK** | Placeholder / fake implementation. Exists for API compatibility but provides no real functionality. |
| **DEPRECATED** | Still present for backward compatibility, but scheduled for removal. |

---

## Registry

### Companion
| Module | Status | Notes |
|--------|--------|-------|
| `src/companion/journal_manager.nim` | **PRODUCTION** | SQLite + JSON fallback. CRUD, search, stats, templates. |

### Companion / Lab
| Module | Status | Notes |
|--------|--------|-------|
| `src/companion/journal_manager.nim` | **MOCK** | SQLite journal without real backend |
| `src/lab/exp004/m17_prospective_lab.nim` | **PROTOTYPE** | Prospective world model experiment |

### Layer 1 — Base ReAct + Tool Security
| Module | Status | Notes |
|--------|--------|-------|
| `src/agent.nim` | **PRODUCTION** | Main ReAct loop |
| `src/core/security.nim` | **PRODUCTION** | Security framework |
| `src/runtime/errors.nim` | **PRODUCTION** | Error handling + ErrorSink |
| `src/runtime/trace.nim` | **PRODUCTION** | Tracing (3 modes: Nul/Error/Full) |
| `src/tools/registry.nim` | **PRODUCTION** | Tool registry |

### Layer 2 — Hooks + Cognitive Security + Threaded Autonomy
| Module | Status | Notes |
|--------|--------|-------|
| `src/autonomous_harness/autonomy_engine.nim` | **PRODUCTION** | Autonomy engine (3 `discard` being replaced) |
| `src/reflection/action_gate.nim` | **PRODUCTION** | Active security logic |
| `src/reflexive/appliance.nim` | **PRODUCTION** | Post-step reflection (function `generatePostStepReflection` is stub) |
| `src/reflexive/introspection.nim` | **PRODUCTION** | Introspection engine |
| `src/runtime/hooks.nim` | **PRODUCTION** | Runtime hooks |

### Layer 3 — Persistent Plural Memory
| Module | Status | Notes |
|--------|--------|-------|
| `src/memory/` (14 modules) | **PRODUCTION** | Episodic, semantic, procedural, prospective, letta, etc. |
| `src/memory/backend.nim` | **PRODUCTION** | Memory backend |
| `src/memory/basic_memory.nim` | **BETA** | Added from arborescence |
| `src/memory/context_composer.nim` | **BETA** | Added from arborescence |
| `src/memory/context_provider.nim` | **BETA** | Added from arborescence |
| `src/memory/episodic.nim` | **BETA** | Added from arborescence |
| `src/memory/hub_backend.nim` | **PRODUCTION** | Hub memory backend |
| `src/memory/letta.nim` | **BETA** | Added from arborescence |
| `src/memory/local_backend.nim` | **BETA** | Added from arborescence |
| `src/memory/memory_candidate.nim` | **BETA** | Added from arborescence |
| `src/memory/memory_commit_adapter.nim` | **BETA** | Added from arborescence |
| `src/memory/memory_write_gate.nim` | **BETA** | Added from arborescence |
| `src/memory/personal_memory_store.nim` | **BETA** | Added from arborescence |
| `src/memory/postgres_vector.nim` | **BETA** | Added from arborescence |
| `src/memory/procedural.nim` | **BETA** | Added from arborescence |
| `src/memory/prospective.nim` | **BETA** | Added from arborescence |
| `src/memory/semantic.nim` | **BETA** | Added from arborescence |
| `src/memory/semantic_context_provider.nim` | **BETA** | Added from arborescence |
| `src/memory/semantic_pointer.nim` | **BETA** | Added from arborescence |
| `src/memory/vector.nim` | **BETA** | Added from arborescence |
| `src/memory/vector_store.nim` | **BETA** | Added from arborescence |
| `src/memory/working.nim` | **BETA** | Added from arborescence |

### Layer 4 — Cognitive Harness Prototype M1-M7
| Module | Status | Notes |
|--------|--------|-------|
| `src/cognitive_harness/m1_perception.nim` | **PRODUCTION** | Perception |
| `src/cognitive_harness/m2_state.nim` | **PRODUCTION** | State dynamics |
| `src/cognitive_harness/m3_gate.nim` | **PRODUCTION** | Gate control |
| `src/cognitive_harness/m4_memory.nim` | **PRODUCTION** | Memory integration |
| `src/cognitive_harness/m5_action.nim` | **PRODUCTION** | Action selection |
| `src/cognitive_harness/m6_learning.nim` | **PRODUCTION** | Learning |
| `src/cognitive_harness/m7_meta.nim` | **PROTOTYPE** | Rolling average stub |
| `src/cognitive_harness/m8_consensus.nim` | **PROTOTYPE** | Echo stub |

### Layer 5 — Assistant Runtime
| Module | Status | Notes |
|--------|--------|-------|
| `src/assistant/` | **BETA** | Assistant Mission orchestration layer |
| `src/assistant/mission_loop.nim` | **RC** | Autonomy engine (Passes 85-88 E2E Acceptance) |
| `src/examples/assistant_full_project_debug_demo.nim` | **PROTOTYPE** | E2E Matrix demo |

### Layer 6 — Deep Harness
| Module | Status | Notes |
|--------|--------|-------|
| `src/context/` | **PRODUCTION** | Context management |
| `src/contextual_safety_runtime/` | **BETA** | Deep harness modules |
| `src/contextual_safety_runtime/context/context_planner.nim` | **BETA** | Added from arborescence |
| `src/contextual_safety_runtime/context/context_window.nim` | **BETA** | Added from arborescence |
| `src/contextual_safety_runtime/context/lazy_tool_harness.nim` | **BETA** | Added from arborescence |
| `src/contextual_safety_runtime/context/view_builder.nim` | **BETA** | Added from arborescence |
| `src/contextual_safety_runtime/core/context_types.nim` | **BETA** | Added from arborescence |
| `src/contextual_safety_runtime/patch/backup_store.nim` | **BETA** | Added from arborescence |
| `src/contextual_safety_runtime/patch/patch_path_resolver.nim` | **BETA** | Added from arborescence |
| `src/contextual_safety_runtime/patch/patch_proposal.nim` | **BETA** | Added from arborescence |
| `src/contextual_safety_runtime/patch/patch_review.nim` | **BETA** | Added from arborescence |
| `src/contextual_safety_runtime/patch/patch_sandbox.nim` | **BETA** | Added from arborescence |
| `src/contextual_safety_runtime/patch/patch_types.nim` | **BETA** | Added from arborescence |
| `src/contextual_safety_runtime/patch/patch_validator.nim` | **BETA** | Added from arborescence |
| `src/contextual_safety_runtime/patch/promote_patch.nim` | **BETA** | Added from arborescence |
| `src/contextual_safety_runtime/patch/promotion_plan.nim` | **BETA** | Added from arborescence |
| `src/contextual_safety_runtime/patch/sandbox_patch_apply.nim` | **BETA** | Added from arborescence |
| `src/contextual_safety_runtime/patch/sandbox_test_runner.nim` | **BETA** | Added from arborescence |
| `src/contextual_safety_runtime/patch/test_plan.nim` | **BETA** | Added from arborescence |
| `src/contextual_safety_runtime/reflection/action_gate.nim` | **BETA** | Added from arborescence |
| `src/contextual_safety_runtime/reflection/action_types.nim` | **BETA** | Added from arborescence |
| `src/contextual_safety_runtime/reflection/context_validators.nim` | **BETA** | Added from arborescence |
| `src/contextual_safety_runtime/reflection/reflection_hooks.nim` | **BETA** | Added from arborescence |
| `src/contextual_safety_runtime/reflection/reflection_types.nim` | **BETA** | Added from arborescence |
| `src/contextual_safety_runtime/router/intent_router.nim` | **BETA** | Added from arborescence |
| `src/contextual_safety_runtime/runtime/context_patch_proposal_bridge.nim` | **BETA** | Added from arborescence |
| `src/contextual_safety_runtime/runtime/context_tool_bridge.nim` | **BETA** | Added from arborescence |
| `src/contextual_safety_runtime/runtime/contextual_agent_runner.nim` | **BETA** | Added from arborescence |
| `src/contextual_safety_runtime/runtime/contextual_runtime_hooks.nim` | **BETA** | Added from arborescence |
| `src/contextual_safety_runtime/runtime/memory_context_bridge.nim` | **BETA** | Added from arborescence |
| `src/contextual_safety_runtime/runtime/minimal_orchestrator.nim` | **BETA** | Added from arborescence |
| `src/contextual_safety_runtime/runtime/proposal_nudger.nim` | **BETA** | Added from arborescence |
| `src/contextual_safety_runtime/runtime/subagent_context_bridge.nim` | **BETA** | Added from arborescence |
| `src/core/` | **PRODUCTION** | Core types |
| `src/patch/` | **BETA** | Patch system |
| `src/reflexion/` | **BETA** | Reflexion system |
| `src/reflexive/` | **PRODUCTION** | Reflexive layer |
| `src/router/` | **PRODUCTION** | Routing |
| `src/runtime/` | **PRODUCTION** | Runtime |

### Network (merged)
| Module | Status | Notes |
|--------|--------|-------|
| `src/gateway/server.nim` | **PRODUCTION** | HTTP API gateway (chat, run, tools, health) |
| `src/network/server.nim` | **REMOVED** | Merged into `src/gateway/server.nim` |
| `src/network/swarm.nim` | **REMOVED** | Merged into `src/swarm/` system |

### Providers
| Module | Status | Notes |
|--------|--------|-------|
| `src/providers/anthropic.nim` | **BETA** | Added from arborescence |
| `src/providers/base.nim` | **BETA** | Added from arborescence |
| `src/providers/gemini.nim` | **BETA** | Added from arborescence |
| `src/providers/http_base.nim` | **BETA** | Added from arborescence |
| `src/providers/llamacpp.nim` | **BETA** | Added from arborescence |
| `src/providers/lmstudio.nim` | **BETA** | Added from arborescence |
| `src/providers/ollama.nim` | **BETA** | Added from arborescence |
| `src/providers/openai_compatible.nim` | **BETA** | Added from arborescence |
| `src/providers/retrieval.nim` | **BETA** | Added from arborescence |
| `src/providers/router.nim` | **BETA** | Added from arborescence |
| `src/providers/tool_call_adapter.nim` | **BETA** | Added from arborescence |
| `src/providers/tool_call_formats.nim` | **BETA** | Added from arborescence |

### Security / Crypto
| Module | Status | Notes |
|--------|--------|-------|
| `src/crypto/encryption.nim` | **PRODUCTION** | AES-256-CTR + HMAC-SHA256 via nimcrypto. PBKDF2 key derivation. |
| `src/network/messaging.nim` | **PRODUCTION** | Encrypted TCP messaging (AES-256-CTR + HMAC-SHA256). asyncdispatch. |
| `src/security/quantum_crypto.nim` | **PRODUCTION** | Kyber KEM (nim_kyber) + AES-256-CTR + HMAC-SHA256 (nimcrypto). ML-DSA fallback HMAC. |

### Uncategorized
| Module | Status | Notes |
|--------|--------|-------|
| `src/CogHarnessGPT.nim` | **BETA** | Added from arborescence |
| `src/agent_control.nim` | **BETA** | Added from arborescence |
| `src/agent_profiles.nim` | **BETA** | Added from arborescence |
| `src/autonomous_harness/long_term_task.nim` | **BETA** | Added from arborescence |
| `src/autonomous_harness/mission_manager.nim` | **BETA** | Added from arborescence |
| `src/autonomous_harness/mission_planner.nim` | **BETA** | Added from arborescence |
| `src/autonomous_harness/templates.nim` | **BETA** | Added from arborescence |
| `src/autonomous_harness/threading_chat.nim` | **BETA** | Added from arborescence |
| `src/cognitive_harness/SemanticPointer/src/attention_motor.nim` | **BETA** | Added from arborescence |
| `src/cognitive_harness/SemanticPointer/src/layers.nim` | **BETA** | Added from arborescence |
| `src/cognitive_harness/SemanticPointer/src/types.nim` | **BETA** | Added from arborescence |
| `src/cognitive_harness/action_validator.nim` | **BETA** | Added from arborescence |
| `src/cognitive_harness/cognitive_cycle.nim` | **BETA** | Added from arborescence |
| `src/cognitive_harness/context_builder.nim` | **BETA** | Added from arborescence |
| `src/cognitive_harness/contradiction_detector.nim` | **BETA** | Added from arborescence |
| `src/cognitive_harness/episodic_memory.nim` | **BETA** | Added from arborescence |
| `src/cognitive_harness/epistemic_policy.nim` | **BETA** | Added from arborescence |
| `src/cognitive_harness/evaluation_harness.nim` | **BETA** | Added from arborescence |
| `src/cognitive_harness/hard_stop.nim` | **BETA** | Added from arborescence |
| `src/cognitive_harness/harness_types.nim` | **BETA** | Added from arborescence |
| `src/cognitive_harness/integration.nim` | **BETA** | Added from arborescence |
| `src/cognitive_harness/internal_regulation.nim` | **BETA** | Added from arborescence |
| `src/cognitive_harness/learning_valuation.nim` | **BETA** | Added from arborescence |
| `src/cognitive_harness/m10_trace.nim` | **BETA** | Added from arborescence |
| `src/cognitive_harness/m16_semantic_pointers.nim` | **BETA** | Added from arborescence |
| `src/cognitive_harness/m17_world_state.nim` | **BETA** | Added from arborescence |
| `src/cognitive_harness/m1_precision_router.nim` | **BETA** | Added from arborescence |
| `src/cognitive_harness/m1_router.nim` | **BETA** | Added from arborescence |
| `src/cognitive_harness/m2_reservoir.nim` | **BETA** | Added from arborescence |
| `src/cognitive_harness/m3_policy_competition.nim` | **BETA** | Added from arborescence |
| `src/cognitive_harness/m4_interrupt_system.nim` | **BETA** | Added from arborescence |
| `src/cognitive_harness/m4_stop.nim` | **BETA** | Added from arborescence |
| `src/cognitive_harness/m5_continuous.nim` | **BETA** | Added from arborescence |
| `src/cognitive_harness/m5_learning.nim` | **BETA** | Added from arborescence |
| `src/cognitive_harness/m6_memory.nim` | **BETA** | Added from arborescence |
| `src/cognitive_harness/memory_binding_replay.nim` | **BETA** | Added from arborescence |
| `src/cognitive_harness/meta_control.nim` | **BETA** | Added from arborescence |
| `src/cognitive_harness/orchestrator.nim` | **BETA** | Added from arborescence |
| `src/cognitive_harness/preference_constraint_model.nim` | **BETA** | Added from arborescence |
| `src/cognitive_harness/safety_invariants.nim` | **BETA** | Added from arborescence |
| `src/cognitive_harness/semantic_memory.nim` | **BETA** | Added from arborescence |
| `src/cognitive_harness/state_dynamics.nim` | **BETA** | Added from arborescence |
| `src/cognitive_harness/t_m5_continuous.nim` | **BETA** | Added from arborescence |
| `src/cognitive_harness/t_m5_spike_density.nim` | **BETA** | Added from arborescence |
| `src/cognitive_harness/task_model_store.nim` | **BETA** | Added from arborescence |
| `src/cognitive_harness/telemetry.nim` | **BETA** | Added from arborescence |
| `src/cognitive_harness/tests/m4_bypass_corpus.nim` | **BETA** | Added from arborescence |
| `src/cognitive_harness/tests/m4_bypass_runner.nim` | **BETA** | Added from arborescence |
| `src/cognitive_harness/ui/dashboard.nim` | **BETA** | Added from arborescence |
| `src/cognitive_harness/ui/dashboard_pro.nim` | **BETA** | Added from arborescence |
| `src/cognitive_harness/uncertainty_estimator.nim` | **BETA** | Added from arborescence |
| `src/companion/communication_analyzer.nim` | **BETA** | Added from arborescence |
| `src/companion/companion.nim` | **BETA** | Added from arborescence |
| `src/companion/draft_assistant.nim` | **BETA** | Added from arborescence |
| `src/companion/literal_decoder.nim` | **BETA** | Added from arborescence |
| `src/companion/neuroa.nim` | **BETA** | Added from arborescence |
| `src/companion/nt_certainty.nim` | **BETA** | Added from arborescence |
| `src/companion/option_synthesizer.nim` | **BETA** | Added from arborescence |
| `src/companion/reception_reader.nim` | **BETA** | Added from arborescence |
| `src/companion/skill_parser.nim` | **BETA** | Added from arborescence |
| `src/config.nim` | **BETA** | Added from arborescence |
| `src/crypto/cognitive_crypto.nim` | **BETA** | Added from arborescence |
| `src/crypto/crypto_module.nim` | **BETA** | Added from arborescence |
| `src/crypto/kyber_crypto.nim` | **BETA** | Added from arborescence |
| `src/math.nim` | **BETA** | Added from arborescence |
| `src/messages.nim` | **BETA** | Added from arborescence |
| `src/nimagent.nim` | **BETA** | Added from arborescence |
| `src/profiles/software_engineer.nim` | **BETA** | Added from arborescence |
| `src/prompts/roles/architect.nim` | **BETA** | Added from arborescence |
| `src/prompts/roles/coder.nim` | **BETA** | Added from arborescence |
| `src/prompts/roles/debugger.nim` | **BETA** | Added from arborescence |
| `src/prompts/roles/librarian.nim` | **BETA** | Added from arborescence |
| `src/prompts/roles/optimizer.nim` | **BETA** | Added from arborescence |
| `src/prompts/roles/orchestrator_role.nim` | **BETA** | Added from arborescence |
| `src/prompts/roles/prompts.nim` | **BETA** | Added from arborescence |
| `src/prompts/roles/researcher.nim` | **BETA** | Added from arborescence |
| `src/prompts/roles/reviewer.nim` | **BETA** | Added from arborescence |
| `src/prompts/roles/security.nim` | **BETA** | Added from arborescence |
| `src/prompts/roles/tester.nim` | **BETA** | Added from arborescence |
| `src/resilience/http_client.nim` | **BETA** | Added from arborescence |
| `src/runtime/comm/error_sink.nim` | **BETA** | Added from arborescence |
| `src/security/interceptor.nim` | **BETA** | Added from arborescence |
| `src/skills/skill_manager.nim` | **BETA** | Added from arborescence |
| `src/stealth_agent.nim` | **BETA** | Added from arborescence |
| `src/swarm/actor.nim` | **BETA** | Added from arborescence |
| `src/swarm/bus.nim` | **BETA** | Added from arborescence |
| `src/swarm/human_in_the_loop.nim` | **BETA** | Added from arborescence |
| `src/swarm/invocation.nim` | **BETA** | Added from arborescence |
| `src/swarm/memory_bridge.nim` | **BETA** | Added from arborescence |
| `src/swarm/modes.nim` | **BETA** | Added from arborescence |
| `src/swarm/node.nim` | **BETA** | Added from arborescence |
| `src/swarm/orchestrator.nim` | **BETA** | Added from arborescence |
| `src/swarm/rights.nim` | **BETA** | Added from arborescence |
| `src/swarm/role_prompts.nim` | **BETA** | Added from arborescence |
| `src/swarm/subagent.nim` | **BETA** | Added from arborescence |
| `src/swarm/swarm.nim` | **BETA** | Added from arborescence |
| `src/swarm/swarm_tools.nim` | **BETA** | Added from arborescence |
| `src/tools/builtin.nim` | **BETA** | Added from arborescence |
| `src/tools/builtin/.ipynb_checkpoints/echo-checkpoint.nim` | **BETA** | Added from arborescence |
| `src/tools/builtin/.ipynb_checkpoints/time-checkpoint.nim` | **BETA** | Added from arborescence |
| `src/tools/builtin/audio.nim` | **BETA** | Added from arborescence |
| `src/tools/builtin/browser_automation.nim` | **BETA** | Added from arborescence |
| `src/tools/builtin/calculator.nim` | **BETA** | Added from arborescence |
| `src/tools/builtin/companion_tool.nim` | **BETA** | Added from arborescence |
| `src/tools/builtin/computer_control.nim` | **BETA** | Added from arborescence |
| `src/tools/builtin/doc_reader.nim` | **BETA** | Added from arborescence |
| `src/tools/builtin/echo.nim` | **BETA** | Added from arborescence |
| `src/tools/builtin/gmail.nim` | **BETA** | Added from arborescence |
| `src/tools/builtin/mcp_connector.nim` | **BETA** | Added from arborescence |
| `src/tools/builtin/mission_tool.nim` | **BETA** | Added from arborescence |
| `src/tools/builtin/neuroa_tool.nim` | **BETA** | Added from arborescence |
| `src/tools/builtin/obsidian.nim` | **BETA** | Added from arborescence |
| `src/tools/builtin/ocr.nim` | **BETA** | Added from arborescence |
| `src/tools/builtin/shell.nim` | **BETA** | Added from arborescence |
| `src/tools/builtin/sql.nim` | **BETA** | Added from arborescence |
| `src/tools/builtin/time.nim` | **BETA** | Added from arborescence |
| `src/tools/builtin/voice.nim` | **BETA** | Added from arborescence |
| `src/tools/builtin/web_search.nim` | **BETA** | Added from arborescence |
| `src/tools/builtin/workspace.nim` | **BETA** | Added from arborescence |
| `src/tools/macros.nim` | **BETA** | Added from arborescence |
| `src/tools/mcp_client.nim` | **BETA** | Added from arborescence |
| `src/tools/permissions.nim` | **BETA** | Added from arborescence |
| `src/ui/human_interface.nim` | **BETA** | Added from arborescence |
| `src/utils/async_compat.nim` | **BETA** | Added from arborescence |
| `src/utils/daemon.nim` | **BETA** | Added from arborescence |
| `src/utils/error_handling.nim` | **BETA** | Added from arborescence |
| `src/utils/http_compat.nim` | **BETA** | Added from arborescence |
| `src/utils/json_compat.nim` | **BETA** | Added from arborescence |
| `src/utils/logger.nim` | **BETA** | Added from arborescence |
| `src/utils/server_compat.nim` | **BETA** | Added from arborescence |
| `src/utils/token_counter.nim` | **BETA** | Added from arborescence |
| `src/web/site/semantic-pointer/admin_setup.nim` | **BETA** | Added from arborescence |
| `src/web/site/semantic-pointer/auth.nim` | **BETA** | Added from arborescence |
| `src/web/site/semantic-pointer/server.nim` | **BETA** | Added from arborescence |
| `src/web/site/semantic-pointer/spdb.nim` | **BETA** | Added from arborescence |

### Validation
| Module | Status | Notes |
|--------|--------|-------|
| `src/validation/json_schema.nim` | **BETA** | Added from arborescence |
| `src/validation/tool_call_schema.nim` | **BETA** | Added from arborescence |

## Changelog

- **2026-06-02** — Created registry. Marked `quantum_crypto`, `encryption`, `network/*`, `journal_manager` as MOCK. Marked `m7_meta`, `m8_consensus`, `m17_prospective_lab` as PROTOTYPE. Corrected `reflexive/appliance` and `reflection/action_gate` to PRODUCTION.
- **2026-06-02** — Ajout de `src/providers/tool_call_adapter.nim` (PRODUCTION) et de l'abstraction `src/memory/context_provider.nim` (PRODUCTION) pour stabiliser le Contextual Safety Runtime.
- **2026-06-02** — Création de la couche `AssistantMission` (`src/assistant/`) pour orchestrer l'intention utilisateur au-dessus du runtime de sécurité.
- **2026-06-03** — Ajout de `AssistantRuntimeAdapter` (`src/assistant/assistant_runtime_adapter.nim`) pour lier la politique de l'assistant (Mission/Policy) à la configuration de bas niveau (`ContextualSafetyConfig`) sans dépendance forte.
- **2026-06-03** — Refonte totale de `MemoryCandidateGate` (Passe 29) pour intégrer `AssistantMissionPolicy`, `MemoryScope`, et un filtrage contextuel strict des secrets et des préférences de l'utilisateur.
- **2026-06-03** — Création de `AssistantRunner` (Passe 30, `src/assistant/assistant_runner.nim`) agissant comme assembleur minimal de mission, déléguant au Runtime ou au Gate selon le mode identifié.
- **2026-06-03** — Création de `MemoryCommitAdapter` (Passe 31, `src/memory/memory_commit_adapter.nim`) permettant de router l'écriture durable d'une `MemoryCandidate` vers le bon backend, mais uniquement si la `MemoryCandidateGate` a préalablement retourné `mwdAllow`.
- **2026-06-03** — Implémentation du test E2E mémoire déterministe (Passe 32A, `tests/test_assistant_personal_memory_e2e.nim`) pour valider la chaîne complète `Prompt -> Runner -> Gate -> Commit -> Backend -> Retrieval`.
- **2026-06-03** — Formalisation de la matrice de priorité d'intentions (Passe 32.1, `src/assistant/intent_priority.nim`) via `AssistantIntentDecision` pour éviter la collision entre les intentions d'action (ex: code, debug) et les intentions de mémoire explicite.
- **2026-06-03** — Passe 38 : Intégration Code/Debug via `ContextualSafetyRuntime`. Validation que le patch/promotion utilise le runtime sans bypass de sécurité.
- **2026-06-03** — Passe 39 : Intégration Swarm/SubAgent foundation. Injection propre du `SubAgentContextBridge` pour isoler les capacités des agents enfants.
- **2026-06-03** — Passe 40 : Scénarios Multi-Agents bornés (40A tests déterministes, 40B provider Cloud). Validation de la règle d'or: un sous-agent n'élargit jamais ses droits (`patchToolsExposed=false`, `memoryWriteAllowed=false`).
- **2026-06-03** — Passe 41 : Création de `MissionWorkspace` agissant comme un journal structuré de la mission (`WorkspaceItem`) avec système granulaire de `WorkspacePermission`.
- **2026-06-03** — Passe 42 : Intégration du `MissionWorkspace` au sein de `AssistantAsyncRunner` qui centralise désormais les références, sources, notes, décisions et audits de la mission, sans écrire directement sur disque.
- **2026-06-04** — Passe 43 : Hardening de l'architecture d'intelligence et consolidation globale des tests (RC). Création de `ASSISTANT_BACKEND_ARCHITECTURE.md`.
- **2026-06-04** — Passe 44 : Création du Daemon minimal (`AssistantDaemon`) offrant une boucle d'exécution REPL (`assistant_daemon_cli.nim`) permettant de lier séquentiellement les tours de parole tout en maintenant la persistance mémoire.
- **2026-06-04** — Passe 45 : Introduction de l'historique conversationnel (`ConversationHistory`) injecté dynamiquement dans les modes appropriés, avec masquage automatique des secrets (`redactions`).
- **2026-06-04** — Passe 46 : Implémentation des Commandes CLI (`/help`, `/memory`, `/history`, `/workspace`, `/audit`, `/clear`) pour inspecter et gérer la session sans contourner les règles de sécurité du système.
- **2026-06-04** — Passe 47 : REPL Acceptance & Restart Recovery. Preuve formelle de la persistance mémoire, du masquage des secrets au redémarrage et de l'isolation de la session via tests et scripts de lancement.
- **2026-06-04** — Passe 48 : REPL Endurance Campaign. Validation de l'assistant sur de longues cessions avec alternance de modes, vérification de l'historique borné et du verrouillage du pipeline de patch.
- **2026-06-04** — Passe 49 : Local Control Layer. Séparation de la configuration locale (`AssistantLocalConfig`), enrichissement des commandes CLI administratives (`/status`, `/config`, `/doctor`), interdiction du stockage en clair des clés API, et tests d'intégrité locaux.
- **2026-06-04** — Passe 50 : Local TUI / Interactive Console. Création d'un cockpit textuel réutilisant les commandes CLI pour fournir un dashboard temps réel (Chat, Status, Memory, Audit, Workspace) sans logique autonome, sécurisé contre la fuite d'API Key.
- **2026-06-04** — Passe 51 : Local HTTP API Minimal. Exposition du daemon via des endpoints REST limités (localhost uniquement) pour préparer le terrain d'un futur client front-end. Maintien strict des invariants de sécurité (masquage de secrets, aucun droit d'écriture réseau).
- **2026-06-04** উন্মPasse 52 : Front-end Local Minimal. Interface web statique agissant comme un terminal distant pur, s'appuyant rigoureusement sur l'API asynchrone sans logique d'autonomie embarquée, et validant l'architecture client-serveur local isolée.
- **2026-06-04** — Passe 53 : Local Session Manager. Ajout d'une gestion de sessions asynchrones parallèles isolant le contexte court (ConversationHistory, Workspace, Audit) tout en partageant le contexte long (PersonalMemoryStore). Le serveur HTTP (Passe 51) et le Front-end (Passe 52) gèrent désormais cette séparation localement.
- **2026-06-04** — Passe 55 : SwarmProfile Runtime Wiring. Connexion exécutive entre l'architecture des profils Swarm et le `SubAgentContextBridge`. Le système interprète désormais dynamiquement le profil inféré, convertit ses restrictions en `ContextualSafetyMission` stricte (ex. blocage absolu du `patchPipelineArmed` pour le `spCodeReadOnlyReviewer`), exécute le sous-agent dans une slice mémoire sécurisée et centralise l'audit et l'autorité de validation au sein du runner parent.
- **2026-06-07** — Passe 85-88 : Intégration de la MissionLoop et E2E Acceptance.
- **2026-06-07** — Passe 89 : Alignement Architecture et Validation Live Provider.
