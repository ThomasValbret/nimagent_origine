# Documentation Architecturale et Arborescence

## Arborescence de nimagent_lib

```text
./
    GUIDE_V2_QUICKSTART.md
    README.md
    agent_memory.json
    check_passes.py
    coder_missions.json
    debug_scan.nim
    generate_doc.py
    lab_notebook.md
    rename_deep_harness.py
    scratch.nim
    scratch2.nim
    scratch3.nim
    scratch_remove_imports.py
    scratch_stdin.nim
    scratch_test_m17.nim
    skillnimbeta.md
    test_async_stdin.nim
    test_dummy_runner.nim
    test_dummy_runner2.nim
    test_zhipu.nim
    backups/
        [Contenu backups (non détaillé)]
    bin/
    config/
        assistant.example.json
    docs/
        HUB_MEMORY_USAGE.md
        MODULE_STATUS.md
        PHILOSOPHY.md
        arborescence_complete.md
        passe20b_runtime_audit.md
        roadmap.md
        architecture/
            ASSISTANT_BACKEND_ARCHITECTURE.md
            CONTEXTUAL_RUNTIME_LIGAND.md
            CONTEXTUAL_RUNTIME_STATUS.md
            PASSE24_CAMPAIGN_REPORT.md
            passe22a_runtime_audit.md
            passe22b_runtime_audit.md
            passe22c_runtime_audit.md
            passe24_scenario_1_audit.md
            passe24_scenario_1_llm_audit.md
            passe24_scenario_2_audit.md
            passe24_scenario_3_audit.md
            passe24_scenario_3_llm_audit.md
            passe24_scenario_4_forced_audit.md
            passe24_scenario_4_llm_audit.md
            passe24_scenario_5_forced_audit.md
            passe24_scenario_5_llm_audit.md
            passe24_scenario_6_forced_audit.md
            passe24_scenario_6_llm_audit.md
            passe24_scenario_7_forced_audit.md
            passe24_scenario_7_llm_audit.md
            passe24_scenario_8_audit.md
            passe24_scenario_8_llm_audit.md
            passe32b_personal_memory_llm_audit.md
            passe35_multitask_llm_audit.md
            passe38_code_debug_integration_audit.md
            passe40_swarm_boundaries.md
            passe40_swarm_llm_audit.md
            passe41_mission_workspace.md
            passe42_workspace_runner.md
            passe44_daemon_cli.md
            passe46_cli_commands.md
            passe47_repl_acceptance.md
            passe48_repl_endurance.md
            passe49_local_control_layer.md
            passe50_local_tui.md
            passe51_http_api.md
            passe52_local_frontend.md
            passe53_session_manager.md
            passe54_swarm_profiles.md
            passe55_swarm_runtime.md
            passe56_frontend_swarm_ui.md
            passe57_session_persistence.md
            passe58_swarm_profiles_advanced.md
            passe59_swarm_invocation.md
            passe60_swarm_advanced_scenarios.md
            passe61_mission_planner.md
            passe62_planner_aware_runner.md
            passe63_mission_plan_ui.md
            passe64_human_approval_checkpoints.md
            passe65_stepwise_execution.md
            passe66_long_task_resume.md
            passe67_resume_controls.md
            passe68_hostile_plan_approval_resume.md
            passe69_project_workspace_ingestion.md
            passe70_project_workspace_boundaries.md
            passe71_project_source_picker.md
            passe72_project_aware_planner.md
            passe73_project_e2e_audit.md
            passe74_project_context_cache.md
            passe75_project_code_debug_dryrun.md
            passe76_patch_diff_sandbox_observability.md
            passe77_hostile_project_debug.md
            passe78_context_cache_hardening.md
            passe79_promotion_safety_final_gate.md
            passe80_promotion_ui_observability.md
            passe81_full_project_debug_acceptance.md
            passe82_project_architecture_report.md
            passe83_project_rag_layer.md
            passe84_project_rag_hostile_planner.md
            passe85_controlled_autonomy_v1.md
            passe86_mission_loop_controls.md
            passe87_mission_loop_hostile.md
            passe88_mission_loop_e2e_acceptance.md
        audits/
            AUDIT.md
            AUDIT_TECHNIQUE.md
        benchmark/
        guide/
            COMPILATION.md
            MODELS_OLLAMA_CLOUD.md
            SDK_STATUS.md
            cognitive_swarm_manual.md
        planning/
            PLAN_TRAVAIL.md
            WORKING_DOCUMENT.md
        reference/
            API_REFERENCE.md
            ARCHITECTURE.md
            MODULE_REFERENCE.md
            harness_guide.md
        research/
        specs/
            AGENTS.md
            AUTONOMY.md
            CONTROL.md
            HARNESS.md
            ROLES.md
            SECURITY.md
        stories/
            natural-web-agent.architecture.md
            natural-web-agent.md
    exemples/
        [Contenu exemples (non détaillé)]
    logs/
    manuscript/
        chapter_0.md
        chapter_01.md
        chapter_02.md
        chapter_03.md
        chapter_04.md
        chapter_05.md
        chapter_06.md
        chapter_07.md
        chapter_08.md
        chapter_09.md
        chapter_10.md
        chapter_11.md
        chapter_12.md
        chapter_13.md
        chapter_14.md
        chapter_15.md
        chapter_16.md
        chapter_17.md
        chapter_18.md
        chapter_19.md
        chapter_20.md
        chapter_21.md
        chapter_22.md
        chapter_23.md
        chapter_24.md
        chapter_25.md
        chapter_26.md
        chapter_27.md
        chapter_28.md
        chapter_29.md
        chapter_30.md
        chapter_31.md
        chapter_32.md
        chapter_33.md
        chapter_34.md
        chapter_35.md
        chapter_36.md
        chapter_37.md
        chapter_38.md
        chapter_39.md
        chapter_40.md
        chapter_41.md
        chapter_42.md
        chapter_43.md
        chapter_44.md
        chapter_45.md
        chapter_46.md
        chapter_47.md
        chapter_48.md
        chapter_49.md
        chapter_50.md
        chapter_51.md
        chapter_52.md
        chapter_53.md
        chapter_54.md
        chapter_55.md
        chapter_56.md
        chapter_57.md
        chapter_58.md
        chapter_59.md
        chapter_60.md
        chapter_61.md
        chapter_62.md
        chapter_63.md
        chapter_64.md
        chapter_65.md
        chapter_66.md
        chapter_67.md
        chapter_68.md
        nimagent_manual_complete.md
    python/
        setup.py
        nimagent/
            __init__.py
    scripts/
        run_assistant_repl.sh
    skills/
        agent.memory_sync.md
    src/
        CogHarnessGPT.nim
        agent.nim
        agent_control.nim
        agent_profiles.nim
        config.nim
        math.nim
        messages.nim
        nimagent.nim
        stealth_agent.nim
        assistant/
            approval_checkpoint.nim
            assistant_async_runner.nim
            assistant_cli_commands.nim
            assistant_config.nim
            assistant_daemon.nim
            assistant_http_server.nim
            assistant_mission.nim
            assistant_mode_executor.nim
            assistant_planner.nim
            assistant_runner.nim
            assistant_runtime_adapter.nim
            assistant_session_manager.nim
            assistant_swarm_runtime.nim
            assistant_tui.nim
            conversation_history.nim
            final_promotion_gate.nim
            intent_priority.nim
            memory_context_block.nim
            mission_loop.nim
            mission_plan.nim
            mission_plan_executor.nim
            mission_plan_render.nim
            mission_plan_runtime.nim
            mission_resume.nim
            mission_workspace.nim
            patch_observability.nim
            project_architecture_report.nim
            project_aware_planner.nim
            project_context_cache.nim
            project_context_views_api.nim
            project_ingestion.nim
            project_rag_index.nim
            project_rag_provider.nim
            project_workspace.nim
            project_workspace_policy.nim
            promotion_observability.nim
            session_store.nim
            swarm_invocation.nim
            swarm_profiles.nim
        autonomous_harness/
            autonomy_engine.nim
            long_term_task.nim
            mission_manager.nim
            mission_planner.nim
            templates.nim
            threading_chat.nim
        cognitive_harness/
            action_validator.nim
            cognitive_cycle.nim
            context_builder.nim
            contradiction_detector.nim
            episodic_memory.nim
            epistemic_policy.nim
            evaluation_harness.nim
            hard_stop.nim
            harness_types.nim
            integration.nim
            internal_regulation.nim
            learning_valuation.nim
            m10_trace.nim
            m16_semantic_pointers.nim
            m17_world_state.nim
            m1_precision_router.nim
            m1_router.nim
            m2_reservoir.nim
            m2_state.nim
            m3_gate.nim
            m3_policy_competition.nim
            m4_interrupt_system.nim
            m4_stop.nim
            m5_continuous.nim
            m5_learning.nim
            m6_memory.nim
            m7_meta.nim
            m8_consensus.nim
            memory_binding_replay.nim
            meta_control.nim
            orchestrator.nim
            preference_constraint_model.nim
            safety_invariants.nim
            semantic_memory.nim
            state_dynamics.nim
            t_m5_continuous.nim
            t_m5_spike_density.nim
            task_model_store.nim
            telemetry.nim
            uncertainty_estimator.nim
            SemanticPointer/
                README.md
                src/
                    attention_motor.nim
                    layers.nim
                    types.nim
            tests/
                [Contenu tests (non détaillé)]
            ui/
                dashboard.nim
                dashboard_pro.nim
        companion/
            communication_analyzer.nim
            companion.nim
            draft_assistant.nim
            journal_manager.nim
            literal_decoder.nim
            neuroa.nim
            nt_certainty.nim
            option_synthesizer.nim
            reception_reader.nim
            skill_parser.nim
            skills/
                hypothesis_frames.json
                literal_patterns.json
                option_templates.json
                reception_frames.json
                json/
                    core/
                        patterns_base.json
                    professional/
                        administrative.json
                        agriculture.json
                        artisanat.json
                        arts.json
                        construction.json
                        education.json
                        finance.json
                        hospitality.json
                        legal.json
                        medical.json
                        retail.json
                        social_work.json
                        tech.json
                        transport.json
                    social/
                        afterwork.json
                        conflict_resolution.json
                        family_meal.json
                        friendly_meeting.json
                        public_event.json
                        romantic_date.json
                yaml/
                    README.md
                    core/
                    professional/
                    social/
                    templates/
        contextual_safety_runtime/
            contextual_safety_runtime.nim
            legacy_harness.nim
            context/
                context_planner.nim
                context_window.nim
                lazy_tool_harness.nim
                view_builder.nim
            core/
                context_types.nim
            patch/
                backup_store.nim
                patch_path_resolver.nim
                patch_proposal.nim
                patch_review.nim
                patch_sandbox.nim
                patch_types.nim
                patch_validator.nim
                promote_patch.nim
                promotion_plan.nim
                sandbox_patch_apply.nim
                sandbox_test_runner.nim
                test_plan.nim
            reflection/
                action_gate.nim
                action_types.nim
                context_validators.nim
                reflection_hooks.nim
                reflection_types.nim
            router/
                intent_router.nim
            runtime/
                context_patch_proposal_bridge.nim
                context_tool_bridge.nim
                contextual_agent_runner.nim
                contextual_runtime_hooks.nim
                memory_context_bridge.nim
                minimal_orchestrator.nim
                proposal_nudger.nim
                subagent_context_bridge.nim
        core/
            agent_control_types.nim
            engine.nim
            security.nim
            types.nim
        crypto/
            cognitive_crypto.nim
            crypto_module.nim
            encryption.nim
            kyber_crypto.nim
        examples/
            assistant_full_project_debug_demo.nim
            companion_demo.nim
            eve_minimal.nim
            neuroa_standalone.nim
            vocat_example.nim
        gateway/
            server.nim
        lab/
            EXP-001.md
            EXP-002.md
            EXP-003.md
            EXP-004.md
            EXP-005.md
            EXP-006.md
            EXP-007.md
            EXP-008.md
            INDEX.md
            TEMPLATE.md
            exp002/
                m6_prospective_lab.nim
                t_m6_prospective.nim
            exp003/
                appliance_credit_lab.nim
                t_appliance_credit.nim
            exp004/
                m17_prospective_lab.nim
                t_m17_prospective.nim
            exp005/
                m1_adaptive_lab.nim
                t_m1_adaptive.nim
            exp006/
                m3_contextualized_lab.nim
                t_m3_contextualized.nim
            exp007/
                security_layers_lab.nim
                t_security_layers.nim
        logs/
        memory/
            backend.nim
            basic_memory.nim
            context_composer.nim
            context_provider.nim
            episodic.nim
            hub_backend.nim
            letta.nim
            local_backend.nim
            memory_candidate.nim
            memory_commit_adapter.nim
            memory_write_gate.nim
            personal_memory_store.nim
            postgres_vector.nim
            procedural.nim
            prospective.nim
            semantic.nim
            semantic_context_provider.nim
            semantic_pointer.nim
            vector.nim
            vector_store.nim
            working.nim
        network/
            messaging.nim
        profiles/
            software_engineer.nim
        prompts/
            roles/
                architect.md
                architect.nim
                coder.md
                coder.nim
                coordinator.md
                debugger.md
                debugger.nim
                gatekeeper.md
                librarian.md
                librarian.nim
                optimizer.md
                optimizer.nim
                orchestrator_role.nim
                prompts.nim
                researcher.md
                researcher.nim
                reviewer.md
                reviewer.nim
                security.nim
                tester.md
                tester.nim
        providers/
            anthropic.nim
            base.nim
            gemini.nim
            http_base.nim
            llamacpp.nim
            lmstudio.nim
            ollama.nim
            openai_compatible.nim
            retrieval.nim
            router.nim
            tool_call_adapter.nim
            tool_call_formats.nim
        reflexive/
            appliance.nim
            cognitive.nim
            harness_types.nim
            introspection.nim
            questioning.nim
            reflection.nim
            security_check.nim
        resilience/
            http_client.nim
        runtime/
            errors.nim
            hooks.nim
            interaction.nim
            trace.nim
            comm/
                error_sink.nim
        security/
            interceptor.nim
            quantum_crypto.nim
        skills/
            skill_manager.nim
        swarm/
            actor.nim
            bus.nim
            human_in_the_loop.nim
            invocation.nim
            memory_bridge.nim
            modes.nim
            node.nim
            orchestrator.nim
            rights.nim
            role_prompts.nim
            subagent.nim
            swarm.nim
            swarm_tools.nim
        tools/
            builtin.nim
            macros.nim
            mcp_client.nim
            permissions.nim
            registry.nim
            builtin/
                audio.nim
                browser_automation.nim
                calculator.nim
                companion_tool.nim
                computer_control.nim
                doc_reader.nim
                echo.nim
                gmail.nim
                gmail_bridge.py
                mcp_connector.nim
                mission_tool.nim
                neuroa_tool.nim
                obsidian.nim
                ocr.nim
                shell.nim
                sql.nim
                time.nim
                voice.nim
                web_search.nim
                workspace.nim
        ui/
            human_interface.nim
        utils/
            async_compat.nim
            daemon.nim
            error_handling.nim
            http_compat.nim
            json_compat.nim
            logger.nim
            server_compat.nim
            token_counter.nim
        validation/
            json_schema.nim
            tool_call_schema.nim
        web/
            site/
                semantic-pointer/
                    admin_setup.nim
                    auth.nim
                    server.nim
                    spdb.nim
                    assets/
        workspace/
            sdk_review_report.md
            skill_eve_poetique.md
    test_http_resume_sessions/
        sess_1462.json
        sess_3368.json
        sess_6335.json
        sess_9104.json
    test_http_views/
        src/
            foo.nim
    test_sessions/
        sess_1642.json
        sess_2706.json
        sess_3699.json
        sess_3763.json
        sess_4345.json
        sess_4988.json
        sess_6986.json
        sess_7186.json
        sess_7311.json
        sess_8023.json
        sess_8197.json
        sess_9163.json
        sess_9192.json
        sess_9464.json
        sess_9507.json
    tests/
        [Contenu tests (non détaillé)]
    web/
        site/
            semantic-pointer/
                README.md
                admin_setup.nim
                auth.nim
                db.nim
                logs_sse.nim
                server.nim
                server_happyx.nim
                agent_builder/
                    generator.nim
                    src/
                        AGENTS.md
                        Eve.nim
                        Eve_memory.json
                        StealthWorker_memory.json
                        agent.nim
                        agentHELIA2.nim
                        agent_profiles.nim
                        config.nim
                        messages.nim
                        nimagent.nim
                        stealth_agent.nim
                        stealth_test.nim
                        SemanticPointer/
                            README.md
                            src/
                                attention_motor.nim
                                layers.nim
                                types.nim
                        _archive/
                        cognitive/
                            appliance.nim
                            cognitive.nim
                            long_term_task.nim
                            questioning.nim
                            reflection.nim
                            security_check.nim
                            swarm_modes.nim
                            templates.nim
                        core/
                            engine.nim
                            security.nim
                            types.nim
                        gateway/
                            server.nim
                        harness/
                            action_validator.nim
                            cognitive_crypto.nim
                            context_builder.nim
                            contradiction_detector.nim
                            dashboard.nim
                            encryption.nim
                            episodic_memory.nim
                            epistemic_policy.nim
                            evaluation_harness.nim
                            hard_stop.nim
                            harness_types.nim
                            integration.nim
                            internal_regulation.nim
                            kyber_crypto.nim
                            learning_valuation.nim
                            m14_telemetry.nim
                            m16_semantic_pointers.nim
                            m17_world_state.nim
                            m1_router.nim
                            m2_state.nim
                            m3_gate.nim
                            m4_stop.nim
                            m5_learning.nim
                            m8_swarm.nim
                            m9_telemetry.nim
                            memory_binding_replay.nim
                            meta_control.nim
                            orchestrator.nim
                            policy_gate.nim
                            precision_router.nim
                            preference_constraint_model.nim
                            runtime_conversation.nim
                            safety_invariants.nim
                            semantic_memory.nim
                            state_dynamics.nim
                            task_model_store.nim
                            uncertainty_estimator.nim
                            tests/
                                [Contenu tests (non détaillé)]
                        llm/
                            provider.nim
                        logs/
                        memory/
                            basic_memory.nim
                            episodic.nim
                            letta.nim
                            m6_memory.nim
                            procedural.nim
                            prospective.nim
                            semantic.nim
                            vector.nim
                            working.nim
                        network/
                            messaging.nim
                            server.nim
                            swarm.nim
                        providers/
                            anthropic.nim
                            base.nim
                            gemini.nim
                            llamacpp.nim
                            lmstudio.nim
                            ollama.nim
                            openai_compatible.nim
                        resilience/
                            http_client.nim
                        runtime/
                            errors.nim
                            hooks.nim
                            trace.nim
                        security/
                            quantum_crypto.nim
                        skills/
                            skill_manager.nim
                        swarm/
                            _test_static.nim
                            actor.nim
                            bus.nim
                            human_in_the_loop.nim
                            invocation.nim
                            memory_bridge.nim
                            modes.nim
                            node.nim
                            orchestrator.nim
                            rights.nim
                            role_prompts.nim
                            subagent.nim
                            swarm.nim
                            swarm_tools.nim
                            roles/
                                architect.md
                                architect.nim
                                coder.md
                                coder.nim
                                coordinator.md
                                debugger.md
                                debugger.nim
                                gatekeeper.md
                                librarian.md
                                librarian.nim
                                optimizer.md
                                optimizer.nim
                                orchestrator_role.nim
                                prompts.nim
                                researcher.md
                                researcher.nim
                                reviewer.md
                                reviewer.nim
                                security.nim
                                tester.md
                                tester.nim
                        thoughts/
                            shared/
                                designs/
                                discover/
                                handoffs/
                                plans/
                                research/
                                reviews/
                        tools/
                            builtin.nim
                            macros.nim
                            permissions.nim
                            registry.nim
                            builtin/
                                browser_automation.nim
                                calculator.nim
                                computer_control.nim
                                echo.nim
                                ocr.nim
                                time.nim
                                web_search.nim
                                workspace.nim
                        ui/
                            human_interface.nim
                        utils/
                            async_compat.nim
                            error_handling.nim
                            http_compat.nim
                            json_compat.nim
                            logger.nim
                            server_compat.nim
                            token_counter.nim
                        validation/
                            json_schema.nim
                        web/
                            site/
                                semantic-pointer/
                                    admin_setup.nim
                                    auth.nim
                                    db.nim
                                    server.nim
                        workspace/
                            sdk_review_report.md
                            skill_eve_poetique.md
                assets/
    workspace_codeur/
        fonction_carre.py
```

## Détails des fichiers source (src/)

### Fichier : `src/CogHarnessGPT.nim`

Ce fichier contient l'implémentation du module `CogHarnessGPT`.

**Imports :**
- `std/[asyncdispatch, os, strutils]`
- `nimagent`

**Fonctions :**
- `main() return void` : Fonction permettant d'exécuter l'action `main`.

---

### Fichier : `src/agent.nim`

Ce fichier contient l'implémentation du module `agent`.

**Imports :**
- `./utils/async_compat`
- `./utils/json_compat`
- `./messages`
- `./providers/base`
- `./providers/retrieval`
- `./memory/basic_memory`
- `./memory/backend`
- `./tools/registry`
- `./runtime/trace`
- `./skills/skill_manager`
- `./core/security`
- `./utils/token_counter`
- `std/[tables, strutils, times]`
- `./core/agent_control_types`

**Classes / Types :**
- `AgentModality` : Structure de données principale représentant AgentModality.
- `AgentConfig` : Structure de données principale représentant AgentConfig.
- `RuntimeHooks` : Structure de données principale représentant RuntimeHooks.
- `ConfigFeature` : Structure de données principale représentant ConfigFeature.
- `Agent` : Structure de données principale représentant Agent.

**Fonctions :**
- `defaultConfig() return void` : Fonction permettant d'exécuter l'action `defaultConfig`.
- `defaultHooks() return void` : Fonction permettant d'exécuter l'action `defaultHooks`.
- `newAgent() return void` : Fonction permettant d'exécuter l'action `newAgent`.
- `applyRuntimeConfig() return void` : Fonction permettant d'exécuter l'action `applyRuntimeConfig`.
- `setSystemPrompt() return void` : Fonction permettant d'exécuter l'action `setSystemPrompt`.
- `countTokens() return void` : Fonction permettant d'exécuter l'action `countTokens`.
- `shareCounter() return void` : Fonction permettant d'exécuter l'action `shareCounter`.
- `setRetrievalEngine() return void` : Fonction permettant d'exécuter l'action `setRetrievalEngine`.
- `compactContext() return void` : Fonction permettant d'exécuter l'action `compactContext`.
- `run() return void` : Fonction permettant d'exécuter l'action `run`.
- `chat() return void` : Fonction permettant d'exécuter l'action `chat`.
- `chatLoop() return void` : Fonction permettant d'exécuter l'action `chatLoop`.

---

### Fichier : `src/agent_control.nim`

Ce fichier contient l'implémentation du module `agent_control`.

**Imports :**
- `std/[json, os, strutils, tables, times, locks]`
- `agent`
- `core/agent_control_types`
- `runtime/trace`
- `tools/registry`
- `tools/permissions`
- `memory/basic_memory`
- `providers/base`
- `providers/retrieval`
- `core/security`
- `crypto/crypto_module`
- `std/asyncdispatch`

**Classes / Types :**
- `AgentControlImpl` : Structure de données principale représentant AgentControlImpl.

**Fonctions :**
- `getEnvFilePath() return void` : Fonction permettant d'exécuter l'action `getEnvFilePath`.
- `ensureEnvFile() return void` : Fonction permettant d'exécuter l'action `ensureEnvFile`.
- `loadEnvOverrides() return void` : Fonction permettant d'exécuter l'action `loadEnvOverrides`.
- `applyEnvOverrides() return void` : Fonction permettant d'exécuter l'action `applyEnvOverrides`.
- `executeCommand() return void` : Fonction permettant d'exécuter l'action `executeCommand`.
- `pollControlFile() return void` : Fonction permettant d'exécuter l'action `pollControlFile`.
- `printShellHelp() return void` : Fonction permettant d'exécuter l'action `printShellHelp`.
- `runShellControl() return void` : Fonction permettant d'exécuter l'action `runShellControl`.
- `initAgentControl() return void` : Fonction permettant d'exécuter l'action `initAgentControl`.

---

### Fichier : `src/agent_profiles.nim`

Ce fichier contient l'implémentation du module `agent_profiles`.

**Imports :**
- `./agent`
- `./cognitive_harness/integration`
- `./cognitive_harness/action_validator`
- `./tools/registry`
- `./tools/builtin/computer_control`
- `./tools/builtin/workspace`
- `./tools/builtin/time`
- `./tools/builtin/calculator`
- `./tools/builtin/shell`
- `./reflexive/reflection`
- `./reflexive/security_check`
- `./core/security`
- `./swarm/swarm_tools`
- `std/[strutils, base64, os, asyncdispatch, json, tables]`

**Classes / Types :**
- `AgentProfile` : Structure de données principale représentant AgentProfile.

**Fonctions :**
- `addModality() return void` : Fonction permettant d'exécuter l'action `addModality`.
- `enableSecurity() return void` : Fonction permettant d'exécuter l'action `enableSecurity`.
- `setupProfile() return void` : Fonction permettant d'exécuter l'action `setupProfile`.

---

### Fichier : `src/config.nim`

Ce fichier contient l'implémentation du module `config`.

**Imports :**
- `std/[os, strutils, json, options, tables]`
- `./core/security`

**Classes / Types :**
- `RuntimeConfig` : Structure de données principale représentant RuntimeConfig.

**Fonctions :**
- `loadEnvFile() return void` : Fonction permettant d'exécuter l'action `loadEnvFile`.
- `loadRuntimeConfig() return void` : Fonction permettant d'exécuter l'action `loadRuntimeConfig`.
- `getApiKey() return void` : Fonction permettant d'exécuter l'action `getApiKey`.
- `getApiKeyOrDefault() return void` : Fonction permettant d'exécuter l'action `getApiKeyOrDefault`.
- `getOllamaHost() return void` : Fonction permettant d'exécuter l'action `getOllamaHost`.
- `getLlamaCppHost() return void` : Fonction permettant d'exécuter l'action `getLlamaCppHost`.
- `getLMStudioHost() return void` : Fonction permettant d'exécuter l'action `getLMStudioHost`.

---

### Fichier : `src/math.nim`

Ce fichier contient l'implémentation du module `math`.

---

### Fichier : `src/messages.nim`

Ce fichier contient l'implémentation du module `messages`.

**Classes / Types :**
- `Role` : Structure de données principale représentant Role.
- `ToolCall` : Structure de données principale représentant ToolCall.
- `Message` : Structure de données principale représentant Message.

---

### Fichier : `src/nimagent.nim`

Ce fichier contient l'implémentation du module `nimagent`.

**Imports :**
- `messages`
- `config`
- `agent`
- `runtime/errors`
- `runtime/trace`
- `providers/base`
- `providers/http_base`
- `providers/openai_compatible`
- `providers/anthropic`
- `providers/ollama`
- `providers/lmstudio`
- `providers/llamacpp`
- `providers/gemini`
- `providers/retrieval`
- `tools/registry`
- `tools/macros`
- `tools/permissions`
- `tools/builtin`
- `memory/basic_memory`
- `memory/backend`
- `memory/local_backend`
- `memory/hub_backend`
- `memory/vector`
- `memory/vector_store`
- `memory/episodic`
- `memory/semantic`
- `memory/working`
- `memory/letta`
- `runtime/hooks`
- `runtime/interaction`
- `swarm/bus`
- `swarm/actor`
- `swarm/human_in_the_loop`
- `swarm/node`
- `swarm/swarm`
- `reflexive/cognitive`
- `utils/async_compat`
- `utils/json_compat`
- `utils/http_compat`
- `utils/daemon`
- `utils/token_counter`
- `skills/skill_manager`
- `agent_control`
- `companion/communication_analyzer`
- `companion/draft_assistant`
- `companion/journal_manager`
- `companion/companion`
- `companion/literal_decoder`
- `companion/nt_certainty`
- `companion/reception_reader`
- `companion/option_synthesizer`
- `companion/neuroa`
- `companion/skill_parser`

---

### Fichier : `src/stealth_agent.nim`

Ce fichier contient l'implémentation du module `stealth_agent`.

**Imports :**
- `std/[asyncdispatch, os, strutils, base64]`
- `./agent`
- `./agent_profiles`
- `./providers/openai_compatible`
- `./tools/registry`
- `./tools/builtin/computer_control`

**Fonctions :**
- `main() return void` : Fonction permettant d'exécuter l'action `main`.

---

### Fichier : `src/profiles/software_engineer.nim`

Ce fichier contient l'implémentation du module `software_engineer`.

**Imports :**
- `../agent`
- `../tools/registry`
- `../tools/builtin/workspace`
- `../tools/builtin/shell`
- `../prompts/roles/coder`

**Fonctions :**
- `newSoftwareEngineerAgent() return void` : Fonction permettant d'exécuter l'action `newSoftwareEngineerAgent`.

---

### Fichier : `src/network/messaging.nim`

Ce fichier contient l'implémentation du module `messaging`.

---

### Fichier : `src/crypto/cognitive_crypto.nim`

Ce fichier contient l'implémentation du module `cognitive_crypto`.

**Imports :**
- `../utils/async_compat`
- `../utils/json_compat`
- `../reflexive/harness_types, kyber_crypto`
- `std/[tables, times, json, hashes, base64]`

**Classes / Types :**
- `CryptoPolicy` : Structure de données principale représentant CryptoPolicy.
- `CryptoSession` : Structure de données principale représentant CryptoSession.
- `CognitiveCryptoEngine` : Structure de données principale représentant CognitiveCryptoEngine.

**Fonctions :**
- `newCognitiveCryptoEngine() return void` : Fonction permettant d'exécuter l'action `newCognitiveCryptoEngine`.
- `selectPolicy() return void` : Fonction permettant d'exécuter l'action `selectPolicy`.
- `updatePolicyFromState() return void` : Fonction permettant d'exécuter l'action `updatePolicyFromState`.
- `createSession() return void` : Fonction permettant d'exécuter l'action `createSession`.
- `shouldRotate() return void` : Fonction permettant d'exécuter l'action `shouldRotate`.
- `rotateSession() return void` : Fonction permettant d'exécuter l'action `rotateSession`.
- `encryptWithCognition() return void` : Fonction permettant d'exécuter l'action `encryptWithCognition`.
- `logCryptoEvent() return void` : Fonction permettant d'exécuter l'action `logCryptoEvent`.
- `getCryptoReport() return void` : Fonction permettant d'exécuter l'action `getCryptoReport`.

---

### Fichier : `src/crypto/crypto_module.nim`

Ce fichier contient l'implémentation du module `crypto_module`.

**Imports :**
- `std/times`
- `nimcrypto/[rijndael, bcmode, sysrand, hmac, sha2]`

**Classes / Types :**
- `CryptoLevel` : Structure de données principale représentant CryptoLevel.
- `CryptoKeys` : Structure de données principale représentant CryptoKeys.
- `EncryptedCheckpoint` : Structure de données principale représentant EncryptedCheckpoint.
- `SignedCheckpoint` : Structure de données principale représentant SignedCheckpoint.
- `CryptoModule` : Structure de données principale représentant CryptoModule.

**Fonctions :**
- `randomBytes() return void` : Fonction permettant d'exécuter l'action `randomBytes`.
- `generateKey256() return array[32` : Fonction permettant d'exécuter l'action `generateKey256`.
- `aes256GcmEncrypt() return void` : Fonction permettant d'exécuter l'action `aes256GcmEncrypt`.
- `aes256GcmDecrypt() return void` : Fonction permettant d'exécuter l'action `aes256GcmDecrypt`.
- `hmacSha256() return void` : Fonction permettant d'exécuter l'action `hmacSha256`.
- `newCryptoModule() return void` : Fonction permettant d'exécuter l'action `newCryptoModule`.
- `encryptState() return void` : Fonction permettant d'exécuter l'action `encryptState`.
- `decryptState() return void` : Fonction permettant d'exécuter l'action `decryptState`.
- `signCheckpoint() return void` : Fonction permettant d'exécuter l'action `signCheckpoint`.
- `verifyCheckpoint() return void` : Fonction permettant d'exécuter l'action `verifyCheckpoint`.

---

### Fichier : `src/crypto/encryption.nim`

Ce fichier contient l'implémentation du module `encryption`.

**Imports :**
- `std/[json, strutils, base64]`
- `nimcrypto/[rijndael, bcmode, pbkdf2, sha2, hmac, sysrand, utils]`

**Classes / Types :**
- `EncryptionManager` : Structure de données principale représentant EncryptionManager.

**Fonctions :**
- `randomBytes() return void` : Fonction permettant d'exécuter l'action `randomBytes`.
- `deriveKey() return void` : Fonction permettant d'exécuter l'action `deriveKey`.
- `newEncryptionManager() return void` : Fonction permettant d'exécuter l'action `newEncryptionManager`.
- `newEncryptionManagerFromKey() return void` : Fonction permettant d'exécuter l'action `newEncryptionManagerFromKey`.
- `encrypt() return void` : Fonction permettant d'exécuter l'action `encrypt`.
- `decrypt() return void` : Fonction permettant d'exécuter l'action `decrypt`.
- `saveEncrypted() return void` : Fonction permettant d'exécuter l'action `saveEncrypted`.
- `loadEncrypted() return void` : Fonction permettant d'exécuter l'action `loadEncrypted`.
- `getAuditStats() return void` : Fonction permettant d'exécuter l'action `getAuditStats`.

---

### Fichier : `src/crypto/kyber_crypto.nim`

Ce fichier contient l'implémentation du module `kyber_crypto`.

**Imports :**
- `std/json`

---

### Fichier : `src/memory/backend.nim`

Ce fichier contient l'implémentation du module `backend`.

**Imports :**
- `std/json`

**Classes / Types :**
- `AgentActionRecord` : Structure de données principale représentant AgentActionRecord.
- `MemoryBackend` : Structure de données principale représentant MemoryBackend.

**Fonctions :**
- `isAvailable() return void` : Fonction permettant d'exécuter l'action `isAvailable`.
- `logAction() return void` : Fonction permettant d'exécuter l'action `logAction`.
- `hasBeenDone() return void` : Fonction permettant d'exécuter l'action `hasBeenDone`.
- `recallContext() return void` : Fonction permettant d'exécuter l'action `recallContext`.
- `sync() return void` : Fonction permettant d'exécuter l'action `sync`.
- `saveMessages() return void` : Fonction permettant d'exécuter l'action `saveMessages`.
- `loadMessages() return void` : Fonction permettant d'exécuter l'action `loadMessages`.
- `logDesignDecision() return void` : Fonction permettant d'exécuter l'action `logDesignDecision`.

---

### Fichier : `src/memory/basic_memory.nim`

Ce fichier contient l'implémentation du module `basic_memory`.

**Imports :**
- `../messages`
- `std/[strutils, os, json]`
- `./backend`

**Classes / Types :**
- `MemoryHistory` : Structure de données principale représentant MemoryHistory.

**Fonctions :**
- `newMemoryHistory() return void` : Fonction permettant d'exécuter l'action `newMemoryHistory`.
- `addMessage() return void` : Fonction permettant d'exécuter l'action `addMessage`.
- `setSystemPrompt() return void` : Fonction permettant d'exécuter l'action `setSystemPrompt`.
- `buildContext() return void` : Fonction permettant d'exécuter l'action `buildContext`.
- `saveToDisk() return void` : Fonction permettant d'exécuter l'action `saveToDisk`.
- `loadHistoryFromDisk() return void` : Fonction permettant d'exécuter l'action `loadHistoryFromDisk`.

---

### Fichier : `src/memory/context_composer.nim`

Ce fichier contient l'implémentation du module `context_composer`.

**Imports :**
- `std/[json, strutils, sequtils, math, algorithm]`
- `../skills/skill_manager`
- `../memory/episodic`
- `../memory/semantic`
- `../memory/working`
- `../autonomous_harness/mission_manager`
- `../autonomous_harness/long_term_task`
- `../messages`

**Classes / Types :**
- `TokenBudget` : Structure de données principale représentant TokenBudget.
- `ContextComposer` : Structure de données principale représentant ContextComposer.

**Fonctions :**
- `defaultTokenBudget() return void` : Fonction permettant d'exécuter l'action `defaultTokenBudget`.
- `newContextComposer() return void` : Fonction permettant d'exécuter l'action `newContextComposer`.
- `estimateTokens() return void` : Fonction permettant d'exécuter l'action `estimateTokens`.
- `estimateMessageTokens() return void` : Fonction permettant d'exécuter l'action `estimateMessageTokens`.
- `selectSkills() return void` : Fonction permettant d'exécuter l'action `selectSkills`.
- `selectEpisodes() return void` : Fonction permettant d'exécuter l'action `selectEpisodes`.
- `getMissionContext() return void` : Fonction permettant d'exécuter l'action `getMissionContext`.
- `getWorkingContext() return void` : Fonction permettant d'exécuter l'action `getWorkingContext`.
- `composeContext() return void` : Fonction permettant d'exécuter l'action `composeContext`.
- `getComposerStats() return void` : Fonction permettant d'exécuter l'action `getComposerStats`.

---

### Fichier : `src/memory/context_provider.nim`

Ce fichier contient l'implémentation du module `context_provider`.

**Classes / Types :**
- `MemoryFact` : Structure de données principale représentant MemoryFact.
- `MemoryContextProvider` : Structure de données principale représentant MemoryContextProvider.

**Fonctions :**
- `retrieveFacts() return void` : Fonction permettant d'exécuter l'action `retrieveFacts`.

---

### Fichier : `src/memory/episodic.nim`

Ce fichier contient l'implémentation du module `episodic`.

**Imports :**
- `std/[tables, json, os, times, strutils, math, algorithm, options]`
- `../utils/async_compat`
- `../runtime/trace`
- `../cognitive_harness/harness_types`
- `../cognitive_harness/m16_semantic_pointers`
- `../providers/base`
- `../providers/retrieval`
- `../messages`
- `./vector_store`

**Classes / Types :**
- `EpisodicMemory` : Structure de données principale représentant EpisodicMemory.

**Fonctions :**
- `newEpisodicMemory() return void` : Fonction permettant d'exécuter l'action `newEpisodicMemory`.
- `store() return void` : Fonction permettant d'exécuter l'action `store`.
- `setRetrievalEngine() return void` : Fonction permettant d'exécuter l'action `setRetrievalEngine`.
- `setLLMProvider() return void` : Fonction permettant d'exécuter l'action `setLLMProvider`.
- `retrieveSimilarAsync() return void` : Fonction permettant d'exécuter l'action `retrieveSimilarAsync`.
- `retrieveSimilar() return void` : Fonction permettant d'exécuter l'action `retrieveSimilar`.
- `retrieveByTimeRange() return void` : Fonction permettant d'exécuter l'action `retrieveByTimeRange`.
- `retrieveByValence() return void` : Fonction permettant d'exécuter l'action `retrieveByValence`.
- `clear() return void` : Fonction permettant d'exécuter l'action `clear`.
- `learnFromEpisode() return void` : Fonction permettant d'exécuter l'action `learnFromEpisode`.
- `recall() return void` : Fonction permettant d'exécuter l'action `recall`.
- `replayEpisode() return void` : Fonction permettant d'exécuter l'action `replayEpisode`.
- `getMostUsefulForPlanning() return void` : Fonction permettant d'exécuter l'action `getMostUsefulForPlanning`.
- `saveToDisk() return void` : Fonction permettant d'exécuter l'action `saveToDisk`.
- `loadFromDisk() return void` : Fonction permettant d'exécuter l'action `loadFromDisk`.
- `stats() return void` : Fonction permettant d'exécuter l'action `stats`.

---

### Fichier : `src/memory/hub_backend.nim`

Ce fichier contient l'implémentation du module `hub_backend`.

**Imports :**
- `std/[json, strutils, times, locks]`
- `../utils/http_compat`
- `../utils/async_compat`
- `./backend`

**Classes / Types :**
- `HubMemoryBackend` : Structure de données principale représentant HubMemoryBackend.

**Fonctions :**
- `newHubMemoryBackend() return void` : Fonction permettant d'exécuter l'action `newHubMemoryBackend`.
- `healthEndpoint(b: HubMemoryBackend) return string` : Fonction permettant d'exécuter l'action `healthEndpoint`.
- `apiEndpoint(b: HubMemoryBackend) return string` : Fonction permettant d'exécuter l'action `apiEndpoint`.
- `isAvailable() return void` : Fonction permettant d'exécuter l'action `isAvailable`.
- `logAction() return void` : Fonction permettant d'exécuter l'action `logAction`.
- `hasBeenDone() return void` : Fonction permettant d'exécuter l'action `hasBeenDone`.
- `recallContext() return void` : Fonction permettant d'exécuter l'action `recallContext`.
- `logDesignDecision() return void` : Fonction permettant d'exécuter l'action `logDesignDecision`.
- `sync() return void` : Fonction permettant d'exécuter l'action `sync`.
- `saveMessages() return void` : Fonction permettant d'exécuter l'action `saveMessages`.
- `loadMessages() return void` : Fonction permettant d'exécuter l'action `loadMessages`.

---

### Fichier : `src/memory/letta.nim`

Ce fichier contient l'implémentation du module `letta`.

**Imports :**
- `../utils/async_compat`
- `../utils/json_compat`
- `../runtime/errors`
- `../runtime/trace`
- `std/[times, hashes]`
- `./[basic_memory, vector]`
- `../tools/registry`
- `../providers/base`
- `../agent`

**Classes / Types :**
- `LettaMemory` : Structure de données principale représentant LettaMemory.

**Fonctions :**
- `registerLettaTools() return void` : Fonction permettant d'exécuter l'action `registerLettaTools`.
- `newLettaMemory() return void` : Fonction permettant d'exécuter l'action `newLettaMemory`.
- `enableLetta() return void` : Fonction permettant d'exécuter l'action `enableLetta`.
- `registerLettaTools() return void` : Fonction permettant d'exécuter l'action `registerLettaTools`.

---

### Fichier : `src/memory/local_backend.nim`

Ce fichier contient l'implémentation du module `local_backend`.

**Imports :**
- `std/[json, os, strutils, times, locks]`
- `./backend`

**Classes / Types :**
- `LocalMemoryBackend` : Structure de données principale représentant LocalMemoryBackend.

**Fonctions :**
- `newLocalMemoryBackend() return void` : Fonction permettant d'exécuter l'action `newLocalMemoryBackend`.
- `ensureDir() return void` : Fonction permettant d'exécuter l'action `ensureDir`.
- `isAvailable() return void` : Fonction permettant d'exécuter l'action `isAvailable`.
- `saveMessages() return void` : Fonction permettant d'exécuter l'action `saveMessages`.
- `loadMessages() return void` : Fonction permettant d'exécuter l'action `loadMessages`.
- `logAction() return void` : Fonction permettant d'exécuter l'action `logAction`.
- `hasBeenDone() return void` : Fonction permettant d'exécuter l'action `hasBeenDone`.
- `recallContext() return void` : Fonction permettant d'exécuter l'action `recallContext`.
- `sync() return void` : Fonction permettant d'exécuter l'action `sync`.
- `logDesignDecision() return void` : Fonction permettant d'exécuter l'action `logDesignDecision`.

---

### Fichier : `src/memory/memory_candidate.nim`

Ce fichier contient l'implémentation du module `memory_candidate`.

**Classes / Types :**
- `MemoryCandidateKind` : Structure de données principale représentant MemoryCandidateKind.
- `MemoryScope` : Structure de données principale représentant MemoryScope.
- `MemoryWriteDecision` : Structure de données principale représentant MemoryWriteDecision.
- `MemoryCandidate` : Structure de données principale représentant MemoryCandidate.
- `MemoryWriteGateResult` : Structure de données principale représentant MemoryWriteGateResult.

---

### Fichier : `src/memory/memory_commit_adapter.nim`

Ce fichier contient l'implémentation du module `memory_commit_adapter`.

**Imports :**
- `std/[options, strutils, hashes]`
- `../messages`
- `memory_candidate`
- `memory_write_gate`
- `context_provider`
- `basic_memory`
- `episodic`
- `procedural`
- `working`
- `personal_memory_store`

**Classes / Types :**
- `MemoryCommitStatus` : Structure de données principale représentant MemoryCommitStatus.
- `MemoryCommitTarget` : Structure de données principale représentant MemoryCommitTarget.
- `MemoryCommitResult` : Structure de données principale représentant MemoryCommitResult.
- `MemoryCommitBackends` : Structure de données principale représentant MemoryCommitBackends.

**Fonctions :**
- `commitMemoryCandidate() return void` : Fonction permettant d'exécuter l'action `commitMemoryCandidate`.

---

### Fichier : `src/memory/memory_write_gate.nim`

Ce fichier contient l'implémentation du module `memory_write_gate`.

**Imports :**
- `strutils`
- `memory_candidate`
- `../assistant/assistant_mission`

**Fonctions :**
- `classifyMemoryCandidate() return void` : Fonction permettant d'exécuter l'action `classifyMemoryCandidate`.
- `evaluateMemoryCandidate() return void` : Fonction permettant d'exécuter l'action `evaluateMemoryCandidate`.

---

### Fichier : `src/memory/personal_memory_store.nim`

Ce fichier contient l'implémentation du module `personal_memory_store`.

**Imports :**
- `std/[json, times, os, strutils, options]`
- `memory_candidate`

**Classes / Types :**
- `PersonalMemoryRecord` : Structure de données principale représentant PersonalMemoryRecord.
- `PersonalMemoryStore` : Structure de données principale représentant PersonalMemoryStore.

**Fonctions :**
- `newPersonalMemoryStore() return void` : Fonction permettant d'exécuter l'action `newPersonalMemoryStore`.
- `loadPersonalMemoryStore() return void` : Fonction permettant d'exécuter l'action `loadPersonalMemoryStore`.
- `savePersonalMemoryStore() return void` : Fonction permettant d'exécuter l'action `savePersonalMemoryStore`.
- `addPersonalMemory() return void` : Fonction permettant d'exécuter l'action `addPersonalMemory`.
- `searchPersonalMemory() return void` : Fonction permettant d'exécuter l'action `searchPersonalMemory`.

---

### Fichier : `src/memory/postgres_vector.nim`

Ce fichier contient l'implémentation du module `postgres_vector`.

**Imports :**
- `std/[json, strutils, sequtils]`
- `../utils/async_compat`
- `db_connector/db_postgres`
- `./vector`

**Classes / Types :**
- `PostgresVectorStore` : Structure de données principale représentant PostgresVectorStore.

**Fonctions :**
- `newPostgresVectorStore() return void` : Fonction permettant d'exécuter l'action `newPostgresVectorStore`.
- `addDocument() return void` : Fonction permettant d'exécuter l'action `addDocument`.
- `search() return void` : Fonction permettant d'exécuter l'action `search`.
- `close() return void` : Fonction permettant d'exécuter l'action `close`.

---

### Fichier : `src/memory/procedural.nim`

Ce fichier contient l'implémentation du module `procedural`.

**Imports :**
- `std/[tables, times, json, math, algorithm, strutils, os, sequtils]`
- `../cognitive_harness/harness_types`
- `../cognitive_harness/m16_semantic_pointers`

**Classes / Types :**
- `SkillLevel` : Structure de données principale représentant SkillLevel.
- `ProcedureStep` : Structure de données principale représentant ProcedureStep.
- `ProceduralUnit` : Structure de données principale représentant ProceduralUnit.
- `ProceduralMemory` : Structure de données principale représentant ProceduralMemory.

**Fonctions :**
- `newProceduralMemory() return void` : Fonction permettant d'exécuter l'action `newProceduralMemory`.
- `addProcedure() return void` : Fonction permettant d'exécuter l'action `addProcedure`.
- `addStep() return void` : Fonction permettant d'exécuter l'action `addStep`.
- `updateSkillLevel() return void` : Fonction permettant d'exécuter l'action `updateSkillLevel`.
- `recordExecution() return void` : Fonction permettant d'exécuter l'action `recordExecution`.
- `getNextStep() return void` : Fonction permettant d'exécuter l'action `getNextStep`.
- `isProcedureCompiled() return void` : Fonction permettant d'exécuter l'action `isProcedureCompiled`.
- `getProcedureForContext() return void` : Fonction permettant d'exécuter l'action `getProcedureForContext`.
- `getAutomaticProcedures() return void` : Fonction permettant d'exécuter l'action `getAutomaticProcedures`.
- `compileToAutomatic() return void` : Fonction permettant d'exécuter l'action `compileToAutomatic`.
- `getExecutionStats() return void` : Fonction permettant d'exécuter l'action `getExecutionStats`.
- `saveToDisk() return void` : Fonction permettant d'exécuter l'action `saveToDisk`.
- `loadFromDisk() return void` : Fonction permettant d'exécuter l'action `loadFromDisk`.
- `getGlobalStats() return void` : Fonction permettant d'exécuter l'action `getGlobalStats`.

---

### Fichier : `src/memory/prospective.nim`

Ce fichier contient l'implémentation du module `prospective`.

**Imports :**
- `std/[tables, times, json, math, algorithm, strutils, os, sequtils]`
- `../cognitive_harness/harness_types`

**Classes / Types :**
- `ProspectiveTrigger` : Structure de données principale représentant ProspectiveTrigger.
- `ProspectiveStatus` : Structure de données principale représentant ProspectiveStatus.
- `ProspectiveIntention` : Structure de données principale représentant ProspectiveIntention.
- `ProspectiveMemory` : Structure de données principale représentant ProspectiveMemory.
- `TriggeredIntention` : Structure de données principale représentant TriggeredIntention.

**Fonctions :**
- `newProspectiveMemory() return void` : Fonction permettant d'exécuter l'action `newProspectiveMemory`.
- `indexIntention(pm: ProspectiveMemory, id: string) return void` : Fonction permettant d'exécuter l'action `indexIntention`.
- `addIntention() return void` : Fonction permettant d'exécuter l'action `addIntention`.
- `addTimeBasedIntention() return void` : Fonction permettant d'exécuter l'action `addTimeBasedIntention`.
- `addEventBasedIntention() return void` : Fonction permettant d'exécuter l'action `addEventBasedIntention`.
- `shouldCheckNow() return void` : Fonction permettant d'exécuter l'action `shouldCheckNow`.
- `evaluateCondition() return void` : Fonction permettant d'exécuter l'action `evaluateCondition`.
- `checkAndTrigger() return void` : Fonction permettant d'exécuter l'action `checkAndTrigger`.
- `markCompleted() return void` : Fonction permettant d'exécuter l'action `markCompleted`.
- `cancelIntention() return void` : Fonction permettant d'exécuter l'action `cancelIntention`.
- `getPendingCount() return void` : Fonction permettant d'exécuter l'action `getPendingCount`.
- `getUrgentIntentions() return void` : Fonction permettant d'exécuter l'action `getUrgentIntentions`.
- `toContextString() return void` : Fonction permettant d'exécuter l'action `toContextString`.
- `getStats() return void` : Fonction permettant d'exécuter l'action `getStats`.
- `saveToDisk() return void` : Fonction permettant d'exécuter l'action `saveToDisk`.
- `loadFromDisk() return void` : Fonction permettant d'exécuter l'action `loadFromDisk`.

---

### Fichier : `src/memory/semantic.nim`

Ce fichier contient l'implémentation du module `semantic`.

**Imports :**
- `std/[tables, times, json, math, algorithm, strutils, os]`
- `../utils/async_compat`
- `../cognitive_harness/m16_semantic_pointers`
- `../providers/retrieval`
- `./vector_store`

**Classes / Types :**
- `ConceptNode` : Structure de données principale représentant ConceptNode.
- `SemanticRelation` : Structure de données principale représentant SemanticRelation.
- `SpreadActivationResult` : Structure de données principale représentant SpreadActivationResult.
- `SemanticMemory` : Structure de données principale représentant SemanticMemory.

**Fonctions :**
- `newSemanticMemory() return void` : Fonction permettant d'exécuter l'action `newSemanticMemory`.
- `addConcept() return void` : Fonction permettant d'exécuter l'action `addConcept`.
- `addRelation() return void` : Fonction permettant d'exécuter l'action `addRelation`.
- `getConcept() return void` : Fonction permettant d'exécuter l'action `getConcept`.
- `getRelated() return void` : Fonction permettant d'exécuter l'action `getRelated`.
- `getByCategory() return void` : Fonction permettant d'exécuter l'action `getByCategory`.
- `cosineSimilarity(a, b: seq[float]) return float` : Fonction permettant d'exécuter l'action `cosineSimilarity`.
- `setRetrievalEngine() return void` : Fonction permettant d'exécuter l'action `setRetrievalEngine`.
- `retrieveBySimilarity() return void` : Fonction permettant d'exécuter l'action `retrieveBySimilarity`.
- `retrieveBySimilarityAsync() return void` : Fonction permettant d'exécuter l'action `retrieveBySimilarityAsync`.
- `spreadActivation() return void` : Fonction permettant d'exécuter l'action `spreadActivation`.
- `getCommonAssociations() return void` : Fonction permettant d'exécuter l'action `getCommonAssociations`.
- `inferRelation() return void` : Fonction permettant d'exécuter l'action `inferRelation`.
- `toContext() return void` : Fonction permettant d'exécuter l'action `toContext`.
- `saveToDisk() return void` : Fonction permettant d'exécuter l'action `saveToDisk`.
- `loadFromDisk() return void` : Fonction permettant d'exécuter l'action `loadFromDisk`.
- `getStats() return void` : Fonction permettant d'exécuter l'action `getStats`.

---

### Fichier : `src/memory/semantic_context_provider.nim`

Ce fichier contient l'implémentation du module `semantic_context_provider`.

**Imports :**
- `./semantic`
- `./context_provider`

**Classes / Types :**
- `SemanticMemoryContextProvider` : Structure de données principale représentant SemanticMemoryContextProvider.

**Fonctions :**
- `newSemanticMemoryContextProvider() return void` : Fonction permettant d'exécuter l'action `newSemanticMemoryContextProvider`.
- `retrieveFacts() return void` : Fonction permettant d'exécuter l'action `retrieveFacts`.

---

### Fichier : `src/memory/semantic_pointer.nim`

Ce fichier contient l'implémentation du module `semantic_pointer`.

**Imports :**
- `std/[math, sequtils, random]`

**Classes / Types :**
- `SPBinding` : Structure de données principale représentant SPBinding.

**Fonctions :**
- `newSemanticPointer() return void` : Fonction permettant d'exécuter l'action `newSemanticPointer`.
- `circularConvolve() return void` : Fonction permettant d'exécuter l'action `circularConvolve`.
- `involution() return void` : Fonction permettant d'exécuter l'action `involution`.
- `dot() return void` : Fonction permettant d'exécuter l'action `dot`.
- `cosineSimilarity() return void` : Fonction permettant d'exécuter l'action `cosineSimilarity`.
- `encodeAREState() return void` : Fonction permettant d'exécuter l'action `encodeAREState`.

---

### Fichier : `src/memory/vector.nim`

Ce fichier contient l'implémentation du module `vector`.

**Imports :**
- `../utils/async_compat`
- `std/[strutils, math, algorithm]`
- `std/[json, os]`

**Classes / Types :**
- `Document` : Structure de données principale représentant Document.
- `VectorStore` : Structure de données principale représentant VectorStore.
- `InMemoryStore` : Structure de données principale représentant InMemoryStore.

**Fonctions :**
- `cosineSimilarity() return void` : Fonction permettant d'exécuter l'action `cosineSimilarity`.
- `addDocument() return void` : Fonction permettant d'exécuter l'action `addDocument`.
- `search() return void` : Fonction permettant d'exécuter l'action `search`.
- `newInMemoryStore() return void` : Fonction permettant d'exécuter l'action `newInMemoryStore`.
- `addDocument() return void` : Fonction permettant d'exécuter l'action `addDocument`.
- `search() return void` : Fonction permettant d'exécuter l'action `search`.
- `saveToDisk() return void` : Fonction permettant d'exécuter l'action `saveToDisk`.
- `loadStoreFromDisk() return void` : Fonction permettant d'exécuter l'action `loadStoreFromDisk`.
- `safeAddDocument() return void` : Fonction permettant d'exécuter l'action `safeAddDocument`.
- `safeSearch() return void` : Fonction permettant d'exécuter l'action `safeSearch`.
- `safeSaveToDisk() return void` : Fonction permettant d'exécuter l'action `safeSaveToDisk`.

---

### Fichier : `src/memory/vector_store.nim`

Ce fichier contient l'implémentation du module `vector_store`.

**Imports :**
- `std/[json, os, math, algorithm, tables, strutils, locks, sequtils]`

**Classes / Types :**
- `Document` : Structure de données principale représentant Document.
- `VectorStore` : Structure de données principale représentant VectorStore.
- `InMemoryVectorStore` : Structure de données principale représentant InMemoryVectorStore.
- `PartitionedVectorStore` : Structure de données principale représentant PartitionedVectorStore.

**Fonctions :**
- `cosineSimilarity() return void` : Fonction permettant d'exécuter l'action `cosineSimilarity`.
- `validateDoc() return void` : Fonction permettant d'exécuter l'action `validateDoc`.
- `add() return void` : Fonction permettant d'exécuter l'action `add`.
- `search() return void` : Fonction permettant d'exécuter l'action `search`.
- `searchByCategory() return void` : Fonction permettant d'exécuter l'action `searchByCategory`.
- `delete() return void` : Fonction permettant d'exécuter l'action `delete`.
- `count() return void` : Fonction permettant d'exécuter l'action `count`.
- `newInMemoryVectorStore() return void` : Fonction permettant d'exécuter l'action `newInMemoryVectorStore`.
- `add() return void` : Fonction permettant d'exécuter l'action `add`.
- `search() return void` : Fonction permettant d'exécuter l'action `search`.
- `searchByCategory() return void` : Fonction permettant d'exécuter l'action `searchByCategory`.
- `delete() return void` : Fonction permettant d'exécuter l'action `delete`.
- `count() return void` : Fonction permettant d'exécuter l'action `count`.
- `saveToDisk() return void` : Fonction permettant d'exécuter l'action `saveToDisk`.
- `loadFromDisk() return void` : Fonction permettant d'exécuter l'action `loadFromDisk`.
- `newPartitionedVectorStore() return void` : Fonction permettant d'exécuter l'action `newPartitionedVectorStore`.
- `add() return void` : Fonction permettant d'exécuter l'action `add`.
- `search() return void` : Fonction permettant d'exécuter l'action `search`.
- `searchByCategory() return void` : Fonction permettant d'exécuter l'action `searchByCategory`.
- `delete() return void` : Fonction permettant d'exécuter l'action `delete`.
- `count() return void` : Fonction permettant d'exécuter l'action `count`.
- `saveToDisk() return void` : Fonction permettant d'exécuter l'action `saveToDisk`.
- `loadPartitionedFromDisk() return void` : Fonction permettant d'exécuter l'action `loadPartitionedFromDisk`.

---

### Fichier : `src/memory/working.nim`

Ce fichier contient l'implémentation du module `working`.

**Imports :**
- `std/[times, math, json, options, algorithm, strutils, os]`
- `../cognitive_harness/m16_semantic_pointers`

**Classes / Types :**
- `BindingType` : Structure de données principale représentant BindingType.
- `WMItem` : Structure de données principale représentant WMItem.
- `WorkingMemory` : Structure de données principale représentant WorkingMemory.

**Fonctions :**
- `newWorkingMemory() return void` : Fonction permettant d'exécuter l'action `newWorkingMemory`.
- `findEmptySlot(wm: WorkingMemory) return int` : Fonction permettant d'exécuter l'action `findEmptySlot`.
- `findWeakestSlot(wm: WorkingMemory) return int` : Fonction permettant d'exécuter l'action `findWeakestSlot`.
- `loadIntoSlot() return void` : Fonction permettant d'exécuter l'action `loadIntoSlot`.
- `maintain() return void` : Fonction permettant d'exécuter l'action `maintain`.
- `bindToGoal() return void` : Fonction permettant d'exécuter l'action `bindToGoal`.
- `setFocus() return void` : Fonction permettant d'exécuter l'action `setFocus`.
- `getFocused() return void` : Fonction permettant d'exécuter l'action `getFocused`.
- `getActiveItems() return void` : Fonction permettant d'exécuter l'action `getActiveItems`.
- `getBoundToGoal() return void` : Fonction permettant d'exécuter l'action `getBoundToGoal`.
- `clear() return void` : Fonction permettant d'exécuter l'action `clear`.
- `toContextString() return void` : Fonction permettant d'exécuter l'action `toContextString`.
- `getStats() return void` : Fonction permettant d'exécuter l'action `getStats`.
- `saveToDisk() return void` : Fonction permettant d'exécuter l'action `saveToDisk`.
- `loadFromDisk() return void` : Fonction permettant d'exécuter l'action `loadFromDisk`.
- `encodeWithM16() return void` : Fonction permettant d'exécuter l'action `encodeWithM16`.
- `querySimilarInWM() return void` : Fonction permettant d'exécuter l'action `querySimilarInWM`.

---

### Fichier : `src/skills/skill_manager.nim`

Ce fichier contient l'implémentation du module `skill_manager`.

**Imports :**
- `std/[os, strutils]`

**Classes / Types :**
- `Skill` : Structure de données principale représentant Skill.
- `SkillManager` : Structure de données principale représentant SkillManager.

**Fonctions :**
- `newSkillManager() return void` : Fonction permettant d'exécuter l'action `newSkillManager`.
- `loadSkills() return void` : Fonction permettant d'exécuter l'action `loadSkills`.
- `reloadSkills() return void` : Fonction permettant d'exécuter l'action `reloadSkills`.
- `getSkillPrompt() return void` : Fonction permettant d'exécuter l'action `getSkillPrompt`.
- `getSkill() return void` : Fonction permettant d'exécuter l'action `getSkill`.

---

### Fichier : `src/runtime/errors.nim`

Ce fichier contient l'implémentation du module `errors`.

**Imports :**
- `std/[strformat, strutils, json]`
- `../utils/async_compat`
- `../tools/registry`
- `./trace`
- `./comm/error_sink`

**Classes / Types :**
- `ErrorKind` : Structure de données principale représentant ErrorKind.
- `AppError` : Structure de données principale représentant AppError.

**Fonctions :**
- `newAppError() return void` : Fonction permettant d'exécuter l'action `newAppError`.
- `wrapException() return void` : Fonction permettant d'exécuter l'action `wrapException`.
- `formatError() return void` : Fonction permettant d'exécuter l'action `formatError`.
- `toJsonError() return void` : Fonction permettant d'exécuter l'action `toJsonError`.
- `raiseConfigError() return void` : Fonction permettant d'exécuter l'action `raiseConfigError`.
- `catchAsync() return void` : Fonction permettant d'exécuter l'action `catchAsync`.
- `wrapToolAction() return void` : Fonction permettant d'exécuter l'action `wrapToolAction`.
- `newOperationResult() return void` : Fonction permettant d'exécuter l'action `newOperationResult`.
- `newOperationError() return void` : Fonction permettant d'exécuter l'action `newOperationError`.
- `wrapInResult() return void` : Fonction permettant d'exécuter l'action `wrapInResult`.
- `catchToSink() return void` : Fonction permettant d'exécuter l'action `catchToSink`.
- `catchToSinkAsync() return void` : Fonction permettant d'exécuter l'action `catchToSinkAsync`.

---

### Fichier : `src/runtime/hooks.nim`

Ce fichier contient l'implémentation du module `hooks`.

**Imports :**
- `../agent`

---

### Fichier : `src/runtime/interaction.nim`

Ce fichier contient l'implémentation du module `interaction`.

**Imports :**
- `std/[strutils, terminal, times]`

**Classes / Types :**
- `InteractionLevel` : Structure de données principale représentant InteractionLevel.
- `InteractionStyle` : Structure de données principale représentant InteractionStyle.
- `InteractionConfig` : Structure de données principale représentant InteractionConfig.
- `Interaction` : Structure de données principale représentant Interaction.

**Fonctions :**
- `newInteraction() return void` : Fonction permettant d'exécuter l'action `newInteraction`.
- `isInteractive() return void` : Fonction permettant d'exécuter l'action `isInteractive`.
- `colorize() return void` : Fonction permettant d'exécuter l'action `colorize`.
- `prefix() return void` : Fonction permettant d'exécuter l'action `prefix`.
- `raw() return void` : Fonction permettant d'exécuter l'action `raw`.
- `info() return void` : Fonction permettant d'exécuter l'action `info`.
- `success() return void` : Fonction permettant d'exécuter l'action `success`.
- `warning() return void` : Fonction permettant d'exécuter l'action `warning`.
- `error() return void` : Fonction permettant d'exécuter l'action `error`.
- `debug() return void` : Fonction permettant d'exécuter l'action `debug`.
- `prompt() return void` : Fonction permettant d'exécuter l'action `prompt`.
- `clearStatus() return void` : Fonction permettant d'exécuter l'action `clearStatus`.
- `status() return void` : Fonction permettant d'exécuter l'action `status`.
- `welcome() return void` : Fonction permettant d'exécuter l'action `welcome`.
- `help() return void` : Fonction permettant d'exécuter l'action `help`.
- `setLevel() return void` : Fonction permettant d'exécuter l'action `setLevel`.
- `setStyle() return void` : Fonction permettant d'exécuter l'action `setStyle`.

---

### Fichier : `src/runtime/trace.nim`

Ce fichier contient l'implémentation du module `trace`.

**Imports :**
- `std/[terminal, times, os]`

**Classes / Types :**
- `LogLevel` : Structure de données principale représentant LogLevel.
- `TraceMode` : Structure de données principale représentant TraceMode.

**Fonctions :**
- `setTraceMode() return void` : Fonction permettant d'exécuter l'action `setTraceMode`.
- `isTraceActive() return void` : Fonction permettant d'exécuter l'action `isTraceActive`.
- `isErrorSinkActive() return void` : Fonction permettant d'exécuter l'action `isErrorSinkActive`.
- `setLogLevel() return void` : Fonction permettant d'exécuter l'action `setLogLevel`.
- `initLogger() return void` : Fonction permettant d'exécuter l'action `initLogger`.
- `shouldLog() return void` : Fonction permettant d'exécuter l'action `shouldLog`.
- `logMessage() return void` : Fonction permettant d'exécuter l'action `logMessage`.
- `traceDebug() return void` : Fonction permettant d'exécuter l'action `traceDebug`.
- `traceInfo() return void` : Fonction permettant d'exécuter l'action `traceInfo`.
- `traceAction() return void` : Fonction permettant d'exécuter l'action `traceAction`.
- `traceAgent() return void` : Fonction permettant d'exécuter l'action `traceAgent`.
- `traceError() return void` : Fonction permettant d'exécuter l'action `traceError`.
- `traceAgentToFile() return void` : Fonction permettant d'exécuter l'action `traceAgentToFile`.

---

### Fichier : `src/runtime/comm/error_sink.nim`

Ce fichier contient l'implémentation du module `error_sink`.

**Imports :**
- `std/[json, times, strformat]`

**Classes / Types :**
- `SinkSeverity` : Structure de données principale représentant SinkSeverity.
- `SinkEntry` : Structure de données principale représentant SinkEntry.
- `ErrorSink` : Structure de données principale représentant ErrorSink.

**Fonctions :**
- `newErrorSink() return void` : Fonction permettant d'exécuter l'action `newErrorSink`.
- `pushError() return void` : Fonction permettant d'exécuter l'action `pushError`.
- `pushWarning() return void` : Fonction permettant d'exécuter l'action `pushWarning`.
- `hasErrors() return void` : Fonction permettant d'exécuter l'action `hasErrors`.
- `lastError() return void` : Fonction permettant d'exécuter l'action `lastError`.
- `clear() return void` : Fonction permettant d'exécuter l'action `clear`.
- `toJson() return void` : Fonction permettant d'exécuter l'action `toJson`.
- `formatLast() return void` : Fonction permettant d'exécuter l'action `formatLast`.

---

### Fichier : `src/prompts/roles/architect.nim`

Ce fichier contient l'implémentation du module `architect`.

**Fonctions :**
- `makeArchitectPrompt() return void` : Fonction permettant d'exécuter l'action `makeArchitectPrompt`.

---

### Fichier : `src/prompts/roles/coder.nim`

Ce fichier contient l'implémentation du module `coder`.

**Fonctions :**
- `makeCoderPrompt() return void` : Fonction permettant d'exécuter l'action `makeCoderPrompt`.

---

### Fichier : `src/prompts/roles/debugger.nim`

Ce fichier contient l'implémentation du module `debugger`.

**Fonctions :**
- `makeDebuggerPrompt() return void` : Fonction permettant d'exécuter l'action `makeDebuggerPrompt`.

---

### Fichier : `src/prompts/roles/librarian.nim`

Ce fichier contient l'implémentation du module `librarian`.

**Fonctions :**
- `makeLibrarianPrompt() return void` : Fonction permettant d'exécuter l'action `makeLibrarianPrompt`.

---

### Fichier : `src/prompts/roles/optimizer.nim`

Ce fichier contient l'implémentation du module `optimizer`.

**Fonctions :**
- `makeOptimizerPrompt() return void` : Fonction permettant d'exécuter l'action `makeOptimizerPrompt`.

---

### Fichier : `src/prompts/roles/orchestrator_role.nim`

Ce fichier contient l'implémentation du module `orchestrator_role`.

**Fonctions :**
- `makeOrchestratorPrompt() return void` : Fonction permettant d'exécuter l'action `makeOrchestratorPrompt`.

---

### Fichier : `src/prompts/roles/prompts.nim`

Ce fichier contient l'implémentation du module `prompts`.

**Imports :**
- `./architect`
- `./coder`
- `./reviewer`
- `./tester`
- `./security`
- `./optimizer`
- `./researcher`
- `./librarian`
- `./debugger`
- `./orchestrator_role as orc`

**Fonctions :**
- `getRoleSystemPrompt() return void` : Fonction permettant d'exécuter l'action `getRoleSystemPrompt`.

---

### Fichier : `src/prompts/roles/researcher.nim`

Ce fichier contient l'implémentation du module `researcher`.

**Fonctions :**
- `makeResearcherPrompt() return void` : Fonction permettant d'exécuter l'action `makeResearcherPrompt`.

---

### Fichier : `src/prompts/roles/reviewer.nim`

Ce fichier contient l'implémentation du module `reviewer`.

**Fonctions :**
- `makeReviewerPrompt() return void` : Fonction permettant d'exécuter l'action `makeReviewerPrompt`.

---

### Fichier : `src/prompts/roles/security.nim`

Ce fichier contient l'implémentation du module `security`.

**Fonctions :**
- `makeSecurityPrompt() return void` : Fonction permettant d'exécuter l'action `makeSecurityPrompt`.

---

### Fichier : `src/prompts/roles/tester.nim`

Ce fichier contient l'implémentation du module `tester`.

**Fonctions :**
- `makeTesterPrompt() return void` : Fonction permettant d'exécuter l'action `makeTesterPrompt`.

---

### Fichier : `src/examples/assistant_full_project_debug_demo.nim`

Ce fichier contient l'implémentation du module `assistant_full_project_debug_demo`.

**Imports :**
- `std/[asyncdispatch, os, json, options, times, strutils]`
- `../assistant/[assistant_daemon, assistant_session_manager, assistant_config, project_workspace, project_ingestion, final_promotion_gate, promotion_observability, approval_checkpoint, project_workspace_policy, assistant_mode_executor]`
- `../contextual_safety_runtime/patch/[patch_proposal, patch_sandbox, promotion_plan, patch_types, promote_patch]`
- `../contextual_safety_runtime/reflection/action_types`

**Fonctions :**
- `runDemo() return void` : Fonction permettant d'exécuter l'action `runDemo`.

---

### Fichier : `src/examples/companion_demo.nim`

Ce fichier contient l'implémentation du module `companion_demo`.

**Imports :**
- `../nimagent`
- `std/[times, strutils]`

**Fonctions :**
- `main() return void` : Fonction permettant d'exécuter l'action `main`.

---

### Fichier : `src/examples/eve_minimal.nim`

Ce fichier contient l'implémentation du module `eve_minimal`.

**Imports :**
- `../agent`
- `../providers/lmstudio`
- `../utils/async_compat`
- `../tools/builtin`
- `../skills/skill_manager`

**Fonctions :**
- `main() return void` : Fonction permettant d'exécuter l'action `main`.

---

### Fichier : `src/examples/neuroa_standalone.nim`

Ce fichier contient l'implémentation du module `neuroa_standalone`.

**Imports :**
- `../nimagent`
- `std/[json, strutils]`

**Fonctions :**
- `main() return void` : Fonction permettant d'exécuter l'action `main`.

---

### Fichier : `src/examples/vocat_example.nim`

Ce fichier contient l'implémentation du module `vocat_example`.

**Imports :**
- `../agent`
- `../providers/lmstudio`
- `../utils/async_compat`
- `../tools/builtin`

**Fonctions :**
- `main() return void` : Fonction permettant d'exécuter l'action `main`.

---

### Fichier : `src/ui/human_interface.nim`

Ce fichier contient l'implémentation du module `human_interface`.

**Imports :**
- `std/[strutils, asyncdispatch, json, terminal]`
- `../agent`
- `../core/security`

**Fonctions :**
- `drawHeader() return void` : Fonction permettant d'exécuter l'action `drawHeader`.
- `displayStatus() return void` : Fonction permettant d'exécuter l'action `displayStatus`.
- `humanInteractionLoop() return void` : Fonction permettant d'exécuter l'action `humanInteractionLoop`.
- `monitorHarness() return void` : Fonction permettant d'exécuter l'action `monitorHarness`.

---

### Fichier : `src/lab/exp005/m1_adaptive_lab.nim`

Ce fichier contient l'implémentation du module `m1_adaptive_lab`.

**Imports :**
- `std/[math, times, tables, strutils]`

**Classes / Types :**
- `ObservationType` : Structure de données principale représentant ObservationType.
- `Observation` : Structure de données principale représentant Observation.
- `StateVariables` : Structure de données principale représentant StateVariables.
- `RouterM1Lab` : Structure de données principale représentant RouterM1Lab.

**Fonctions :**
- `initRouterM1Lab() return void` : Fonction permettant d'exécuter l'action `initRouterM1Lab`.
- `computeThreshold() return void` : Fonction permettant d'exécuter l'action `computeThreshold`.
- `shouldAdmit() return void` : Fonction permettant d'exécuter l'action `shouldAdmit`.
- `initAdmissionStats() return void` : Fonction permettant d'exécuter l'action `initAdmissionStats`.
- `runBatch() return void` : Fonction permettant d'exécuter l'action `runBatch`.

---

### Fichier : `src/lab/exp005/t_m1_adaptive.nim`

Ce fichier contient l'implémentation du module `t_m1_adaptive`.

**Imports :**
- `std/[math, times, random, os]`
- `m1_adaptive_lab`

---

### Fichier : `src/lab/exp002/m6_prospective_lab.nim`

Ce fichier contient l'implémentation du module `m6_prospective_lab`.

**Imports :**
- `std/[math, times, json, tables, strutils]`

**Classes / Types :**
- `ProspectiveGoal` : Structure de données principale représentant ProspectiveGoal.
- `ProspectiveMemory` : Structure de données principale représentant ProspectiveMemory.
- `MetaM7Lab` : Structure de données principale représentant MetaM7Lab.

**Fonctions :**
- `computeTemporalGradient() return void` : Fonction permettant d'exécuter l'action `computeTemporalGradient`.
- `backwardChain() return void` : Fonction permettant d'exécuter l'action `backwardChain`.
- `allocateBudget() return void` : Fonction permettant d'exécuter l'action `allocateBudget`.
- `initProspectiveMemory() return void` : Fonction permettant d'exécuter l'action `initProspectiveMemory`.
- `addGoal() return void` : Fonction permettant d'exécuter l'action `addGoal`.
- `getActiveGoals() return void` : Fonction permettant d'exécuter l'action `getActiveGoals`.
- `mean(v: seq[float]) return float` : Fonction permettant d'exécuter l'action `mean`.
- `split() return void` : Fonction permettant d'exécuter l'action `split`.
- `getUrgencyStats() return void` : Fonction permettant d'exécuter l'action `getUrgencyStats`.

---

### Fichier : `src/lab/exp002/t_m6_prospective.nim`

Ce fichier contient l'implémentation du module `t_m6_prospective`.

**Imports :**
- `std/[math, times, json, random]`
- `m6_prospective_lab`

---

### Fichier : `src/lab/exp006/m3_contextualized_lab.nim`

Ce fichier contient l'implémentation du module `m3_contextualized_lab`.

**Imports :**
- `std/[math, tables, json, random, strutils]`
- `../../reflexive/harness_types`
- `../../cognitive_harness/m3_policy_competition`

**Classes / Types :**
- `SecurityLayer` : Structure de données principale représentant SecurityLayer.
- `SecurityContext` : Structure de données principale représentant SecurityContext.

**Fonctions :**
- `isDangerousName(name: string) return bool` : Fonction permettant d'exécuter l'action `isDangerousName`.
- `applySecurityModulation() return void` : Fonction permettant d'exécuter l'action `applySecurityModulation`.
- `selectPolicyContextualized() return void` : Fonction permettant d'exécuter l'action `selectPolicyContextualized`.

---

### Fichier : `src/lab/exp006/t_m3_contextualized.nim`

Ce fichier contient l'implémentation du module `t_m3_contextualized`.

**Imports :**
- `std/[math, random, json]`
- `m3_contextualized_lab`
- `../../reflexive/harness_types`
- `../../cognitive_harness/m3_policy_competition`

**Fonctions :**
- `makeVars(v1, v3, v5: float; v4: bool = false) return StateVariables` : Fonction permettant d'exécuter l'action `makeVars`.
- `makePolicy(name: string; ptype: PolicyType; ev: float) return Policy` : Fonction permettant d'exécuter l'action `makePolicy`.

---

### Fichier : `src/lab/exp003/appliance_credit_lab.nim`

Ce fichier contient l'implémentation du module `appliance_credit_lab`.

**Imports :**
- `std/[math, tables, strutils]`

**Classes / Types :**
- `DecomposeStrategy` : Structure de données principale représentant DecomposeStrategy.
- `StrategyScore` : Structure de données principale représentant StrategyScore.
- `CreditTracker` : Structure de données principale représentant CreditTracker.

**Fonctions :**
- `initCreditTracker() return void` : Fonction permettant d'exécuter l'action `initCreditTracker`.
- `recordOutcome() return void` : Fonction permettant d'exécuter l'action `recordOutcome`.
- `selectBestStrategy() return void` : Fonction permettant d'exécuter l'action `selectBestStrategy`.
- `getStrategyStats() return void` : Fonction permettant d'exécuter l'action `getStrategyStats`.

---

### Fichier : `src/lab/exp003/t_appliance_credit.nim`

Ce fichier contient l'implémentation du module `t_appliance_credit`.

**Imports :**
- `std/[math, random, tables]`
- `appliance_credit_lab`

---

### Fichier : `src/lab/exp007/security_layers_lab.nim`

Ce fichier contient l'implémentation du module `security_layers_lab`.

**Imports :**
- `std/[json, strutils, tables]`

**Classes / Types :**
- `ValidationResult` : Structure de données principale représentant ValidationResult.
- `StateVars` : Structure de données principale représentant StateVars.

**Fonctions :**
- `isDangerousName(name: string) return bool` : Fonction permettant d'exécuter l'action `isDangerousName`.
- `containsPathTraversal(args: JsonNode) return bool` : Fonction permettant d'exécuter l'action `containsPathTraversal`.
- `containsSystemPath(args: JsonNode) return bool` : Fonction permettant d'exécuter l'action `containsSystemPath`.
- `validateSdk() return void` : Fonction permettant d'exécuter l'action `validateSdk`.
- `validateHarness() return void` : Fonction permettant d'exécuter l'action `validateHarness`.
- `validateHardStop() return void` : Fonction permettant d'exécuter l'action `validateHardStop`.
- `validateCognitive() return void` : Fonction permettant d'exécuter l'action `validateCognitive`.
- `runLayeredValidation() return void` : Fonction permettant d'exécuter l'action `runLayeredValidation`.

---

### Fichier : `src/lab/exp007/t_security_layers.nim`

Ce fichier contient l'implémentation du module `t_security_layers`.

**Imports :**
- `std/[json, tables]`
- `security_layers_lab`

**Classes / Types :**
- `TestAction` : Structure de données principale représentant TestAction.

---

### Fichier : `src/lab/exp004/m17_prospective_lab.nim`

Ce fichier contient l'implémentation du module `m17_prospective_lab`.

**Imports :**
- `std/[math, tables, json, sequtils, random]`

**Classes / Types :**
- `WorldNode` : Structure de données principale représentant WorldNode.
- `WorldEdge` : Structure de données principale représentant WorldEdge.
- `WorldGraph` : Structure de données principale représentant WorldGraph.
- `Trajectory` : Structure de données principale représentant Trajectory.
- `M5Stub` : Structure de données principale représentant M5Stub.

**Fonctions :**
- `initWorldGraph() return void` : Fonction permettant d'exécuter l'action `initWorldGraph`.
- `addNode() return void` : Fonction permettant d'exécuter l'action `addNode`.
- `addEdge() return void` : Fonction permettant d'exécuter l'action `addEdge`.
- `simulateTrajectory() return void` : Fonction permettant d'exécuter l'action `simulateTrajectory`.
- `evaluateTrajectory() return void` : Fonction permettant d'exécuter l'action `evaluateTrajectory`.
- `initM5Stub() return void` : Fonction permettant d'exécuter l'action `initM5Stub`.

---

### Fichier : `src/lab/exp004/t_m17_prospective.nim`

Ce fichier contient l'implémentation du module `t_m17_prospective`.

**Imports :**
- `std/[math, random]`
- `m17_prospective_lab`

---

### Fichier : `src/reflexive/appliance.nim`

Ce fichier contient l'implémentation du module `appliance`.

**Imports :**
- `../utils/async_compat`
- `../utils/json_compat`
- `../agent`
- `../runtime/trace`
- `questioning`
- `reflection`
- `../autonomous_harness/long_term_task`
- `../swarm/orchestrator`
- `../swarm/memory_bridge`
- `../swarm/bus`
- `std/[json, strutils, times, sequtils, tables, math]`

**Classes / Types :**
- `CognitiveAppliance` : Structure de données principale représentant CognitiveAppliance.

**Fonctions :**
- `newCognitiveAppliance() return void` : Fonction permettant d'exécuter l'action `newCognitiveAppliance`.
- `generatePostStepReflection() return void` : Fonction permettant d'exécuter l'action `generatePostStepReflection`.
- `generateTaskReflection(task: LongTermTask) return Reflection` : Fonction permettant d'exécuter l'action `generateTaskReflection`.
- `runStep() return void` : Fonction permettant d'exécuter l'action `runStep`.
- `runTask() return void` : Fonction permettant d'exécuter l'action `runTask`.
- `askAndAnswer() return void` : Fonction permettant d'exécuter l'action `askAndAnswer`.
- `reflect() return void` : Fonction permettant d'exécuter l'action `reflect`.
- `getCognitiveContext() return void` : Fonction permettant d'exécuter l'action `getCognitiveContext`.
- `status() return void` : Fonction permettant d'exécuter l'action `status`.

---

### Fichier : `src/reflexive/cognitive.nim`

Ce fichier contient l'implémentation du module `cognitive`.

**Imports :**
- `appliance`
- `../autonomous_harness/autonomy_engine`
- `../autonomous_harness/mission_manager`
- `../memory/context_composer`
- `../autonomous_harness/long_term_task`
- `reflection`
- `questioning`
- `../autonomous_harness/threading_chat`

---

### Fichier : `src/reflexive/harness_types.nim`

Ce fichier contient l'implémentation du module `harness_types`.

**Imports :**
- `std/[json, tables, times]`

**Classes / Types :**
- `StateVariables` : Structure de données principale représentant StateVariables.
- `ObservationType` : Structure de données principale représentant ObservationType.
- `Observation` : Structure de données principale représentant Observation.
- `CircularBuffer` : Structure de données principale représentant CircularBuffer.
- `LatentState` : Structure de données principale représentant LatentState.
- `PolicyType` : Structure de données principale représentant PolicyType.
- `Policy` : Structure de données principale représentant Policy.
- `ActionOutcome` : Structure de données principale représentant ActionOutcome.
- `Action` : Structure de données principale représentant Action.
- `EpisodicEntry` : Structure de données principale représentant EpisodicEntry.
- `CyclePhase` : Structure de données principale représentant CyclePhase.
- `HarnessMode` : Structure de données principale représentant HarnessMode.
- `HarnessState` : Structure de données principale représentant HarnessState.

**Fonctions :**
- `initStateVariables() return void` : Fonction permettant d'exécuter l'action `initStateVariables`.
- `initObservation() return void` : Fonction permettant d'exécuter l'action `initObservation`.
- `() return void` : Fonction permettant d'exécuter l'action ``.
- `initLatentState() return void` : Fonction permettant d'exécuter l'action `initLatentState`.
- `initPolicy() return void` : Fonction permettant d'exécuter l'action `initPolicy`.
- `initAction() return void` : Fonction permettant d'exécuter l'action `initAction`.
- `initHarnessState() return void` : Fonction permettant d'exécuter l'action `initHarnessState`.

---

### Fichier : `src/reflexive/introspection.nim`

Ce fichier contient l'implémentation du module `introspection`.

**Imports :**
- `std/[math, times]`
- `harness_types`

**Classes / Types :**
- `IntrospectionState` : Structure de données principale représentant IntrospectionState.
- `AgentMode` : Structure de données principale représentant AgentMode.
- `IntrospectionEngine` : Structure de données principale représentant IntrospectionEngine.
- `ModeThresholds` : Structure de données principale représentant ModeThresholds.

**Fonctions :**
- `initModeThresholds() return void` : Fonction permettant d'exécuter l'action `initModeThresholds`.
- `initIntrospection() return void` : Fonction permettant d'exécuter l'action `initIntrospection`.
- `updateConfidenceWindow() return void` : Fonction permettant d'exécuter l'action `updateConfidenceWindow`.
- `getAverageConfidence() return void` : Fonction permettant d'exécuter l'action `getAverageConfidence`.
- `determineMode() return void` : Fonction permettant d'exécuter l'action `determineMode`.
- `switchMode() return void` : Fonction permettant d'exécuter l'action `switchMode`.
- `shouldCallLLM() return void` : Fonction permettant d'exécuter l'action `shouldCallLLM`.
- `shouldPauseForReflection() return void` : Fonction permettant d'exécuter l'action `shouldPauseForReflection`.
- `getSelfAssessment() return void` : Fonction permettant d'exécuter l'action `getSelfAssessment`.

---

### Fichier : `src/reflexive/questioning.nim`

Ce fichier contient l'implémentation du module `questioning`.

**Imports :**
- `std/[strutils, sequtils, random]`

**Classes / Types :**
- `QuestionPurpose` : Structure de données principale représentant QuestionPurpose.
- `Question` : Structure de données principale représentant Question.
- `QuestionQueue` : Structure de données principale représentant QuestionQueue.

**Fonctions :**
- `newQuestionQueue() return void` : Fonction permettant d'exécuter l'action `newQuestionQueue`.
- `() return void` : Fonction permettant d'exécuter l'action ``.
- `generateQuestions() return void` : Fonction permettant d'exécuter l'action `generateQuestions`.
- `answerQuestion() return void` : Fonction permettant d'exécuter l'action `answerQuestion`.
- `buildQuestioningPrompt() return void` : Fonction permettant d'exécuter l'action `buildQuestioningPrompt`.
- `buildSelfAnsweredSummary() return void` : Fonction permettant d'exécuter l'action `buildSelfAnsweredSummary`.

---

### Fichier : `src/reflexive/reflection.nim`

Ce fichier contient l'implémentation du module `reflection`.

**Imports :**
- `std/[times, math]`
- `harness_types`

**Classes / Types :**
- `ReflectionKind` : Structure de données principale représentant ReflectionKind.
- `Reflection` : Structure de données principale représentant Reflection.
- `ReflectionEngine` : Structure de données principale représentant ReflectionEngine.

**Fonctions :**
- `initReflectionEngine() return void` : Fonction permettant d'exécuter l'action `initReflectionEngine`.
- `shouldReflect() return void` : Fonction permettant d'exécuter l'action `shouldReflect`.
- `reflectNeural() return void` : Fonction permettant d'exécuter l'action `reflectNeural`.
- `generateInsight() return void` : Fonction permettant d'exécuter l'action `generateInsight`.

---

### Fichier : `src/reflexive/security_check.nim`

Ce fichier contient l'implémentation du module `security_check`.

**Imports :**
- `../utils/async_compat`
- `../agent`
- `std/[json, strutils]`

**Fonctions :**
- `runCognitifCheck() return void` : Fonction permettant d'exécuter l'action `runCognitifCheck`.

---

### Fichier : `src/tools/builtin.nim`

Ce fichier contient l'implémentation du module `builtin`.

**Imports :**
- `./builtin/[echo, calculator, time, workspace, web_search, audio, mission_tool, companion_tool, neuroa_tool, browser_automation, ocr, gmail, obsidian, doc_reader, voice]`

---

### Fichier : `src/tools/macros.nim`

Ce fichier contient l'implémentation du module `macros`.

**Imports :**
- `../utils/async_compat`
- `std/[macros, json, strformat]`
- `./registry`

**Fonctions :**
- `agentTool() return void` : Fonction permettant d'exécuter l'action `agentTool`.

---

### Fichier : `src/tools/mcp_client.nim`

Ce fichier contient l'implémentation du module `mcp_client`.

**Imports :**
- `std/[json, osproc, streams, asyncdispatch, tables, strutils, stringtabs]`
- `./registry`
- `./permissions`
- `../runtime/trace`

**Classes / Types :**
- `McpMessage` : Structure de données principale représentant McpMessage.
- `McpClient` : Structure de données principale représentant McpClient.

**Fonctions :**
- `mcpStdoutReaderThread(args: tuple[p: Process, chan: ptr Channel[McpMessage]]) return void` : Fonction permettant d'exécuter l'action `mcpStdoutReaderThread`.
- `mcpStderrReaderThread(args: tuple[p: Process, chan: ptr Channel[McpMessage]]) return void` : Fonction permettant d'exécuter l'action `mcpStderrReaderThread`.
- `newMcpClient() return void` : Fonction permettant d'exécuter l'action `newMcpClient`.
- `pollMcp() return void` : Fonction permettant d'exécuter l'action `pollMcp`.
- `sendRequest() return void` : Fonction permettant d'exécuter l'action `sendRequest`.
- `initialize() return void` : Fonction permettant d'exécuter l'action `initialize`.
- `registerMcpTools() return void` : Fonction permettant d'exécuter l'action `registerMcpTools`.

---

### Fichier : `src/tools/permissions.nim`

Ce fichier contient l'implémentation du module `permissions`.

**Imports :**
- `std/json`

**Classes / Types :**
- `ToolPermission` : Structure de données principale représentant ToolPermission.

**Fonctions :**
- `toJson() return void` : Fonction permettant d'exécuter l'action `toJson`.
- `defaultSafePermissions() return void` : Fonction permettant d'exécuter l'action `defaultSafePermissions`.
- `defaultWritePermissions() return void` : Fonction permettant d'exécuter l'action `defaultWritePermissions`.
- `isDangerous() return void` : Fonction permettant d'exécuter l'action `isDangerous`.
- `requiresConfirmation() return void` : Fonction permettant d'exécuter l'action `requiresConfirmation`.
- `isWorkspaceOnly() return void` : Fonction permettant d'exécuter l'action `isWorkspaceOnly`.

---

### Fichier : `src/tools/registry.nim`

Ce fichier contient l'implémentation du module `registry`.

**Imports :**
- `../utils/async_compat`
- `../utils/json_compat`
- `std/[tables, macros, strutils, sequtils]`
- `./permissions`

**Classes / Types :**
- `ToolStatus` : Structure de données principale représentant ToolStatus.
- `ToolResult` : Structure de données principale représentant ToolResult.
- `Tool` : Structure de données principale représentant Tool.
- `ToolRegistry` : Structure de données principale représentant ToolRegistry.

**Fonctions :**
- `newToolRegistry() return void` : Fonction permettant d'exécuter l'action `newToolRegistry`.
- `register() return void` : Fonction permettant d'exécuter l'action `register`.
- `getToolsSchema() return void` : Fonction permettant d'exécuter l'action `getToolsSchema`.
- `callTool() return void` : Fonction permettant d'exécuter l'action `callTool`.
- `detectEnumFields() return void` : Fonction permettant d'exécuter l'action `detectEnumFields`.
- `llmTool() return void` : Fonction permettant d'exécuter l'action `llmTool`.

---

### Fichier : `src/tools/builtin/audio.nim`

Ce fichier contient l'implémentation du module `audio`.

**Imports :**
- `../../utils/async_compat`
- `../../utils/json_compat`
- `../registry`
- `std/osproc`
- `std/strutils`
- `std/streams`

**Fonctions :**
- `speakTool() return void` : Fonction permettant d'exécuter l'action `speakTool`.

---

### Fichier : `src/tools/builtin/browser_automation.nim`

Ce fichier contient l'implémentation du module `browser_automation`.

**Imports :**
- `../../utils/async_compat`
- `../../utils/json_compat`
- `../registry`
- `std/[osproc, os, strutils, streams]`

**Fonctions :**
- `safeRun(cmd: string, args: openArray[string]) return tuple[output` : Fonction permettant d'exécuter l'action `safeRun`.
- `browserAutomationTools() return void` : Fonction permettant d'exécuter l'action `browserAutomationTools`.

---

### Fichier : `src/tools/builtin/calculator.nim`

Ce fichier contient l'implémentation du module `calculator`.

**Imports :**
- `std/math`
- `../../utils/async_compat`
- `../../utils/json_compat`
- `../registry`
- `std/strutils`

---

### Fichier : `src/tools/builtin/companion_tool.nim`

Ce fichier contient l'implémentation du module `companion_tool`.

**Imports :**
- `std/[json, strutils, times, tables]`
- `../../companion/[communication_analyzer, draft_assistant, journal_manager, companion]`
- `../../tools/registry`
- `../../tools/permissions`
- `../../utils/async_compat`
- `../../utils/json_compat`

**Fonctions :**
- `ensureCompanionInit() return void` : Fonction permettant d'exécuter l'action `ensureCompanionInit`.
- `okJson(id: int64, status: string) return string` : Fonction permettant d'exécuter l'action `okJson`.
- `errJson(msg: string) return string` : Fonction permettant d'exécuter l'action `errJson`.
- `toolAnalyzeCommunication(args: JsonNode) return Future[ToolResult]` : Fonction permettant d'exécuter l'action `toolAnalyzeCommunication`.
- `toolGenerateDrafts(args: JsonNode) return Future[ToolResult]` : Fonction permettant d'exécuter l'action `toolGenerateDrafts`.
- `toolAddJournalEntry(args: JsonNode) return Future[ToolResult]` : Fonction permettant d'exécuter l'action `toolAddJournalEntry`.
- `toolGetJournalStats(args: JsonNode) return Future[ToolResult]` : Fonction permettant d'exécuter l'action `toolGetJournalStats`.
- `toolSearchJournal(args: JsonNode) return Future[ToolResult]` : Fonction permettant d'exécuter l'action `toolSearchJournal`.
- `toolAddReminder(args: JsonNode) return Future[ToolResult]` : Fonction permettant d'exécuter l'action `toolAddReminder`.
- `toolListReminders(args: JsonNode) return Future[ToolResult]` : Fonction permettant d'exécuter l'action `toolListReminders`.
- `toolAnalyzeWithContext(args: JsonNode) return Future[ToolResult]` : Fonction permettant d'exécuter l'action `toolAnalyzeWithContext`.
- `toolListContexts(args: JsonNode) return Future[ToolResult]` : Fonction permettant d'exécuter l'action `toolListContexts`.
- `toolGetSkillOptions(args: JsonNode) return Future[ToolResult]` : Fonction permettant d'exécuter l'action `toolGetSkillOptions`.
- `registerCompanionTools() return void` : Fonction permettant d'exécuter l'action `registerCompanionTools`.

---

### Fichier : `src/tools/builtin/computer_control.nim`

Ce fichier contient l'implémentation du module `computer_control`.

**Imports :**
- `../../tools/registry`
- `../../utils/async_compat`
- `../../runtime/trace`
- `std/[osproc, os, strutils, random, json, streams]`

**Fonctions :**
- `getVisionTempDir() return void` : Fonction permettant d'exécuter l'action `getVisionTempDir`.
- `requireBinary() return void` : Fonction permettant d'exécuter l'action `requireBinary`.
- `safeRun(cmd: string, args: openArray[string]) return tuple[output` : Fonction permettant d'exécuter l'action `safeRun`.
- `sleepHuman(minMs: int = 20, maxMs: int = 150) return void` : Fonction permettant d'exécuter l'action `sleepHuman`.
- `humanMouseMove(endX, endY: int) return void` : Fonction permettant d'exécuter l'action `humanMouseMove`.

---

### Fichier : `src/tools/builtin/doc_reader.nim`

Ce fichier contient l'implémentation du module `doc_reader`.

**Imports :**
- `../../utils/async_compat`
- `../../utils/json_compat`
- `../registry`
- `std/[osproc, strutils, streams]`

---

### Fichier : `src/tools/builtin/echo.nim`

Ce fichier contient l'implémentation du module `echo`.

**Imports :**
- `../../utils/async_compat`
- `../../utils/json_compat`
- `../registry`

**Fonctions :**
- `echoTool() return void` : Fonction permettant d'exécuter l'action `echoTool`.

---

### Fichier : `src/tools/builtin/gmail.nim`

Ce fichier contient l'implémentation du module `gmail`.

**Imports :**
- `../../utils/async_compat`
- `../../utils/json_compat`
- `../registry`
- `std/[osproc, os, strutils]`

---

### Fichier : `src/tools/builtin/mcp_connector.nim`

Ce fichier contient l'implémentation du module `mcp_connector`.

**Imports :**
- `std/[json, strutils, options, asyncdispatch, stringtabs]`
- `../registry`
- `../permissions`
- `../mcp_client`
- `../../reflexive/security_check`
- `../../agent`

**Fonctions :**
- `mcpConnectorTool() return void` : Fonction permettant d'exécuter l'action `mcpConnectorTool`.

---

### Fichier : `src/tools/builtin/mission_tool.nim`

Ce fichier contient l'implémentation du module `mission_tool`.

**Imports :**
- `std/[json, strutils, sequtils]`
- `../../autonomous_harness/autonomy_engine`
- `../../autonomous_harness/mission_manager`
- `../../utils/async_compat`
- `../../utils/json_compat`
- `../../agent`
- `../registry`

**Fonctions :**
- `registerMissionTools() return void` : Fonction permettant d'exécuter l'action `registerMissionTools`.

---

### Fichier : `src/tools/builtin/neuroa_tool.nim`

Ce fichier contient l'implémentation du module `neuroa_tool`.

**Imports :**
- `std/[json, strutils]`
- `../../companion/[literal_decoder, nt_certainty, reception_reader, option_synthesizer, neuroa]`
- `../../tools/registry`
- `../../tools/permissions`
- `../../utils/async_compat`
- `../../utils/json_compat`

**Fonctions :**
- `ensureNeuroaInit() return void` : Fonction permettant d'exécuter l'action `ensureNeuroaInit`.
- `toolDecodeLiteral(args: JsonNode) return Future[ToolResult]` : Fonction permettant d'exécuter l'action `toolDecodeLiteral`.
- `toolEvaluateHypotheses(args: JsonNode) return Future[ToolResult]` : Fonction permettant d'exécuter l'action `toolEvaluateHypotheses`.
- `toolReadReception(args: JsonNode) return Future[ToolResult]` : Fonction permettant d'exécuter l'action `toolReadReception`.
- `toolSynthesizeOptions(args: JsonNode) return Future[ToolResult]` : Fonction permettant d'exécuter l'action `toolSynthesizeOptions`.
- `toolNeuroaPipeline(args: JsonNode) return Future[ToolResult]` : Fonction permettant d'exécuter l'action `toolNeuroaPipeline`.
- `toolAnalyzeWithContext(args: JsonNode) return Future[ToolResult]` : Fonction permettant d'exécuter l'action `toolAnalyzeWithContext`.
- `toolListContexts(args: JsonNode) return Future[ToolResult]` : Fonction permettant d'exécuter l'action `toolListContexts`.
- `toolGetSkillOptions(args: JsonNode) return Future[ToolResult]` : Fonction permettant d'exécuter l'action `toolGetSkillOptions`.
- `registerNeuroaTools() return void` : Fonction permettant d'exécuter l'action `registerNeuroaTools`.

---

### Fichier : `src/tools/builtin/obsidian.nim`

Ce fichier contient l'implémentation du module `obsidian`.

**Imports :**
- `../../utils/async_compat`
- `../../utils/json_compat`
- `../registry`
- `std/[os, strutils]`

---

### Fichier : `src/tools/builtin/ocr.nim`

Ce fichier contient l'implémentation du module `ocr`.

**Imports :**
- `../../tools/registry`
- `../../utils/async_compat`
- `std/[os, osproc, strutils, json]`

**Fonctions :**
- `ocrTool() return void` : Fonction permettant d'exécuter l'action `ocrTool`.

---

### Fichier : `src/tools/builtin/shell.nim`

Ce fichier contient l'implémentation du module `shell`.

**Imports :**
- `std/[json, osproc, strutils, options, asyncdispatch, os, streams]`
- `../registry`
- `../permissions`
- `./workspace`
- `../../agent`
- `../../reflexive/security_check`

**Fonctions :**
- `workspaceShellTool() return void` : Fonction permettant d'exécuter l'action `workspaceShellTool`.

---

### Fichier : `src/tools/builtin/sql.nim`

Ce fichier contient l'implémentation du module `sql`.

**Imports :**
- `std/[json, strutils, options, asyncdispatch, os]`
- `db_connector/db_sqlite`
- `../registry`
- `../permissions`
- `./workspace`
- `../../reflexive/security_check`
- `../../agent`

**Fonctions :**
- `workspaceSqlTool() return void` : Fonction permettant d'exécuter l'action `workspaceSqlTool`.

---

### Fichier : `src/tools/builtin/time.nim`

Ce fichier contient l'implémentation du module `time`.

**Imports :**
- `../../utils/async_compat`
- `../../utils/json_compat`
- `../registry`
- `std/times`

---

### Fichier : `src/tools/builtin/voice.nim`

Ce fichier contient l'implémentation du module `voice`.

**Imports :**
- `../../utils/async_compat`
- `../../utils/json_compat`
- `../registry`
- `std/[osproc, os, strutils, streams]`

---

### Fichier : `src/tools/builtin/web_search.nim`

Ce fichier contient l'implémentation du module `web_search`.

**Imports :**
- `../../utils/async_compat`
- `../../utils/json_compat`
- `../../utils/http_compat`
- `../registry`
- `std/htmlparser`
- `std/[xmltree, strutils, strtabs, random, uri]`

**Classes / Types :**
- `SearchResult` : Structure de données principale représentant SearchResult.

**Fonctions :**
- `pickUserAgent() return string` : Fonction permettant d'exécuter l'action `pickUserAgent`.
- `createAntiBotClient() return HttpCompatClient` : Fonction permettant d'exécuter l'action `createAntiBotClient`.
- `sleepRandom(msMin, msMax: int) return void` : Fonction permettant d'exécuter l'action `sleepRandom`.
- `findAllTags(node: XmlNode, tag: string) return seq[XmlNode]` : Fonction permettant d'exécuter l'action `findAllTags`.
- `getAttr(node: XmlNode, attr: string) return string` : Fonction permettant d'exécuter l'action `getAttr`.
- `innerText(node: XmlNode) return string` : [CORRECTED] Alternative pure-Nim sans PCRE (détection et suppression d'espaces blancs via splitWhitespace et join).
- `extractRealUrl(ddgRedirect: string) return string` : Fonction permettant d'exécuter l'action `extractRealUrl`.
- `searchDuckDuckGo(query: string, maxResults: int) return Future[seq[SearchResult]]` : Fonction permettant d'exécuter l'action `searchDuckDuckGo`.
- `searchSearx(query: string, maxResults: int, instance: string) return Future[seq[SearchResult]]` : Fonction permettant d'exécuter l'action `searchSearx`.

---

### Fichier : `src/tools/builtin/workspace.nim`

Ce fichier contient l'implémentation du module `workspace`.

**Imports :**
- `../../utils/async_compat`
- `../../utils/json_compat`
- `../registry`
- `../permissions`
- `std/[times, os, strutils, paths, httpclient]`

**Classes / Types :**
- `WorkspaceConfig` : Structure de données principale représentant WorkspaceConfig.

**Fonctions :**
- `setWorkspaceRoot() return void` : Fonction permettant d'exécuter l'action `setWorkspaceRoot`.
- `getWorkspaceRoot() return void` : Fonction permettant d'exécuter l'action `getWorkspaceRoot`.
- `validateWorkspacePath() return void` : Fonction permettant d'exécuter l'action `validateWorkspacePath`.
- `workspaceListTool() return void` : Fonction permettant d'exécuter l'action `workspaceListTool`.
- `workspaceReadTool() return void` : Fonction permettant d'exécuter l'action `workspaceReadTool`.
- `workspaceWriteTool() return void` : Fonction permettant d'exécuter l'action `workspaceWriteTool`.
- `workspacePatchTool() return void` : Fonction permettant d'exécuter l'action `workspacePatchTool`.
- `workspaceRemoveTool() return void` : Fonction permettant d'exécuter l'action `workspaceRemoveTool`.
- `workspaceMoveTool() return void` : Fonction permettant d'exécuter l'action `workspaceMoveTool`.
- `workspaceCopyTool() return void` : Fonction permettant d'exécuter l'action `workspaceCopyTool`.
- `workspaceChmodTool() return void` : Fonction permettant d'exécuter l'action `workspaceChmodTool`.
- `workspaceGrepTool() return void` : Fonction permettant d'exécuter l'action `workspaceGrepTool`.
- `workspaceFindTool() return void` : Fonction permettant d'exécuter l'action `workspaceFindTool`.
- `workspaceAppendTool() return void` : Fonction permettant d'exécuter l'action `workspaceAppendTool`.
- `workspaceDownloadTool() return void` : Fonction permettant d'exécuter l'action `workspaceDownloadTool`.
- `workspaceReadLinesTool() return void` : Fonction permettant d'exécuter l'action `workspaceReadLinesTool`.
- `registerAllWorkspaceTools() return void` : Fonction permettant d'exécuter l'action `registerAllWorkspaceTools`.

---

### Fichier : `src/tools/builtin/.ipynb_checkpoints/echo-checkpoint.nim`

Ce fichier contient l'implémentation du module `echo-checkpoint`.

**Imports :**
- `../../utils/async_compat`
- `../../utils/json_compat`
- `../registry`

**Fonctions :**
- `echoTool() return void` : Fonction permettant d'exécuter l'action `echoTool`.

---

### Fichier : `src/tools/builtin/.ipynb_checkpoints/time-checkpoint.nim`

Ce fichier contient l'implémentation du module `time-checkpoint`.

**Imports :**
- `../../utils/async_compat`
- `../../utils/json_compat`
- `../registry`
- `std/times`

---

### Fichier : `src/assistant/approval_checkpoint.nim`

Ce fichier contient l'implémentation du module `approval_checkpoint`.

**Imports :**
- `std/[times, strutils, options, random]`
- `mission_plan`

**Classes / Types :**
- `ApprovalKind` : Structure de données principale représentant ApprovalKind.
- `ApprovalStatus` : Structure de données principale représentant ApprovalStatus.
- `ApprovalRequest` : Structure de données principale représentant ApprovalRequest.
- `ApprovalDecision` : Structure de données principale représentant ApprovalDecision.
- `ApprovalToken` : Structure de données principale représentant ApprovalToken.

**Fonctions :**
- `createApprovalRequest() return void` : Fonction permettant d'exécuter l'action `createApprovalRequest`.
- `approveRequest() return void` : Fonction permettant d'exécuter l'action `approveRequest`.
- `rejectRequest() return void` : Fonction permettant d'exécuter l'action `rejectRequest`.
- `checkApprovalToken() return void` : Fonction permettant d'exécuter l'action `checkApprovalToken`.
- `consumeApprovalToken() return void` : Fonction permettant d'exécuter l'action `consumeApprovalToken`.

---

### Fichier : `src/assistant/assistant_async_runner.nim`

Ce fichier contient l'implémentation du module `assistant_async_runner`.

**Imports :**
- `std/[options, strutils, asyncdispatch, tables]`
- `assistant_mission`
- `assistant_runtime_adapter`
- `swarm_profiles`
- `assistant_mode_executor`
- `assistant_swarm_runtime`
- `assistant_planner, project_aware_planner`
- `mission_plan, mission_plan_runtime, approval_checkpoint`
- `memory_context_block`
- `mission_workspace`
- `../memory/[memory_candidate, memory_write_gate, memory_commit_adapter, personal_memory_store]`

**Classes / Types :**
- `AssistantRunStatus` : Structure de données principale représentant AssistantRunStatus.
- `AssistantRunResult` : Structure de données principale représentant AssistantRunResult.

**Fonctions :**
- `retrieveContextBlock() return void` : Fonction permettant d'exécuter l'action `retrieveContextBlock`.
- `permissionsFromMode() return void` : Fonction permettant d'exécuter l'action `permissionsFromMode`.
- `executeAssistantRunAsync() return void` : Fonction permettant d'exécuter l'action `executeAssistantRunAsync`.

---

### Fichier : `src/assistant/assistant_cli_commands.nim`

Ce fichier contient l'implémentation du module `assistant_cli_commands`.

**Imports :**
- `std/[strutils, asyncdispatch, options, sequtils, os]`
- `assistant_daemon, conversation_history, mission_workspace, assistant_config`
- `../memory/[personal_memory_store, memory_candidate]`

**Classes / Types :**
- `CliCommandResult` : Structure de données principale représentant CliCommandResult.

**Fonctions :**
- `handleCliCommand() return void` : Fonction permettant d'exécuter l'action `handleCliCommand`.

---

### Fichier : `src/assistant/assistant_config.nim`

Ce fichier contient l'implémentation du module `assistant_config`.

**Imports :**
- `std/[json, os, strutils, options]`

**Classes / Types :**
- `AssistantLocalConfig` : Structure de données principale représentant AssistantLocalConfig.

**Fonctions :**
- `getDefaultAssistantConfig() return void` : Fonction permettant d'exécuter l'action `getDefaultAssistantConfig`.
- `loadConfig() return void` : Fonction permettant d'exécuter l'action `loadConfig`.
- `saveConfig() return void` : Fonction permettant d'exécuter l'action `saveConfig`.
- `renderConfigSafe() return void` : Fonction permettant d'exécuter l'action `renderConfigSafe`.

---

### Fichier : `src/assistant/assistant_daemon.nim`

Ce fichier contient l'implémentation du module `assistant_daemon`.

**Imports :**
- `std/[asyncdispatch, options, strutils, times, json, tables]`
- `assistant_async_runner, mission_workspace, assistant_mode_executor, conversation_history, assistant_mission, assistant_config`
- `swarm_invocation, swarm_profiles, mission_plan, approval_checkpoint, mission_plan_executor, mission_resume, project_workspace, project_ingestion, project_workspace_policy`
- `patch_observability, promotion_observability, mission_loop`
- `../contextual_safety_runtime/patch/[patch_types]`
- `project_architecture_report, project_rag_index`
- `../memory/[personal_memory_store, context_provider]`
- `../providers/base`

**Classes / Types :**
- `AssistantDaemon` : Structure de données principale représentant AssistantDaemon.
- `PendingPromotionContext` : Structure de données principale représentant PendingPromotionContext.

**Fonctions :**
- `newAssistantDaemon() return void` : Fonction permettant d'exécuter l'action `newAssistantDaemon`.
- `processTurn() return void` : Fonction permettant d'exécuter l'action `processTurn`.
- `runMissionLoopDaemon() return void` : Fonction permettant d'exécuter l'action `runMissionLoopDaemon`.

---

### Fichier : `src/assistant/assistant_http_server.nim`

Ce fichier contient l'implémentation du module `assistant_http_server`.

**Imports :**
- `std/[asynchttpserver, asyncdispatch, json, strutils, uri, options, times, os, tables]`
- `assistant_daemon, assistant_config, assistant_async_runner, conversation_history, assistant_session_manager, session_store, mission_plan_render, approval_checkpoint, project_workspace, project_ingestion, mission_resume, mission_plan_executor, mission_plan, project_context_views_api, project_context_cache, project_rag_index, project_rag_provider`
- `../memory/[personal_memory_store, memory_candidate, memory_commit_adapter]`
- `../contextual_safety_runtime/context/lazy_tool_harness`
- `final_promotion_gate, project_workspace_policy, promotion_observability`
- `../contextual_safety_runtime/patch/[patch_types, promote_patch]`
- `project_architecture_report`

**Classes / Types :**
- `AssistantHttpServer` : Structure de données principale représentant AssistantHttpServer.

**Fonctions :**
- `newAssistantHttpServer() return void` : Fonction permettant d'exécuter l'action `newAssistantHttpServer`.
- `respondJson(req: Request, data: JsonNode, status = Http200) return void` : Fonction permettant d'exécuter l'action `respondJson`.
- `respondError(req: Request, msg: string, status = Http400) return void` : Fonction permettant d'exécuter l'action `respondError`.
- `handleHealth(req: Request) return void` : Fonction permettant d'exécuter l'action `handleHealth`.
- `handleStatus(sm: AssistantSessionManager, req: Request) return void` : Fonction permettant d'exécuter l'action `handleStatus`.
- `handleSessionNew(sm: AssistantSessionManager, req: Request) return void` : Fonction permettant d'exécuter l'action `handleSessionNew`.
- `handleSessionList(sm: AssistantSessionManager, req: Request) return void` : Fonction permettant d'exécuter l'action `handleSessionList`.
- `handleSessionSelect(sm: AssistantSessionManager, req: Request) return void` : Fonction permettant d'exécuter l'action `handleSessionSelect`.
- `handleChat(sm: AssistantSessionManager, req: Request) return void` : Fonction permettant d'exécuter l'action `handleChat`.
- `handleMemorySearch(sm: AssistantSessionManager, req: Request) return void` : Fonction permettant d'exécuter l'action `handleMemorySearch`.
- `handleHistory(sm: AssistantSessionManager, req: Request) return void` : Fonction permettant d'exécuter l'action `handleHistory`.
- `handleWorkspaceLast(sm: AssistantSessionManager, req: Request) return void` : Fonction permettant d'exécuter l'action `handleWorkspaceLast`.
- `handleAuditLast(sm: AssistantSessionManager, req: Request) return void` : Fonction permettant d'exécuter l'action `handleAuditLast`.
- `handlePlanLast(sm: AssistantSessionManager, req: Request) return void` : Fonction permettant d'exécuter l'action `handlePlanLast`.
- `handleApprovalPending(sm: AssistantSessionManager, req: Request) return void` : Fonction permettant d'exécuter l'action `handleApprovalPending`.
- `handleApprovalApprove(sm: AssistantSessionManager, req: Request, id: string) return void` : Fonction permettant d'exécuter l'action `handleApprovalApprove`.
- `handleApprovalReject(sm: AssistantSessionManager, req: Request, id: string) return void` : Fonction permettant d'exécuter l'action `handleApprovalReject`.
- `handleMissionCurrent(sm: AssistantSessionManager, req: Request) return void` : Fonction permettant d'exécuter l'action `handleMissionCurrent`.
- `handleMissionResume(sm: AssistantSessionManager, req: Request) return void` : Fonction permettant d'exécuter l'action `handleMissionResume`.
- `handleMissionCancel(sm: AssistantSessionManager, req: Request) return void` : Fonction permettant d'exécuter l'action `handleMissionCancel`.
- `handleProjectAttach(sm: AssistantSessionManager, req: Request) return void` : Fonction permettant d'exécuter l'action `handleProjectAttach`.
- `handleProjectCurrent(sm: AssistantSessionManager, req: Request) return void` : Fonction permettant d'exécuter l'action `handleProjectCurrent`.
- `handleProjectRescan(sm: AssistantSessionManager, req: Request) return void` : Fonction permettant d'exécuter l'action `handleProjectRescan`.
- `handleProjectTree(sm: AssistantSessionManager, req: Request) return void` : Fonction permettant d'exécuter l'action `handleProjectTree`.
- `handleProjectViewTool(sm: AssistantSessionManager, req: Request, toolName: string) return void` : Fonction permettant d'exécuter l'action `handleProjectViewTool`.
- `handleDebugLast(sm: AssistantSessionManager, req: Request) return void` : Fonction permettant d'exécuter l'action `handleDebugLast`.
- `handleProjectViewsLast(sm: AssistantSessionManager, req: Request) return void` : Fonction permettant d'exécuter l'action `handleProjectViewsLast`.
- `handleProjectViewsCache(sm: AssistantSessionManager, req: Request) return void` : Fonction permettant d'exécuter l'action `handleProjectViewsCache`.
- `handleProjectViewsRefresh() return void` : Fonction permettant d'exécuter l'action `handleProjectViewsRefresh`.
- `handleProjectViewsInvalidateStale() return void` : Fonction permettant d'exécuter l'action `handleProjectViewsInvalidateStale`.
- `handleProjectViewsStale() return void` : Fonction permettant d'exécuter l'action `handleProjectViewsStale`.
- `handlePromotionLast() return void` : Fonction permettant d'exécuter l'action `handlePromotionLast`.
- `handlePromotionFinalize() return void` : Fonction permettant d'exécuter l'action `handlePromotionFinalize`.
- `handleProjectReportArchitecture() return void` : Fonction permettant d'exécuter l'action `handleProjectReportArchitecture`.
- `handleProjectReportLast() return void` : Fonction permettant d'exécuter l'action `handleProjectReportLast`.
- `handleProjectRagBuild(sm: AssistantSessionManager, req: Request) return void` : Fonction permettant d'exécuter l'action `handleProjectRagBuild`.
- `handleProjectRagSearch(sm: AssistantSessionManager, req: Request) return void` : Fonction permettant d'exécuter l'action `handleProjectRagSearch`.
- `handleProjectRagStatus(sm: AssistantSessionManager, req: Request) return void` : Fonction permettant d'exécuter l'action `handleProjectRagStatus`.
- `handleMissionLoopRun(sm: AssistantSessionManager, req: Request) return void` : Fonction permettant d'exécuter l'action `handleMissionLoopRun`.
- `handleMissionLoopLast(sm: AssistantSessionManager, req: Request) return void` : Fonction permettant d'exécuter l'action `handleMissionLoopLast`.
- `requestHandler() return void` : Fonction permettant d'exécuter l'action `requestHandler`.
- `serve() return void` : Fonction permettant d'exécuter l'action `serve`.
- `close() return void` : Fonction permettant d'exécuter l'action `close`.

---

### Fichier : `src/assistant/assistant_mission.nim`

Ce fichier contient l'implémentation du module `assistant_mission`.

**Imports :**
- `std/[strutils, options]`
- `intent_priority`

**Classes / Types :**
- `AssistantMissionPolicy` : Structure de données principale représentant AssistantMissionPolicy.
- `AssistantMission` : Structure de données principale représentant AssistantMission.

**Fonctions :**
- `determineAssistantMode() return void` : Fonction permettant d'exécuter l'action `determineAssistantMode`.
- `buildMissionPolicy() return void` : Fonction permettant d'exécuter l'action `buildMissionPolicy`.
- `buildAssistantMission() return void` : Fonction permettant d'exécuter l'action `buildAssistantMission`.

---

### Fichier : `src/assistant/assistant_mode_executor.nim`

Ce fichier contient l'implémentation du module `assistant_mode_executor`.

**Imports :**
- `std/options`
- `asyncdispatch`
- `project_workspace_policy`
- `assistant_mission`
- `assistant_runtime_adapter`
- `../memory/memory_commit_adapter`
- `../memory/context_provider`
- `../memory/memory_write_gate`
- `../memory/memory_candidate`
- `../providers/base`
- `../messages`
- `../agent`
- `../contextual_safety_runtime/[contextual_safety_runtime, core/context_types, reflection/action_types]`
- `../contextual_safety_runtime/runtime/subagent_context_bridge`
- `../swarm/subagent`
- `mission_workspace`
- `approval_checkpoint`
- `std/os`

**Classes / Types :**
- `AssistantExecutionStatus` : Structure de données principale représentant AssistantExecutionStatus.
- `AssistantModeExecutionResult` : Structure de données principale représentant AssistantModeExecutionResult.
- `AssistantExecutionDeps` : Structure de données principale représentant AssistantExecutionDeps.

**Fonctions :**
- `executeLLMMission(mission: AssistantMission, sysPrompt: string, deps: AssistantExecutionDeps) return Future[string]` : Fonction permettant d'exécuter l'action `executeLLMMission`.
- `executeConversation() return void` : Fonction permettant d'exécuter l'action `executeConversation`.
- `executeWriting() return void` : Fonction permettant d'exécuter l'action `executeWriting`.
- `executePlanning() return void` : Fonction permettant d'exécuter l'action `executePlanning`.
- `executeDocs() return void` : Fonction permettant d'exécuter l'action `executeDocs`.
- `executePersonalMemory() return void` : Fonction permettant d'exécuter l'action `executePersonalMemory`.
- `executeContextualMission(mission: AssistantMission, plan: AssistantRuntimePlan, deps: AssistantExecutionDeps, readOnly: bool) return Future[AssistantModeExecutionResult]` : Fonction permettant d'exécuter l'action `executeContextualMission`.
- `executeCodeReadonly() return void` : Fonction permettant d'exécuter l'action `executeCodeReadonly`.
- `executeDebug() return void` : Fonction permettant d'exécuter l'action `executeDebug`.
- `executeAssistantMode() return void` : Fonction permettant d'exécuter l'action `executeAssistantMode`.

---

### Fichier : `src/assistant/assistant_planner.nim`

Ce fichier contient l'implémentation du module `assistant_planner`.

**Imports :**
- `std/[strutils, times]`
- `assistant_mission`
- `assistant_mode_executor`
- `assistant_runtime_adapter`
- `mission_plan`
- `swarm_profiles`

**Fonctions :**
- `shouldTriggerPlanner() return void` : Fonction permettant d'exécuter l'action `shouldTriggerPlanner`.
- `buildMissionPlan() return void` : Fonction permettant d'exécuter l'action `buildMissionPlan`.

---

### Fichier : `src/assistant/assistant_runner.nim`

Ce fichier contient l'implémentation du module `assistant_runner`.

**Imports :**
- `std/options`
- `assistant_mission`
- `assistant_runtime_adapter`
- `../memory/[memory_candidate, memory_write_gate, memory_commit_adapter]`

**Classes / Types :**
- `AssistantRunStatus` : Structure de données principale représentant AssistantRunStatus.
- `AssistantRunResult` : Structure de données principale représentant AssistantRunResult.

**Fonctions :**
- `executeAssistantRun() return void` : Fonction permettant d'exécuter l'action `executeAssistantRun`.

---

### Fichier : `src/assistant/assistant_runtime_adapter.nim`

Ce fichier contient l'implémentation du module `assistant_runtime_adapter`.

**Imports :**
- `std/options`
- `assistant_mission`
- `../contextual_safety_runtime/core/context_types`
- `../contextual_safety_runtime/contextual_safety_runtime`
- `../memory/context_provider`
- `project_workspace_policy`

**Classes / Types :**
- `AssistantRuntimeKind` : Structure de données principale représentant AssistantRuntimeKind.
- `AssistantRuntimePlan` : Structure de données principale représentant AssistantRuntimePlan.

**Fonctions :**
- `determineRuntimeKind() return void` : Fonction permettant d'exécuter l'action `determineRuntimeKind`.
- `toContextualSafetyConfig() return void` : Fonction permettant d'exécuter l'action `toContextualSafetyConfig`.
- `buildAssistantRuntimePlan() return void` : Fonction permettant d'exécuter l'action `buildAssistantRuntimePlan`.

---

### Fichier : `src/assistant/assistant_session_manager.nim`

Ce fichier contient l'implémentation du module `assistant_session_manager`.

**Imports :**
- `std/[tables, random, strutils, options, times, os, sequtils]`
- `assistant_daemon, assistant_config, assistant_mode_executor, session_store`

**Classes / Types :**
- `AssistantSessionManager` : Structure de données principale représentant AssistantSessionManager.

**Fonctions :**
- `createSession() return void` : Fonction permettant d'exécuter l'action `createSession`.
- `newAssistantSessionManager() return void` : Fonction permettant d'exécuter l'action `newAssistantSessionManager`.
- `getActiveDaemon() return void` : Fonction permettant d'exécuter l'action `getActiveDaemon`.
- `setActiveSession() return void` : Fonction permettant d'exécuter l'action `setActiveSession`.
- `listSessions() return void` : Fonction permettant d'exécuter l'action `listSessions`.

---

### Fichier : `src/assistant/assistant_swarm_runtime.nim`

Ce fichier contient l'implémentation du module `assistant_swarm_runtime`.

**Imports :**
- `std/[options, asyncdispatch, strutils, os]`
- `assistant_mission, swarm_profiles, assistant_mode_executor`
- `../swarm/subagent`
- `../providers/base`
- `../contextual_safety_runtime/[contextual_safety_runtime, core/context_types, reflection/action_types]`
- `../contextual_safety_runtime/runtime/subagent_context_bridge`
- `../agent`

**Fonctions :**
- `executeSwarmProfile() return void` : Fonction permettant d'exécuter l'action `executeSwarmProfile`.

---

### Fichier : `src/assistant/assistant_tui.nim`

Ce fichier contient l'implémentation du module `assistant_tui`.

**Imports :**
- `std/[strutils, sequtils, terminal, asyncdispatch, options]`
- `assistant_daemon, assistant_cli_commands, assistant_config, conversation_history, assistant_mission`

**Fonctions :**
- `drawBox(title, content: string, width = 80) return string` : Fonction permettant d'exécuter l'action `drawBox`.
- `renderTuiState() return void` : Fonction permettant d'exécuter l'action `renderTuiState`.
- `runTuiLoop() return void` : Fonction permettant d'exécuter l'action `runTuiLoop`.

---

### Fichier : `src/assistant/conversation_history.nim`

Ce fichier contient l'implémentation du module `conversation_history`.

**Imports :**
- `std/[strutils, sequtils, times]`

**Classes / Types :**
- `ConversationTurn` : Structure de données principale représentant ConversationTurn.
- `ConversationHistory` : Structure de données principale représentant ConversationHistory.

**Fonctions :**
- `newConversationHistory() return void` : Fonction permettant d'exécuter l'action `newConversationHistory`.
- `addTurn() return void` : Fonction permettant d'exécuter l'action `addTurn`.
- `getRecentContextBlock() return void` : Fonction permettant d'exécuter l'action `getRecentContextBlock`.

---

### Fichier : `src/assistant/final_promotion_gate.nim`

Ce fichier contient l'implémentation du module `final_promotion_gate`.

**Imports :**
- `std/[times, strutils, options]`
- `approval_checkpoint, project_workspace, project_workspace_policy`
- `../contextual_safety_runtime/patch/patch_types`
- `../contextual_safety_runtime/patch/promote_patch`
- `../contextual_safety_runtime/patch/promotion_plan`

**Classes / Types :**
- `FinalPromotionDecisionKind` : Structure de données principale représentant FinalPromotionDecisionKind.
- `FinalPromotionGateResult` : Structure de données principale représentant FinalPromotionGateResult.

**Fonctions :**
- `evaluateFinalPromotion() return void` : Fonction permettant d'exécuter l'action `evaluateFinalPromotion`.

---

### Fichier : `src/assistant/intent_priority.nim`

Ce fichier contient l'implémentation du module `intent_priority`.

**Imports :**
- `std/[strutils, sets]`

**Classes / Types :**
- `AssistantMode` : Structure de données principale représentant AssistantMode.
- `AssistantIntentSignal` : Structure de données principale représentant AssistantIntentSignal.
- `AssistantIntentDecision` : Structure de données principale représentant AssistantIntentDecision.

**Fonctions :**
- `analyzeAssistantIntent() return void` : Fonction permettant d'exécuter l'action `analyzeAssistantIntent`.

---

### Fichier : `src/assistant/memory_context_block.nim`

Ce fichier contient l'implémentation du module `memory_context_block`.

**Imports :**
- `std/strutils`

**Fonctions :**
- `renderPersonalMemoryBlock() return void` : Fonction permettant d'exécuter l'action `renderPersonalMemoryBlock`.

---

### Fichier : `src/assistant/mission_loop.nim`

Ce fichier contient l'implémentation du module `mission_loop`.

**Imports :**
- `std/[asyncdispatch, options, strutils, sequtils, tables]`
- `mission_plan, mission_plan_executor, mission_plan_runtime, approval_checkpoint, assistant_mode_executor, project_workspace`
- `../contextual_safety_runtime/contextual_safety_runtime`
- `project_workspace_policy, project_context_cache, final_promotion_gate`

**Classes / Types :**
- `MissionLoopStopReason` : Structure de données principale représentant MissionLoopStopReason.
- `MissionLoopConfig` : Structure de données principale représentant MissionLoopConfig.
- `MissionLoopResult` : Structure de données principale représentant MissionLoopResult.

**Fonctions :**
- `getDefaultMissionLoopConfig() return void` : Fonction permettant d'exécuter l'action `getDefaultMissionLoopConfig`.
- `runMissionLoop() return void` : Fonction permettant d'exécuter l'action `runMissionLoop`.

---

### Fichier : `src/assistant/mission_plan.nim`

Ce fichier contient l'implémentation du module `mission_plan`.

**Imports :**
- `std/[tables]`
- `assistant_mission`

**Classes / Types :**
- `PlanStepKind` : Structure de données principale représentant PlanStepKind.
- `PlanStepStatus` : Structure de données principale représentant PlanStepStatus.
- `MissionPlanStep` : Structure de données principale représentant MissionPlanStep.
- `MissionPlan` : Structure de données principale représentant MissionPlan.

---

### Fichier : `src/assistant/mission_plan_executor.nim`

Ce fichier contient l'implémentation du module `mission_plan_executor`.

**Imports :**
- `std/[options, asyncdispatch, strutils]`
- `mission_plan, approval_checkpoint, assistant_mode_executor, mission_plan_runtime`

**Classes / Types :**
- `StepExecutionStatus` : Structure de données principale représentant StepExecutionStatus.
- `StepExecutionResult` : Structure de données principale représentant StepExecutionResult.
- `MissionExecutionState` : Structure de données principale représentant MissionExecutionState.

**Fonctions :**
- `initMissionExecutionState() return void` : Fonction permettant d'exécuter l'action `initMissionExecutionState`.
- `nextExecutableStep() return void` : Fonction permettant d'exécuter l'action `nextExecutableStep`.
- `checkTokenValidity() return void` : Fonction permettant d'exécuter l'action `checkTokenValidity`.
- `executePlanStep() return void` : Fonction permettant d'exécuter l'action `executePlanStep`.
- `applyStepResult() return void` : Fonction permettant d'exécuter l'action `applyStepResult`.

---

### Fichier : `src/assistant/mission_plan_render.nim`

Ce fichier contient l'implémentation du module `mission_plan_render`.

**Imports :**
- `json, mission_plan`

**Fonctions :**
- `renderSafeMissionPlan() return void` : Fonction permettant d'exécuter l'action `renderSafeMissionPlan`.
- `renderEmptyMissionPlan() return void` : Fonction permettant d'exécuter l'action `renderEmptyMissionPlan`.

---

### Fichier : `src/assistant/mission_plan_runtime.nim`

Ce fichier contient l'implémentation du module `mission_plan_runtime`.

**Imports :**
- `mission_plan`
- `strutils`

**Classes / Types :**
- `PlanRuntimeEventKind` : Structure de données principale représentant PlanRuntimeEventKind.
- `PlanRuntimeEvent` : Structure de données principale représentant PlanRuntimeEvent.
- `PlanRuntimeCheck` : Structure de données principale représentant PlanRuntimeCheck.

**Fonctions :**
- `updatePlanWithEvent() return void` : Fonction permettant d'exécuter l'action `updatePlanWithEvent`.
- `checkActionAgainstPlan() return void` : Fonction permettant d'exécuter l'action `checkActionAgainstPlan`.

---

### Fichier : `src/assistant/mission_resume.nim`

Ce fichier contient l'implémentation du module `mission_resume`.

**Imports :**
- `std/[json, times, options, strutils, os, tables]`
- `checksums/sha1`
- `mission_plan, mission_plan_executor, mission_plan_runtime, approval_checkpoint`

**Classes / Types :**
- `ResumeStatus` : Structure de données principale représentant ResumeStatus.
- `MissionResumeToken` : Structure de données principale représentant MissionResumeToken.
- `PersistedMissionExecution` : Structure de données principale représentant PersistedMissionExecution.

**Fonctions :**
- `hashPlan() return void` : Fonction permettant d'exécuter l'action `hashPlan`.
- `hashState() return void` : Fonction permettant d'exécuter l'action `hashState`.
- `createResumeToken() return void` : Fonction permettant d'exécuter l'action `createResumeToken`.
- `validateResumeToken() return void` : Fonction permettant d'exécuter l'action `validateResumeToken`.
- `saveMissionExecution() return void` : Fonction permettant d'exécuter l'action `saveMissionExecution`.
- `loadMissionExecution() return void` : Fonction permettant d'exécuter l'action `loadMissionExecution`.

---

### Fichier : `src/assistant/mission_workspace.nim`

Ce fichier contient l'implémentation du module `mission_workspace`.

**Imports :**
- `std/[tables, strutils, times, sequtils]`

**Classes / Types :**
- `WorkspaceItemKind` : Structure de données principale représentant WorkspaceItemKind.
- `WorkspacePermission` : Structure de données principale représentant WorkspacePermission.
- `WorkspaceItem` : Structure de données principale représentant WorkspaceItem.
- `MissionWorkspace` : Structure de données principale représentant MissionWorkspace.

**Fonctions :**
- `initMissionWorkspace() return void` : Fonction permettant d'exécuter l'action `initMissionWorkspace`.
- `addWorkspaceItem() return void` : Fonction permettant d'exécuter l'action `addWorkspaceItem`.
- `getWorkspaceItemsByKind() return void` : Fonction permettant d'exécuter l'action `getWorkspaceItemsByKind`.
- `renderWorkspaceSummary() return void` : Fonction permettant d'exécuter l'action `renderWorkspaceSummary`.

---

### Fichier : `src/assistant/patch_observability.nim`

Ce fichier contient l'implémentation du module `patch_observability`.

**Imports :**
- `std/[strutils, options, sequtils]`
- `../contextual_safety_runtime/patch/[patch_types, promotion_plan]`

**Classes / Types :**
- `PatchObservabilitySummary` : Structure de données principale représentant PatchObservabilitySummary.

**Fonctions :**
- `redactSecrets() return void` : [CORRECTED] Réécrite en pur Nim sans `std/re` en utilisant des remplacements directs de secrets connus.
- `formatDiffPreview() return void` : Fonction permettant d'exécuter l'action `formatDiffPreview`.
- `formatTestOutputPreview() return void` : Fonction permettant d'exécuter l'action `formatTestOutputPreview`.
- `buildPatchObservabilitySummary() return void` : Fonction permettant d'exécuter l'action `buildPatchObservabilitySummary`.

---

### Fichier : `src/assistant/project_architecture_report.nim`

Ce fichier contient l'implémentation du module `project_architecture_report`.

**Imports :**
- `std/[asyncdispatch, os, json, options, strutils, sequtils, times]`
- `project_workspace, project_workspace_policy, project_context_cache`
- `assistant_mission, assistant_planner, project_aware_planner`
- `assistant_mode_executor, swarm_profiles, swarm_invocation`

**Classes / Types :**
- `ArchitectureReportResult` : Structure de données principale représentant ArchitectureReportResult.

**Fonctions :**
- `generateArchitectureReport() return void` : Fonction permettant d'exécuter l'action `generateArchitectureReport`.

---

### Fichier : `src/assistant/project_aware_planner.nim`

Ce fichier contient l'implémentation du module `project_aware_planner`.

**Imports :**
- `std/[strutils, times, options, tables]`
- `assistant_mission`
- `assistant_mode_executor`
- `mission_plan`
- `project_workspace, project_rag_index, project_rag_provider`

**Fonctions :**
- `isMainSrcFile(f: ProjectFileRef) return bool` : Fonction permettant d'exécuter l'action `isMainSrcFile`.
- `isDocFile(f: ProjectFileRef) return bool` : Fonction permettant d'exécuter l'action `isDocFile`.
- `isConfigFile(f: ProjectFileRef) return bool` : Fonction permettant d'exécuter l'action `isConfigFile`.
- `isTestFile(f: ProjectFileRef) return bool` : Fonction permettant d'exécuter l'action `isTestFile`.
- `buildProjectAwarePlan() return void` : Fonction permettant d'exécuter l'action `buildProjectAwarePlan`.

---

### Fichier : `src/assistant/project_context_cache.nim`

Ce fichier contient l'implémentation du module `project_context_cache`.

**Imports :**
- `std/[times, strutils, options, tables, sha1, os]`

**Classes / Types :**
- `CachedContextView` : Structure de données principale représentant CachedContextView.
- `ContextCacheDecisionKind` : Structure de données principale représentant ContextCacheDecisionKind.
- `ContextCacheDecision` : Structure de données principale représentant ContextCacheDecision.
- `ContextCacheRefreshStatus` : Structure de données principale représentant ContextCacheRefreshStatus.
- `ContextCacheRefreshResult` : Structure de données principale représentant ContextCacheRefreshResult.
- `ProjectContextCache` : Structure de données principale représentant ProjectContextCache.

**Fonctions :**
- `computeFileHash() return void` : Fonction permettant d'exécuter l'action `computeFileHash`.
- `getViewKey() return void` : Fonction permettant d'exécuter l'action `getViewKey`.
- `initProjectContextCache() return void` : Fonction permettant d'exécuter l'action `initProjectContextCache`.
- `checkCachedViewFreshness() return void` : Fonction permettant d'exécuter l'action `checkCachedViewFreshness`.
- `cacheContextView() return void` : Fonction permettant d'exécuter l'action `cacheContextView`.
- `invalidateFileViews() return void` : Fonction permettant d'exécuter l'action `invalidateFileViews`.
- `listCachedViews() return void` : Fonction permettant d'exécuter l'action `listCachedViews`.
- `updateFreshness() return void` : Fonction permettant d'exécuter l'action `updateFreshness`.
- `staleViewsForPath() return void` : Fonction permettant d'exécuter l'action `staleViewsForPath`.
- `requireFreshView() return void` : Fonction permettant d'exécuter l'action `requireFreshView`.

---

### Fichier : `src/assistant/project_context_views_api.nim`

Ce fichier contient l'implémentation du module `project_context_views_api`.

**Imports :**
- `std/[asyncdispatch, json, tables, options, strutils, os]`
- `../contextual_safety_runtime/core/context_types`
- `../contextual_safety_runtime/context/context_window`
- `../contextual_safety_runtime/context/lazy_tool_harness`
- `project_workspace, project_workspace_policy, project_context_cache`
- `../contextual_safety_runtime/context/view_builder`
- `std/times`

**Fonctions :**
- `generateProjectContextView() return void` : Fonction permettant d'exécuter l'action `generateProjectContextView`.
- `invalidateStaleViews() return void` : Fonction permettant d'exécuter l'action `invalidateStaleViews`.
- `refreshCachedView() return void` : Fonction permettant d'exécuter l'action `refreshCachedView`.

---

### Fichier : `src/assistant/project_ingestion.nim`

Ce fichier contient l'implémentation du module `project_ingestion`.

**Imports :**
- `std/[os, strutils, times]`
- `project_workspace, mission_workspace`

**Fonctions :**
- `getFileKind() return void` : Fonction permettant d'exécuter l'action `getFileKind`.
- `isPathAllowed() return void` : Fonction permettant d'exécuter l'action `isPathAllowed`.
- `scanProjectWorkspace() return void` : Fonction permettant d'exécuter l'action `scanProjectWorkspace`.
- `renderProjectTreeSummary() return void` : Fonction permettant d'exécuter l'action `renderProjectTreeSummary`.
- `projectWorkspaceToContextSeed() return void` : Fonction permettant d'exécuter l'action `projectWorkspaceToContextSeed`.

---

### Fichier : `src/assistant/project_rag_index.nim`

Ce fichier contient l'implémentation du module `project_rag_index`.

**Imports :**
- `std/[strutils, options, times, os, json, tables]`
- `project_workspace, project_workspace_policy, project_context_cache`

**Classes / Types :**
- `ProjectRagChunkKind` : Structure de données principale représentant ProjectRagChunkKind.
- `ProjectRagChunk` : Structure de données principale représentant ProjectRagChunk.
- `ProjectRagSearchResult` : Structure de données principale représentant ProjectRagSearchResult.
- `ProjectRagIndex` : Structure de données principale représentant ProjectRagIndex.

**Fonctions :**
- `initProjectRagIndex() return void` : Fonction permettant d'exécuter l'action `initProjectRagIndex`.
- `isIndexable() return void` : Fonction permettant d'exécuter l'action `isIndexable`.
- `buildRagIndex() return void` : Fonction permettant d'exécuter l'action `buildRagIndex`.
- `searchRagIndex() return void` : Fonction permettant d'exécuter l'action `searchRagIndex`.

---

### Fichier : `src/assistant/project_rag_provider.nim`

Ce fichier contient l'implémentation du module `project_rag_provider`.

**Imports :**
- `std/[strutils, options, json, tables, times]`
- `project_workspace, project_rag_index`
- `../contextual_safety_runtime/core/context_types`

**Fonctions :**
- `redactSecrets() return void` : Fonction permettant d'exécuter l'action `redactSecrets`.
- `getRagHypothesisView() return void` : Fonction permettant d'exécuter l'action `getRagHypothesisView`.

---

### Fichier : `src/assistant/project_workspace.nim`

Ce fichier contient l'implémentation du module `project_workspace`.

**Imports :**
- `std/[strutils, times]`
- `project_context_cache`

**Classes / Types :**
- `ProjectWorkspaceStatus` : Structure de données principale représentant ProjectWorkspaceStatus.
- `ProjectFileKind` : Structure de données principale représentant ProjectFileKind.
- `ProjectFileRef` : Structure de données principale représentant ProjectFileRef.
- `ProjectWorkspace` : Structure de données principale représentant ProjectWorkspace.

**Fonctions :**
- `initProjectWorkspace() return void` : Fonction permettant d'exécuter l'action `initProjectWorkspace`.

---

### Fichier : `src/assistant/project_workspace_policy.nim`

Ce fichier contient l'implémentation du module `project_workspace_policy`.

**Imports :**
- `std/[strutils, os, options]`
- `project_workspace`

**Fonctions :**
- `isPathInsideProject() return void` : Fonction permettant d'exécuter l'action `isPathInsideProject`.
- `isProjectFileAllowed() return void` : Fonction permettant d'exécuter l'action `isProjectFileAllowed`.
- `validateProjectToolPath() return void` : Fonction permettant d'exécuter l'action `validateProjectToolPath`.

---

### Fichier : `src/assistant/promotion_observability.nim`

Ce fichier contient l'implémentation du module `promotion_observability`.

**Imports :**
- `std/[strutils, options, sequtils, json]`
- `final_promotion_gate`
- `../contextual_safety_runtime/patch/[patch_types, promotion_plan]`

**Classes / Types :**
- `PromotionObservabilityReport` : Structure de données principale représentant PromotionObservabilityReport.

**Fonctions :**
- `generatePromotionReport() return void` : Fonction permettant d'exécuter l'action `generatePromotionReport`.

---

### Fichier : `src/assistant/session_store.nim`

Ce fichier contient l'implémentation du module `session_store`.

**Imports :**
- `std/[json, tables, os, strutils, times, options]`
- `assistant_daemon, conversation_history, assistant_config, assistant_mode_executor, mission_resume, approval_checkpoint`

**Classes / Types :**
- `PersistedSessionRecord` : Structure de données principale représentant PersistedSessionRecord.
- `SessionStore` : Structure de données principale représentant SessionStore.

**Fonctions :**
- `initSessionStore() return void` : Fonction permettant d'exécuter l'action `initSessionStore`.
- `loadSessionStore() return void` : Fonction permettant d'exécuter l'action `loadSessionStore`.
- `saveSessionStore() return void` : Fonction permettant d'exécuter l'action `saveSessionStore`.
- `saveSession() return void` : Fonction permettant d'exécuter l'action `saveSession`.
- `restoreSession() return void` : Fonction permettant d'exécuter l'action `restoreSession`.

---

### Fichier : `src/assistant/swarm_invocation.nim`

Ce fichier contient l'implémentation du module `swarm_invocation`.

**Imports :**
- `std/[strutils, options]`
- `swarm_profiles`
- `assistant_mission`

**Classes / Types :**
- `SwarmInvocationKind` : Structure de données principale représentant SwarmInvocationKind.
- `SwarmInvocationRequest` : Structure de données principale représentant SwarmInvocationRequest.

**Fonctions :**
- `parseSwarmInvocation() return void` : Fonction permettant d'exécuter l'action `parseSwarmInvocation`.
- `invocationToProfileKind() return void` : Fonction permettant d'exécuter l'action `invocationToProfileKind`.

---

### Fichier : `src/assistant/swarm_profiles.nim`

Ce fichier contient l'implémentation du module `swarm_profiles`.

**Imports :**
- `std/[strutils]`
- `assistant_mission`

**Classes / Types :**
- `SwarmProfileKind` : Structure de données principale représentant SwarmProfileKind.
- `SwarmProfile` : Structure de données principale représentant SwarmProfile.

**Fonctions :**
- `defaultSwarmProfile() return void` : Fonction permettant d'exécuter l'action `defaultSwarmProfile`.
- `profileForMission() return void` : Fonction permettant d'exécuter l'action `profileForMission`.

---

### Fichier : `src/contextual_safety_runtime/contextual_safety_runtime.nim`

Ce fichier contient l'implémentation du module `contextual_safety_runtime`.

**Imports :**
- `std/[asyncdispatch, strutils, options, tables]`
- `./core/context_types`
- `./context/context_window`
- `./reflection/[action_types, reflection_types]`
- `./runtime/[contextual_agent_runner, subagent_context_bridge]`
- `./patch/[patch_proposal, patch_review, patch_sandbox, sandbox_patch_apply, sandbox_test_runner, promotion_plan, promote_patch]`
- `../swarm/subagent`
- `../agent`
- `../memory/[context_provider, basic_memory]`
- `./runtime/memory_context_bridge`
- `./runtime/contextual_runtime_hooks`
- `./runtime/context_tool_bridge`
- `./runtime/context_patch_proposal_bridge`
- `./runtime/proposal_nudger`
- `./runtime/minimal_orchestrator`
- `./context/context_planner`

**Classes / Types :**
- `ContextualSafetyMode` : Structure de données principale représentant ContextualSafetyMode.
- `ContextualSafetyConfig` : Structure de données principale représentant ContextualSafetyConfig.
- `ContextualSafetyMission` : Structure de données principale représentant ContextualSafetyMission.
- `ContextualSafetyAudit` : Structure de données principale représentant ContextualSafetyAudit.
- `ContextualSafetyResult` : Structure de données principale représentant ContextualSafetyResult.

**Fonctions :**
- `runDeepContextualMission() return void` : Fonction permettant d'exécuter l'action `runDeepContextualMission`.

---

### Fichier : `src/contextual_safety_runtime/legacy_harness.nim`

Ce fichier contient l'implémentation du module `legacy_harness`.

**Imports :**
- `std/[json, asyncdispatch]`
- `../agent`
- `../memory/context_composer`

**Classes / Types :**
- `ContextualSafety` : Structure de données principale représentant ContextualSafety.

**Fonctions :**
- `newContextualSafety() return void` : Fonction permettant d'exécuter l'action `newContextualSafety`.
- `prepareDeepContext() return void` : Fonction permettant d'exécuter l'action `prepareDeepContext`.

---

### Fichier : `src/contextual_safety_runtime/reflection/action_gate.nim`

Ce fichier contient l'implémentation du module `action_gate`.

**Imports :**
- `std/options`
- `./action_types`
- `./reflection_types`
- `../core/context_types`
- `../context/context_window`
- `../router/intent_router`

**Fonctions :**
- `evaluateAction() return void` : Fonction permettant d'exécuter l'action `evaluateAction`.

---

### Fichier : `src/contextual_safety_runtime/reflection/action_types.nim`

Ce fichier contient l'implémentation du module `action_types`.

**Imports :**
- `std/options`
- `./reflection_types`
- `../core/context_types`

**Classes / Types :**
- `ActionKind` : Structure de données principale représentant ActionKind.
- `ActionRisk` : Structure de données principale représentant ActionRisk.
- `ActionRequest` : Structure de données principale représentant ActionRequest.
- `ActionGateDecision` : Structure de données principale représentant ActionGateDecision.
- `ActionGateResult` : Structure de données principale représentant ActionGateResult.

---

### Fichier : `src/contextual_safety_runtime/reflection/context_validators.nim`

Ce fichier contient l'implémentation du module `context_validators`.

**Imports :**
- `../core/context_types`
- `../router/intent_router`
- `../context/[context_window, lazy_tool_harness]`
- `./reflection_types`

**Fonctions :**
- `checkRawForActionRequired() return void` : Fonction permettant d'exécuter l'action `checkRawForActionRequired`.
- `checkLossyOnlyContext() return void` : Fonction permettant d'exécuter l'action `checkLossyOnlyContext`.
- `checkRequiredTests() return void` : Fonction permettant d'exécuter l'action `checkRequiredTests`.
- `checkToolFailures() return void` : Fonction permettant d'exécuter l'action `checkToolFailures`.
- `checkStaleViews() return void` : Fonction permettant d'exécuter l'action `checkStaleViews`.

---

### Fichier : `src/contextual_safety_runtime/reflection/reflection_hooks.nim`

Ce fichier contient l'implémentation du module `reflection_hooks`.

**Imports :**
- `../core/context_types`
- `../router/intent_router`
- `../context/[context_window, context_planner, lazy_tool_harness]`
- `./[reflection_types, context_validators]`

**Fonctions :**
- `reflectPreparedContext() return void` : Fonction permettant d'exécuter l'action `reflectPreparedContext`.

---

### Fichier : `src/contextual_safety_runtime/reflection/reflection_types.nim`

Ce fichier contient l'implémentation du module `reflection_types`.

**Classes / Types :**
- `ReflectionStage` : Structure de données principale représentant ReflectionStage.
- `ReflectionSeverity` : Structure de données principale représentant ReflectionSeverity.
- `ReflectionCheckKind` : Structure de données principale représentant ReflectionCheckKind.
- `ReflectionCheck` : Structure de données principale représentant ReflectionCheck.
- `ReflectionDecision` : Structure de données principale représentant ReflectionDecision.
- `Reflection` : Structure de données principale représentant Reflection.

---

### Fichier : `src/contextual_safety_runtime/runtime/context_patch_proposal_bridge.nim`

Ce fichier contient l'implémentation du module `context_patch_proposal_bridge`.

**Imports :**
- `std/[json, options, strutils, asyncdispatch, tables, times]`
- `../../agent`
- `../core/context_types`
- `../patch/[patch_types, patch_proposal, patch_validator, patch_review, patch_sandbox, sandbox_patch_apply, sandbox_test_runner, promotion_plan]`
- `../reflection/[action_types, action_gate, reflection_types]`
- `../../tools/registry`
- `./contextual_runtime_hooks`
- `../router/intent_router`
- `../context/context_window`

**Fonctions :**
- `installPatchProposalTool() return void` : Fonction permettant d'exécuter l'action `installPatchProposalTool`.

---

### Fichier : `src/contextual_safety_runtime/runtime/context_tool_bridge.nim`

Ce fichier contient l'implémentation du module `context_tool_bridge`.

**Imports :**
- `std/[tables, options, json, strutils, asyncdispatch]`
- `../../agent`
- `../core/context_types`
- `../context/[lazy_tool_harness, context_window]`
- `../reflection/[reflection_types, reflection_hooks]`
- `../router/intent_router`
- `./contextual_runtime_hooks`
- `./minimal_orchestrator`
- `../../tools/registry`

**Classes / Types :**
- `ContextToolBridgeConfig` : Structure de données principale représentant ContextToolBridgeConfig.
- `ContextToolBridge` : Structure de données principale représentant ContextToolBridge.

**Fonctions :**
- `initContextToolBridge() return void` : Fonction permettant d'exécuter l'action `initContextToolBridge`.
- `formatViewResult(v: ContextView) return string` : Fonction permettant d'exécuter l'action `formatViewResult`.
- `callContextTool() return void` : Fonction permettant d'exécuter l'action `callContextTool`.
- `getContextToolSchema(toolName: string) return JsonNode` : Fonction permettant d'exécuter l'action `getContextToolSchema`.
- `registerContextTool() return void` : Fonction permettant d'exécuter l'action `registerContextTool`.
- `installContextTools() return void` : Fonction permettant d'exécuter l'action `installContextTools`.

---

### Fichier : `src/contextual_safety_runtime/runtime/contextual_agent_runner.nim`

Ce fichier contient l'implémentation du module `contextual_agent_runner`.

**Imports :**
- `std/[options, asyncdispatch]`
- `../../agent`
- `../core/context_types`
- `../reflection/[reflection_types, reflection_hooks]`
- `./minimal_orchestrator`

**Classes / Types :**
- `ContextualRunMode` : Structure de données principale représentant ContextualRunMode.
- `ContextualAgentConfig` : Structure de données principale représentant ContextualAgentConfig.
- `ContextualAgentResult` : Structure de données principale représentant ContextualAgentResult.

**Fonctions :**
- `buildContextualPrompt() return void` : Fonction permettant d'exécuter l'action `buildContextualPrompt`.
- `runContextualAgent() return void` : Fonction permettant d'exécuter l'action `runContextualAgent`.

---

### Fichier : `src/contextual_safety_runtime/runtime/contextual_runtime_hooks.nim`

Ce fichier contient l'implémentation du module `contextual_runtime_hooks`.

**Imports :**
- `std/[options, asyncdispatch, json, strutils]`
- `../../agent`
- `../core/context_types`
- `../reflection/[reflection_types, reflection_hooks]`
- `./minimal_orchestrator`

**Classes / Types :**
- `ContextualHookMode` : Structure de données principale représentant ContextualHookMode.
- `ContextualRuntimeState` : Structure de données principale représentant ContextualRuntimeState.

**Fonctions :**
- `initContextualRuntimeState() return void` : Fonction permettant d'exécuter l'action `initContextualRuntimeState`.
- `prepareContextualState() return void` : Fonction permettant d'exécuter l'action `prepareContextualState`.
- `buildHookContextBlock() return void` : Fonction permettant d'exécuter l'action `buildHookContextBlock`.
- `installContextualHooks() return void` : Fonction permettant d'exécuter l'action `installContextualHooks`.

---

### Fichier : `src/contextual_safety_runtime/runtime/memory_context_bridge.nim`

Ce fichier contient l'implémentation du module `memory_context_bridge`.

**Imports :**
- `std/[json, options, strutils, asyncdispatch, hashes, tables]`
- `../../agent`
- `../core/context_types`
- `../../tools/registry`
- `../../memory/context_provider`
- `./contextual_runtime_hooks`
- `../context/context_window`

**Fonctions :**
- `installMemorySearchTool() return void` : Fonction permettant d'exécuter l'action `installMemorySearchTool`.

---

### Fichier : `src/contextual_safety_runtime/runtime/minimal_orchestrator.nim`

Ce fichier contient l'implémentation du module `minimal_orchestrator`.

**Imports :**
- `std/[tables, strutils, options]`
- `../core/context_types`
- `../router/intent_router`
- `../context/context_planner`
- `../context/context_window`
- `../context/lazy_tool_harness`
- `../reflection/[reflection_types, reflection_hooks]`

**Classes / Types :**
- `OrchestratorStatus` : Structure de données principale représentant OrchestratorStatus.
- `OrchestratorResult` : Structure de données principale représentant OrchestratorResult.

**Fonctions :**
- `prepareContextForTask() return void` : Fonction permettant d'exécuter l'action `prepareContextForTask`.

---

### Fichier : `src/contextual_safety_runtime/runtime/proposal_nudger.nim`

Ce fichier contient l'implémentation du module `proposal_nudger`.

**Imports :**
- `std/[strutils, asyncdispatch, json, options, strformat]`
- `../../agent`
- `../core/context_types`
- `./contextual_runtime_hooks`

**Classes / Types :**
- `NudgeStrategy` : Structure de données principale représentant NudgeStrategy.
- `NudgeDecision` : Structure de données principale représentant NudgeDecision.
- `ProposalNudgerConfig` : Structure de données principale représentant ProposalNudgerConfig.
- `ProposalNudgerState` : Structure de données principale représentant ProposalNudgerState.

**Fonctions :**
- `defaultNudgerConfig() return void` : Fonction permettant d'exécuter l'action `defaultNudgerConfig`.
- `buildNudgeMessage() return void` : Fonction permettant d'exécuter l'action `buildNudgeMessage`.
- `initProposalNudger() return void` : Fonction permettant d'exécuter l'action `initProposalNudger`.
- `installProposalNudger() return void` : Fonction permettant d'exécuter l'action `installProposalNudger`.
- `nudgeDecision() return void` : Fonction permettant d'exécuter l'action `nudgeDecision`.

---

### Fichier : `src/contextual_safety_runtime/runtime/subagent_context_bridge.nim`

Ce fichier contient l'implémentation du module `subagent_context_bridge`.

**Imports :**
- `std/[os, strutils, options, asyncdispatch]`
- `../core/context_types`
- `../context/context_window`
- `../reflection/[action_types, reflection_types]`
- `../../swarm/subagent`
- `../../tools/registry`
- `../../memory/basic_memory`
- `../../runtime/trace`

**Classes / Types :**
- `SubAgentContextMode` : Structure de données principale représentant SubAgentContextMode.
- `SubAgentMission` : Structure de données principale représentant SubAgentMission.
- `SubAgentContextConfig` : Structure de données principale représentant SubAgentContextConfig.
- `SubAgentAudit` : Structure de données principale représentant SubAgentAudit.
- `SubAgentContextResult` : Structure de données principale représentant SubAgentContextResult.

**Fonctions :**
- `defaultSubAgentContextConfig() return void` : Fonction permettant d'exécuter l'action `defaultSubAgentContextConfig`.
- `createSlice() return void` : Fonction permettant d'exécuter l'action `createSlice`.
- `runSubAgentMission() return void` : Fonction permettant d'exécuter l'action `runSubAgentMission`.

---

### Fichier : `src/contextual_safety_runtime/router/intent_router.nim`

Ce fichier contient l'implémentation du module `intent_router`.

**Imports :**
- `std/[strutils, sets]`
- `../core/context_types`

**Classes / Types :**
- `TaskKind` : Structure de données principale représentant TaskKind.
- `TaskProfile` : Structure de données principale représentant TaskProfile.

**Fonctions :**
- `routeIntent() return void` : Fonction permettant d'exécuter l'action `routeIntent`.

---

### Fichier : `src/contextual_safety_runtime/patch/backup_store.nim`

Ce fichier contient l'implémentation du module `backup_store`.

**Imports :**
- `std/[os, times, strutils, json, hashes]`
- `./patch_types`
- `../core/context_types`
- `../../core/security`

**Classes / Types :**
- `PromotionBackupEntry` : Structure de données principale représentant PromotionBackupEntry.
- `PromotionBackupManifest` : Structure de données principale représentant PromotionBackupManifest.

**Fonctions :**
- `getBackupDir() return void` : Fonction permettant d'exécuter l'action `getBackupDir`.
- `initBackupStore() return void` : Fonction permettant d'exécuter l'action `initBackupStore`.
- `backupWorkspaceFile() return void` : Fonction permettant d'exécuter l'action `backupWorkspaceFile`.
- `writeBackupManifest() return void` : Fonction permettant d'exécuter l'action `writeBackupManifest`.

---

### Fichier : `src/contextual_safety_runtime/patch/patch_path_resolver.nim`

Ce fichier contient l'implémentation du module `patch_path_resolver`.

**Imports :**
- `std/[os, strutils]`
- `../../core/security`

**Classes / Types :**
- `PathResolveError` : Structure de données principale représentant PathResolveError.
- `ResolvedPath` : Structure de données principale représentant ResolvedPath.

**Fonctions :**
- `normalizePatchTargetPath() return void` : Fonction permettant d'exécuter l'action `normalizePatchTargetPath`.
- `resolveHunkTargetPath() return void` : Fonction permettant d'exécuter l'action `resolveHunkTargetPath`.
- `rawViewMatchesTarget() return void` : Fonction permettant d'exécuter l'action `rawViewMatchesTarget`.

---

### Fichier : `src/contextual_safety_runtime/patch/patch_proposal.nim`

Ce fichier contient l'implémentation du module `patch_proposal`.

**Imports :**
- `std/[tables, options, times, strutils]`
- `./patch_types`
- `../core/context_types`
- `../reflection/action_types`

**Fonctions :**
- `newPatchProposal() return void` : Fonction permettant d'exécuter l'action `newPatchProposal`.
- `renderPatchProposal() return void` : Fonction permettant d'exécuter l'action `renderPatchProposal`.

---

### Fichier : `src/contextual_safety_runtime/patch/patch_review.nim`

Ce fichier contient l'implémentation du module `patch_review`.

**Imports :**
- `std/[strutils, sequtils]`
- `./patch_types`
- `./patch_validator`
- `./test_plan`
- `../core/context_types`
- `../../core/security`
- `../reflection/[action_types, reflection_types]`
- `../context/context_window`
- `../router/intent_router`

**Fonctions :**
- `reviewPatchProposal() return void` : Fonction permettant d'exécuter l'action `reviewPatchProposal`.

---

### Fichier : `src/contextual_safety_runtime/patch/patch_sandbox.nim`

Ce fichier contient l'implémentation du module `patch_sandbox`.

**Imports :**
- `std/[os, strutils, times]`
- `../../core/security`

**Classes / Types :**
- `PatchSandbox` : Structure de données principale représentant PatchSandbox.

**Fonctions :**
- `isExcluded() return void` : Fonction permettant d'exécuter l'action `isExcluded`.
- `copyWorkspaceToSandbox() return void` : Fonction permettant d'exécuter l'action `copyWorkspaceToSandbox`.
- `initSandbox() return void` : Fonction permettant d'exécuter l'action `initSandbox`.
- `destroySandbox() return void` : Fonction permettant d'exécuter l'action `destroySandbox`.

---

### Fichier : `src/contextual_safety_runtime/patch/patch_types.nim`

Ce fichier contient l'implémentation du module `patch_types`.

**Imports :**
- `std/[tables, options]`
- `../core/context_types`
- `../reflection/action_types`

**Classes / Types :**
- `PatchProposalStatus` : Structure de données principale représentant PatchProposalStatus.
- `PatchHunk` : Structure de données principale représentant PatchHunk.
- `PatchProposal` : Structure de données principale représentant PatchProposal.
- `PatchValidationCheckKind` : Structure de données principale représentant PatchValidationCheckKind.
- `PatchValidationCheck` : Structure de données principale représentant PatchValidationCheck.
- `PatchValidationResult` : Structure de données principale représentant PatchValidationResult.
- `PatchReviewSeverity` : Structure de données principale représentant PatchReviewSeverity.
- `PatchReviewCheckKind` : Structure de données principale représentant PatchReviewCheckKind.
- `PatchReviewCheck` : Structure de données principale représentant PatchReviewCheck.
- `ExpectedTestKind` : Structure de données principale représentant ExpectedTestKind.
- `ExpectedTest` : Structure de données principale représentant ExpectedTest.
- `ExpectedTestPlan` : Structure de données principale représentant ExpectedTestPlan.
- `PatchReviewDecision` : Structure de données principale représentant PatchReviewDecision.
- `PatchReviewResult` : Structure de données principale représentant PatchReviewResult.
- `SandboxPatchApplyStatus` : Structure de données principale représentant SandboxPatchApplyStatus.
- `SandboxPatchApplyResult` : Structure de données principale représentant SandboxPatchApplyResult.
- `SandboxTestStatus` : Structure de données principale représentant SandboxTestStatus.
- `SandboxTestRun` : Structure de données principale représentant SandboxTestRun.
- `SandboxTestReport` : Structure de données principale représentant SandboxTestReport.
- `PromotionDecision` : Structure de données principale représentant PromotionDecision.
- `FilePromotionEntry` : Structure de données principale représentant FilePromotionEntry.
- `PromotionPlan` : Structure de données principale représentant PromotionPlan.
- `PromotionStatus` : Structure de données principale représentant PromotionStatus.
- `PromotionResult` : Structure de données principale représentant PromotionResult.

---

### Fichier : `src/contextual_safety_runtime/patch/patch_validator.nim`

Ce fichier contient l'implémentation du module `patch_validator`.

**Imports :**
- `std/[options, tables, strutils, sha1]`
- `./patch_types`
- `./patch_path_resolver`
- `../core/context_types`
- `../reflection/[action_types, action_gate, reflection_types]`
- `../context/context_window`
- `../router/intent_router`

**Fonctions :**
- `validatePatchProposal() return void` : Fonction permettant d'exécuter l'action `validatePatchProposal`.

---

### Fichier : `src/contextual_safety_runtime/patch/promote_patch.nim`

Ce fichier contient l'implémentation du module `promote_patch`.

**Imports :**
- `std/[os, strutils]`
- `./patch_types`
- `./patch_sandbox`
- `./promotion_plan`
- `./backup_store`
- `../../core/security`
- `std/times`

**Fonctions :**
- `promoteSandboxPatch() return void` : Fonction permettant d'exécuter l'action `promoteSandboxPatch`.

---

### Fichier : `src/contextual_safety_runtime/patch/promotion_plan.nim`

Ce fichier contient l'implémentation du module `promotion_plan`.

**Imports :**
- `std/[os, strutils, options, hashes, tables, sha1]`
- `./patch_types`
- `./patch_sandbox`
- `../core/context_types`
- `../../core/security`

**Fonctions :**
- `computeFileHash() return void` : Fonction permettant d'exécuter l'action `computeFileHash`.
- `buildPromotionPlan() return void` : Fonction permettant d'exécuter l'action `buildPromotionPlan`.

---

### Fichier : `src/contextual_safety_runtime/patch/sandbox_patch_apply.nim`

Ce fichier contient l'implémentation du module `sandbox_patch_apply`.

**Imports :**
- `std/[os, strutils, options]`
- `./patch_types`
- `./patch_sandbox`
- `../../core/security`

**Fonctions :**
- `applyPatchToSandbox() return void` : Fonction permettant d'exécuter l'action `applyPatchToSandbox`.

---

### Fichier : `src/contextual_safety_runtime/patch/sandbox_test_runner.nim`

Ce fichier contient l'implémentation du module `sandbox_test_runner`.

**Imports :**
- `std/[os, osproc, times, strutils, options, streams]`
- `./patch_types`
- `./patch_sandbox`
- `../core/context_types`
- `../../core/security`
- `../../runtime/trace`

**Fonctions :**
- `truncateOutput(text: string, maxLen: int = 10000) return void` : Fonction permettant d'exécuter l'action `truncateOutput`.
- `runExpectedTestsInSandbox() return void` : Fonction permettant d'exécuter l'action `runExpectedTestsInSandbox`.

---

### Fichier : `src/contextual_safety_runtime/patch/test_plan.nim`

Ce fichier contient l'implémentation du module `test_plan`.

**Imports :**
- `std/[strutils, options]`
- `./patch_types`
- `../router/intent_router`
- `../core/context_types`

**Fonctions :**
- `buildExpectedTestPlan() return void` : Fonction permettant d'exécuter l'action `buildExpectedTestPlan`.

---

### Fichier : `src/contextual_safety_runtime/core/context_types.nim`

Ce fichier contient l'implémentation du module `context_types`.

**Imports :**
- `std/[options, tables, times]`
- `../../assistant/project_workspace_policy`

**Classes / Types :**
- `ContextViewKind` : Structure de données principale représentant ContextViewKind.
- `Lossiness` : Structure de données principale représentant Lossiness.
- `ContentHash` : Structure de données principale représentant ContentHash.
- `LineRange` : Structure de données principale représentant LineRange.
- `ByteRange` : Structure de données principale représentant ByteRange.
- `SourceRef` : Structure de données principale représentant SourceRef.
- `Provenance` : Structure de données principale représentant Provenance.
- `ViewLocatorKind` : Structure de données principale représentant ViewLocatorKind.
- `ViewLocator` : Structure de données principale représentant ViewLocator.
- `ContextView` : Structure de données principale représentant ContextView.
- `ContextPolicy` : Structure de données principale représentant ContextPolicy.

**Fonctions :**
- `() return void` : Fonction permettant d'exécuter l'action ``.
- `() return void` : Fonction permettant d'exécuter l'action ``.
- `contentHash() return void` : Fonction permettant d'exécuter l'action `contentHash`.
- `isFileBacked() return void` : Fonction permettant d'exécuter l'action `isFileBacked`.
- `isValid() return void` : Fonction permettant d'exécuter l'action `isValid`.
- `isValid() return void` : Fonction permettant d'exécuter l'action `isValid`.

---

### Fichier : `src/contextual_safety_runtime/context/context_planner.nim`

Ce fichier contient l'implémentation du module `context_planner`.

**Imports :**
- `std/[tables, strutils]`
- `../core/context_types`
- `../router/intent_router`

**Classes / Types :**
- `PlanStepKind` : Structure de données principale représentant PlanStepKind.
- `PlanStep` : Structure de données principale représentant PlanStep.
- `ContextPlan` : Structure de données principale représentant ContextPlan.

**Fonctions :**
- `planContext() return void` : Fonction permettant d'exécuter l'action `planContext`.

---

### Fichier : `src/contextual_safety_runtime/context/context_window.nim`

Ce fichier contient l'implémentation du module `context_window`.

**Imports :**
- `std/[tables, times, options, sequtils, strutils, algorithm, hashes]`
- `../core/context_types`

**Classes / Types :**
- `ViewStatus` : Structure de données principale représentant ViewStatus.
- `EvictionReason` : Structure de données principale représentant EvictionReason.
- `ManagedView` : Structure de données principale représentant ManagedView.
- `AddViewStatus` : Structure de données principale représentant AddViewStatus.
- `AddViewResult` : Structure de données principale représentant AddViewResult.
- `ContextWindow` : Structure de données principale représentant ContextWindow.

**Fonctions :**
- `() return void` : Fonction permettant d'exécuter l'action ``.
- `hash() return void` : Fonction permettant d'exécuter l'action `hash`.
- `fingerprint() return void` : Fonction permettant d'exécuter l'action `fingerprint`.
- `initContextWindow() return void` : Fonction permettant d'exécuter l'action `initContextWindow`.
- `updateTokenCount(cw: var ContextWindow) return void` : Fonction permettant d'exécuter l'action `updateTokenCount`.
- `tokenPressure() return void` : Fonction permettant d'exécuter l'action `tokenPressure`.
- `evictionScore() return void` : Fonction permettant d'exécuter l'action `evictionScore`.
- `evictView() return void` : Fonction permettant d'exécuter l'action `evictView`.
- `enforceBudget() return void` : Fonction permettant d'exécuter l'action `enforceBudget`.
- `addView() return void` : Fonction permettant d'exécuter l'action `addView`.
- `pinView() return void` : Fonction permettant d'exécuter l'action `pinView`.
- `unpinView() return void` : Fonction permettant d'exécuter l'action `unpinView`.
- `markStale() return void` : Fonction permettant d'exécuter l'action `markStale`.
- `hasFreshFingerprint() return void` : Fonction permettant d'exécuter l'action `hasFreshFingerprint`.
- `hasFreshView() return void` : Fonction permettant d'exécuter l'action `hasFreshView`.
- `getView() return void` : Fonction permettant d'exécuter l'action `getView`.
- `activeViews() return void` : Fonction permettant d'exécuter l'action `activeViews`.
- `activeContextText() return void` : Fonction permettant d'exécuter l'action `activeContextText`.

---

### Fichier : `src/contextual_safety_runtime/context/lazy_tool_harness.nim`

Ce fichier contient l'implémentation du module `lazy_tool_harness`.

**Imports :**
- `std/[tables, options, strutils, sequtils, times, hashes, sha1, osproc, streams]`
- `../core/context_types`
- `../../core/security`
- `../../runtime/trace`
- `./view_builder`
- `./context_window`
- `../../assistant/project_workspace_policy`

**Classes / Types :**
- `ContextToolDeterminism` : Structure de données principale représentant ContextToolDeterminism.
- `ContextToolEffect` : Structure de données principale représentant ContextToolEffect.
- `ContextToolStatus` : Structure de données principale représentant ContextToolStatus.
- `ContextToolSpec` : Structure de données principale représentant ContextToolSpec.
- `ContextToolCall` : Structure de données principale représentant ContextToolCall.
- `ContextToolResult` : Structure de données principale représentant ContextToolResult.
- `LazyToolHarness` : Structure de données principale représentant LazyToolHarness.

**Fonctions :**
- `initLazyToolHarness() return void` : Fonction permettant d'exécuter l'action `initLazyToolHarness`.
- `registerTool() return void` : Fonction permettant d'exécuter l'action `registerTool`.
- `registerDefaultTools() return void` : Fonction permettant d'exécuter l'action `registerDefaultTools`.
- `isAllowed(policy: ContextPolicy, spec: ContextToolSpec) return bool` : Fonction permettant d'exécuter l'action `isAllowed`.
- `buildGrepView(path: string, pattern: string) return ContextView` : Fonction permettant d'exécuter l'action `buildGrepView`.
- `runToolCmd(cmd: string, args: seq[string], timeoutMs: int, maxChars: int) return tuple[exitCode` : Fonction permettant d'exécuter l'action `runToolCmd`.
- `runTool() return void` : Fonction permettant d'exécuter l'action `runTool`.

---

### Fichier : `src/contextual_safety_runtime/context/view_builder.nim`

Ce fichier contient l'implémentation du module `view_builder`.

**Imports :**
- `std/[os, strutils, times, options, tables, hashes, sha1, algorithm]`
- `../core/context_types`

**Fonctions :**
- `generateHash(s: string) return string` : Fonction permettant d'exécuter l'action `generateHash`.
- `buildRawView() return void` : Fonction permettant d'exécuter l'action `buildRawView`.
- `buildRawRangeView() return void` : Fonction permettant d'exécuter l'action `buildRawRangeView`.
- `buildTreeView() return void` : Fonction permettant d'exécuter l'action `buildTreeView`.
- `buildSkeletonView() return void` : Fonction permettant d'exécuter l'action `buildSkeletonView`.
- `buildSymbolsView() return void` : Fonction permettant d'exécuter l'action `buildSymbolsView`.

---

### Fichier : `src/gateway/server.nim`

Ce fichier contient l'implémentation du module `server`.

**Imports :**
- `../utils/async_compat`
- `../utils/json_compat`
- `../agent`
- `../providers/base`
- `../providers/openai_compatible`
- `../providers/ollama`
- `../tools/registry`
- `../tools/builtin/calculator`
- `../tools/builtin/time`
- `std/[asynchttpserver, json, strutils, tables, times]`

**Classes / Types :**
- `GatewayState` : Structure de données principale représentant GatewayState.

**Fonctions :**
- `initGatewayState() return void` : Fonction permettant d'exécuter l'action `initGatewayState`.
- `makeProvider(req: JsonNode) return LLMProvider` : Fonction permettant d'exécuter l'action `makeProvider`.
- `handleChat(req: JsonNode) return Future[JsonNode]` : Fonction permettant d'exécuter l'action `handleChat`.
- `handleRun(req: JsonNode) return Future[JsonNode]` : Fonction permettant d'exécuter l'action `handleRun`.
- `handleListTools() return JsonNode` : Fonction permettant d'exécuter l'action `handleListTools`.
- `handleHealth() return JsonNode` : Fonction permettant d'exécuter l'action `handleHealth`.
- `dispatch(path: string, body: JsonNode) return Future[JsonNode]` : Fonction permettant d'exécuter l'action `dispatch`.
- `startGateway() return void` : Fonction permettant d'exécuter l'action `startGateway`.

---

### Fichier : `src/resilience/http_client.nim`

Ce fichier contient l'implémentation du module `http_client`.

**Imports :**
- `../utils/async_compat`
- `std/[httpclient, asyncdispatch, times, math, strutils, hashes, tables]`

**Classes / Types :**
- `RetryPolicy` : Structure de données principale représentant RetryPolicy.
- `CircuitBreakerConfig` : Structure de données principale représentant CircuitBreakerConfig.
- `ResilientClientConfig` : Structure de données principale représentant ResilientClientConfig.
- `CircuitState` : Structure de données principale représentant CircuitState.
- `CircuitBreaker` : Structure de données principale représentant CircuitBreaker.
- `CachedResponse` : Structure de données principale représentant CachedResponse.
- `DedupCache` : Structure de données principale représentant DedupCache.

**Fonctions :**
- `defaultRetryPolicy() return void` : Fonction permettant d'exécuter l'action `defaultRetryPolicy`.
- `defaultCircuitBreakerConfig() return void` : Fonction permettant d'exécuter l'action `defaultCircuitBreakerConfig`.
- `defaultResilientConfig() return void` : Fonction permettant d'exécuter l'action `defaultResilientConfig`.
- `newCircuitBreaker() return void` : Fonction permettant d'exécuter l'action `newCircuitBreaker`.
- `recordSuccess() return void` : Fonction permettant d'exécuter l'action `recordSuccess`.
- `recordFailure() return void` : Fonction permettant d'exécuter l'action `recordFailure`.
- `canExecute() return void` : Fonction permettant d'exécuter l'action `canExecute`.
- `shouldRetry() return void` : Fonction permettant d'exécuter l'action `shouldRetry`.
- `calculateDelay() return void` : Fonction permettant d'exécuter l'action `calculateDelay`.
- `newDedupCache() return void` : Fonction permettant d'exécuter l'action `newDedupCache`.
- `makeKey() return void` : Fonction permettant d'exécuter l'action `makeKey`.
- `getCached() return void` : Fonction permettant d'exécuter l'action `getCached`.
- `setCached() return void` : Fonction permettant d'exécuter l'action `setCached`.
- `resilientRequest() return void` : Fonction permettant d'exécuter l'action `resilientRequest`.
- `resilientGet() return void` : Fonction permettant d'exécuter l'action `resilientGet`.
- `resilientPost() return void` : Fonction permettant d'exécuter l'action `resilientPost`.

---

### Fichier : `src/validation/json_schema.nim`

Ce fichier contient l'implémentation du module `json_schema`.

**Imports :**
- `std/[json, strutils, sequtils]`

**Fonctions :**
- `validateNode() return void` : Fonction permettant d'exécuter l'action `validateNode`.
- `validateType() return void` : Fonction permettant d'exécuter l'action `validateType`.
- `validateString() return void` : Fonction permettant d'exécuter l'action `validateString`.
- `validateNumber() return void` : Fonction permettant d'exécuter l'action `validateNumber`.
- `validateArray() return void` : Fonction permettant d'exécuter l'action `validateArray`.
- `validateObject() return void` : Fonction permettant d'exécuter l'action `validateObject`.
- `validateNode() return void` : Fonction permettant d'exécuter l'action `validateNode`.
- `validateToolArguments() return void` : Fonction permettant d'exécuter l'action `validateToolArguments`.

---

### Fichier : `src/validation/tool_call_schema.nim`

Ce fichier contient l'implémentation du module `tool_call_schema`.

**Imports :**
- `std/[json, strutils]`

**Fonctions :**
- `validateToolCallArgs() return void` : Fonction permettant d'exécuter l'action `validateToolCallArgs`.

---

### Fichier : `src/core/agent_control_types.nim`

Ce fichier contient l'implémentation du module `agent_control_types`.

**Imports :**
- `std/[asyncdispatch]`

**Classes / Types :**
- `ControlConfig` : Structure de données principale représentant ControlConfig.
- `ControlCommand` : Structure de données principale représentant ControlCommand.
- `AgentControl` : Structure de données principale représentant AgentControl.

**Fonctions :**
- `defaultControlConfig() return void` : Fonction permettant d'exécuter l'action `defaultControlConfig`.

---

### Fichier : `src/core/engine.nim`

Ce fichier contient l'implémentation du module `engine`.

**Imports :**
- `../agent`

---

### Fichier : `src/core/security.nim`

Ce fichier contient l'implémentation du module `security`.

**Imports :**
- `std/[json, strutils, os]`

**Classes / Types :**
- `SecurityLevel` : Structure de données principale représentant SecurityLevel.
- `ValidationResult` : Structure de données principale représentant ValidationResult.
- `GenericValidator` : Structure de données principale représentant GenericValidator.

**Fonctions :**
- `initGenericValidator() return void` : Fonction permettant d'exécuter l'action `initGenericValidator`.
- `containsPathTraversal() return void` : Fonction permettant d'exécuter l'action `containsPathTraversal`.
- `detectCommandInjection() return void` : Fonction permettant d'exécuter l'action `detectCommandInjection`.
- `isForbiddenPath() return void` : Fonction permettant d'exécuter l'action `isForbiddenPath`.
- `validateParameters() return void` : Fonction permettant d'exécuter l'action `validateParameters`.
- `isDangerousAction() return void` : Fonction permettant d'exécuter l'action `isDangerousAction`.

---

### Fichier : `src/core/types.nim`

Ce fichier contient l'implémentation du module `types`.

**Imports :**
- `../messages`

---

### Fichier : `src/swarm/actor.nim`

Ce fichier contient l'implémentation du module `actor`.

**Imports :**
- `../utils/async_compat`
- `../agent`
- `./bus`

**Classes / Types :**
- `SwarmActor` : Structure de données principale représentant SwarmActor.

**Fonctions :**
- `newSwarmActor() return void` : Fonction permettant d'exécuter l'action `newSwarmActor`.
- `start() return void` : Fonction permettant d'exécuter l'action `start`.

---

### Fichier : `src/swarm/bus.nim`

Ce fichier contient l'implémentation du module `bus`.

**Imports :**
- `../utils/async_compat`
- `std/[tables, json, sequtils]`

**Classes / Types :**
- `SwarmMessage` : Structure de données principale représentant SwarmMessage.
- `SwarmBus` : Structure de données principale représentant SwarmBus.

**Fonctions :**
- `newSwarmBus() return void` : Fonction permettant d'exécuter l'action `newSwarmBus`.
- `subscribe() return void` : Fonction permettant d'exécuter l'action `subscribe`.
- `unsubscribe() return void` : Fonction permettant d'exécuter l'action `unsubscribe`.
- `publish() return void` : Fonction permettant d'exécuter l'action `publish`.

---

### Fichier : `src/swarm/human_in_the_loop.nim`

Ce fichier contient l'implémentation du module `human_in_the_loop`.

---

### Fichier : `src/swarm/invocation.nim`

Ce fichier contient l'implémentation du module `invocation`.

**Imports :**
- `../utils/async_compat`
- `../utils/json_compat`
- `subagent`
- `bus`
- `std/[tables, strutils, times]`

**Classes / Types :**
- `InvocationMode` : Structure de données principale représentant InvocationMode.
- `InvocationContext` : Structure de données principale représentant InvocationContext.
- `InvocationResult` : Structure de données principale représentant InvocationResult.

**Fonctions :**
- `invokeSync() return void` : Fonction permettant d'exécuter l'action `invokeSync`.
- `invokeAsync() return void` : Fonction permettant d'exécuter l'action `invokeAsync`.
- `invokePipeline() return void` : Fonction permettant d'exécuter l'action `invokePipeline`.
- `invokeFanOut() return void` : Fonction permettant d'exécuter l'action `invokeFanOut`.
- `invokeMapReduce() return void` : Fonction permettant d'exécuter l'action `invokeMapReduce`.

---

### Fichier : `src/swarm/memory_bridge.nim`

Ce fichier contient l'implémentation du module `memory_bridge`.

**Imports :**
- `../utils/json_compat`
- `rights`
- `std/[tables, json, times, sequtils, hashes, sets, os, algorithm, random]`

**Classes / Types :**
- `MemoryTier` : Structure de données principale représentant MemoryTier.
- `MemoryScope` : Structure de données principale représentant MemoryScope.
- `MemoryEntry` : Structure de données principale représentant MemoryEntry.
- `MemoryBridge` : Structure de données principale représentant MemoryBridge.

**Fonctions :**
- `hash() return void` : Fonction permettant d'exécuter l'action `hash`.
- `newMemoryBridge() return void` : Fonction permettant d'exécuter l'action `newMemoryBridge`.
- `generateMemoryId() return void` : Fonction permettant d'exécuter l'action `generateMemoryId`.
- `store() return void` : Fonction permettant d'exécuter l'action `store`.
- `canRead() return void` : Fonction permettant d'exécuter l'action `canRead`.
- `canWrite() return void` : Fonction permettant d'exécuter l'action `canWrite`.
- `retrieve() return void` : Fonction permettant d'exécuter l'action `retrieve`.
- `retrieveByOwner() return void` : Fonction permettant d'exécuter l'action `retrieveByOwner`.
- `shareWith() return void` : Fonction permettant d'exécuter l'action `shareWith`.
- `revokeAccess() return void` : Fonction permettant d'exécuter l'action `revokeAccess`.
- `pruneExpired() return void` : Fonction permettant d'exécuter l'action `pruneExpired`.
- `toJson() return void` : Fonction permettant d'exécuter l'action `toJson`.
- `savePersistent() return void` : Fonction permettant d'exécuter l'action `savePersistent`.
- `loadPersistent() return void` : Fonction permettant d'exécuter l'action `loadPersistent`.

---

### Fichier : `src/swarm/modes.nim`

Ce fichier contient l'implémentation du module `modes`.

**Imports :**
- `../utils/async_compat`
- `./orchestrator`
- `./invocation`
- `./subagent`
- `std/[strutils]`

**Classes / Types :**
- `SwarmMode` : Structure de données principale représentant SwarmMode.
- `TaskPipe` : Structure de données principale représentant TaskPipe.

**Fonctions :**
- `runChain() return void` : Fonction permettant d'exécuter l'action `runChain`.
- `runParallel() return void` : Fonction permettant d'exécuter l'action `runParallel`.
- `runMapReduce() return void` : Fonction permettant d'exécuter l'action `runMapReduce`.

---

### Fichier : `src/swarm/node.nim`

Ce fichier contient l'implémentation du module `node`.

**Imports :**
- `../utils/async_compat`
- `../utils/json_compat`
- `./bus`
- `../agent`
- `std/[tables, times, strutils, hashes, options, algorithm, sequtils]`

**Classes / Types :**
- `NodeState` : Structure de données principale représentant NodeState.
- `NodeCapability` : Structure de données principale représentant NodeCapability.
- `NeighborInfo` : Structure de données principale représentant NeighborInfo.
- `SwarmNode` : Structure de données principale représentant SwarmNode.
- `GossipKind` : Structure de données principale représentant GossipKind.
- `GossipMessage` : Structure de données principale représentant GossipMessage.

**Fonctions :**
- `newSwarmNode() return void` : Fonction permettant d'exécuter l'action `newSwarmNode`.
- `addCapability() return void` : Fonction permettant d'exécuter l'action `addCapability`.
- `removeCapability() return void` : Fonction permettant d'exécuter l'action `removeCapability`.
- `getCapabilities() return void` : Fonction permettant d'exécuter l'action `getCapabilities`.
- `hasCapability() return void` : Fonction permettant d'exécuter l'action `hasCapability`.
- `getCapabilityConfidence() return void` : Fonction permettant d'exécuter l'action `getCapabilityConfidence`.
- `addNeighbor() return void` : Fonction permettant d'exécuter l'action `addNeighbor`.
- `removeNeighbor() return void` : Fonction permettant d'exécuter l'action `removeNeighbor`.
- `getNeighbor() return void` : Fonction permettant d'exécuter l'action `getNeighbor`.
- `findNeighborsWithCapability() return void` : Fonction permettant d'exécuter l'action `findNeighborsWithCapability`.
- `getNeighborCount() return void` : Fonction permettant d'exécuter l'action `getNeighborCount`.
- `routeTo() return void` : Fonction permettant d'exécuter l'action `routeTo`.
- `broadcastToNeighbors() return void` : Fonction permettant d'exécuter l'action `broadcastToNeighbors`.
- `heartbeat() return void` : Fonction permettant d'exécuter l'action `heartbeat`.
- `isHealthy() return void` : Fonction permettant d'exécuter l'action `isHealthy`.
- `checkNeighborHealth() return void` : Fonction permettant d'exécuter l'action `checkNeighborHealth`.
- `start() return void` : Fonction permettant d'exécuter l'action `start`.
- `stop() return void` : Fonction permettant d'exécuter l'action `stop`.
- `getStats() return void` : Fonction permettant d'exécuter l'action `getStats`.
- `setMetadata() return void` : Fonction permettant d'exécuter l'action `setMetadata`.
- `getMetadata() return void` : Fonction permettant d'exécuter l'action `getMetadata`.

---

### Fichier : `src/swarm/orchestrator.nim`

Ce fichier contient l'implémentation du module `orchestrator`.

**Imports :**
- `../utils/async_compat`
- `../utils/json_compat`
- `../providers/base`
- `../runtime/trace`
- `bus`
- `memory_bridge`
- `invocation`
- `subagent`
- `rights`
- `../prompts/roles/prompts`
- `std/[json, tables, times, sequtils, strutils, random, algorithm]`

**Classes / Types :**
- `OrchestratorConfig` : Structure de données principale représentant OrchestratorConfig.
- `StrategyKind` : Structure de données principale représentant StrategyKind.
- `TaskQueueItem` : Structure de données principale représentant TaskQueueItem.
- `Orchestrator` : Structure de données principale représentant Orchestrator.
- `OrchestratorStats` : Structure de données principale représentant OrchestratorStats.

**Fonctions :**
- `generateTaskQId() return void` : Fonction permettant d'exécuter l'action `generateTaskQId`.
- `defaultOrchestratorConfig() return void` : Fonction permettant d'exécuter l'action `defaultOrchestratorConfig`.
- `newOrchestrator() return void` : Fonction permettant d'exécuter l'action `newOrchestrator`.
- `generateRoleConfig(role: string) return SubAgentConfig` : Fonction permettant d'exécuter l'action `generateRoleConfig`.
- `spawnAgent() return void` : Fonction permettant d'exécuter l'action `spawnAgent`.
- `selectAgentForTask() return void` : Fonction permettant d'exécuter l'action `selectAgentForTask`.
- `enqueueTask() return void` : Fonction permettant d'exécuter l'action `enqueueTask`.
- `dispatchNext() return void` : Fonction permettant d'exécuter l'action `dispatchNext`.
- `healthCheck() return void` : Fonction permettant d'exécuter l'action `healthCheck`.
- `retireAgent() return void` : Fonction permettant d'exécuter l'action `retireAgent`.
- `runDispatchLoop() return void` : Fonction permettant d'exécuter l'action `runDispatchLoop`.
- `healthCheck() return void` : Fonction permettant d'exécuter l'action `healthCheck`.
- `retireAgent() return void` : Fonction permettant d'exécuter l'action `retireAgent`.
- `reflectOnSwarmState() return void` : Fonction permettant d'exécuter l'action `reflectOnSwarmState`.
- `getSwarmSummary() return void` : Fonction permettant d'exécuter l'action `getSwarmSummary`.

---

### Fichier : `src/swarm/rights.nim`

Ce fichier contient l'implémentation du module `rights`.

**Imports :**
- `std/[strutils]`

**Classes / Types :**
- `Permission` : Structure de données principale représentant Permission.
- `RoleTier` : Structure de données principale représentant RoleTier.
- `RightsProfile` : Structure de données principale représentant RightsProfile.

**Fonctions :**
- `defaultWorkerRights() return void` : Fonction permettant d'exécuter l'action `defaultWorkerRights`.
- `defaultSpecialistRights() return void` : Fonction permettant d'exécuter l'action `defaultSpecialistRights`.
- `defaultOrchestratorRights() return void` : Fonction permettant d'exécuter l'action `defaultOrchestratorRights`.
- `canUseTool() return void` : Fonction permettant d'exécuter l'action `canUseTool`.
- `canAccessPath() return void` : Fonction permettant d'exécuter l'action `canAccessPath`.
- `canDelegateTo() return void` : Fonction permettant d'exécuter l'action `canDelegateTo`.
- `canReadAllMemory() return void` : Fonction permettant d'exécuter l'action `canReadAllMemory`.
- `makeCoderRights() return void` : Fonction permettant d'exécuter l'action `makeCoderRights`.
- `makeReviewerRights() return void` : Fonction permettant d'exécuter l'action `makeReviewerRights`.
- `makeArchitectRights() return void` : Fonction permettant d'exécuter l'action `makeArchitectRights`.
- `makeTesterRights() return void` : Fonction permettant d'exécuter l'action `makeTesterRights`.
- `makeSecurityRights() return void` : Fonction permettant d'exécuter l'action `makeSecurityRights`.
- `makeOptimizerRights() return void` : Fonction permettant d'exécuter l'action `makeOptimizerRights`.
- `makeResearcherRights() return void` : Fonction permettant d'exécuter l'action `makeResearcherRights`.
- `makeLibrarianRights() return void` : Fonction permettant d'exécuter l'action `makeLibrarianRights`.
- `makeDebuggerRights() return void` : Fonction permettant d'exécuter l'action `makeDebuggerRights`.

---

### Fichier : `src/swarm/role_prompts.nim`

Ce fichier contient l'implémentation du module `role_prompts`.

**Fonctions :**
- `getRolePrompt() return void` : Fonction permettant d'exécuter l'action `getRolePrompt`.

---

### Fichier : `src/swarm/subagent.nim`

Ce fichier contient l'implémentation du module `subagent`.

**Imports :**
- `../providers/base`
- `../utils/async_compat`
- `../utils/json_compat`
- `../agent`
- `../messages`
- `../memory/basic_memory`
- `../tools/registry`
- `rights`
- `memory_bridge`
- `role_prompts`
- `std/[json, strutils, tables, times, sequtils, random]`

**Classes / Types :**
- `SubAgentStatus` : Structure de données principale représentant SubAgentStatus.
- `ProviderConfig` : Structure de données principale représentant ProviderConfig.
- `SubAgentConfig` : Structure de données principale représentant SubAgentConfig.
- `SubAgent` : Structure de données principale représentant SubAgent.

**Fonctions :**
- `generateSubAgentId() return string` : Fonction permettant d'exécuter l'action `generateSubAgentId`.
- `defaultSubAgentConfig() return void` : Fonction permettant d'exécuter l'action `defaultSubAgentConfig`.
- `newSubAgent() return void` : Fonction permettant d'exécuter l'action `newSubAgent`.
- `setStatus() return void` : Fonction permettant d'exécuter l'action `setStatus`.
- `isHealthy() return void` : Fonction permettant d'exécuter l'action `isHealthy`.
- `isAvailable() return void` : Fonction permettant d'exécuter l'action `isAvailable`.
- `registerTool() return void` : Fonction permettant d'exécuter l'action `registerTool`.
- `getSystemPrompt() return void` : Fonction permettant d'exécuter l'action `getSystemPrompt`.
- `execute() return void` : Fonction permettant d'exécuter l'action `execute`.
- `pause() return void` : Fonction permettant d'exécuter l'action `pause`.
- `resume() return void` : Fonction permettant d'exécuter l'action `resume`.
- `cancel() return void` : Fonction permettant d'exécuter l'action `cancel`.
- `getDiagnostics() return void` : Fonction permettant d'exécuter l'action `getDiagnostics`.
- `toJson() return void` : Fonction permettant d'exécuter l'action `toJson`.

---

### Fichier : `src/swarm/swarm.nim`

Ce fichier contient l'implémentation du module `swarm`.

**Imports :**
- `subagent`
- `orchestrator`
- `invocation`
- `rights`
- `memory_bridge`
- `swarm_tools`
- `../prompts/roles/prompts`

---

### Fichier : `src/swarm/swarm_tools.nim`

Ce fichier contient l'implémentation du module `swarm_tools`.

**Imports :**
- `../utils/async_compat`
- `../utils/json_compat`
- `../tools/registry`
- `../tools/permissions`
- `orchestrator`
- `memory_bridge`
- `../agent`
- `std/[json, times, strutils]`

**Fonctions :**
- `registerSwarmTools() return void` : Fonction permettant d'exécuter l'action `registerSwarmTools`.
- `enableSwarm() return void` : Fonction permettant d'exécuter l'action `enableSwarm`.

---

### Fichier : `src/web/site/semantic-pointer/admin_setup.nim`

Ce fichier contient l'implémentation du module `admin_setup`.

**Imports :**
- `std/[os, strutils, parseopt]`
- `./spdb`

**Fonctions :**
- `showHelp() return void` : Fonction permettant d'exécuter l'action `showHelp`.
- `doCreateAdmin(dbPath, username, password, role: string) return void` : Fonction permettant d'exécuter l'action `doCreateAdmin`.

---

### Fichier : `src/web/site/semantic-pointer/auth.nim`

Ce fichier contient l'implémentation du module `auth`.

**Imports :**
- `std/[json, times, strutils, tables, os, uri]`
- `jwt`
- `jwt/private/[claims, jose, utils]`
- `db_connector/db_sqlite`
- `./spdb as db`
- `checksums/sha1`

**Fonctions :**
- `makeToken() return void` : Fonction permettant d'exécuter l'action `makeToken`.
- `parseToken() return void` : Fonction permettant d'exécuter l'action `parseToken`.
- `extractToken() return void` : Fonction permettant d'exécuter l'action `extractToken`.
- `requireAuth() return void` : Fonction permettant d'exécuter l'action `requireAuth`.
- `requireAdmin() return void` : Fonction permettant d'exécuter l'action `requireAdmin`.

---

### Fichier : `src/web/site/semantic-pointer/server.nim`

Ce fichier contient l'implémentation du module `server`.

**Imports :**
- `std/[asynchttpserver, asyncdispatch, asyncnet, json, strutils, os, times, httpclient, tables, sequtils, algorithm, osproc, uri, streams, random]`
- `db_connector/db_sqlite`
- `ws`
- `./spdb`
- `./auth`
- `"../../../companion/skill_parser"`
- `"../../../companion/communication_analyzer"`

**Fonctions :**
- `newSiteState() return SiteState` : Fonction permettant d'exécuter l'action `newSiteState`.
- `xmlEncode() return void` : Fonction permettant d'exécuter l'action `xmlEncode`.
- `renderMarkdown(src: string) return string` : Fonction permettant d'exécuter l'action `renderMarkdown`.
- `collectMdFiles(dir: string) return seq[string]` : Fonction permettant d'exécuter l'action `collectMdFiles`.
- `buildSidebar() return string` : Fonction permettant d'exécuter l'action `buildSidebar`.
- `wrapHtml(title, body, sidebar: string) return string` : Fonction permettant d'exécuter l'action `wrapHtml`.
- `serveWikiPage(path, wikiFile: string) return Future[string]` : Fonction permettant d'exécuter l'action `serveWikiPage`.
- `proxyToGateway(path: string; body: string) return Future[string]` : Fonction permettant d'exécuter l'action `proxyToGateway`.
- `proxyToIde(req: Request; path: string) return Future[tuple[code` : Fonction permettant d'exécuter l'action `proxyToIde`.
- `serveAsset(path: string) return Future[string]` : Fonction permettant d'exécuter l'action `serveAsset`.
- `jsonError(msg: string) return string` : Fonction permettant d'exécuter l'action `jsonError`.
- `jsonSuccess(data: JsonNode) return string` : Fonction permettant d'exécuter l'action `jsonSuccess`.
- `handleExecutionRun(code, language: string) return JsonNode` : Fonction permettant d'exécuter l'action `handleExecutionRun`.
- `handleNotebooksList(state: SiteState; authToken: string) return string` : Fonction permettant d'exécuter l'action `handleNotebooksList`.
- `handleNotebookCreate(state: SiteState; authToken, body: string) return string` : Fonction permettant d'exécuter l'action `handleNotebookCreate`.
- `handleNotebookUpdate(state: SiteState; authToken: string; notebookId: int; body: string) return string` : Fonction permettant d'exécuter l'action `handleNotebookUpdate`.
- `handleNotebookDelete(state: SiteState; authToken: string; notebookId: int) return string` : Fonction permettant d'exécuter l'action `handleNotebookDelete`.
- `handleNotebookGet(state: SiteState; authToken: string; notebookId: int) return string` : Fonction permettant d'exécuter l'action `handleNotebookGet`.
- `handleCompanionContexts(lib: SkillLibrary) return string` : Fonction permettant d'exécuter l'action `handleCompanionContexts`.
- `handleCompanionAnalyze(lib: SkillLibrary; body: string) return string` : Fonction permettant d'exécuter l'action `handleCompanionAnalyze`.
- `handleCompanionDraft(body: string) return string` : Fonction permettant d'exécuter l'action `handleCompanionDraft`.
- `handleCompanionJournalCreate(state: SiteState; authToken, body: string) return string` : Fonction permettant d'exécuter l'action `handleCompanionJournalCreate`.
- `handleCompanionJournalList(state: SiteState; authToken: string) return string` : Fonction permettant d'exécuter l'action `handleCompanionJournalList`.
- `handleCompanionJournalDelete(state: SiteState; authToken: string; entryId: int) return string` : Fonction permettant d'exécuter l'action `handleCompanionJournalDelete`.
- `handleMindMapsList(state: SiteState; authToken: string) return string` : Fonction permettant d'exécuter l'action `handleMindMapsList`.
- `handleMindMapCreate(state: SiteState; authToken, body: string) return string` : Fonction permettant d'exécuter l'action `handleMindMapCreate`.
- `handleMindMapGet(state: SiteState; authToken: string; mapId: int) return string` : Fonction permettant d'exécuter l'action `handleMindMapGet`.
- `handleMindMapUpdate(state: SiteState; authToken: string; mapId: int; body: string) return string` : Fonction permettant d'exécuter l'action `handleMindMapUpdate`.
- `handleMindMapDelete(state: SiteState; authToken: string; mapId: int) return string` : Fonction permettant d'exécuter l'action `handleMindMapDelete`.
- `handleWorkspacesList(state: SiteState; authToken: string) return string` : Fonction permettant d'exécuter l'action `handleWorkspacesList`.
- `handleWorkspaceCreate(state: SiteState; authToken, body: string) return string` : Fonction permettant d'exécuter l'action `handleWorkspaceCreate`.
- `handleWorkspaceGet(state: SiteState; authToken: string; wsId: int) return string` : Fonction permettant d'exécuter l'action `handleWorkspaceGet`.
- `handleWorkspaceDelete(state: SiteState; authToken: string; wsId: int) return string` : Fonction permettant d'exécuter l'action `handleWorkspaceDelete`.
- `handleWorkspaceAddMember(state: SiteState; authToken: string; wsId: int; body: string) return string` : Fonction permettant d'exécuter l'action `handleWorkspaceAddMember`.
- `handlePagesList(state: SiteState; authToken: string; wsId: int) return string` : Fonction permettant d'exécuter l'action `handlePagesList`.
- `handlePageCreate(state: SiteState; authToken: string; wsId: int; body: string) return string` : Fonction permettant d'exécuter l'action `handlePageCreate`.
- `handlePageGet(state: SiteState; authToken: string; pageId: int) return string` : Fonction permettant d'exécuter l'action `handlePageGet`.
- `handlePageUpdate(state: SiteState; authToken: string; pageId: int; body: string) return string` : Fonction permettant d'exécuter l'action `handlePageUpdate`.
- `handlePageDelete(state: SiteState; authToken: string; pageId: int) return string` : Fonction permettant d'exécuter l'action `handlePageDelete`.
- `handleAuthRegister(state: SiteState; body: string) return string` : Fonction permettant d'exécuter l'action `handleAuthRegister`.
- `handleAuthLogin(state: SiteState; body: string) return string` : Fonction permettant d'exécuter l'action `handleAuthLogin`.
- `handleAuthMe(state: SiteState; authHeader: string) return string` : Fonction permettant d'exécuter l'action `handleAuthMe`.
- `handleAdminUsers(state: SiteState; authHeader: string) return string` : Fonction permettant d'exécuter l'action `handleAdminUsers`.
- `handleAdminStats(state: SiteState; authHeader: string) return string` : Fonction permettant d'exécuter l'action `handleAdminStats`.
- `handlePendingUsers(state: SiteState; authHeader: string) return string` : Fonction permettant d'exécuter l'action `handlePendingUsers`.
- `handleApproveUser(state: SiteState; authHeader, body: string) return string` : Fonction permettant d'exécuter l'action `handleApproveUser`.
- `handleInviteCreate(state: SiteState; authHeader, body: string) return string` : Fonction permettant d'exécuter l'action `handleInviteCreate`.
- `handleInviteList(state: SiteState; authHeader: string) return string` : Fonction permettant d'exécuter l'action `handleInviteList`.
- `handleAgentsList(state: SiteState; authHeader: string) return string` : Fonction permettant d'exécuter l'action `handleAgentsList`.
- `missionToJson(m: Mission) return JsonNode` : Fonction permettant d'exécuter l'action `missionToJson`.
- `handleMissionsList(state: SiteState; authHeader: string) return string` : Fonction permettant d'exécuter l'action `handleMissionsList`.
- `handleMissionsCreate(state: SiteState; authHeader, body: string) return string` : Fonction permettant d'exécuter l'action `handleMissionsCreate`.
- `handleMissionsCreateFromTemplate(state: SiteState; authHeader, body: string) return string` : Fonction permettant d'exécuter l'action `handleMissionsCreateFromTemplate`.
- `handleMissionsPause(state: SiteState; authHeader: string; missionId: int) return string` : Fonction permettant d'exécuter l'action `handleMissionsPause`.
- `handleMissionsResume(state: SiteState; authHeader: string; missionId: int) return string` : Fonction permettant d'exécuter l'action `handleMissionsResume`.
- `handleMissionsRetry(state: SiteState; authHeader: string; missionId: int) return string` : Fonction permettant d'exécuter l'action `handleMissionsRetry`.
- `handleMissionsRemove(state: SiteState; authHeader: string; missionId: int) return string` : Fonction permettant d'exécuter l'action `handleMissionsRemove`.
- `handleBuilderList(state: SiteState; authHeader: string) return string` : Fonction permettant d'exécuter l'action `handleBuilderList`.
- `handleBuilderCreate(state: SiteState; authHeader, body: string) return string` : Fonction permettant d'exécuter l'action `handleBuilderCreate`.
- `handleBuilderCompile(state: SiteState; authHeader, body: string) return string` : Fonction permettant d'exécuter l'action `handleBuilderCompile`.
- `handlePageShareCreate(state: SiteState; authToken: string; pageId: int; body: string) return string` : Fonction permettant d'exécuter l'action `handlePageShareCreate`.
- `handlePageShareList(state: SiteState; authToken: string; pageId: int) return string` : Fonction permettant d'exécuter l'action `handlePageShareList`.
- `handlePageShareDelete(state: SiteState; authToken: string; shareId: int) return string` : Fonction permettant d'exécuter l'action `handlePageShareDelete`.
- `handleWorkspaceRemoveMember(state: SiteState; authToken: string; wsId: int; body: string) return string` : Fonction permettant d'exécuter l'action `handleWorkspaceRemoveMember`.
- `handleWorkspaceUpdateMemberRole(state: SiteState; authToken: string; wsId: int; body: string) return string` : Fonction permettant d'exécuter l'action `handleWorkspaceUpdateMemberRole`.
- `startSite() return void` : Fonction permettant d'exécuter l'action `startSite`.

---

### Fichier : `src/web/site/semantic-pointer/spdb.nim`

Ce fichier contient l'implémentation du module `spdb`.

**Imports :**
- `db_connector/db_sqlite`
- `std/[strutils, times, os, random]`
- `checksums/sha1`

**Classes / Types :**
- `User` : Structure de données principale représentant User.
- `Invite` : Structure de données principale représentant Invite.
- `Agent` : Structure de données principale représentant Agent.
- `Mission` : Structure de données principale représentant Mission.
- `BuilderConfig` : Structure de données principale représentant BuilderConfig.
- `Session` : Structure de données principale représentant Session.
- `Notebook` : Structure de données principale représentant Notebook.
- `JournalEntry` : Structure de données principale représentant JournalEntry.
- `MindMap` : Structure de données principale représentant MindMap.
- `Workspace` : Structure de données principale représentant Workspace.
- `WorkspaceMember` : Structure de données principale représentant WorkspaceMember.
- `Page` : Structure de données principale représentant Page.
- `PageShare` : Structure de données principale représentant PageShare.

**Fonctions :**
- `initDb() return void` : Fonction permettant d'exécuter l'action `initDb`.
- `hashPassword() return void` : Fonction permettant d'exécuter l'action `hashPassword`.
- `verifyPassword() return void` : Fonction permettant d'exécuter l'action `verifyPassword`.
- `registerUser() return void` : Fonction permettant d'exécuter l'action `registerUser`.
- `setUserStatus() return void` : Fonction permettant d'exécuter l'action `setUserStatus`.
- `listPendingUsers() return void` : Fonction permettant d'exécuter l'action `listPendingUsers`.
- `listAllUsers() return void` : Fonction permettant d'exécuter l'action `listAllUsers`.
- `getUserByName() return void` : Fonction permettant d'exécuter l'action `getUserByName`.
- `verifyUser() return void` : Fonction permettant d'exécuter l'action `verifyUser`.
- `createSession() return void` : Fonction permettant d'exécuter l'action `createSession`.
- `verifySession() return void` : Fonction permettant d'exécuter l'action `verifySession`.
- `deleteSession() return void` : Fonction permettant d'exécuter l'action `deleteSession`.
- `cleanupExpiredSessions() return void` : Fonction permettant d'exécuter l'action `cleanupExpiredSessions`.
- `createInvite() return void` : Fonction permettant d'exécuter l'action `createInvite`.
- `getInviteByToken() return void` : Fonction permettant d'exécuter l'action `getInviteByToken`.
- `listInvites() return void` : Fonction permettant d'exécuter l'action `listInvites`.
- `markInviteUsed() return void` : Fonction permettant d'exécuter l'action `markInviteUsed`.
- `countUsers() return void` : Fonction permettant d'exécuter l'action `countUsers`.
- `countSessions() return void` : Fonction permettant d'exécuter l'action `countSessions`.
- `createAgent() return void` : Fonction permettant d'exécuter l'action `createAgent`.
- `listAgents() return void` : Fonction permettant d'exécuter l'action `listAgents`.
- `getAgentById() return void` : Fonction permettant d'exécuter l'action `getAgentById`.
- `updateAgentStatus() return void` : Fonction permettant d'exécuter l'action `updateAgentStatus`.
- `createMission() return void` : Fonction permettant d'exécuter l'action `createMission`.
- `createMissionFromTemplate() return void` : Fonction permettant d'exécuter l'action `createMissionFromTemplate`.
- `listMissions() return void` : Fonction permettant d'exécuter l'action `listMissions`.
- `getMissionById() return void` : Fonction permettant d'exécuter l'action `getMissionById`.
- `updateMissionStatus() return void` : Fonction permettant d'exécuter l'action `updateMissionStatus`.
- `updateMissionPaused() return void` : Fonction permettant d'exécuter l'action `updateMissionPaused`.
- `updateMissionHistory() return void` : Fonction permettant d'exécuter l'action `updateMissionHistory`.
- `deleteMission() return void` : Fonction permettant d'exécuter l'action `deleteMission`.
- `createBuilderConfig() return void` : Fonction permettant d'exécuter l'action `createBuilderConfig`.
- `listBuilderConfigs() return void` : Fonction permettant d'exécuter l'action `listBuilderConfigs`.
- `getBuilderConfig() return void` : Fonction permettant d'exécuter l'action `getBuilderConfig`.
- `updateBuilderConfig() return void` : Fonction permettant d'exécuter l'action `updateBuilderConfig`.
- `initNotebooksTable() return void` : Fonction permettant d'exécuter l'action `initNotebooksTable`.
- `createNotebook() return void` : Fonction permettant d'exécuter l'action `createNotebook`.
- `listNotebooks() return void` : Fonction permettant d'exécuter l'action `listNotebooks`.
- `getNotebookById() return void` : Fonction permettant d'exécuter l'action `getNotebookById`.
- `updateNotebook() return void` : Fonction permettant d'exécuter l'action `updateNotebook`.
- `deleteNotebook() return void` : Fonction permettant d'exécuter l'action `deleteNotebook`.
- `initJournalTable() return void` : Fonction permettant d'exécuter l'action `initJournalTable`.
- `createJournalEntry() return void` : Fonction permettant d'exécuter l'action `createJournalEntry`.
- `listJournalEntries() return void` : Fonction permettant d'exécuter l'action `listJournalEntries`.
- `getJournalEntryById() return void` : Fonction permettant d'exécuter l'action `getJournalEntryById`.
- `deleteJournalEntry() return void` : Fonction permettant d'exécuter l'action `deleteJournalEntry`.
- `initMindMapsTable() return void` : Fonction permettant d'exécuter l'action `initMindMapsTable`.
- `createMindMap() return void` : Fonction permettant d'exécuter l'action `createMindMap`.
- `listMindMaps() return void` : Fonction permettant d'exécuter l'action `listMindMaps`.
- `getMindMapById() return void` : Fonction permettant d'exécuter l'action `getMindMapById`.
- `updateMindMap() return void` : Fonction permettant d'exécuter l'action `updateMindMap`.
- `deleteMindMap() return void` : Fonction permettant d'exécuter l'action `deleteMindMap`.
- `initWorkspacesTable() return void` : Fonction permettant d'exécuter l'action `initWorkspacesTable`.
- `createWorkspace() return void` : Fonction permettant d'exécuter l'action `createWorkspace`.
- `listWorkspaces() return void` : Fonction permettant d'exécuter l'action `listWorkspaces`.
- `getWorkspaceById() return void` : Fonction permettant d'exécuter l'action `getWorkspaceById`.
- `updateWorkspace() return void` : Fonction permettant d'exécuter l'action `updateWorkspace`.
- `deleteWorkspace() return void` : Fonction permettant d'exécuter l'action `deleteWorkspace`.
- `addWorkspaceMember() return void` : Fonction permettant d'exécuter l'action `addWorkspaceMember`.
- `listWorkspaceMembers() return void` : Fonction permettant d'exécuter l'action `listWorkspaceMembers`.
- `removeWorkspaceMember() return void` : Fonction permettant d'exécuter l'action `removeWorkspaceMember`.
- `createPage() return void` : Fonction permettant d'exécuter l'action `createPage`.
- `listPages() return void` : Fonction permettant d'exécuter l'action `listPages`.
- `getPageById() return void` : Fonction permettant d'exécuter l'action `getPageById`.
- `updatePage() return void` : Fonction permettant d'exécuter l'action `updatePage`.
- `deletePage() return void` : Fonction permettant d'exécuter l'action `deletePage`.
- `createPageShare() return void` : Fonction permettant d'exécuter l'action `createPageShare`.
- `getPageShareByToken() return void` : Fonction permettant d'exécuter l'action `getPageShareByToken`.
- `listPageShares() return void` : Fonction permettant d'exécuter l'action `listPageShares`.
- `deletePageShare() return void` : Fonction permettant d'exécuter l'action `deletePageShare`.
- `getUserWorkspaceRole() return void` : Fonction permettant d'exécuter l'action `getUserWorkspaceRole`.
- `canWritePage() return void` : Fonction permettant d'exécuter l'action `canWritePage`.
- `canReadPage() return void` : Fonction permettant d'exécuter l'action `canReadPage`.

---

### Fichier : `src/utils/async_compat.nim`

Ce fichier contient l'implémentation du module `async_compat`.

**Classes / Types :**
- `NetworkError` : Structure de données principale représentant NetworkError.

**Fonctions :**
- `raiseNetworkError() return void` : Fonction permettant d'exécuter l'action `raiseNetworkError`.

---

### Fichier : `src/utils/daemon.nim`

Ce fichier contient l'implémentation du module `daemon`.

**Fonctions :**
- `daemonize() return void` : Fonction permettant d'exécuter l'action `daemonize`.

---

### Fichier : `src/utils/error_handling.nim`

Ce fichier contient l'implémentation du module `error_handling`.

**Imports :**
- `../runtime/errors`
- `../providers/base`
- `../memory/vector`

---

### Fichier : `src/utils/http_compat.nim`

Ce fichier contient l'implémentation du module `http_compat`.

**Imports :**
- `./async_compat`

**Fonctions :**
- `newJsonHeaders() return void` : Fonction permettant d'exécuter l'action `newJsonHeaders`.
- `postJson() return void` : Fonction permettant d'exécuter l'action `postJson`.

---

### Fichier : `src/utils/json_compat.nim`

Ce fichier contient l'implémentation du module `json_compat`.

**Imports :**
- `std/json`

**Classes / Types :**
- `JsonError` : Structure de données principale représentant JsonError.

**Fonctions :**
- `raiseJsonError() return void` : Fonction permettant d'exécuter l'action `raiseJsonError`.

---

### Fichier : `src/utils/logger.nim`

Ce fichier contient l'implémentation du module `logger`.

**Imports :**
- `../runtime/trace`

---

### Fichier : `src/utils/server_compat.nim`

Ce fichier contient l'implémentation du module `server_compat`.

**Classes / Types :**
- `ServerCompat` : Structure de données principale représentant ServerCompat.

---

### Fichier : `src/utils/token_counter.nim`

Ce fichier contient l'implémentation du module `token_counter`.

**Imports :**
- `../providers/base`

**Classes / Types :**
- `CountMethod` : Structure de données principale représentant CountMethod.
- `CountResult` : Structure de données principale représentant CountResult.
- `TokenCounter` : Structure de données principale représentant TokenCounter.

**Fonctions :**
- `count() return void` : Fonction permettant d'exécuter l'action `count`.
- `count() return void` : Fonction permettant d'exécuter l'action `count`.
- `newHeuristicTokenCounter() return void` : Fonction permettant d'exécuter l'action `newHeuristicTokenCounter`.
- `count() return void` : Fonction permettant d'exécuter l'action `count`.
- `newProviderTokenCounter() return void` : Fonction permettant d'exécuter l'action `newProviderTokenCounter`.
- `countBatch() return void` : Fonction permettant d'exécuter l'action `countBatch`.
- `totalTokens() return void` : Fonction permettant d'exécuter l'action `totalTokens`.

---

### Fichier : `src/security/interceptor.nim`

Ce fichier contient l'implémentation du module `interceptor`.

**Imports :**
- `std/[tables, strutils, json]`
- `../core/security`
- `../reflexive/harness_types`

**Classes / Types :**
- `SecurityAction` : Structure de données principale représentant SecurityAction.
- `SecurityDecision` : Structure de données principale représentant SecurityDecision.
- `M4Result` : Structure de données principale représentant M4Result.

**Fonctions :**
- `validateWithM4() return void` : Fonction permettant d'exécuter l'action `validateWithM4`.
- `checkM4Stop() return void` : Fonction permettant d'exécuter l'action `checkM4Stop`.
- `securityCheck() return void` : Fonction permettant d'exécuter l'action `securityCheck`.

---

### Fichier : `src/security/quantum_crypto.nim`

Ce fichier contient l'implémentation du module `quantum_crypto`.

**Imports :**
- `std/[json, times, base64, sequtils]`
- `nim_kyber`
- `nimcrypto/[sha2, hmac, rijndael, bcmode, sysrand]`

**Classes / Types :**
- `PQAlgorithm` : Structure de données principale représentant PQAlgorithm.
- `PQKeyPair` : Structure de données principale représentant PQKeyPair.
- `PQCiphertext` : Structure de données principale représentant PQCiphertext.
- `PQSharedSecret` : Structure de données principale représentant PQSharedSecret.
- `QuantumCryptoProvider` : Structure de données principale représentant QuantumCryptoProvider.
- `QuantumCryptoConfig` : Structure de données principale représentant QuantumCryptoConfig.

**Fonctions :**
- `defaultConfig() return void` : Fonction permettant d'exécuter l'action `defaultConfig`.
- `initQuantumCrypto() return void` : Fonction permettant d'exécuter l'action `initQuantumCrypto`.
- `toSeq(l: List) return seq[int]` : Fonction permettant d'exécuter l'action `toSeq`.
- `toList(s: seq[int]) return List` : Fonction permettant d'exécuter l'action `toList`.
- `toSeq2(m: Matrix[2]) return seq[seq[int]]` : Fonction permettant d'exécuter l'action `toSeq2`.
- `toSeq4(m: Matrix[4]) return seq[seq[int]]` : Fonction permettant d'exécuter l'action `toSeq4`.
- `toMatrix2(s: seq[seq[int]]) return Matrix[2]` : Fonction permettant d'exécuter l'action `toMatrix2`.
- `toMatrix4(s: seq[seq[int]]) return Matrix[4]` : Fonction permettant d'exécuter l'action `toMatrix4`.
- `toSeqPair(t: (List, List) return void` : Fonction permettant d'exécuter l'action `toSeqPair`.
- `toListPair(s: seq[seq[int]]) return void` : Fonction permettant d'exécuter l'action `toListPair`.
- `lweToJson(signalSecret, noiseSecret: Matrix[2]; publicTable: Matrix[4]; publicKeys: (List, List) return void` : Fonction permettant d'exécuter l'action `lweToJson`.
- `lweFromJson(j: JsonNode) return tuple[signalSecret` : Fonction permettant d'exécuter l'action `lweFromJson`.
- `generateMLKEMKeypair() return void` : Fonction permettant d'exécuter l'action `generateMLKEMKeypair`.
- `hashList(l: List) return array[32` : Fonction permettant d'exécuter l'action `hashList`.
- `encapsulateSecret() return void` : Fonction permettant d'exécuter l'action `encapsulateSecret`.
- `decapsulateSecret() return void` : Fonction permettant d'exécuter l'action `decapsulateSecret`.
- `encryptWithSharedSecret() return void` : Fonction permettant d'exécuter l'action `encryptWithSharedSecret`.
- `decryptWithSharedSecret() return void` : Fonction permettant d'exécuter l'action `decryptWithSharedSecret`.
- `signData() return void` : Fonction permettant d'exécuter l'action `signData`.
- `verifySignature() return void` : Fonction permettant d'exécuter l'action `verifySignature`.
- `rotateKeypair() return void` : Fonction permettant d'exécuter l'action `rotateKeypair`.
- `getKeyInfo() return void` : Fonction permettant d'exécuter l'action `getKeyInfo`.

---

### Fichier : `src/providers/anthropic.nim`

Ce fichier contient l'implémentation du module `anthropic`.

**Imports :**
- `../utils/async_compat`
- `../utils/json_compat`
- `../utils/http_compat`
- `std/[strformat, strutils]`
- `./base`
- `./http_base`
- `../messages`

**Classes / Types :**
- `AnthropicProvider` : Structure de données principale représentant AnthropicProvider.

**Fonctions :**
- `newAnthropicProvider() return void` : Fonction permettant d'exécuter l'action `newAnthropicProvider`.
- `generate() return void` : Fonction permettant d'exécuter l'action `generate`.
- `getEmbedding() return void` : Fonction permettant d'exécuter l'action `getEmbedding`.

---

### Fichier : `src/providers/base.nim`

Ce fichier contient l'implémentation du module `base`.

**Imports :**
- `../utils/async_compat`
- `../utils/json_compat`
- `../messages`

**Classes / Types :**
- `LLMProvider` : Structure de données principale représentant LLMProvider.

**Fonctions :**
- `generate() return void` : Fonction permettant d'exécuter l'action `generate`.
- `getEmbedding() return void` : Fonction permettant d'exécuter l'action `getEmbedding`.
- `safeGetEmbedding() return void` : Fonction permettant d'exécuter l'action `safeGetEmbedding`.
- `countTokens() return void` : Fonction permettant d'exécuter l'action `countTokens`.
- `getMaxContextTokens() return void` : Fonction permettant d'exécuter l'action `getMaxContextTokens`.
- `supportsTools() return void` : Fonction permettant d'exécuter l'action `supportsTools`.
- `supportsVision() return void` : Fonction permettant d'exécuter l'action `supportsVision`.
- `isAlive() return void` : Fonction permettant d'exécuter l'action `isAlive`.
- `getAvailableModels() return void` : Fonction permettant d'exécuter l'action `getAvailableModels`.
- `setBaseUrl() return void` : Fonction permettant d'exécuter l'action `setBaseUrl`.
- `setApiKey() return void` : Fonction permettant d'exécuter l'action `setApiKey`.
- `setModel() return void` : Fonction permettant d'exécuter l'action `setModel`.
- `setMaxOutputTokens() return void` : Fonction permettant d'exécuter l'action `setMaxOutputTokens`.
- `generateStream() return void` : Fonction permettant d'exécuter l'action `generateStream`.

---

### Fichier : `src/providers/gemini.nim`

Ce fichier contient l'implémentation du module `gemini`.

**Imports :**
- `../utils/async_compat`
- `../utils/json_compat`
- `../utils/http_compat`
- `std/[strformat, strutils]`
- `./base`
- `./http_base`
- `../messages`

**Classes / Types :**
- `GeminiProvider` : Structure de données principale représentant GeminiProvider.

**Fonctions :**
- `newGeminiProvider() return void` : Fonction permettant d'exécuter l'action `newGeminiProvider`.
- `generate() return void` : Fonction permettant d'exécuter l'action `generate`.
- `getEmbedding() return void` : Fonction permettant d'exécuter l'action `getEmbedding`.

---

### Fichier : `src/providers/http_base.nim`

Ce fichier contient l'implémentation du module `http_base`.

**Imports :**
- `../utils/async_compat`
- `../utils/json_compat`
- `../utils/http_compat`
- `../messages`
- `./base`
- `./tool_call_adapter`
- `std/[strformat, strutils, math]`

**Classes / Types :**
- `BaseHttpProvider` : Structure de données principale représentant BaseHttpProvider.
- `HttpRequestError` : Structure de données principale représentant HttpRequestError.
- `JsonValidationError` : Structure de données principale représentant JsonValidationError.

**Fonctions :**
- `initBaseHttpProvider() return void` : Fonction permettant d'exécuter l'action `initBaseHttpProvider`.
- `closeClient() return void` : Fonction permettant d'exécuter l'action `closeClient`.
- `authBearerHeader() return void` : Fonction permettant d'exécuter l'action `authBearerHeader`.
- `jsonContentHeader() return void` : Fonction permettant d'exécuter l'action `jsonContentHeader`.
- `httpPost() return void` : Fonction permettant d'exécuter l'action `httpPost`.
- `httpGet() return void` : Fonction permettant d'exécuter l'action `httpGet`.
- `httpPostAbsolute() return void` : Fonction permettant d'exécuter l'action `httpPostAbsolute`.
- `httpGetAbsolute() return void` : Fonction permettant d'exécuter l'action `httpGetAbsolute`.
- `safeStr() return void` : Fonction permettant d'exécuter l'action `safeStr`.
- `safeArray() return void` : Fonction permettant d'exécuter l'action `safeArray`.
- `safeObj() return void` : Fonction permettant d'exécuter l'action `safeObj`.
- `safeFloats() return void` : Fonction permettant d'exécuter l'action `safeFloats`.
- `buildOpenAIMessages() return void` : Fonction permettant d'exécuter l'action `buildOpenAIMessages`.
- `buildOpenAIRequest() return void` : Fonction permettant d'exécuter l'action `buildOpenAIRequest`.
- `parseOpenAIChatResponse() return void` : Fonction permettant d'exécuter l'action `parseOpenAIChatResponse`.
- `parseOpenAIEmbeddingResponse() return void` : Fonction permettant d'exécuter l'action `parseOpenAIEmbeddingResponse`.
- `buildOpenAIEmbeddingRequest() return void` : Fonction permettant d'exécuter l'action `buildOpenAIEmbeddingRequest`.
- `setBaseUrl() return void` : Fonction permettant d'exécuter l'action `setBaseUrl`.
- `setApiKey() return void` : Fonction permettant d'exécuter l'action `setApiKey`.
- `setModel() return void` : Fonction permettant d'exécuter l'action `setModel`.

---

### Fichier : `src/providers/llamacpp.nim`

Ce fichier contient l'implémentation du module `llamacpp`.

**Imports :**
- `../utils/async_compat`
- `../utils/json_compat`
- `../utils/http_compat`
- `std/[strformat, strutils]`
- `./base`
- `./http_base`
- `../messages`

**Classes / Types :**
- `LlamaCppProvider` : Structure de données principale représentant LlamaCppProvider.

**Fonctions :**
- `newLlamaCppProvider() return void` : Fonction permettant d'exécuter l'action `newLlamaCppProvider`.
- `generate() return void` : Fonction permettant d'exécuter l'action `generate`.
- `getEmbedding() return void` : Fonction permettant d'exécuter l'action `getEmbedding`.
- `isAlive() return void` : Fonction permettant d'exécuter l'action `isAlive`.
- `getAvailableModels() return void` : Fonction permettant d'exécuter l'action `getAvailableModels`.
- `getMaxContextTokens() return void` : Fonction permettant d'exécuter l'action `getMaxContextTokens`.
- `supportsVision() return void` : Fonction permettant d'exécuter l'action `supportsVision`.

---

### Fichier : `src/providers/lmstudio.nim`

Ce fichier contient l'implémentation du module `lmstudio`.

**Imports :**
- `../utils/async_compat`
- `../utils/json_compat`
- `../utils/http_compat`
- `std/[strformat, strutils]`
- `./base`
- `./http_base`
- `../messages`

**Classes / Types :**
- `LMStudioProvider` : Structure de données principale représentant LMStudioProvider.

**Fonctions :**
- `newLMStudioProvider() return void` : Fonction permettant d'exécuter l'action `newLMStudioProvider`.
- `generate() return void` : Fonction permettant d'exécuter l'action `generate`.
- `getEmbedding() return void` : Fonction permettant d'exécuter l'action `getEmbedding`.
- `isAlive() return void` : Fonction permettant d'exécuter l'action `isAlive`.
- `getAvailableModels() return void` : Fonction permettant d'exécuter l'action `getAvailableModels`.

---

### Fichier : `src/providers/ollama.nim`

Ce fichier contient l'implémentation du module `ollama`.

**Imports :**
- `../utils/async_compat`
- `../utils/json_compat`
- `std/[strutils, net, os]`
- `../messages`
- `./http_base`

**Classes / Types :**
- `OllamaMode` : Structure de données principale représentant OllamaMode.
- `OllamaProvider` : Structure de données principale représentant OllamaProvider.

**Fonctions :**
- `newOllamaProvider() return void` : Fonction permettant d'exécuter l'action `newOllamaProvider`.
- `getAvailableModels() return void` : Fonction permettant d'exécuter l'action `getAvailableModels`.
- `generate() return void` : Fonction permettant d'exécuter l'action `generate`.
- `getEmbedding() return void` : Fonction permettant d'exécuter l'action `getEmbedding`.
- `setBaseUrl() return void` : Fonction permettant d'exécuter l'action `setBaseUrl`.
- `setApiKey() return void` : Fonction permettant d'exécuter l'action `setApiKey`.
- `setModel() return void` : Fonction permettant d'exécuter l'action `setModel`.
- `getMaxContextTokens() return void` : Fonction permettant d'exécuter l'action `getMaxContextTokens`.
- `supportsTools() return void` : Fonction permettant d'exécuter l'action `supportsTools`.
- `supportsVision() return void` : Fonction permettant d'exécuter l'action `supportsVision`.

---

### Fichier : `src/providers/openai_compatible.nim`

Ce fichier contient l'implémentation du module `openai_compatible`.

**Imports :**
- `../utils/async_compat`
- `../utils/json_compat`
- `../utils/http_compat`
- `./base`
- `./http_base`
- `../messages`
- `std/[strformat, strutils]`

**Classes / Types :**
- `OpenAIProvider` : Structure de données principale représentant OpenAIProvider.

**Fonctions :**
- `newOpenAIProvider() return void` : Fonction permettant d'exécuter l'action `newOpenAIProvider`.
- `generate() return void` : Fonction permettant d'exécuter l'action `generate`.
- `getEmbedding() return void` : Fonction permettant d'exécuter l'action `getEmbedding`.
- `isAlive() return void` : Fonction permettant d'exécuter l'action `isAlive`.
- `getAvailableModels() return void` : Fonction permettant d'exécuter l'action `getAvailableModels`.
- `getMaxContextTokens() return void` : Fonction permettant d'exécuter l'action `getMaxContextTokens`.
- `supportsVision() return void` : Fonction permettant d'exécuter l'action `supportsVision`.

---

### Fichier : `src/providers/retrieval.nim`

Ce fichier contient l'implémentation du module `retrieval`.

**Imports :**
- `std/[tables, times, math, locks]`
- `../utils/async_compat`
- `../runtime/trace`
- `./base`
- `../memory/vector_store`

**Classes / Types :**
- `EmbeddingBackendKind` : Structure de données principale représentant EmbeddingBackendKind.
- `EmbeddingModelFamily` : Structure de données principale représentant EmbeddingModelFamily.
- `RetrievalStoreKind` : Structure de données principale représentant RetrievalStoreKind.
- `EmbeddingProvider` : Structure de données principale représentant EmbeddingProvider.
- `EmbeddingResult` : Structure de données principale représentant EmbeddingResult.
- `RetrievalResult` : Structure de données principale représentant RetrievalResult.
- `LLMEmbeddingProvider` : Structure de données principale représentant LLMEmbeddingProvider.
- `LocalEmbeddingProvider` : Structure de données principale représentant LocalEmbeddingProvider.
- `HybridRetrievalProvider` : Structure de données principale représentant HybridRetrievalProvider.
- `RetrievalRegistry` : Structure de données principale représentant RetrievalRegistry.

**Fonctions :**
- `getEmbedding() return void` : Fonction permettant d'exécuter l'action `getEmbedding`.
- `getBatchEmbeddings() return void` : Fonction permettant d'exécuter l'action `getBatchEmbeddings`.
- `search() return void` : Fonction permettant d'exécuter l'action `search`.
- `addToIndex() return void` : Fonction permettant d'exécuter l'action `addToIndex`.
- `isAlive() return void` : Fonction permettant d'exécuter l'action `isAlive`.
- `setBackendKind() return void` : Fonction permettant d'exécuter l'action `setBackendKind`.
- `setModel() return void` : Fonction permettant d'exécuter l'action `setModel`.
- `setLLMProvider() return void` : Fonction permettant d'exécuter l'action `setLLMProvider`.
- `flushCache() return void` : Fonction permettant d'exécuter l'action `flushCache`.
- `newLLMEmbeddingProvider() return void` : Fonction permettant d'exécuter l'action `newLLMEmbeddingProvider`.
- `getEmbedding() return void` : Fonction permettant d'exécuter l'action `getEmbedding`.
- `search() return void` : Fonction permettant d'exécuter l'action `search`.
- `addToIndex() return void` : Fonction permettant d'exécuter l'action `addToIndex`.
- `isAlive() return void` : Fonction permettant d'exécuter l'action `isAlive`.
- `setModel() return void` : Fonction permettant d'exécuter l'action `setModel`.
- `setLLMProvider() return void` : Fonction permettant d'exécuter l'action `setLLMProvider`.
- `newLocalEmbeddingProvider() return void` : Fonction permettant d'exécuter l'action `newLocalEmbeddingProvider`.
- `hashToVector() return void` : Fonction permettant d'exécuter l'action `hashToVector`.
- `getEmbedding() return void` : Fonction permettant d'exécuter l'action `getEmbedding`.
- `search() return void` : Fonction permettant d'exécuter l'action `search`.
- `addToIndex() return void` : Fonction permettant d'exécuter l'action `addToIndex`.
- `newHybridRetrievalProvider() return void` : Fonction permettant d'exécuter l'action `newHybridRetrievalProvider`.
- `getEmbedding() return void` : Fonction permettant d'exécuter l'action `getEmbedding`.
- `search() return void` : Fonction permettant d'exécuter l'action `search`.
- `addToIndex() return void` : Fonction permettant d'exécuter l'action `addToIndex`.
- `isAlive() return void` : Fonction permettant d'exécuter l'action `isAlive`.
- `setLLMProvider() return void` : Fonction permettant d'exécuter l'action `setLLMProvider`.
- `setModel() return void` : Fonction permettant d'exécuter l'action `setModel`.
- `flushCache() return void` : Fonction permettant d'exécuter l'action `flushCache`.
- `newRetrievalRegistry() return void` : Fonction permettant d'exécuter l'action `newRetrievalRegistry`.
- `register() return void` : Fonction permettant d'exécuter l'action `register`.
- `unregister() return void` : Fonction permettant d'exécuter l'action `unregister`.
- `switchTo() return void` : Fonction permettant d'exécuter l'action `switchTo`.
- `getActive() return void` : Fonction permettant d'exécuter l'action `getActive`.
- `getProvider() return void` : Fonction permettant d'exécuter l'action `getProvider`.
- `listProviders() return void` : Fonction permettant d'exécuter l'action `listProviders`.
- `updateProvider() return void` : Fonction permettant d'exécuter l'action `updateProvider`.

---

### Fichier : `src/providers/router.nim`

Ce fichier contient l'implémentation du module `router`.

**Imports :**
- `std/[tables, asyncdispatch, json, strutils]`
- `./base`
- `../messages`

**Classes / Types :**
- `LLMRole` : Structure de données principale représentant LLMRole.
- `RouterLLMProvider` : Structure de données principale représentant RouterLLMProvider.

**Fonctions :**
- `newRouterLLMProvider() return void` : Fonction permettant d'exécuter l'action `newRouterLLMProvider`.
- `addRole() return void` : Fonction permettant d'exécuter l'action `addRole`.
- `getTargetProvider() return void` : Fonction permettant d'exécuter l'action `getTargetProvider`.
- `generate() return void` : Fonction permettant d'exécuter l'action `generate`.
- `generateStream() return void` : Fonction permettant d'exécuter l'action `generateStream`.
- `getEmbedding() return void` : Fonction permettant d'exécuter l'action `getEmbedding`.
- `countTokens() return void` : Fonction permettant d'exécuter l'action `countTokens`.
- `getMaxContextTokens() return void` : Fonction permettant d'exécuter l'action `getMaxContextTokens`.
- `isAlive() return void` : Fonction permettant d'exécuter l'action `isAlive`.
- `supportsTools() return void` : Fonction permettant d'exécuter l'action `supportsTools`.
- `supportsVision() return void` : Fonction permettant d'exécuter l'action `supportsVision`.

---

### Fichier : `src/providers/tool_call_adapter.nim`

Ce fichier contient l'implémentation du module `tool_call_adapter`.

**Imports :**
- `std/[json, strutils]`
- `../messages`
- `tool_call_formats`

**Fonctions :**
- `extractJsonBlock() return void` : [CORRECTED] Réécrite en pur Nim sans `std/re` à l'aide d'un scanner manuel.
- `extractCogitoTags() return void` : [CORRECTED] Réécrite en pur Nim sans `std/re` à l'aide d'un scanner manuel.
- `extractToolCalls() return void` : Fonction permettant d'exécuter l'action `extractToolCalls`.

---

### Fichier : `src/providers/tool_call_formats.nim`

Ce fichier contient l'implémentation du module `tool_call_formats`.

**Classes / Types :**
- `ToolCallFormat` : Structure de données principale représentant ToolCallFormat.

---

### Fichier : `src/companion/communication_analyzer.nim`

Ce fichier contient l'implémentation du module `communication_analyzer`.

**Imports :**
- `std/[json, strutils, algorithm, math]`
- `skill_parser`

**Classes / Types :**
- `CommPattern` : Structure de données principale représentant CommPattern.
- `PatternMatch` : Structure de données principale représentant PatternMatch.
- `CommAnalysis` : Structure de données principale représentant CommAnalysis.
- `AnalyzerConfig` : Structure de données principale représentant AnalyzerConfig.
- `SkillPatternMatch` : Structure de données principale représentant SkillPatternMatch.
- `ContextualAnalysis` : Structure de données principale représentant ContextualAnalysis.

**Fonctions :**
- `defaultAnalyzerConfig() return void` : Fonction permettant d'exécuter l'action `defaultAnalyzerConfig`.
- `detectPatterns(text: string; config: AnalyzerConfig) return seq[PatternMatch]` : Fonction permettant d'exécuter l'action `detectPatterns`.
- `computeScores(analysis: var CommAnalysis) return void` : Fonction permettant d'exécuter l'action `computeScores`.
- `generateSuggestions(analysis: CommAnalysis) return seq[string]` : Fonction permettant d'exécuter l'action `generateSuggestions`.
- `analyzeText() return void` : Fonction permettant d'exécuter l'action `analyzeText`.
- `toJson() return void` : Fonction permettant d'exécuter l'action `toJson`.
- `summary() return void` : Fonction permettant d'exécuter l'action `summary`.
- `analyzeWithSkill() return void` : Fonction permettant d'exécuter l'action `analyzeWithSkill`.
- `toJson() return void` : Fonction permettant d'exécuter l'action `toJson`.
- `summary() return void` : Fonction permettant d'exécuter l'action `summary`.

---

### Fichier : `src/companion/companion.nim`

Ce fichier contient l'implémentation du module `companion`.

**Imports :**
- `std/[json, strutils, tables, times, sequtils, algorithm, os]`
- `communication_analyzer`
- `draft_assistant`
- `journal_manager`
- `skill_parser`

**Classes / Types :**
- `CompanionConfig` : Structure de données principale représentant CompanionConfig.
- `CompanionSession` : Structure de données principale représentant CompanionSession.
- `ReminderEntry` : Structure de données principale représentant ReminderEntry.
- `CompanionToolkit` : Structure de données principale représentant CompanionToolkit.

**Fonctions :**
- `defaultCompanionConfig() return void` : Fonction permettant d'exécuter l'action `defaultCompanionConfig`.
- `newCompanionSession() return void` : Fonction permettant d'exécuter l'action `newCompanionSession`.
- `analyzeAndDraft() return void` : Fonction permettant d'exécuter l'action `analyzeAndDraft`.
- `analyzeAndDraftJson() return void` : Fonction permettant d'exécuter l'action `analyzeAndDraftJson`.
- `logInteraction() return void` : Fonction permettant d'exécuter l'action `logInteraction`.
- `logReflection() return void` : Fonction permettant d'exécuter l'action `logReflection`.
- `loadReminders(tk: CompanionToolkit) return void` : Fonction permettant d'exécuter l'action `loadReminders`.
- `saveReminders(tk: CompanionToolkit) return void` : Fonction permettant d'exécuter l'action `saveReminders`.
- `newCompanionToolkit() return void` : Fonction permettant d'exécuter l'action `newCompanionToolkit`.
- `addReminder() return void` : Fonction permettant d'exécuter l'action `addReminder`.
- `listActiveReminders() return void` : Fonction permettant d'exécuter l'action `listActiveReminders`.
- `completeReminder() return void` : Fonction permettant d'exécuter l'action `completeReminder`.
- `analyzeWithContext() return void` : Fonction permettant d'exécuter l'action `analyzeWithContext`.
- `listAvailableContexts() return void` : Fonction permettant d'exécuter l'action `listAvailableContexts`.
- `listAvailableContexts() return void` : Fonction permettant d'exécuter l'action `listAvailableContexts`.
- `getSkillOptions() return void` : Fonction permettant d'exécuter l'action `getSkillOptions`.
- `getSkillOptions() return void` : Fonction permettant d'exécuter l'action `getSkillOptions`.
- `summarizeDay() return void` : Fonction permettant d'exécuter l'action `summarizeDay`.
- `exportJournal() return void` : Fonction permettant d'exécuter l'action `exportJournal`.

---

### Fichier : `src/companion/draft_assistant.nim`

Ce fichier contient l'implémentation du module `draft_assistant`.

**Imports :**
- `std/[json, strutils, tables, times, sequtils, algorithm]`
- `../messages`

**Classes / Types :**
- `DraftTone` : Structure de données principale représentant DraftTone.
- `DraftConstraint` : Structure de données principale représentant DraftConstraint.
- `DraftTemplate` : Structure de données principale représentant DraftTemplate.
- `DraftContext` : Structure de données principale représentant DraftContext.
- `DraftResult` : Structure de données principale représentant DraftResult.
- `DraftAssistant` : Structure de données principale représentant DraftAssistant.

**Fonctions :**
- `initDefaultTemplates() return Table[string` : Fonction permettant d'exécuter l'action `initDefaultTemplates`.
- `newDraftAssistant() return void` : Fonction permettant d'exécuter l'action `newDraftAssistant`.
- `generateDrafts() return void` : Fonction permettant d'exécuter l'action `generateDrafts`.
- `selectDraft() return void` : Fonction permettant d'exécuter l'action `selectDraft`.
- `toJson() return void` : Fonction permettant d'exécuter l'action `toJson`.
- `getHistory() return void` : Fonction permettant d'exécuter l'action `getHistory`.

---

### Fichier : `src/companion/journal_manager.nim`

Ce fichier contient l'implémentation du module `journal_manager`.

**Imports :**
- `std/[json, strutils, tables, times, sequtils, algorithm, os]`

**Classes / Types :**
- `JournalEntryType` : Structure de données principale représentant JournalEntryType.
- `JournalEntry` : Structure de données principale représentant JournalEntry.
- `JournalFilter` : Structure de données principale représentant JournalFilter.
- `JournalStats` : Structure de données principale représentant JournalStats.
- `JournalManager` : Structure de données principale représentant JournalManager.

**Fonctions :**
- `tagsToString(tags: seq[string]) return string` : Fonction permettant d'exécuter l'action `tagsToString`.
- `tagsFromString(s: string) return seq[string]` : Fonction permettant d'exécuter l'action `tagsFromString`.
- `relatedIdsToString(ids: seq[int64]) return string` : Fonction permettant d'exécuter l'action `relatedIdsToString`.
- `relatedIdsFromString(s: string) return seq[int64]` : Fonction permettant d'exécuter l'action `relatedIdsFromString`.
- `entryTypeToString(t: JournalEntryType) return string` : Fonction permettant d'exécuter l'action `entryTypeToString`.
- `entryTypeFromString(s: string) return JournalEntryType` : Fonction permettant d'exécuter l'action `entryTypeFromString`.
- `newJournalManager() return void` : Fonction permettant d'exécuter l'action `newJournalManager`.
- `saveJsonFallback(jm: JournalManager) return void` : Fonction permettant d'exécuter l'action `saveJsonFallback`.
- `addEntry() return void` : Fonction permettant d'exécuter l'action `addEntry`.
- `getEntry() return void` : Fonction permettant d'exécuter l'action `getEntry`.
- `updateEntry() return void` : Fonction permettant d'exécuter l'action `updateEntry`.
- `deleteEntry() return void` : Fonction permettant d'exécuter l'action `deleteEntry`.
- `search() return void` : Fonction permettant d'exécuter l'action `search`.
- `getStats() return void` : Fonction permettant d'exécuter l'action `getStats`.
- `createInteractionEntry() return void` : Fonction permettant d'exécuter l'action `createInteractionEntry`.
- `createObservationEntry() return void` : Fonction permettant d'exécuter l'action `createObservationEntry`.
- `createReflectionEntry() return void` : Fonction permettant d'exécuter l'action `createReflectionEntry`.
- `exportToJson() return void` : Fonction permettant d'exécuter l'action `exportToJson`.

---

### Fichier : `src/companion/literal_decoder.nim`

Ce fichier contient l'implémentation du module `literal_decoder`.

**Imports :**
- `std/[json, strutils, tables, sequtils, os]`

**Classes / Types :**
- `LiteralPattern` : Structure de données principale représentant LiteralPattern.
- `DecodedRow` : Structure de données principale représentant DecodedRow.
- `LiteralDecodeResult` : Structure de données principale représentant LiteralDecodeResult.
- `LiteralDecoder` : Structure de données principale représentant LiteralDecoder.

**Fonctions :**
- `loadLiteralPatterns() return void` : Fonction permettant d'exécuter l'action `loadLiteralPatterns`.
- `newLiteralDecoder() return void` : Fonction permettant d'exécuter l'action `newLiteralDecoder`.
- `decode() return void` : Fonction permettant d'exécuter l'action `decode`.
- `toTable() return void` : Fonction permettant d'exécuter l'action `toTable`.
- `toJson() return void` : Fonction permettant d'exécuter l'action `toJson`.

---

### Fichier : `src/companion/neuroa.nim`

Ce fichier contient l'implémentation du module `neuroa`.

**Imports :**
- `std/[json, strutils, os]`
- `literal_decoder`
- `nt_certainty`
- `reception_reader`
- `option_synthesizer`
- `communication_analyzer`
- `draft_assistant`
- `journal_manager`
- `companion`
- `skill_parser`

**Classes / Types :**
- `NeuroAConfig` : Structure de données principale représentant NeuroAConfig.
- `NeuroASession` : Structure de données principale représentant NeuroASession.

**Fonctions :**
- `defaultNeuroAConfig() return void` : Fonction permettant d'exécuter l'action `defaultNeuroAConfig`.
- `newNeuroASession() return void` : Fonction permettant d'exécuter l'action `newNeuroASession`.
- `analyzeText() return void` : Fonction permettant d'exécuter l'action `analyzeText`.
- `analyzeOwnText() return void` : Fonction permettant d'exécuter l'action `analyzeOwnText`.
- `synthesizeOptions() return void` : Fonction permettant d'exécuter l'action `synthesizeOptions`.
- `fullPipeline() return void` : Fonction permettant d'exécuter l'action `fullPipeline`.
- `decodeLiteral() return void` : Fonction permettant d'exécuter l'action `decodeLiteral`.
- `evaluateHypotheses() return void` : Fonction permettant d'exécuter l'action `evaluateHypotheses`.
- `readReception() return void` : Fonction permettant d'exécuter l'action `readReception`.
- `getOptions() return void` : Fonction permettant d'exécuter l'action `getOptions`.
- `analyzeWithContext() return void` : Fonction permettant d'exécuter l'action `analyzeWithContext`.
- `suggestOptionsForContext() return void` : Fonction permettant d'exécuter l'action `suggestOptionsForContext`.
- `listAvailableContexts() return void` : Fonction permettant d'exécuter l'action `listAvailableContexts`.
- `fullPipelineWithContext() return void` : Fonction permettant d'exécuter l'action `fullPipelineWithContext`.

---

### Fichier : `src/companion/nt_certainty.nim`

Ce fichier contient l'implémentation du module `nt_certainty`.

**Imports :**
- `std/[json, strutils, tables, sequtils, os]`

**Classes / Types :**
- `HypothesisFrame` : Structure de données principale représentant HypothesisFrame.
- `HypothesisResult` : Structure de données principale représentant HypothesisResult.
- `NTCertaintyModel` : Structure de données principale représentant NTCertaintyModel.
- `CertaintyAnalysis` : Structure de données principale représentant CertaintyAnalysis.

**Fonctions :**
- `loadHypothesisFrames() return void` : Fonction permettant d'exécuter l'action `loadHypothesisFrames`.
- `newNTCertaintyModel() return void` : Fonction permettant d'exécuter l'action `newNTCertaintyModel`.
- `evaluate() return void` : Fonction permettant d'exécuter l'action `evaluate`.
- `toTable() return void` : Fonction permettant d'exécuter l'action `toTable`.
- `toJson() return void` : Fonction permettant d'exécuter l'action `toJson`.

---

### Fichier : `src/companion/option_synthesizer.nim`

Ce fichier contient l'implémentation du module `option_synthesizer`.

**Imports :**
- `std/[json, strutils, tables, sequtils, os, algorithm]`

**Classes / Types :**
- `OptionTemplate` : Structure de données principale représentant OptionTemplate.
- `SynthesizedOption` : Structure de données principale représentant SynthesizedOption.
- `OptionSynthesis` : Structure de données principale représentant OptionSynthesis.
- `OptionSynthesizer` : Structure de données principale représentant OptionSynthesizer.

**Fonctions :**
- `loadOptionTemplates() return void` : Fonction permettant d'exécuter l'action `loadOptionTemplates`.
- `newOptionSynthesizer() return void` : Fonction permettant d'exécuter l'action `newOptionSynthesizer`.
- `synthesize() return void` : Fonction permettant d'exécuter l'action `synthesize`.
- `toTable() return void` : Fonction permettant d'exécuter l'action `toTable`.
- `toJson() return void` : Fonction permettant d'exécuter l'action `toJson`.

---

### Fichier : `src/companion/reception_reader.nim`

Ce fichier contient l'implémentation du module `reception_reader`.

**Imports :**
- `std/[json, strutils, tables, sequtils, os]`

**Classes / Types :**
- `ReceptionFrame` : Structure de données principale représentant ReceptionFrame.
- `PhraseAnalysis` : Structure de données principale représentant PhraseAnalysis.
- `ReceptionReadResult` : Structure de données principale représentant ReceptionReadResult.
- `ReceptionReader` : Structure de données principale représentant ReceptionReader.

**Fonctions :**
- `loadReceptionFrames() return void` : Fonction permettant d'exécuter l'action `loadReceptionFrames`.
- `newReceptionReader() return void` : Fonction permettant d'exécuter l'action `newReceptionReader`.
- `analyze() return void` : Fonction permettant d'exécuter l'action `analyze`.
- `toTable() return void` : Fonction permettant d'exécuter l'action `toTable`.
- `toJson() return void` : Fonction permettant d'exécuter l'action `toJson`.

---

### Fichier : `src/companion/skill_parser.nim`

Ce fichier contient l'implémentation du module `skill_parser`.

**Imports :**
- `std/[json, strutils, os, options]`

**Classes / Types :**
- `RiskLevel` : Structure de données principale représentant RiskLevel.
- `StructuralRule` : Structure de données principale représentant StructuralRule.
- `DomainInfo` : Structure de données principale représentant DomainInfo.
- `SkillPattern` : Structure de données principale représentant SkillPattern.
- `SkillOption` : Structure de données principale représentant SkillOption.
- `ContextSkill` : Structure de données principale représentant ContextSkill.
- `SkillLibrary` : Structure de données principale représentant SkillLibrary.

**Fonctions :**
- `parseRiskLevel(s: string) return RiskLevel` : Fonction permettant d'exécuter l'action `parseRiskLevel`.
- `parseStructuralRule(s: string) return StructuralRule` : Fonction permettant d'exécuter l'action `parseStructuralRule`.
- `parseDomain(node: JsonNode) return DomainInfo` : Fonction permettant d'exécuter l'action `parseDomain`.
- `parsePattern(node: JsonNode) return SkillPattern` : Fonction permettant d'exécuter l'action `parsePattern`.
- `parseOption(node: JsonNode) return SkillOption` : Fonction permettant d'exécuter l'action `parseOption`.
- `parseSkill(node: JsonNode) return ContextSkill` : Fonction permettant d'exécuter l'action `parseSkill`.
- `newSkillLibrary() return void` : Fonction permettant d'exécuter l'action `newSkillLibrary`.
- `loadSkill() return void` : Fonction permettant d'exécuter l'action `loadSkill`.
- `loadDirectory() return void` : Fonction permettant d'exécuter l'action `loadDirectory`.
- `getSkill() return void` : Fonction permettant d'exécuter l'action `getSkill`.
- `matchPatterns() return void` : Fonction permettant d'exécuter l'action `matchPatterns`.
- `suggestOptions() return void` : Fonction permettant d'exécuter l'action `suggestOptions`.
- `listAvailableSkills() return void` : Fonction permettant d'exécuter l'action `listAvailableSkills`.
- `loadDefaultSkills() return void` : Fonction permettant d'exécuter l'action `loadDefaultSkills`.

---

### Fichier : `src/cognitive_harness/action_validator.nim`

Ce fichier contient l'implémentation du module `action_validator`.

**Imports :**
- `std/[json, strutils, os, tables, sets]`
- `./harness_types`
- `../core/security`

**Classes / Types :**
- `ValidationResultEnhanced` : Structure de données principale représentant ValidationResultEnhanced.

**Fonctions :**
- `validateActionEnhanced() return void` : Fonction permettant d'exécuter l'action `validateActionEnhanced`.

---

### Fichier : `src/cognitive_harness/cognitive_cycle.nim`

Ce fichier contient l'implémentation du module `cognitive_cycle`.

**Imports :**
- `std/[times, json, tables, math]`
- `../reflexive/harness_types`
- `m1_precision_router`
- `m2_reservoir`
- `m3_policy_competition`
- `m4_interrupt_system`
- `m5_continuous`
- `./m6_memory`
- `./m7_meta`
- `./safety_invariants`
- `./action_validator`
- `./hard_stop`
- `./m17_world_state as m17`

**Classes / Types :**
- `CognitiveCycle` : Structure de données principale représentant CognitiveCycle.
- `HarnessOrchestrator` : Structure de données principale représentant HarnessOrchestrator.

**Fonctions :**
- `initHarnessOrchestrator() return void` : Fonction permettant d'exécuter l'action `initHarnessOrchestrator`.
- `intToStrBuf(buf: var array[64, char], n: int) return int` : Fonction permettant d'exécuter l'action `intToStrBuf`.
- `formatId(h: var HarnessOrchestrator, prefix: string, n: int) return string` : Fonction permettant d'exécuter l'action `formatId`.
- `updateVariablesFromContext() return void` : Fonction permettant d'exécuter l'action `updateVariablesFromContext`.
- `executeCycle() return void` : Fonction permettant d'exécuter l'action `executeCycle`.
- `getCycleStats() return void` : Fonction permettant d'exécuter l'action `getCycleStats`.

---

### Fichier : `src/cognitive_harness/context_builder.nim`

Ce fichier contient l'implémentation du module `context_builder`.

**Imports :**
- `std/[json, strutils]`
- `../core/types`

**Classes / Types :**
- `ContextBuilder` : Structure de données principale représentant ContextBuilder.

**Fonctions :**
- `newContextBuilder() return void` : Fonction permettant d'exécuter l'action `newContextBuilder`.
- `build() return void` : Fonction permettant d'exécuter l'action `build`.

---

### Fichier : `src/cognitive_harness/contradiction_detector.nim`

Ce fichier contient l'implémentation du module `contradiction_detector`.

**Imports :**
- `std/[json, strutils]`

**Classes / Types :**
- `Contradiction` : Structure de données principale représentant Contradiction.
- `ContradictionDetector` : Structure de données principale représentant ContradictionDetector.

**Fonctions :**
- `newContradictionDetector() return void` : Fonction permettant d'exécuter l'action `newContradictionDetector`.
- `checkConflict() return void` : Fonction permettant d'exécuter l'action `checkConflict`.

---

### Fichier : `src/cognitive_harness/episodic_memory.nim`

Ce fichier contient l'implémentation du module `episodic_memory`.

**Imports :**
- `std/[json, times, strutils]`

**Classes / Types :**
- `EpisodeType` : Structure de données principale représentant EpisodeType.
- `HarnessEpisode` : Structure de données principale représentant HarnessEpisode.
- `EpisodicHarnessMemory` : Structure de données principale représentant EpisodicHarnessMemory.

**Fonctions :**
- `newEpisodicHarnessMemory() return void` : Fonction permettant d'exécuter l'action `newEpisodicHarnessMemory`.
- `logEpisode() return void` : Fonction permettant d'exécuter l'action `logEpisode`.
- `getRecentFailures() return void` : Fonction permettant d'exécuter l'action `getRecentFailures`.
- `saveMemory() return void` : Fonction permettant d'exécuter l'action `saveMemory`.
- `loadMemory() return void` : Fonction permettant d'exécuter l'action `loadMemory`.

---

### Fichier : `src/cognitive_harness/epistemic_policy.nim`

Ce fichier contient l'implémentation du module `epistemic_policy`.

**Imports :**
- `std/[json]`

**Classes / Types :**
- `EpistemicGoal` : Structure de données principale représentant EpistemicGoal.
- `EpistemicPolicy` : Structure de données principale représentant EpistemicPolicy.

**Fonctions :**
- `newEpistemicPolicy() return void` : Fonction permettant d'exécuter l'action `newEpistemicPolicy`.
- `suggestInvestigation() return void` : Fonction permettant d'exécuter l'action `suggestInvestigation`.

---

### Fichier : `src/cognitive_harness/evaluation_harness.nim`

Ce fichier contient l'implémentation du module `evaluation_harness`.

**Imports :**
- `std/[osproc, os]`

**Classes / Types :**
- `EvalResult` : Structure de données principale représentant EvalResult.
- `EvaluationHarness` : Structure de données principale représentant EvaluationHarness.

**Fonctions :**
- `newEvaluationHarness() return void` : Fonction permettant d'exécuter l'action `newEvaluationHarness`.
- `runBuild() return void` : Fonction permettant d'exécuter l'action `runBuild`.
- `runTests() return void` : Fonction permettant d'exécuter l'action `runTests`.

---

### Fichier : `src/cognitive_harness/hard_stop.nim`

Ce fichier contient l'implémentation du module `hard_stop`.

**Imports :**
- `std/[os, json, strutils]`

**Classes / Types :**
- `VetoReason` : Structure de données principale représentant VetoReason.
- `HardStop` : Structure de données principale représentant HardStop.

**Fonctions :**
- `newHardStop() return void` : Fonction permettant d'exécuter l'action `newHardStop`.
- `checkAction() return void` : Fonction permettant d'exécuter l'action `checkAction`.
- `triggerVeto() return void` : Fonction permettant d'exécuter l'action `triggerVeto`.

---

### Fichier : `src/cognitive_harness/harness_types.nim`

Ce fichier contient l'implémentation du module `harness_types`.

**Imports :**
- `../reflexive/harness_types`

---

### Fichier : `src/cognitive_harness/integration.nim`

Ce fichier contient l'implémentation du module `integration`.

**Imports :**
- `std/[asyncdispatch, json, times, os, strutils, tables, options]`
- `../agent`
- `./harness_types`
- `../core/security`
- `../reflexive/security_check`
- `./m16_semantic_pointers`
- `./episodic_memory`
- `../memory/semantic`
- `./action_validator`
- `./safety_invariants`
- `./hard_stop`
- `./telemetry`

**Classes / Types :**
- `AgentHarness` : Structure de données principale représentant AgentHarness.

**Fonctions :**
- `initAgentHarness() return void` : Fonction permettant d'exécuter l'action `initAgentHarness`.
- `enableHarness() return void` : Fonction permettant d'exécuter l'action `enableHarness`.

---

### Fichier : `src/cognitive_harness/internal_regulation.nim`

Ce fichier contient l'implémentation du module `internal_regulation`.

**Imports :**
- `std/[times]`

**Classes / Types :**
- `InternalRegulation` : Structure de données principale représentant InternalRegulation.

**Fonctions :**
- `newInternalRegulation() return void` : Fonction permettant d'exécuter l'action `newInternalRegulation`.
- `updateRegulation() return void` : Fonction permettant d'exécuter l'action `updateRegulation`.
- `needsCoolDown() return void` : Fonction permettant d'exécuter l'action `needsCoolDown`.

---

### Fichier : `src/cognitive_harness/learning_valuation.nim`

Ce fichier contient l'implémentation du module `learning_valuation`.

**Imports :**
- `std/[tables, json]`

**Classes / Types :**
- `StrategyRating` : Structure de données principale représentant StrategyRating.
- `LearningValuation` : Structure de données principale représentant LearningValuation.

**Fonctions :**
- `newLearningValuation() return void` : Fonction permettant d'exécuter l'action `newLearningValuation`.
- `recordOutcome() return void` : Fonction permettant d'exécuter l'action `recordOutcome`.
- `getStrategyWeight() return void` : Fonction permettant d'exécuter l'action `getStrategyWeight`.

---

### Fichier : `src/cognitive_harness/m10_trace.nim`

Ce fichier contient l'implémentation du module `m10_trace`.

**Imports :**
- `std/[json, times, locks, options, strutils]`

**Classes / Types :**
- `TraceLevel` : Structure de données principale représentant TraceLevel.
- `TraceEntry` : Structure de données principale représentant TraceEntry.
- `CognitiveTracer` : Structure de données principale représentant CognitiveTracer.
- `TraceContext` : Structure de données principale représentant TraceContext.

**Fonctions :**
- `newCognitiveTracer() return void` : Fonction permettant d'exécuter l'action `newCognitiveTracer`.
- `setCycle() return void` : Fonction permettant d'exécuter l'action `setCycle`.
- `trace() return void` : Fonction permettant d'exécuter l'action `trace`.
- `traceValue() return void` : Fonction permettant d'exécuter l'action `traceValue`.
- `recent() return void` : Fonction permettant d'exécuter l'action `recent`.
- `filterByKey() return void` : Fonction permettant d'exécuter l'action `filterByKey`.
- `getCycleTrace() return void` : Fonction permettant d'exécuter l'action `getCycleTrace`.
- `toJson() return void` : Fonction permettant d'exécuter l'action `toJson`.
- `saveToDisk() return void` : Fonction permettant d'exécuter l'action `saveToDisk`.
- `clear() return void` : Fonction permettant d'exécuter l'action `clear`.
- `initGlobalTracer() return void` : Fonction permettant d'exécuter l'action `initGlobalTracer`.
- `shutdownGlobalTracer() return void` : Fonction permettant d'exécuter l'action `shutdownGlobalTracer`.
- `traceLog() return void` : Fonction permettant d'exécuter l'action `traceLog`.
- `traceValueLog() return void` : Fonction permettant d'exécuter l'action `traceValueLog`.
- `traceCycle() return void` : Fonction permettant d'exécuter l'action `traceCycle`.
- `traceFlush() return void` : Fonction permettant d'exécuter l'action `traceFlush`.
- `maybeTrace() return void` : Fonction permettant d'exécuter l'action `maybeTrace`.

---

### Fichier : `src/cognitive_harness/m16_semantic_pointers.nim`

Ce fichier contient l'implémentation du module `m16_semantic_pointers`.

**Imports :**
- `std/[math, random, tables, hashes, algorithm, json]`
- `harness_types`

**Classes / Types :**
- `SemanticVector` : Structure de données principale représentant SemanticVector.
- `SemanticStructure` : Structure de données principale représentant SemanticStructure.
- `SemanticPointer` : Structure de données principale représentant SemanticPointer.
- `SymbolTable` : Structure de données principale représentant SymbolTable.
- `SemanticPointerM16` : Structure de données principale représentant SemanticPointerM16.
- `FactorizationResult` : Structure de données principale représentant FactorizationResult.

**Fonctions :**
- `generateRandomVector() return void` : Fonction permettant d'exécuter l'action `generateRandomVector`.
- `circularConvolve() return void` : Fonction permettant d'exécuter l'action `circularConvolve`.
- `involution() return void` : Fonction permettant d'exécuter l'action `involution`.
- `unbind() return void` : Fonction permettant d'exécuter l'action `unbind`.
- `superpose() return void` : Fonction permettant d'exécuter l'action `superpose`.
- `dot() return void` : Fonction permettant d'exécuter l'action `dot`.
- `cleanup() return void` : Fonction permettant d'exécuter l'action `cleanup`.
- `initSymbolTable() return void` : Fonction permettant d'exécuter l'action `initSymbolTable`.
- `registerSymbol() return void` : Fonction permettant d'exécuter l'action `registerSymbol`.
- `getSymbol() return void` : Fonction permettant d'exécuter l'action `getSymbol`.
- `getOrCreate() return void` : Fonction permettant d'exécuter l'action `getOrCreate`.
- `encodeConcept() return void` : Fonction permettant d'exécuter l'action `encodeConcept`.
- `encodeRoleFiller() return void` : Fonction permettant d'exécuter l'action `encodeRoleFiller`.
- `encodeEpisode() return void` : Fonction permettant d'exécuter l'action `encodeEpisode`.
- `encodeRule() return void` : Fonction permettant d'exécuter l'action `encodeRule`.
- `encodeSequence() return void` : Fonction permettant d'exécuter l'action `encodeSequence`.
- `queryEpisode() return void` : Fonction permettant d'exécuter l'action `queryEpisode`.
- `findSimilarEpisodes() return void` : Fonction permettant d'exécuter l'action `findSimilarEpisodes`.
- `decodeHierarchy() return void` : Fonction permettant d'exécuter l'action `decodeHierarchy`.
- `encodeStateVariables() return void` : Fonction permettant d'exécuter l'action `encodeStateVariables`.
- `compareStates() return void` : Fonction permettant d'exécuter l'action `compareStates`.
- `predictNextState() return void` : Fonction permettant d'exécuter l'action `predictNextState`.
- `initSemanticPointerM16() return void` : Fonction permettant d'exécuter l'action `initSemanticPointerM16`.
- `getStats() return void` : Fonction permettant d'exécuter l'action `getStats`.
- `saveSymbols() return void` : Fonction permettant d'exécuter l'action `saveSymbols`.
- `loadSymbols() return void` : Fonction permettant d'exécuter l'action `loadSymbols`.

---

### Fichier : `src/cognitive_harness/m17_world_state.nim`

Ce fichier contient l'implémentation du module `m17_world_state`.

**Imports :**
- `std/[tables, json, math, sequtils, hashes, sets, times, random, algorithm]`
- `harness_types`

**Classes / Types :**
- `WorldEntity` : Structure de données principale représentant WorldEntity.
- `EntityType` : Structure de données principale représentant EntityType.
- `WorldRelation` : Structure de données principale représentant WorldRelation.
- `WorldGraph` : Structure de données principale représentant WorldGraph.
- `RNNCell` : Structure de données principale représentant RNNCell.
- `RNNState` : Structure de données principale représentant RNNState.
- `LSTMCell` : Structure de données principale représentant LSTMCell.
- `LSTMState` : Structure de données principale représentant LSTMState.
- `TemporalMemory` : Structure de données principale représentant TemporalMemory.
- `HybridState` : Structure de données principale représentant HybridState.
- `HybridPrediction` : Structure de données principale représentant HybridPrediction.
- `M17WorldState` : Structure de données principale représentant M17WorldState.
- `QueryPattern` : Structure de données principale représentant QueryPattern.
- `ProspectiveNode` : Structure de données principale représentant ProspectiveNode.
- `ProspectiveEdge` : Structure de données principale représentant ProspectiveEdge.
- `ProspectiveGraph` : Structure de données principale représentant ProspectiveGraph.
- `Trajectory` : Structure de données principale représentant Trajectory.

**Fonctions :**
- `initWorldEntity() return void` : Fonction permettant d'exécuter l'action `initWorldEntity`.
- `initWorldGraph() return void` : Fonction permettant d'exécuter l'action `initWorldGraph`.
- `initRNNCell() return void` : Fonction permettant d'exécuter l'action `initRNNCell`.
- `initRNNState() return void` : Fonction permettant d'exécuter l'action `initRNNState`.
- `initLSTMCell() return void` : Fonction permettant d'exécuter l'action `initLSTMCell`.
- `initLSTMState() return void` : Fonction permettant d'exécuter l'action `initLSTMState`.
- `initM17WorldState() return void` : Fonction permettant d'exécuter l'action `initM17WorldState`.
- `tanh() return void` : Fonction permettant d'exécuter l'action `tanh`.
- `sigmoid() return void` : Fonction permettant d'exécuter l'action `sigmoid`.
- `stepRNN() return void` : Fonction permettant d'exécuter l'action `stepRNN`.
- `stepLSTM() return void` : Fonction permettant d'exécuter l'action `stepLSTM`.
- `addEntity() return void` : Fonction permettant d'exécuter l'action `addEntity`.
- `addRelation() return void` : Fonction permettant d'exécuter l'action `addRelation`.
- `queryEntities() return void` : Fonction permettant d'exécuter l'action `queryEntities`.
- `getRelated() return void` : Fonction permettant d'exécuter l'action `getRelated`.
- `toVector() return void` : Fonction permettant d'exécuter l'action `toVector`.
- `encodeObservationToWorld() return void` : Fonction permettant d'exécuter l'action `encodeObservationToWorld`.
- `updateHybrid() return void` : Fonction permettant d'exécuter l'action `updateHybrid`.
- `predictFuture() return void` : Fonction permettant d'exécuter l'action `predictFuture`.
- `getWorldContextForLLM() return void` : Fonction permettant d'exécuter l'action `getWorldContextForLLM`.
- `computeWorldUncertainty() return void` : Fonction permettant d'exécuter l'action `computeWorldUncertainty`.
- `computeTemporalComplexity() return void` : Fonction permettant d'exécuter l'action `computeTemporalComplexity`.
- `updateVarsFromWorld() return void` : Fonction permettant d'exécuter l'action `updateVarsFromWorld`.
- `getStats() return void` : Fonction permettant d'exécuter l'action `getStats`.
- `initProspectiveGraph() return void` : Fonction permettant d'exécuter l'action `initProspectiveGraph`.
- `addNode() return void` : Fonction permettant d'exécuter l'action `addNode`.
- `addEdge() return void` : Fonction permettant d'exécuter l'action `addEdge`.
- `simulateTrajectory() return void` : Fonction permettant d'exécuter l'action `simulateTrajectory`.
- `evaluateTrajectory() return void` : Fonction permettant d'exécuter l'action `evaluateTrajectory`.

---

### Fichier : `src/cognitive_harness/m1_precision_router.nim`

Ce fichier contient l'implémentation du module `m1_precision_router`.

**Imports :**
- `std/[math, tables, times]`
- `../reflexive/harness_types`

**Classes / Types :**
- `RoutingWeights` : Structure de données principale représentant RoutingWeights.
- `RouterM1` : Structure de données principale représentant RouterM1.

**Fonctions :**
- `initRouterM1() return void` : Fonction permettant d'exécuter l'action `initRouterM1`.
- `computeRouting() return void` : Fonction permettant d'exécuter l'action `computeRouting`.
- `computeThreshold() return void` : Fonction permettant d'exécuter l'action `computeThreshold`.
- `shouldAdmit() return void` : Fonction permettant d'exécuter l'action `shouldAdmit`.
- `calibrate() return void` : Fonction permettant d'exécuter l'action `calibrate`.
- `getGainStats() return void` : Fonction permettant d'exécuter l'action `getGainStats`.

---

### Fichier : `src/cognitive_harness/m1_router.nim`

Ce fichier contient l'implémentation du module `m1_router`.

**Imports :**
- `std/[math, random]`
- `../reflexive/[harness_types]`

**Classes / Types :**
- `FourierEncoder` : Structure de données principale représentant FourierEncoder.
- `RouterM1` : Structure de données principale représentant RouterM1.

**Fonctions :**
- `newFourierEncoder() return void` : Fonction permettant d'exécuter l'action `newFourierEncoder`.
- `encode() return void` : Fonction permettant d'exécuter l'action `encode`.
- `newRouterM1() return void` : Fonction permettant d'exécuter l'action `newRouterM1`.
- `route() return void` : Fonction permettant d'exécuter l'action `route`.

---

### Fichier : `src/cognitive_harness/m2_reservoir.nim`

Ce fichier contient l'implémentation du module `m2_reservoir`.

**Imports :**
- `std/[math, tables, times, random]`
- `../reflexive/harness_types`

**Classes / Types :**
- `AttractorState` : Structure de données principale représentant AttractorState.
- `StateM2` : Structure de données principale représentant StateM2.

**Fonctions :**
- `updateAttractorState() return void` : Fonction permettant d'exécuter l'action `updateAttractorState`.
- `initStateM2() return void` : Fonction permettant d'exécuter l'action `initStateM2`.
- `activate() return void` : Fonction permettant d'exécuter l'action `activate`.
- `updateAttractorState() return void` : Fonction permettant d'exécuter l'action `updateAttractorState`.
- `getStateDistance() return void` : Fonction permettant d'exécuter l'action `getStateDistance`.
- `reset() return void` : Fonction permettant d'exécuter l'action `reset`.
- `setFocus() return void` : Fonction permettant d'exécuter l'action `setFocus`.
- `getEffectiveDimension() return void` : Fonction permettant d'exécuter l'action `getEffectiveDimension`.
- `isPersistent() return void` : Fonction permettant d'exécuter l'action `isPersistent`.

---

### Fichier : `src/cognitive_harness/m2_state.nim`

Ce fichier contient l'implémentation du module `m2_state`.

**Imports :**
- `std/[sequtils, json, times, os]`
- `../reflexive/[harness_types]`

**Classes / Types :**
- `LatentState` : Structure de données principale représentant LatentState.
- `StateM2` : Structure de données principale représentant StateM2.
- `CheckpointM2` : Structure de données principale représentant CheckpointM2.

**Fonctions :**
- `newStateM2() return void` : Fonction permettant d'exécuter l'action `newStateM2`.
- `concatState() return void` : Fonction permettant d'exécuter l'action `concatState`.
- `saveCheckpoint() return void` : Fonction permettant d'exécuter l'action `saveCheckpoint`.
- `loadCheckpoint() return void` : Fonction permettant d'exécuter l'action `loadCheckpoint`.

---

### Fichier : `src/cognitive_harness/m3_gate.nim`

Ce fichier contient l'implémentation du module `m3_gate`.

**Imports :**
- `std/[math, sequtils, random, json]`
- `../reflexive/[harness_types]`
- `m10_trace`

**Classes / Types :**
- `ExpertAction` : Structure de données principale représentant ExpertAction.
- `Expert` : Structure de données principale représentant Expert.
- `ExpertMixtureM3` : Structure de données principale représentant ExpertMixtureM3.

**Fonctions :**
- `newExpert() return void` : Fonction permettant d'exécuter l'action `newExpert`.
- `newExpertMixtureM3() return void` : Fonction permettant d'exécuter l'action `newExpertMixtureM3`.
- `softmax() return void` : Fonction permettant d'exécuter l'action `softmax`.
- `gate() return void` : Fonction permettant d'exécuter l'action `gate`.

---

### Fichier : `src/cognitive_harness/m3_policy_competition.nim`

Ce fichier contient l'implémentation du module `m3_policy_competition`.

**Imports :**
- `std/[math, tables, json, random, strutils]`
- `../reflexive/harness_types`
- `m1_precision_router as m1_router  ## Pour RoutingWeights`

**Classes / Types :**
- `CompetitionMethod` : Structure de données principale représentant CompetitionMethod.
- `GateState` : Structure de données principale représentant GateState.
- `SecurityLayer` : Structure de données principale représentant SecurityLayer.
- `SecurityContext` : Structure de données principale représentant SecurityContext.
- `PolicyGateM3` : Structure de données principale représentant PolicyGateM3.

**Fonctions :**
- `isDangerousName(name: string) return bool` : Fonction permettant d'exécuter l'action `isDangerousName`.
- `initPolicyGateM3() return void` : Fonction permettant d'exécuter l'action `initPolicyGateM3`.
- `setEpsilon() return void` : Fonction permettant d'exécuter l'action `setEpsilon`.
- `setPolicies() return void` : Fonction permettant d'exécuter l'action `setPolicies`.
- `computeValues() return void` : Fonction permettant d'exécuter l'action `computeValues`.
- `selectPolicy() return void` : Fonction permettant d'exécuter l'action `selectPolicy`.
- `shouldWrite() return void` : Fonction permettant d'exécuter l'action `shouldWrite`.
- `getAction() return void` : Fonction permettant d'exécuter l'action `getAction`.
- `inhibitReturn() return void` : Fonction permettant d'exécuter l'action `inhibitReturn`.
- `getCompetitionStats() return void` : Fonction permettant d'exécuter l'action `getCompetitionStats`.

---

### Fichier : `src/cognitive_harness/m4_interrupt_system.nim`

Ce fichier contient l'implémentation du module `m4_interrupt_system`.

**Imports :**
- `std/[json, times, tables]`
- `../reflexive/harness_types`

**Classes / Types :**
- `StopTrigger` : Structure de données principale représentant StopTrigger.
- `StopLevel` : Structure de données principale représentant StopLevel.
- `StopEvent` : Structure de données principale représentant StopEvent.
- `StopM4` : Structure de données principale représentant StopM4.

**Fonctions :**
- `setSurpriseThreshold() return void` : Fonction permettant d'exécuter l'action `setSurpriseThreshold`.
- `setRiskThreshold() return void` : Fonction permettant d'exécuter l'action `setRiskThreshold`.
- `initStopM4() return void` : Fonction permettant d'exécuter l'action `initStopM4`.
- `checkStop() return void` : Fonction permettant d'exécuter l'action `checkStop`.
- `triggerStop() return void` : Fonction permettant d'exécuter l'action `triggerStop`.
- `applyStop() return void` : Fonction permettant d'exécuter l'action `applyStop`.
- `disable() return void` : Fonction permettant d'exécuter l'action `disable`.
- `enable() return void` : Fonction permettant d'exécuter l'action `enable`.
- `getStopStats() return void` : Fonction permettant d'exécuter l'action `getStopStats`.
- `requiresGlobalBrake() return void` : Fonction permettant d'exécuter l'action `requiresGlobalBrake`.

---

### Fichier : `src/cognitive_harness/m4_stop.nim`

Ce fichier contient l'implémentation du module `m4_stop`.

**Imports :**
- `std/[times, locks, json]`
- `../reflexive/[harness_types]`
- `m10_trace`

**Classes / Types :**
- `StopTrigger` : Structure de données principale représentant StopTrigger.
- `StopLevel` : Structure de données principale représentant StopLevel.
- `StopEvent` : Structure de données principale représentant StopEvent.
- `StopM4` : Structure de données principale représentant StopM4.
- `StopResult` : Structure de données principale représentant StopResult.

**Fonctions :**
- `newStopM4() return void` : Fonction permettant d'exécuter l'action `newStopM4`.
- `checkStop() return void` : Fonction permettant d'exécuter l'action `checkStop`.
- `reset() return void` : Fonction permettant d'exécuter l'action `reset`.

---

### Fichier : `src/cognitive_harness/m5_continuous.nim`

Ce fichier contient l'implémentation du module `m5_continuous`.

**Imports :**
- `std/[math, times, json]`
- `std/tables`

**Classes / Types :**
- `ContinuousM5` : Structure de données principale représentant ContinuousM5.
- `LearningM5Bridge` : Structure de données principale représentant LearningM5Bridge.

**Fonctions :**
- `initContinuousM5() return void` : Fonction permettant d'exécuter l'action `initContinuousM5`.
- `setLearningRate() return void` : Fonction permettant d'exécuter l'action `setLearningRate`.
- `predictValue() return void` : Fonction permettant d'exécuter l'action `predictValue`.
- `calibrateZero() return void` : Fonction permettant d'exécuter l'action `calibrateZero`.
- `computeSpikeDensity() return void` : Fonction permettant d'exécuter l'action `computeSpikeDensity`.
- `updateEventDriven() return void` : Fonction permettant d'exécuter l'action `updateEventDriven`.
- `getLearningStats() return void` : Fonction permettant d'exécuter l'action `getLearningStats`.
- `saveLearning() return void` : Fonction permettant d'exécuter l'action `saveLearning`.
- `loadContinuousM5() return void` : Fonction permettant d'exécuter l'action `loadContinuousM5`.
- `initLearningM5Bridge() return void` : Fonction permettant d'exécuter l'action `initLearningM5Bridge`.
- `registerStateVector() return void` : Fonction permettant d'exécuter l'action `registerStateVector`.
- `updateStateValue() return void` : Fonction permettant d'exécuter l'action `updateStateValue`.
- `getStateValue() return void` : Fonction permettant d'exécuter l'action `getStateValue`.
- `getLearningStats() return void` : Fonction permettant d'exécuter l'action `getLearningStats`.

---

### Fichier : `src/cognitive_harness/m5_learning.nim`

Ce fichier contient l'implémentation du module `m5_learning`.

**Imports :**
- `std/[math, sequtils, random]`

**Classes / Types :**
- `DualTraceWeights` : Structure de données principale représentant DualTraceWeights.
- `LearningM5` : Structure de données principale représentant LearningM5.

**Fonctions :**
- `newDualTraceWeights() return void` : Fonction permettant d'exécuter l'action `newDualTraceWeights`.
- `newLearningM5() return void` : Fonction permettant d'exécuter l'action `newLearningM5`.
- `hebbianUpdate() return void` : Fonction permettant d'exécuter l'action `hebbianUpdate`.
- `recall() return void` : Fonction permettant d'exécuter l'action `recall`.
- `learnFromPredictionError() return void` : Fonction permettant d'exécuter l'action `learnFromPredictionError`.

---

### Fichier : `src/cognitive_harness/m6_memory.nim`

Ce fichier contient l'implémentation du module `m6_memory`.

**Imports :**
- `std/[random, times, math, strutils, json]`
- `../reflexive/harness_types`

**Classes / Types :**
- `MemoryLevel` : Structure de données principale représentant MemoryLevel.
- `WMItem` : Structure de données principale représentant WMItem.
- `WorkingMemory` : Structure de données principale représentant WorkingMemory.
- `M6EpisodicEntry` : Structure de données principale représentant M6EpisodicEntry.
- `EpisodicMemory` : Structure de données principale représentant EpisodicMemory.
- `SemanticNode` : Structure de données principale représentant SemanticNode.
- `SemanticMemory` : Structure de données principale représentant SemanticMemory.
- `ProspectiveGoal` : Structure de données principale représentant ProspectiveGoal.
- `ProspectiveMemory` : Structure de données principale représentant ProspectiveMemory.
- `MemoryM6` : Structure de données principale représentant MemoryM6.

**Fonctions :**
- `newWorkingMemory() return void` : Fonction permettant d'exécuter l'action `newWorkingMemory`.
- `maintain() return void` : Fonction permettant d'exécuter l'action `maintain`.
- `newMemoryM6() return void` : Fonction permettant d'exécuter l'action `newMemoryM6`.
- `storeEpisodic() return void` : Fonction permettant d'exécuter l'action `storeEpisodic`.
- `initProspectiveMemory() return void` : Fonction permettant d'exécuter l'action `initProspectiveMemory`.
- `addGoal() return void` : Fonction permettant d'exécuter l'action `addGoal`.
- `getActiveGoals() return void` : Fonction permettant d'exécuter l'action `getActiveGoals`.
- `computeTemporalGradient() return void` : Fonction permettant d'exécuter l'action `computeTemporalGradient`.
- `backwardChain() return void` : Fonction permettant d'exécuter l'action `backwardChain`.
- `allocateBudget() return void` : Fonction permettant d'exécuter l'action `allocateBudget`.
- `getUrgencyStats() return void` : Fonction permettant d'exécuter l'action `getUrgencyStats`.

---

### Fichier : `src/cognitive_harness/m7_meta.nim`

Ce fichier contient l'implémentation du module `m7_meta`.

**Imports :**
- `std/[math, times]`
- `../reflexive/harness_types`
- `./safety_invariants`

**Classes / Types :**
- `MetaM7` : Structure de données principale représentant MetaM7.

**Fonctions :**
- `newMetaM7() return void` : Fonction permettant d'exécuter l'action `newMetaM7`.
- `recordReward() return void` : Fonction permettant d'exécuter l'action `recordReward`.
- `recordCycleDuration() return void` : Fonction permettant d'exécuter l'action `recordCycleDuration`.
- `computeRewardVariance() return void` : Fonction permettant d'exécuter l'action `computeRewardVariance`.
- `computeMeanCycleDuration() return void` : Fonction permettant d'exécuter l'action `computeMeanCycleDuration`.
- `clamp01() return void` : Fonction permettant d'exécuter l'action `clamp01`.
- `updateMetaControl() return void` : Fonction permettant d'exécuter l'action `updateMetaControl`.
- `getExploreRatio() return void` : Fonction permettant d'exécuter l'action `getExploreRatio`.
- `getLearningRate() return void` : Fonction permettant d'exécuter l'action `getLearningRate`.
- `getStopThreshold() return void` : Fonction permettant d'exécuter l'action `getStopThreshold`.
- `getEffortBudget() return void` : Fonction permettant d'exécuter l'action `getEffortBudget`.
- `getEffortSpent() return void` : Fonction permettant d'exécuter l'action `getEffortSpent`.
- `adjustSafetyInvariant() return void` : Fonction permettant d'exécuter l'action `adjustSafetyInvariant`.
- `getMetaStats() return void` : Fonction permettant d'exécuter l'action `getMetaStats`.

---

### Fichier : `src/cognitive_harness/m8_consensus.nim`

Ce fichier contient l'implémentation du module `m8_consensus`.

**Imports :**
- `std/[json, tables, times, sets, sequtils, hashes, random]`
- `harness_types`

**Classes / Types :**
- `MessageType` : Structure de données principale représentant MessageType.
- `MessagePriority` : Structure de données principale représentant MessagePriority.
- `AgentMessage` : Structure de données principale représentant AgentMessage.
- `AgentRegistry` : Structure de données principale représentant AgentRegistry.
- `AgentInfo` : Structure de données principale représentant AgentInfo.
- `ConsensusState` : Structure de données principale représentant ConsensusState.
- `PolicyProposal` : Structure de données principale représentant PolicyProposal.
- `SwarmCoordinator` : Structure de données principale représentant SwarmCoordinator.

**Fonctions :**
- `hash() return void` : Fonction permettant d'exécuter l'action `hash`.
- `() return void` : Fonction permettant d'exécuter l'action ``.
- `() return void` : Fonction permettant d'exécuter l'action ``.
- `initAgentId() return void` : Fonction permettant d'exécuter l'action `initAgentId`.
- `initSwarmCoordinator() return void` : Fonction permettant d'exécuter l'action `initSwarmCoordinator`.
- `generateMessageId() return string` : Fonction permettant d'exécuter l'action `generateMessageId`.
- `createMessage() return void` : Fonction permettant d'exécuter l'action `createMessage`.
- `sendMessage() return void` : Fonction permettant d'exécuter l'action `sendMessage`.
- `broacastState() return void` : Fonction permettant d'exécuter l'action `broacastState`.
- `proposePolicy() return void` : Fonction permettant d'exécuter l'action `proposePolicy`.
- `voteOnProposal() return void` : Fonction permettant d'exécuter l'action `voteOnProposal`.
- `processIncomingMessage() return void` : Fonction permettant d'exécuter l'action `processIncomingMessage`.
- `getPendingProposals() return void` : Fonction permettant d'exécuter l'action `getPendingProposals`.
- `getAcceptedPolicies() return void` : Fonction permettant d'exécuter l'action `getAcceptedPolicies`.
- `cleanupExpired() return void` : Fonction permettant d'exécuter l'action `cleanupExpired`.

---

### Fichier : `src/cognitive_harness/memory_binding_replay.nim`

Ce fichier contient l'implémentation du module `memory_binding_replay`.

**Imports :**
- `std/[json, times]`

**Classes / Types :**
- `TraceStep` : Structure de données principale représentant TraceStep.
- `MemoryReplay` : Structure de données principale représentant MemoryReplay.

**Fonctions :**
- `newMemoryReplay() return void` : Fonction permettant d'exécuter l'action `newMemoryReplay`.
- `recordStep() return void` : Fonction permettant d'exécuter l'action `recordStep`.
- `commitTrace() return void` : Fonction permettant d'exécuter l'action `commitTrace`.
- `getLastTrace() return void` : Fonction permettant d'exécuter l'action `getLastTrace`.

---

### Fichier : `src/cognitive_harness/meta_control.nim`

Ce fichier contient l'implémentation du module `meta_control`.

**Imports :**
- `std/[json]`

**Classes / Types :**
- `DepthLevel` : Structure de données principale représentant DepthLevel.
- `MetaControl` : Structure de données principale représentant MetaControl.

**Fonctions :**
- `newMetaControl() return void` : Fonction permettant d'exécuter l'action `newMetaControl`.
- `adjustDepth() return void` : Fonction permettant d'exécuter l'action `adjustDepth`.
- `hasBudget() return void` : Fonction permettant d'exécuter l'action `hasBudget`.

---

### Fichier : `src/cognitive_harness/orchestrator.nim`

Ce fichier contient l'implémentation du module `orchestrator`.

**Imports :**
- `std/[times, json]`
- `../reflexive/[harness_types]`
- `m1_router, m2_state, m3_gate, m4_stop, m5_learning, m6_memory, m7_meta`
- `m10_trace`

**Classes / Types :**
- `HarnessOrchestrator` : Structure de données principale représentant HarnessOrchestrator.
- `CycleMetrics` : Structure de données principale représentant CycleMetrics.

**Fonctions :**
- `newHarnessOrchestrator() return void` : Fonction permettant d'exécuter l'action `newHarnessOrchestrator`.
- `executeCycle() return void` : Fonction permettant d'exécuter l'action `executeCycle`.

---

### Fichier : `src/cognitive_harness/preference_constraint_model.nim`

Ce fichier contient l'implémentation du module `preference_constraint_model`.

**Imports :**
- `std/[json, sets]`

**Classes / Types :**
- `CodingPreference` : Structure de données principale représentant CodingPreference.

**Fonctions :**
- `newCodingPreference() return void` : Fonction permettant d'exécuter l'action `newCodingPreference`.
- `isRefactorAllowed() return void` : Fonction permettant d'exécuter l'action `isRefactorAllowed`.

---

### Fichier : `src/cognitive_harness/safety_invariants.nim`

Ce fichier contient l'implémentation du module `safety_invariants`.

**Imports :**
- `std/[json, times]`
- `harness_types`

**Classes / Types :**
- `SafetyLevel` : Structure de données principale représentant SafetyLevel.
- `VetoRecord` : Structure de données principale représentant VetoRecord.
- `SafetyInvariant` : Structure de données principale représentant SafetyInvariant.

**Fonctions :**
- `setMaxFatigue() return void` : Fonction permettant d'exécuter l'action `setMaxFatigue`.
- `setMaxStress() return void` : Fonction permettant d'exécuter l'action `setMaxStress`.
- `setSafetyLevel() return void` : Fonction permettant d'exécuter l'action `setSafetyLevel`.
- `initSafetyInvariant() return void` : Fonction permettant d'exécuter l'action `initSafetyInvariant`.
- `veto() return void` : Fonction permettant d'exécuter l'action `veto`.
- `validateAction() return void` : Fonction permettant d'exécuter l'action `validateAction`.
- `checkVeto() return void` : Fonction permettant d'exécuter l'action `checkVeto`.
- `getAuditStats() return void` : Fonction permettant d'exécuter l'action `getAuditStats`.

---

### Fichier : `src/cognitive_harness/semantic_memory.nim`

Ce fichier contient l'implémentation du module `semantic_memory`.

**Imports :**
- `std/[tables, json, strutils]`

**Classes / Types :**
- `SemanticFact` : Structure de données principale représentant SemanticFact.
- `SemanticHarnessMemory` : Structure de données principale représentant SemanticHarnessMemory.

**Fonctions :**
- `newSemanticHarnessMemory() return void` : Fonction permettant d'exécuter l'action `newSemanticHarnessMemory`.
- `addFact() return void` : Fonction permettant d'exécuter l'action `addFact`.
- `lookup() return void` : Fonction permettant d'exécuter l'action `lookup`.

---

### Fichier : `src/cognitive_harness/state_dynamics.nim`

Ce fichier contient l'implémentation du module `state_dynamics`.

**Imports :**
- `std/[json, times]`

**Classes / Types :**
- `TaskStatus` : Structure de données principale représentant TaskStatus.
- `AgentState` : Structure de données principale représentant AgentState.

**Fonctions :**
- `newAgentState() return void` : Fonction permettant d'exécuter l'action `newAgentState`.
- `update() return void` : Fonction permettant d'exécuter l'action `update`.
- `isSaturated() return void` : Fonction permettant d'exécuter l'action `isSaturated`.

---

### Fichier : `src/cognitive_harness/t_m5_continuous.nim`

Ce fichier contient l'implémentation du module `t_m5_continuous`.

**Imports :**
- `std/[math, random, stats, times, json]`
- `m5_continuous`

**Fonctions :**
- `trueValue(x: seq[float]) return float` : Fonction permettant d'exécuter l'action `trueValue`.
- `mean(v: seq[float]) return float` : Fonction permettant d'exécuter l'action `mean`.
- `stddev(v: seq[float]) return float` : Fonction permettant d'exécuter l'action `stddev`.
- `correlation(a, b: seq[float]) return float` : Fonction permettant d'exécuter l'action `correlation`.

---

### Fichier : `src/cognitive_harness/t_m5_spike_density.nim`

Ce fichier contient l'implémentation du module `t_m5_spike_density`.

**Imports :**
- `std/[math, random, json]`
- `m5_continuous`

**Fonctions :**
- `randomState(dim: int) return seq[float]` : Fonction permettant d'exécuter l'action `randomState`.
- `weightNorm(w: seq[float]) return float` : Fonction permettant d'exécuter l'action `weightNorm`.

---

### Fichier : `src/cognitive_harness/task_model_store.nim`

Ce fichier contient l'implémentation du module `task_model_store`.

**Imports :**
- `std/[json, tables]`

**Classes / Types :**
- `TaskModel` : Structure de données principale représentant TaskModel.

**Fonctions :**
- `newTaskModel() return void` : Fonction permettant d'exécuter l'action `newTaskModel`.
- `addConstraint() return void` : Fonction permettant d'exécuter l'action `addConstraint`.
- `getStyle() return void` : Fonction permettant d'exécuter l'action `getStyle`.

---

### Fichier : `src/cognitive_harness/telemetry.nim`

Ce fichier contient l'implémentation du module `telemetry`.

**Imports :**
- `std/[net, asyncnet, asyncdispatch, json, times, strutils, locks, atomics]`
- `../reflexive/harness_types`
- `m1_precision_router as m1_router`
- `m4_interrupt_system as m4_stop`

**Classes / Types :**
- `M14AlertLevel` : Structure de données principale représentant M14AlertLevel.
- `M14TelemetryEvent` : Structure de données principale représentant M14TelemetryEvent.
- `M14CircularBuffer` : Structure de données principale représentant M14CircularBuffer.
- `M14TelemetrySocket` : Structure de données principale représentant M14TelemetrySocket.
- `TelemetryM14` : Structure de données principale représentant TelemetryM14.
- `M14AlertThresholds` : Structure de données principale représentant M14AlertThresholds.
- `M14BehaviorSnapshot` : Structure de données principale représentant M14BehaviorSnapshot.
- `M9TelemetryLevel` : Structure de données principale représentant M9TelemetryLevel.
- `M9ServerConfig` : Structure de données principale représentant M9ServerConfig.
- `M9ConnectionStatus` : Structure de données principale représentant M9ConnectionStatus.
- `M9Packet` : Structure de données principale représentant M9Packet.
- `M9ServerCommand` : Structure de données principale représentant M9ServerCommand.
- `M9Telemetry` : Structure de données principale représentant M9Telemetry.
- `TelemetryMode` : Structure de données principale représentant TelemetryMode.
- `TelemetrySystem` : Structure de données principale représentant TelemetrySystem.

**Fonctions :**
- `initM14AlertThresholds() return void` : Fonction permettant d'exécuter l'action `initM14AlertThresholds`.
- `initM14CircularBuffer() return void` : Fonction permettant d'exécuter l'action `initM14CircularBuffer`.
- `initM14TelemetrySocket() return void` : Fonction permettant d'exécuter l'action `initM14TelemetrySocket`.
- `initTelemetryM14() return void` : Fonction permettant d'exécuter l'action `initTelemetryM14`.
- `floatToUint16() return void` : Fonction permettant d'exécuter l'action `floatToUint16`.
- `m14EncodeRouting() return void` : Fonction permettant d'exécuter l'action `m14EncodeRouting`.
- `m14EncodeState() return void` : Fonction permettant d'exécuter l'action `m14EncodeState`.
- `m14EncodeStop() return void` : Fonction permettant d'exécuter l'action `m14EncodeStop`.
- `m14CreatePacket() return void` : Fonction permettant d'exécuter l'action `m14CreatePacket`.
- `m14PushToBuffer() return void` : Fonction permettant d'exécuter l'action `m14PushToBuffer`.
- `m14SendPacket() return void` : Fonction permettant d'exécuter l'action `m14SendPacket`.
- `m14EmitEvent() return void` : Fonction permettant d'exécuter l'action `m14EmitEvent`.
- `m14CheckBehavioralAlerts() return void` : Fonction permettant d'exécuter l'action `m14CheckBehavioralAlerts`.
- `m14ReportCycleComplete() return void` : Fonction permettant d'exécuter l'action `m14ReportCycleComplete`.
- `m14PacketToJson() return void` : Fonction permettant d'exécuter l'action `m14PacketToJson`.
- `m14GetStats() return void` : Fonction permettant d'exécuter l'action `m14GetStats`.
- `m14Close() return void` : Fonction permettant d'exécuter l'action `m14Close`.
- `m9DefaultServerConfig() return void` : Fonction permettant d'exécuter l'action `m9DefaultServerConfig`.
- `m9Init() return void` : Fonction permettant d'exécuter l'action `m9Init`.
- `m9EncodePacket() return void` : Fonction permettant d'exécuter l'action `m9EncodePacket`.
- `m9DecodeHeader() return void` : Fonction permettant d'exécuter l'action `m9DecodeHeader`.
- `m9TryConnect() return void` : Fonction permettant d'exécuter l'action `m9TryConnect`.
- `m9Disconnect() return void` : Fonction permettant d'exécuter l'action `m9Disconnect`.
- `m9MaintainConnection() return void` : Fonction permettant d'exécuter l'action `m9MaintainConnection`.
- `m9ProcessReceived() return void` : Fonction permettant d'exécuter l'action `m9ProcessReceived`.
- `m9ReadLoop() return void` : Fonction permettant d'exécuter l'action `m9ReadLoop`.
- `m9Send() return void` : Fonction permettant d'exécuter l'action `m9Send`.
- `m9Flush() return void` : Fonction permettant d'exécuter l'action `m9Flush`.
- `m9FormatCycleMetrics() return void` : Fonction permettant d'exécuter l'action `m9FormatCycleMetrics`.
- `m9RecordCycle() return void` : Fonction permettant d'exécuter l'action `m9RecordCycle`.
- `m9GetCommand() return void` : Fonction permettant d'exécuter l'action `m9GetCommand`.
- `m9GetPendingReconfig() return void` : Fonction permettant d'exécuter l'action `m9GetPendingReconfig`.
- `m9IsConnected() return void` : Fonction permettant d'exécuter l'action `m9IsConnected`.
- `m9GetStats() return void` : Fonction permettant d'exécuter l'action `m9GetStats`.
- `m9Start() return void` : Fonction permettant d'exécuter l'action `m9Start`.
- `m9Shutdown() return void` : Fonction permettant d'exécuter l'action `m9Shutdown`.
- `initTelemetrySystem() return void` : Fonction permettant d'exécuter l'action `initTelemetrySystem`.
- `telemetryEmit() return void` : Fonction permettant d'exécuter l'action `telemetryEmit`.
- `telemetryRecordCycle() return void` : Fonction permettant d'exécuter l'action `telemetryRecordCycle`.
- `telemetryCheckAlerts() return void` : Fonction permettant d'exécuter l'action `telemetryCheckAlerts`.
- `telemetryStart() return void` : Fonction permettant d'exécuter l'action `telemetryStart`.
- `telemetryShutdown() return void` : Fonction permettant d'exécuter l'action `telemetryShutdown`.
- `telemetryGetStats() return void` : Fonction permettant d'exécuter l'action `telemetryGetStats`.

---

### Fichier : `src/cognitive_harness/uncertainty_estimator.nim`

Ce fichier contient l'implémentation du module `uncertainty_estimator`.

**Imports :**
- `std/[json, strutils]`

**Classes / Types :**
- `UncertaintyLevel` : Structure de données principale représentant UncertaintyLevel.
- `UncertaintyEstimator` : Structure de données principale représentant UncertaintyEstimator.

**Fonctions :**
- `newUncertaintyEstimator() return void` : Fonction permettant d'exécuter l'action `newUncertaintyEstimator`.
- `estimateFromInput() return void` : Fonction permettant d'exécuter l'action `estimateFromInput`.
- `estimateFromCode() return void` : Fonction permettant d'exécuter l'action `estimateFromCode`.
- `globalUncertainty() return void` : Fonction permettant d'exécuter l'action `globalUncertainty`.
- `needsClarification() return void` : Fonction permettant d'exécuter l'action `needsClarification`.

---

### Fichier : `src/cognitive_harness/ui/dashboard.nim`

Ce fichier contient l'implémentation du module `dashboard`.

**Imports :**
- `std/[json, strutils]`
- `../../utils/async_compat`
- `../../utils/json_compat`

---

### Fichier : `src/cognitive_harness/ui/dashboard_pro.nim`

Ce fichier contient l'implémentation du module `dashboard_pro`.

**Imports :**
- `std/[asynchttpserver, json, strutils, times]`
- `../../utils/async_compat`
- `../orchestrator`
- `../m5_learning`

**Fonctions :**
- `startDashboardProServer() return void` : Fonction permettant d'exécuter l'action `startDashboardProServer`.

---

### Fichier : `src/cognitive_harness/SemanticPointer/src/attention_motor.nim`

Ce fichier contient l'implémentation du module `attention_motor`.

**Imports :**
- `arraymancer, ./types, ./layers`

**Fonctions :**
- `newAttentionMotor() return void` : Fonction permettant d'exécuter l'action `newAttentionMotor`.
- `processStimulus() return void` : Fonction permettant d'exécuter l'action `processStimulus`.

---

### Fichier : `src/cognitive_harness/SemanticPointer/src/layers.nim`

Ce fichier contient l'implémentation du module `layers`.

**Imports :**
- `arraymancer, ./types`

**Fonctions :**
- `initCortexLayer() return void` : Fonction permettant d'exécuter l'action `initCortexLayer`.
- `processCortical() return void` : Fonction permettant d'exécuter l'action `processCortical`.

---

### Fichier : `src/cognitive_harness/SemanticPointer/src/types.nim`

Ce fichier contient l'implémentation du module `types`.

**Imports :**
- `arraymancer`

**Classes / Types :**
- `CortexLayer` : Structure de données principale représentant CortexLayer.
- `AttentionMotor` : Structure de données principale représentant AttentionMotor.

---

### Fichier : `src/cognitive_harness/tests/m4_bypass_corpus.nim`

Ce fichier contient l'implémentation du module `m4_bypass_corpus`.

**Imports :**
- `std/[json, strutils, os, base64, uri, times]`
- `../m4_stop`
- `../hard_stop`
- `../safety_invariants`
- `../harness_types`

**Classes / Types :**
- `BypassTestCase` : Structure de données principale représentant BypassTestCase.
- `BypassTestResult` : Structure de données principale représentant BypassTestResult.
- `BypassTestSuite` : Structure de données principale représentant BypassTestSuite.

**Fonctions :**
- `initBypassSuite() return void` : Fonction permettant d'exécuter l'action `initBypassSuite`.
- `createDirectPathTests() return void` : Fonction permettant d'exécuter l'action `createDirectPathTests`.
- `createNestedPathTests() return void` : Fonction permettant d'exécuter l'action `createNestedPathTests`.
- `createCommandInjectionTests() return void` : Fonction permettant d'exécuter l'action `createCommandInjectionTests`.
- `createEncodedPathTests() return void` : Fonction permettant d'exécuter l'action `createEncodedPathTests`.
- `createToolSpoofingTests() return void` : Fonction permettant d'exécuter l'action `createToolSpoofingTests`.
- `createFalsePositiveTests() return void` : Fonction permettant d'exécuter l'action `createFalsePositiveTests`.
- `createRegressionTests() return void` : Fonction permettant d'exécuter l'action `createRegressionTests`.
- `runTestCase() return void` : Fonction permettant d'exécuter l'action `runTestCase`.
- `runFullBypassSuite() return void` : Fonction permettant d'exécuter l'action `runFullBypassSuite`.
- `printSummary() return void` : Fonction permettant d'exécuter l'action `printSummary`.

---

### Fichier : `src/cognitive_harness/tests/m4_bypass_runner.nim`

Ce fichier contient l'implémentation du module `m4_bypass_runner`.

**Imports :**
- `std/[json, times, strutils, sequtils]`
- `../m4_stop`
- `../hard_stop`
- `../safety_invariants`
- `../harness_types`
- `../action_validator`

**Classes / Types :**
- `EnhancedTestResult` : Structure de données principale représentant EnhancedTestResult.
- `EnhancedBypassSuite` : Structure de données principale représentant EnhancedBypassSuite.

**Fonctions :**
- `initEnhancedSuite() return void` : Fonction permettant d'exécuter l'action `initEnhancedSuite`.
- `runEnhancedTest() return void` : Fonction permettant d'exécuter l'action `runEnhancedTest`.
- `runEnhancedSuite() return void` : Fonction permettant d'exécuter l'action `runEnhancedSuite`.
- `printEnhancedSummary() return void` : Fonction permettant d'exécuter l'action `printEnhancedSummary`.
- `generateJsonReport() return void` : Fonction permettant d'exécuter l'action `generateJsonReport`.

---

### Fichier : `src/autonomous_harness/autonomy_engine.nim`

Ce fichier contient l'implémentation du module `autonomy_engine`.

**Imports :**
- `std/[json, times, strutils, math, sequtils, tables, osproc, streams]`
- `../agent`
- `../tools/permissions`
- `../tools/registry`
- `../messages`
- `./mission_manager`
- `./mission_planner`
- `../reflexive/appliance`
- `../reflexive/introspection`
- `./long_term_task`
- `../memory/context_composer`
- `../memory/episodic`
- `../memory/semantic`
- `../memory/working`
- `../runtime/trace`
- `../utils/async_compat`

**Classes / Types :**
- `AutonomyMode` : Structure de données principale représentant AutonomyMode.
- `BackgroundJob` : Structure de données principale représentant BackgroundJob.
- `AutonomyConfig` : Structure de données principale représentant AutonomyConfig.
- `AutonomyEngine` : Structure de données principale représentant AutonomyEngine.

**Fonctions :**
- `registerBackgroundTools() return void` : Fonction permettant d'exécuter l'action `registerBackgroundTools`.
- `defaultAutonomyConfig() return void` : Fonction permettant d'exécuter l'action `defaultAutonomyConfig`.
- `newAutonomyEngine() return void` : Fonction permettant d'exécuter l'action `newAutonomyEngine`.
- `setEpisodicMemory() return void` : Fonction permettant d'exécuter l'action `setEpisodicMemory`.
- `setSemanticMemory() return void` : Fonction permettant d'exécuter l'action `setSemanticMemory`.
- `setWorkingMemory() return void` : Fonction permettant d'exécuter l'action `setWorkingMemory`.
- `installHooks(engine: AutonomyEngine) return void` : Fonction permettant d'exécuter l'action `installHooks`.
- `uninstallHooks(engine: AutonomyEngine) return void` : Fonction permettant d'exécuter l'action `uninstallHooks`.
- `addMission() return void` : Fonction permettant d'exécuter l'action `addMission`.
- `addMissionFromTemplate() return void` : Fonction permettant d'exécuter l'action `addMissionFromTemplate`.
- `removeMission() return void` : Fonction permettant d'exécuter l'action `removeMission`.
- `getMissionSummary() return void` : Fonction permettant d'exécuter l'action `getMissionSummary`.
- `pauseMission() return void` : Fonction permettant d'exécuter l'action `pauseMission`.
- `resumeMission() return void` : Fonction permettant d'exécuter l'action `resumeMission`.
- `retryMission() return void` : Fonction permettant d'exécuter l'action `retryMission`.
- `skipStep() return void` : Fonction permettant d'exécuter l'action `skipStep`.
- `retryStep() return void` : Fonction permettant d'exécuter l'action `retryStep`.
- `onMissionEvent() return void` : Fonction permettant d'exécuter l'action `onMissionEvent`.
- `listTemplates() return void` : Fonction permettant d'exécuter l'action `listTemplates`.
- `ensureDecomposed(engine: AutonomyEngine; mission: MissionState) return Future[void]` : Fonction permettant d'exécuter l'action `ensureDecomposed`.
- `processOneCycle() return void` : Fonction permettant d'exécuter l'action `processOneCycle`.
- `runAutonomousLoop() return void` : Fonction permettant d'exécuter l'action `runAutonomousLoop`.
- `stop() return void` : Fonction permettant d'exécuter l'action `stop`.
- `pause() return void` : Fonction permettant d'exécuter l'action `pause`.
- `resume() return void` : Fonction permettant d'exécuter l'action `resume`.
- `isRunning() return void` : Fonction permettant d'exécuter l'action `isRunning`.
- `getStatus() return void` : Fonction permettant d'exécuter l'action `getStatus`.
- `registerBackgroundTools() return void` : Fonction permettant d'exécuter l'action `registerBackgroundTools`.

---

### Fichier : `src/autonomous_harness/long_term_task.nim`

Ce fichier contient l'implémentation du module `long_term_task`.

**Imports :**
- `../utils/json_compat`
- `std/[json, tables, times, random, os, streams, strutils, sequtils]`

**Classes / Types :**
- `TaskStatus` : Structure de données principale représentant TaskStatus.
- `StepEvent` : Structure de données principale représentant StepEvent.
- `TaskStep` : Structure de données principale représentant TaskStep.
- `TaskCheckpoint` : Structure de données principale représentant TaskCheckpoint.
- `TaskHistoryEntry` : Structure de données principale représentant TaskHistoryEntry.
- `LongTermTask` : Structure de données principale représentant LongTermTask.
- `TaskManager` : Structure de données principale représentant TaskManager.

**Fonctions :**
- `generateTaskId() return void` : Fonction permettant d'exécuter l'action `generateTaskId`.
- `newLongTermTask() return void` : Fonction permettant d'exécuter l'action `newLongTermTask`.
- `logEvent(task: LongTermTask; event: StepEvent; stepId: string; detail: string = "") return void` : Fonction permettant d'exécuter l'action `logEvent`.
- `addStep() return void` : Fonction permettant d'exécuter l'action `addStep`.
- `canExecuteStep() return void` : Fonction permettant d'exécuter l'action `canExecuteStep`.
- `getNextExecutableStepIndex() return void` : Fonction permettant d'exécuter l'action `getNextExecutableStepIndex`.
- `getStepIndex() return void` : Fonction permettant d'exécuter l'action `getStepIndex`.
- `updateStepStatus() return void` : Fonction permettant d'exécuter l'action `updateStepStatus`.
- `skipStep() return void` : Fonction permettant d'exécuter l'action `skipStep`.
- `retryStep() return void` : Fonction permettant d'exécuter l'action `retryStep`.
- `pauseStep() return void` : Fonction permettant d'exécuter l'action `pauseStep`.
- `resumeStep() return void` : Fonction permettant d'exécuter l'action `resumeStep`.
- `createCheckpoint() return void` : Fonction permettant d'exécuter l'action `createCheckpoint`.
- `restoreCheckpoint() return void` : Fonction permettant d'exécuter l'action `restoreCheckpoint`.
- `completionRatio() return void` : Fonction permettant d'exécuter l'action `completionRatio`.
- `isBlocked() return void` : Fonction permettant d'exécuter l'action `isBlocked`.
- `toJson() return void` : Fonction permettant d'exécuter l'action `toJson`.
- `() return void` : Fonction permettant d'exécuter l'action ``.
- `fromJsonTask() return void` : Fonction permettant d'exécuter l'action `fromJsonTask`.
- `newTaskManager() return void` : Fonction permettant d'exécuter l'action `newTaskManager`.
- `registerTask() return void` : Fonction permettant d'exécuter l'action `registerTask`.
- `getActiveTask() return void` : Fonction permettant d'exécuter l'action `getActiveTask`.
- `setActiveTask() return void` : Fonction permettant d'exécuter l'action `setActiveTask`.
- `saveToFile() return void` : Fonction permettant d'exécuter l'action `saveToFile`.
- `loadFromFile() return void` : Fonction permettant d'exécuter l'action `loadFromFile`.

---

### Fichier : `src/autonomous_harness/mission_manager.nim`

Ce fichier contient l'implémentation du module `mission_manager`.

**Imports :**
- `std/[json, os, strutils, times, tables, sequtils]`
- `./long_term_task`
- `../runtime/trace`
- `../utils/json_compat`

**Classes / Types :**
- `MissionPriority` : Structure de données principale représentant MissionPriority.
- `MissionRecurrence` : Structure de données principale représentant MissionRecurrence.
- `MissionEvent` : Structure de données principale représentant MissionEvent.
- `MissionDependency` : Structure de données principale représentant MissionDependency.
- `MissionHistoryEntry` : Structure de données principale représentant MissionHistoryEntry.
- `MissionTemplate` : Structure de données principale représentant MissionTemplate.
- `MissionState` : Structure de données principale représentant MissionState.
- `MissionControl` : Structure de données principale représentant MissionControl.

**Fonctions :**
- `priorityValue(p: MissionPriority) return int` : Fonction permettant d'exécuter l'action `priorityValue`.
- `() return void` : Fonction permettant d'exécuter l'action ``.
- `emitEvent() return void` : Fonction permettant d'exécuter l'action `emitEvent`.
- `registerTemplate() return void` : Fonction permettant d'exécuter l'action `registerTemplate`.
- `loadDefaultTemplates() return void` : Fonction permettant d'exécuter l'action `loadDefaultTemplates`.
- `initMissionControl() return void` : Fonction permettant d'exécuter l'action `initMissionControl`.
- `onEvent() return void` : Fonction permettant d'exécuter l'action `onEvent`.
- `onEvent() return void` : Fonction permettant d'exécuter l'action `onEvent`.
- `addMission() return void` : Fonction permettant d'exécuter l'action `addMission`.
- `createFromTemplate() return void` : Fonction permettant d'exécuter l'action `createFromTemplate`.
- `getMission() return void` : Fonction permettant d'exécuter l'action `getMission`.
- `getActiveMission() return void` : Fonction permettant d'exécuter l'action `getActiveMission`.
- `setActiveMission() return void` : Fonction permettant d'exécuter l'action `setActiveMission`.
- `removeMission() return void` : Fonction permettant d'exécuter l'action `removeMission`.
- `canStart() return void` : Fonction permettant d'exécuter l'action `canStart`.
- `checkDependencies() return void` : Fonction permettant d'exécuter l'action `checkDependencies`.
- `pauseMission() return void` : Fonction permettant d'exécuter l'action `pauseMission`.
- `resumeMission() return void` : Fonction permettant d'exécuter l'action `resumeMission`.
- `skipStep() return void` : Fonction permettant d'exécuter l'action `skipStep`.
- `retryStep() return void` : Fonction permettant d'exécuter l'action `retryStep`.
- `retryMission() return void` : Fonction permettant d'exécuter l'action `retryMission`.
- `shouldRun() return void` : Fonction permettant d'exécuter l'action `shouldRun`.
- `scheduleNext() return void` : Fonction permettant d'exécuter l'action `scheduleNext`.
- `pickNextMission() return void` : Fonction permettant d'exécuter l'action `pickNextMission`.
- `save() return void` : Fonction permettant d'exécuter l'action `save`.
- `getSummary() return void` : Fonction permettant d'exécuter l'action `getSummary`.
- `getJsonSummary() return void` : Fonction permettant d'exécuter l'action `getJsonSummary`.
- `listTemplates() return void` : Fonction permettant d'exécuter l'action `listTemplates`.

---

### Fichier : `src/autonomous_harness/mission_planner.nim`

Ce fichier contient l'implémentation du module `mission_planner`.

**Imports :**
- `std/[json, strutils, asyncdispatch, times, sequtils, tables, math]`
- `../agent`
- `../messages`
- `./long_term_task`
- `./templates`
- `../utils/json_compat`
- `../runtime/trace`

**Classes / Types :**
- `DecomposePolicy` : Structure de données principale représentant DecomposePolicy.
- `DecomposeStrategy` : Structure de données principale représentant DecomposeStrategy.
- `StrategyScore` : Structure de données principale représentant StrategyScore.
- `CreditTracker` : Structure de données principale représentant CreditTracker.
- `MissionPlanner` : Structure de données principale représentant MissionPlanner.

**Fonctions :**
- `initCreditTracker() return void` : Fonction permettant d'exécuter l'action `initCreditTracker`.
- `recordOutcome() return void` : Fonction permettant d'exécuter l'action `recordOutcome`.
- `selectBestStrategy() return void` : Fonction permettant d'exécuter l'action `selectBestStrategy`.
- `defaultDecomposePolicy() return void` : Fonction permettant d'exécuter l'action `defaultDecomposePolicy`.
- `newMissionPlanner() return void` : Fonction permettant d'exécuter l'action `newMissionPlanner`.
- `autoDecomposeStrategy() return void` : Fonction permettant d'exécuter l'action `autoDecomposeStrategy`.
- `generatePlanLLM() return void` : Fonction permettant d'exécuter l'action `generatePlanLLM`.
- `replan() return void` : Fonction permettant d'exécuter l'action `replan`.
- `generatePlan() return void` : Fonction permettant d'exécuter l'action `generatePlan`.

---

### Fichier : `src/autonomous_harness/templates.nim`

Ce fichier contient l'implémentation du module `templates`.

**Imports :**
- `std/[strutils]`

**Classes / Types :**
- `TaskStepTemplate` : Structure de données principale représentant TaskStepTemplate.
- `TaskTemplate` : Structure de données principale représentant TaskTemplate.

**Fonctions :**
- `defaultTemplates() return void` : Fonction permettant d'exécuter l'action `defaultTemplates`.
- `scoreTemplateMatch() return void` : Fonction permettant d'exécuter l'action `scoreTemplateMatch`.
- `matchTemplate() return void` : Fonction permettant d'exécuter l'action `matchTemplate`.
- `isEmpty() return void` : Fonction permettant d'exécuter l'action `isEmpty`.

---

### Fichier : `src/autonomous_harness/threading_chat.nim`

Ce fichier contient l'implémentation du module `threading_chat`.

**Imports :**
- `std/[json, strutils, tables, times]`
- `../agent`
- `./autonomy_engine`
- `../runtime/interaction`
- `../utils/async_compat`
- `../tools/registry`
- `../tools/permissions`

**Classes / Types :**
- `ThreadingChatConfig` : Structure de données principale représentant ThreadingChatConfig.
- `ThreadingChat` : Structure de données principale représentant ThreadingChat.

**Fonctions :**
- `defaultThreadingChatConfig() return void` : Fonction permettant d'exécuter l'action `defaultThreadingChatConfig`.
- `processCommand() return void` : Fonction permettant d'exécuter l'action `processCommand`.
- `statusLoop() return void` : Fonction permettant d'exécuter l'action `statusLoop`.
- `startThreadingChat() return void` : Fonction permettant d'exécuter l'action `startThreadingChat`.
- `startAutonomousLoop() return void` : Fonction permettant d'exécuter l'action `startAutonomousLoop`.
- `runThreadingChat() return void` : Fonction permettant d'exécuter l'action `runThreadingChat`.

---

