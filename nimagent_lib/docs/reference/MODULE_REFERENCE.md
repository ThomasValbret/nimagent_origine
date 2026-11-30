# Référence des Modules — nimagent SDK

> Inventaire exhaustif des modules Nim sous `src/` (hors `src_svg/`).  
> Pour chaque module : types exportés, procédures/macros exportés, statut de maturité, notes d'audit.

---


## 1. Core

### `src/CogHarnessGPT.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `main(): void`

### `src/agent.nim`
- **Statut** : ✅ Stable
- **Types** :
  - `AgentModality*` — modText, modVision, modSound, modSoundToSound, modVisionToVision
  - `AgentConfig*` — maxSteps, maxContextTokens, enableTracing, compactEvery, systemPrompt, model, heartbeatMs, autoSaveMemory, autoSavePath
  - `RuntimeHooks*` — beforeInference, afterInference, beforeToolCall, afterToolCall, onError, onCycleEnd
  - `ConfigFeature*` — cfgSecurity, cfgModel, cfgVision, cfgProvider, cfgHarness, cfgHeartbeat
  - `Agent*` — name, config, provider, memory, tools, hooks, skills, modalities, securityLevel, toolSecurity, allowedRuntimeConfigs, forceJson
- **Procs** :
  - `defaultConfig(): AgentConfig`
  - `defaultHooks(): RuntimeHooks`
  - `newAgent(name, provider, memory, tools, config, hooks, skills, forceJson, autoSave): Agent`
  - `applyRuntimeConfig(agent, config: JsonNode)` — applique dynamiquement SEULEMENT les features autorisées
  - `setSystemPrompt(agent, prompt)`
  - `compactContext(agent)` — résume anciens messages quand >80% capacité
  - `run(agent, prompt)` — cycle ReAct complet
  - `chat(agent, prompt)` — alias de run
  - `chatLoop(agent)` — boucle interactive CLI
- **Notes** :
  - `model: "gpt-4o-mini"` en dur dans `defaultConfig`.
  - `actualKeepCount = 12` et `threshold = 0.8 * limit` en dur dans `compactContext`.
  - `cfgProvider` et `cfgHarness` définis mais non gérés dans `applyRuntimeConfig`.

### `src/agent_control.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `AgentControlImpl*`
- **Procs** :
  - `getEnvFilePath(): void`
  - `ensureEnvFile(): void`
  - `loadEnvOverrides(): void`
  - `applyEnvOverrides(): void`
  - `executeCommand(): void`
  - `pollControlFile(): void`
  - `printShellHelp(): void`
  - `runShellControl(): void`
  - `initAgentControl(): void`

### `src/agent_profiles.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `AgentProfile*` — profileComputerVision, profileChatMail, profileDeepAgent
- **Procs** :
  - `addModality(agent, modality)` — injecte tools + hooks (modVision encode screenshot en base64)
  - `enableSecurity(agent, level)` — installe beforeToolCall avec validation + HITL
  - `setupProfile(agent, profile)` — applique ComputerVision (⚠️ désactive harnais, forceJson=true), ChatMail, DeepAgent
- **Notes** :
  - `profileComputerVision` désactive le harnais et met `forceJson = true`.
  - `isDangerousAction` dupliquée ici (sous-chaînes fragiles).

### `src/config.nim`
- **Statut** : ✅ Stable
- **Types** :
  - `RuntimeConfig*` — securityLevel, model, baseUrl, apiKey, enableVision
- **Procs** :
  - `loadRuntimeConfig(configPath, useEnv): JsonNode`
  - `getApiKey(provider): string` — lit env var (OPENAI_API_KEY, etc.)
  - `getApiKeyOrDefault(provider, default): string`
  - `getOllamaHost(): string` — default `localhost:11434`
  - `getLlamaCppHost(): string` — default `localhost:8080`
  - `getLMStudioHost(): string` — default `localhost:1234/v1`

### `src/math.nim`
- **Statut** : 🟡 Alpha

### `src/messages.nim`
- **Statut** : ✅ Stable
- **Types** :
  - `Role*` = enum { System, User, Assistant, Tool }
  - `ToolCall*` — id, name, arguments (JSON string)
  - `Message*` — role, content, images (seq[string]), toolCallId, toolCalls

### `src/nimagent.nim`
- **Statut** : 🟡 Alpha

### `src/stealth_agent.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `main(): void`


## 2. Assistant

### `src/assistant/approval_checkpoint.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `ApprovalKind*`
  - `ApprovalStatus*`
  - `ApprovalRequest*`
  - `ApprovalDecision*`
  - `ApprovalToken*`
- **Procs** :
  - `createApprovalRequest(): void`
  - `approveRequest(): void`
  - `rejectRequest(): void`
  - `checkApprovalToken(): void`
  - `consumeApprovalToken(): void`

### `src/assistant/assistant_async_runner.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `AssistantRunStatus*`
  - `AssistantRunResult*`
- **Procs** :
  - `retrieveContextBlock(): void`
  - `permissionsFromMode(): void`
  - `executeAssistantRunAsync(): void`

### `src/assistant/assistant_cli_commands.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `CliCommandResult*`
- **Procs** :
  - `handleCliCommand(): void`

### `src/assistant/assistant_config.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `AssistantLocalConfig*`
- **Procs** :
  - `getDefaultAssistantConfig(): void`
  - `loadConfig(): void`
  - `saveConfig(): void`
  - `renderConfigSafe(): void`

### `src/assistant/assistant_daemon.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `AssistantDaemon*`
  - `PendingPromotionContext*`
- **Procs** :
  - `newAssistantDaemon(): void`
  - `processTurn(): void`
  - `runMissionLoopDaemon(): void`

### `src/assistant/assistant_http_server.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `AssistantHttpServer*`
- **Procs** :
  - `newAssistantHttpServer(): void`
  - `respondJson(req: Request, data: JsonNode, status = Http200): void`
  - `respondError(req: Request, msg: string, status = Http400): void`
  - `handleHealth(req: Request): void`
  - `handleStatus(sm: AssistantSessionManager, req: Request): void`
  - `handleSessionNew(sm: AssistantSessionManager, req: Request): void`
  - `handleSessionList(sm: AssistantSessionManager, req: Request): void`
  - `handleSessionSelect(sm: AssistantSessionManager, req: Request): void`
  - `handleChat(sm: AssistantSessionManager, req: Request): void`
  - `handleMemorySearch(sm: AssistantSessionManager, req: Request): void`
  - `handleHistory(sm: AssistantSessionManager, req: Request): void`
  - `handleWorkspaceLast(sm: AssistantSessionManager, req: Request): void`
  - `handleAuditLast(sm: AssistantSessionManager, req: Request): void`
  - `handlePlanLast(sm: AssistantSessionManager, req: Request): void`
  - `handleApprovalPending(sm: AssistantSessionManager, req: Request): void`
  - `handleApprovalApprove(sm: AssistantSessionManager, req: Request, id: string): void`
  - `handleApprovalReject(sm: AssistantSessionManager, req: Request, id: string): void`
  - `handleMissionCurrent(sm: AssistantSessionManager, req: Request): void`
  - `handleMissionResume(sm: AssistantSessionManager, req: Request): void`
  - `handleMissionCancel(sm: AssistantSessionManager, req: Request): void`
  - `handleProjectAttach(sm: AssistantSessionManager, req: Request): void`
  - `handleProjectCurrent(sm: AssistantSessionManager, req: Request): void`
  - `handleProjectRescan(sm: AssistantSessionManager, req: Request): void`
  - `handleProjectTree(sm: AssistantSessionManager, req: Request): void`
  - `handleProjectViewTool(sm: AssistantSessionManager, req: Request, toolName: string): void`
  - `handleDebugLast(sm: AssistantSessionManager, req: Request): void`
  - `handleProjectViewsLast(sm: AssistantSessionManager, req: Request): void`
  - `handleProjectViewsCache(sm: AssistantSessionManager, req: Request): void`
  - `handleProjectViewsRefresh(): void`
  - `handleProjectViewsInvalidateStale(): void`
  - `handleProjectViewsStale(): void`
  - `handlePromotionLast(): void`
  - `handlePromotionFinalize(): void`
  - `handleProjectReportArchitecture(): void`
  - `handleProjectReportLast(): void`
  - `handleProjectRagBuild(sm: AssistantSessionManager, req: Request): void`
  - `handleProjectRagSearch(sm: AssistantSessionManager, req: Request): void`
  - `handleProjectRagStatus(sm: AssistantSessionManager, req: Request): void`
  - `handleMissionLoopRun(sm: AssistantSessionManager, req: Request): void`
  - `handleMissionLoopLast(sm: AssistantSessionManager, req: Request): void`
  - `requestHandler(): void`
  - `serve(): void`
  - `close(): void`

### `src/assistant/assistant_mission.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `AssistantMissionPolicy*`
  - `AssistantMission*`
- **Procs** :
  - `determineAssistantMode(): void`
  - `buildMissionPolicy(): void`
  - `buildAssistantMission(): void`

### `src/assistant/assistant_mode_executor.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `AssistantExecutionStatus*`
  - `AssistantModeExecutionResult*`
  - `AssistantExecutionDeps*`
- **Procs** :
  - `executeLLMMission(mission: AssistantMission, sysPrompt: string, deps: AssistantExecutionDeps): Future[string]`
  - `executeConversation(): void`
  - `executeWriting(): void`
  - `executePlanning(): void`
  - `executeDocs(): void`
  - `executePersonalMemory(): void`
  - `executeContextualMission(mission: AssistantMission, plan: AssistantRuntimePlan, deps: AssistantExecutionDeps, readOnly: bool): Future[AssistantModeExecutionResult]`
  - `executeCodeReadonly(): void`
  - `executeDebug(): void`
  - `executeAssistantMode(): void`

### `src/assistant/assistant_planner.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `shouldTriggerPlanner(): void`
  - `buildMissionPlan(): void`

### `src/assistant/assistant_runner.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `AssistantRunStatus*`
  - `AssistantRunResult*`
- **Procs** :
  - `executeAssistantRun(): void`

### `src/assistant/assistant_runtime_adapter.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `AssistantRuntimeKind*`
  - `AssistantRuntimePlan*`
- **Procs** :
  - `determineRuntimeKind(): void`
  - `toContextualSafetyConfig(): void`
  - `buildAssistantRuntimePlan(): void`

### `src/assistant/assistant_session_manager.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `AssistantSessionManager*`
- **Procs** :
  - `createSession(): void`
  - `newAssistantSessionManager(): void`
  - `getActiveDaemon(): void`
  - `setActiveSession(): void`
  - `listSessions(): void`

### `src/assistant/assistant_swarm_runtime.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `executeSwarmProfile(): void`

### `src/assistant/assistant_tui.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `drawBox(title, content: string, width = 80): string`
  - `renderTuiState(): void`
  - `runTuiLoop(): void`

### `src/assistant/conversation_history.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `ConversationTurn*`
  - `ConversationHistory*`
- **Procs** :
  - `newConversationHistory(): void`
  - `addTurn(): void`
  - `getRecentContextBlock(): void`

### `src/assistant/final_promotion_gate.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `FinalPromotionDecisionKind*`
  - `FinalPromotionGateResult*`
- **Procs** :
  - `evaluateFinalPromotion(): void`

### `src/assistant/intent_priority.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `AssistantMode*`
  - `AssistantIntentSignal*`
  - `AssistantIntentDecision*`
- **Procs** :
  - `analyzeAssistantIntent(): void`

### `src/assistant/memory_context_block.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `renderPersonalMemoryBlock(): void`

### `src/assistant/mission_loop.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `MissionLoopStopReason*`
  - `MissionLoopConfig*`
  - `MissionLoopResult*`
- **Procs** :
  - `getDefaultMissionLoopConfig(): void`
  - `runMissionLoop(): void`

### `src/assistant/mission_plan.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `PlanStepKind*`
  - `PlanStepStatus*`
  - `MissionPlanStep*`
  - `MissionPlan*`

### `src/assistant/mission_plan_executor.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `StepExecutionStatus*`
  - `StepExecutionResult*`
  - `MissionExecutionState*`
- **Procs** :
  - `initMissionExecutionState(): void`
  - `nextExecutableStep(): void`
  - `checkTokenValidity(): void`
  - `executePlanStep(): void`
  - `applyStepResult(): void`

### `src/assistant/mission_plan_render.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `renderSafeMissionPlan(): void`
  - `renderEmptyMissionPlan(): void`

### `src/assistant/mission_plan_runtime.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `PlanRuntimeEventKind*`
  - `PlanRuntimeEvent*`
  - `PlanRuntimeCheck*`
- **Procs** :
  - `updatePlanWithEvent(): void`
  - `checkActionAgainstPlan(): void`

### `src/assistant/mission_resume.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `ResumeStatus*`
  - `MissionResumeToken*`
  - `PersistedMissionExecution*`
- **Procs** :
  - `hashPlan(): void`
  - `hashState(): void`
  - `createResumeToken(): void`
  - `validateResumeToken(): void`
  - `saveMissionExecution(): void`
  - `loadMissionExecution(): void`

### `src/assistant/mission_workspace.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `WorkspaceItemKind*`
  - `WorkspacePermission*`
  - `WorkspaceItem*`
  - `MissionWorkspace*`
- **Procs** :
  - `initMissionWorkspace(): void`
  - `addWorkspaceItem(): void`
  - `getWorkspaceItemsByKind(): void`
  - `renderWorkspaceSummary(): void`

### `src/assistant/patch_observability.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `PatchObservabilitySummary*`
- **Procs** :
  - `redactSecrets(): void`
  - `formatDiffPreview(): void`
  - `formatTestOutputPreview(): void`
  - `buildPatchObservabilitySummary(): void`

### `src/assistant/project_architecture_report.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `ArchitectureReportResult*`
- **Procs** :
  - `generateArchitectureReport(): void`

### `src/assistant/project_aware_planner.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `isMainSrcFile(f: ProjectFileRef): bool`
  - `isDocFile(f: ProjectFileRef): bool`
  - `isConfigFile(f: ProjectFileRef): bool`
  - `isTestFile(f: ProjectFileRef): bool`
  - `buildProjectAwarePlan(): void`

### `src/assistant/project_context_cache.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `CachedContextView*`
  - `ContextCacheDecisionKind*`
  - `ContextCacheDecision*`
  - `ContextCacheRefreshStatus*`
  - `ContextCacheRefreshResult*`
  - `ProjectContextCache*`
- **Procs** :
  - `computeFileHash(): void`
  - `getViewKey(): void`
  - `initProjectContextCache(): void`
  - `checkCachedViewFreshness(): void`
  - `cacheContextView(): void`
  - `invalidateFileViews(): void`
  - `listCachedViews(): void`
  - `updateFreshness(): void`
  - `staleViewsForPath(): void`
  - `requireFreshView(): void`

### `src/assistant/project_context_views_api.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `generateProjectContextView(): void`
  - `invalidateStaleViews(): void`
  - `refreshCachedView(): void`

### `src/assistant/project_ingestion.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `getFileKind(): void`
  - `isPathAllowed(): void`
  - `scanProjectWorkspace(): void`
  - `renderProjectTreeSummary(): void`
  - `projectWorkspaceToContextSeed(): void`

### `src/assistant/project_rag_index.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `ProjectRagChunkKind*`
  - `ProjectRagChunk*`
  - `ProjectRagSearchResult*`
  - `ProjectRagIndex*`
- **Procs** :
  - `initProjectRagIndex(): void`
  - `isIndexable(): void`
  - `buildRagIndex(): void`
  - `searchRagIndex(): void`

### `src/assistant/project_rag_provider.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `redactSecrets(): void`
  - `getRagHypothesisView(): void`

### `src/assistant/project_workspace.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `ProjectWorkspaceStatus*`
  - `ProjectFileKind*`
  - `ProjectFileRef*`
  - `ProjectWorkspace*`
- **Procs** :
  - `initProjectWorkspace(): void`

### `src/assistant/project_workspace_policy.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `isPathInsideProject(): void`
  - `isProjectFileAllowed(): void`
  - `validateProjectToolPath(): void`

### `src/assistant/promotion_observability.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `PromotionObservabilityReport*`
- **Procs** :
  - `generatePromotionReport(): void`

### `src/assistant/session_store.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `PersistedSessionRecord*`
  - `SessionStore*`
- **Procs** :
  - `initSessionStore(): void`
  - `loadSessionStore(): void`
  - `saveSessionStore(): void`
  - `saveSession(): void`
  - `restoreSession(): void`

### `src/assistant/swarm_invocation.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `SwarmInvocationKind*`
  - `SwarmInvocationRequest*`
- **Procs** :
  - `parseSwarmInvocation(): void`
  - `invocationToProfileKind(): void`

### `src/assistant/swarm_profiles.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `SwarmProfileKind*`
  - `SwarmProfile*`
- **Procs** :
  - `defaultSwarmProfile(): void`
  - `profileForMission(): void`


## 3. Autonomous Harness

### `src/autonomous_harness/autonomy_engine.nim`
- **Statut** : ✅ Stable
- **Types** : `AutonomyEngine*`, `AutonomyConfig*`
- **Procs** :
  - `defaultAutonomyConfig(): AutonomyConfig`
  - `runAutonomousLoop(engine): Future[void]`
  - `processOneCycle(engine): Future[bool]`
  - `pause(engine)`, `resume(engine)`, `stop(engine)`
  - `getStatus(engine): JsonNode`
- **Notes** : Gère la boucle asynchrone (Tick/Tock), vérifie les signaux d'arrêt, propage les événements au Swarm, et orchestre le `MissionControl`.

### `src/autonomous_harness/long_term_task.nim`
- **Statut** : ✅ Stable
- **Types** : `LongTermTask*`, `TaskStatus*`
- **Procs** :
  - `newTask(description, dependencies)`
  - `execute(task, delegateAgent)`
- **Notes** : Entité unitaire représentant une étape de la mission. Gère son statut (Pending, Running, Completed, Failed) et ses dépendances bloquantes.

### `src/autonomous_harness/mission_manager.nim`
- **Statut** : ✅ Stable
- **Types** : `MissionControl*`, `MissionState*`, `MissionPriority*`
- **Procs** :
  - `initMissionControl(persistPath): MissionControl`
  - `addMission(...)`, `removeMission(mc, id)`, `pauseMission(mc, id)`
  - `pickNextMission(mc): MissionState`
  - `scheduleNext(ms)`
  - `save(mc)` / `getJsonSummary(mc): JsonNode`
- **Notes** : Responsable de la file de missions (`MissionControl`), gère la persistance JSON, les récurrences et priorités, fait appel au `MissionPlanner` pour générer le plan.

### `src/autonomous_harness/mission_planner.nim`
- **Statut** : ✅ Stable
- **Types** : `MissionPlanner*`, `DecomposeStrategy*`, `CreditTracker*`
- **Procs** :
  - `newMissionPlanner(): MissionPlanner`
  - `generatePlanLLM(agent, objective, context): Future[seq[TaskStep]]`
  - `generatePlan(planner, agent, objective, context): Future[seq[TaskStep]]`
  - `replan(agent, task, lastStepIndex, lastObservation): Future[bool]`
- **Notes** : Utilise le LLM pour décomposer l'objectif via un schéma structuré (Plan-and-Execute) selon différentes stratégies (LLM pur, heuristique, hybride).

### `src/autonomous_harness/templates.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `TaskStepTemplate*`
  - `TaskTemplate*`
- **Procs** :
  - `defaultTemplates(): void`
  - `scoreTemplateMatch(): void`
  - `matchTemplate(): void`
  - `isEmpty(): void`

### `src/autonomous_harness/threading_chat.nim`
- **Statut** : 🟡 Alpha
- **Notes** : Interface conversationnelle qui wrap l'engine autonome pour interagir avec l'utilisateur pendant l'exécution.


## 4. Cognitive Harness

### `src/cognitive_harness/SemanticPointer/src/attention_motor.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `newAttentionMotor(): void`
  - `processStimulus(): void`

### `src/cognitive_harness/SemanticPointer/src/layers.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `initCortexLayer(): void`
  - `processCortical(): void`

### `src/cognitive_harness/SemanticPointer/src/types.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `CortexLayer*`
  - `AttentionMotor*`

### `src/cognitive_harness/action_validator.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `validateActionEnhanced(action, stateVars): ValidationResult`
- **Notes** : Validation technique via `core/security` + règles harnais.

### `src/cognitive_harness/cognitive_cycle.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `CognitiveCycle*`
  - `HarnessOrchestrator*`
- **Procs** :
  - `initHarnessOrchestrator(): void`
  - `intToStrBuf(buf: var array[64, char], n: int): int`
  - `formatId(h: var HarnessOrchestrator, prefix: string, n: int): string`
  - `updateVariablesFromContext(): void`
  - `executeCycle(): void`
  - `getCycleStats(): void`

### `src/cognitive_harness/context_builder.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `ContextBuilder*`
- **Procs** :
  - `newContextBuilder(): void`
  - `build(): void`

### `src/cognitive_harness/contradiction_detector.nim`
- **Statut** : ⚠️ Orphelin
- **Types** :
  - `ContradictionDetector*`, `ConflictResult*`
- **Procs** :
  - `newContradictionDetector(): ContradictionDetector`
  - `checkConflict(det, statement1, statement2): ConflictResult`

### `src/cognitive_harness/episodic_memory.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `EpisodicHarnessMemory*` (alias `HarnessEpisode`)
- **Procs** :
  - `newEpisodicHarnessMemory(): EpisodicHarnessMemory`
  - `logEpisode(mem, kind, content, success)`
  - `getRecentFailures(mem): seq[HarnessEpisode]`
  - `saveMemory(mem, filepath)` / `loadMemory(filepath): EpisodicHarnessMemory`

### Autres modules harness (orphelins / stubs)
| Module | Description | Statut |
|--------|-------------|--------|
| `context_builder.nim` | `ContextBuilder`, `build()` | ⚠️ Orphelin |
| `evaluation_harness.nim` | `EvaluationHarness`, `runBuild()`, `runTests()` | ⚠️ Orphelin |
| `hard_stop.nim` | `HardStop`, `checkAction()`, `triggerVeto()` | ⚠️ Orphelin |
| `memory_binding_replay.nim` | `MemoryReplay`, `recordStep()`, `commitTrace()` | ⚠️ Orphelin |
| `policy_gate.nim` | `PolicyGate`, `decideNext()` | ⚠️ Orphelin (redondant avec m3_gate) |
| `precision_router.nim` | `Router`, `route()` | ⚠️ Orphelin (redondant avec m1_router) |
| `preference_constraint_model.nim` | `CodingPreference`, `isRefactorAllowed()` | ⚠️ Orphelin |
| `runtime_conversation.nim` | `RuntimeHarness`, `step()` | ⚠️ Orphelin |
| `safety_invariants.nim` | `SafetyInvariant`, `validateAction()`, `checkVeto()` | ⚠️ Orphelin (redondant avec m4_stop) |
| `semantic_memory.nim` | `SemanticHarnessMemory`, `addFact()`, `lookup()` | ⚠️ Orphelin (redondant avec memory/semantic.nim) |
| `state_dynamics.nim` | `AgentState`, `update()`, `isSaturated()` | ⚠️ Orphelin |
| `task_model_store.nim` | `TaskModel`, `addConstraint()`, `getStyle()` | ⚠️ Orphelin |

---

### `src/cognitive_harness/epistemic_policy.nim`
- **Statut** : ⚠️ Orphelin
- **Types** :
  - `EpistemicPolicy*`, `EpistemicGoal*`
- **Procs** :
  - `newEpistemicPolicy(threshold): EpistemicPolicy`
  - `suggestInvestigation(policy, uncertainty): seq[EpistemicGoal]`

### `src/cognitive_harness/evaluation_harness.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `EvalResult*`
  - `EvaluationHarness*`
- **Procs** :
  - `newEvaluationHarness(): void`
  - `runBuild(): void`
  - `runTests(): void`

### `src/cognitive_harness/hard_stop.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `VetoReason*`
  - `HardStop*`
- **Procs** :
  - `newHardStop(): void`
  - `checkAction(): void`
  - `triggerVeto(): void`

### `src/cognitive_harness/harness_types.nim`
- **Statut** : 🟡 Alpha
- **Types** (fondamentaux) :
  - `StateVariables*` — V1-V5 (precision, confidence, arousal, vigilance, effort, fatigue, stress, threat, urgency, time_pressure, deadline_proximity)
  - `ObservationType*` — otPerceptual, otEvent, otSurprise, otStopCue, otSocial, otInteroceptive
  - `Observation*` — timestamp, obs_type, source, content, salience, raw_signal
  - `CircularBuffer*` — array[20, seq[float]], head, count
  - `LatentState*` — activation, stability, integration_time, current_focus, active_bindings, activation_history
  - `PolicyType*` — ptObserve, ptThink, ptAct, ptRetrieve, ptReplay, ptInquire, ptRest, ptStop
  - `Policy*` — ptype, name, expected_value, expected_cost, epistemic_value, probability, action_template
  - `ActionOutcome*` — aoPending, aoExecuting, aoSuccess, aoFailure, aoAborted
  - `Action*` — name, policy_type, parameters, outcome, valence, stopped, dangerous, duration_ms, stopped_at
  - `StopEvent*`, `StopTrigger*`, `StopLevel*`, `RoutingWeights*`, `EpisodicEntry*`, `EpisodeType*`, `HarnessState*`
- **Procs** :
  - `initStateVariables(): StateVariables`
  - `initObservation(obsType, source, content): Observation`
  - `initLatentState(dim): LatentState`
  - `initPolicy(ptype, name): Policy`
  - `initAction(toolName, policyType, params): Action`
  - `initHarnessState(): HarnessState`
- **Notes** : Types bien structurés. Seuls `ptThink` et `ptAct` sont réellement instanciés dans le cycle.

### `src/cognitive_harness/integration.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `AgentHarness*` — orchestrator, m16, m6_episodic, semantic
- **Procs** :
  - `initAgentHarness(agentName): AgentHarness` — charge poids/mémoires depuis disque
  - `enableHarness(agent, harnessCtx)` — **remplace les hooks** de l'agent (beforeInference, beforeToolCall, onCycleEnd)
- **Mécanisme critique** :
  1. Sauvegarde anciens hooks.
  2. Met `agent.securityLevel = secNone`.
  3. Installe beforeInference : exécute `executeCycle`, injecte contexte sémantique.
  4. Installe beforeToolCall : validation technique + cognitive + HITL.
  5. Installe onCycleEnd : M5 save, M6 log, M16 encode, sauvegarde disque.
- **Bugs** :
  - `agent.securityLevel = secNone` persiste si le harnais est désactivé plus tard (pas de restauration).
  - Risque d'écrasement de hooks si `enableHarness` appelé après `enableSecurity` / `enableSwarm`.

### `src/cognitive_harness/internal_regulation.nim`
- **Statut** : ⚠️ Orphelin
- **Types** :
  - `InternalRegulation*`
- **Procs** :
  - `newInternalRegulation(): InternalRegulation`
  - `updateRegulation(reg, loopCount, errorCount)`
  - `needsCoolDown(reg): bool`

### `src/cognitive_harness/learning_valuation.nim`
- **Statut** : ⚠️ Orphelin
- **Types** :
  - `LearningValuation*`
- **Procs** :
  - `newLearningValuation(): LearningValuation`
  - `recordOutcome(val, strategy, success)`
  - `getStrategyWeight(val, strategy): float`

### `src/cognitive_harness/m10_trace.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `TraceLevel*`
  - `TraceEntry*`
  - `CognitiveTracer*`
  - `TraceContext*`
- **Procs** :
  - `newCognitiveTracer(): void`
  - `setCycle(): void`
  - `trace(): void`
  - `traceValue(): void`
  - `recent(): void`
  - `filterByKey(): void`
  - `getCycleTrace(): void`
  - `toJson(): void`
  - `saveToDisk(): void`
  - `clear(): void`
  - `initGlobalTracer(): void`
  - `shutdownGlobalTracer(): void`
  - `traceLog(): void`
  - `traceValueLog(): void`
  - `traceCycle(): void`
  - `traceFlush(): void`
  - `maybeTrace(): void`

### `src/cognitive_harness/m16_semantic_pointers.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `SemanticVector*` — array of float (dim fixe)
  - `SemanticPointer*` — vector + metadata
  - `SymbolTable*` — name → vector
  - `SemanticPointerM16*` — symbol_table, episode_vectors, state_vectors, dim
  - `FactorizationResult*`
- **Procs** :
  - `generateRandomVector(dim): SemanticVector`
  - `circularConvolve(a, b): SemanticVector` — binding HRR
  - `involution(v): SemanticVector` — préparation unbinding
  - `unbind(bound, binder): SemanticVector`
  - `superpose(vectors): SemanticVector` — addition
  - `dot(a, b): float` / `cleanup(v, symbols): FactorizationResult`
  - `initSymbolTable(dim): SymbolTable` / `registerSymbol(table, name)` / `getSymbol(table, name)` / `getOrCreate(table, name)`
  - `encodeConcept(table, id, label, category): SemanticPointer`
  - `encodeRoleFiller(table, role, filler): SemanticPointer`
  - `encodeEpisode(m16, who, what, where, when, valence): SemanticPointer`
  - `encodeRule(table, condition, action, priority): SemanticPointer`
  - `encodeSequence(table, items): SemanticPointer`
  - `queryEpisode(episode, questionPointer, symbols): SemanticPointer`
  - `findSimilarEpisodes(query, corpus, topK): seq[tuple[episode, similarity]]`
  - `decodeHierarchy(root, symbols, depth): SemanticPointer`
  - `encodeStateVariables(m16, vars): SemanticPointer`
  - `compareStates(s1, s2): float` / `predictNextState(m16, history, symbols): SemanticPointer`
  - `initSemanticPointerM16(dim, enabled): SemanticPointerM16`
  - `getStats(m16): JsonNode`
  - `saveSymbols(m16, filepath)` / `loadSymbols(m16, filepath)`
- **Notes** : Holographic Reduced Representations (SPA Eliasmith). Vecteurs 512D. Résultat de `encodeEpisode` est `discard`é dans `integration.nim`.

### `src/cognitive_harness/m17_world_state.nim`
- **Statut** : ⚠️ Orphelin
- **Types** :
  - `EntityType*`, `WorldEntity*`, `WorldRelation*`, `QueryPattern*`
  - `RNNCell*`, `RNNState*`, `LSTMCell*`, `LSTMState*`
  - `WorldGraph*`, `M17WorldState*`
- **Procs** :
  - `initWorldEntity(id, etype, confidence): WorldEntity`
  - `initWorldGraph(): WorldGraph`
  - `initRNNCell(input_dim, hidden_dim): RNNCell` / `initRNNState(cell): RNNState`
  - `initLSTMCell(input_dim, hidden_dim): LSTMCell` / `initLSTMState(cell): LSTMState`
  - `initM17WorldState(input_dim, hidden_dim, useLSTM): M17WorldState`
  - `stepRNN(state, input)` / `stepLSTM(state, cell, input)`
  - `addEntity(world, entity)` / `addRelation(world, rel)`
  - `queryEntities(world, pattern): seq[WorldEntity]` / `getRelated(world, entity_id, relation_type)`
  - `toVector(entity, dim): seq[float]`
  - `encodeObservationToWorld(m17, obs): WorldEntity`
  - `updateHybrid(m17, obs)` / `predictFuture(m17, steps): seq[WorldEntity]`
  - `getWorldContextForLLM(m17): string`
  - `computeWorldUncertainty(m17): float` / `computeTemporalComplexity(m17): float`
  - `updateVarsFromWorld(m17, vars)` / `getStats(m17): JsonNode`
- **Notes** : World model RNN/LSTM sophistiqué. **Jamais importé** par `integration.nim`.

### `src/cognitive_harness/m1_precision_router.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `RoutingWeights*`
  - `RouterM1*`
- **Procs** :
  - `initRouterM1(): void`
  - `computeRouting(): void`
  - `computeThreshold(): void`
  - `shouldAdmit(): void`
  - `calibrate(): void`
  - `getGainStats(): void`

### `src/cognitive_harness/m1_router.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `RouterM1*`, `RoutingWeights*`
- **Procs** :
  - `initRouterM1(baseline, perceptualBias, policyBias, decisionThreshold, writeEnableGain): RouterM1`
  - `computeRouting(r, obs, stateVars): RoutingWeights`
  - `shouldAdmit(r, weights, salience, baseline): bool`
  - `calibrate(r, actualPerformance)` — ajuste seuil par calibration métacognitive
  - `getGainStats(r): tuple[meanV1, meanGain, meanBias, decisionRate]`

### `src/cognitive_harness/m2_reservoir.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `AttractorState*`
  - `StateM2*`
- **Procs** :
  - `updateAttractorState(): void`
  - `initStateM2(): void`
  - `activate(): void`
  - `updateAttractorState(): void`
  - `getStateDistance(): void`
  - `reset(): void`
  - `setFocus(): void`
  - `getEffectiveDimension(): void`
  - `isPersistent(): void`

### `src/cognitive_harness/m2_state.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `StateM2*` — réservoir écho (w_in, w_res, reservoir_size, spectral_radius)
  - `AttractorState*`
- **Procs** :
  - `initStateM2(dim, reservoirSize, spectralRadius, leakRate, sparsity): StateM2`
  - `activate(s, input, stateVars): seq[float]` — passe réservoir
  - `updateAttractorState(s)` — détecte attracteurs
  - `getStateDistance(s1, s2): float`
  - `reset(s, soft)` / `setFocus(s, focus, bindings)` / `getEffectiveDimension(s): int`
  - `isPersistent(s, minStability): bool`
- **Bugs** : `spectral_radius` passé en paramètre mais **non utilisé** lors de l'init des poids `w_res` (`rand(1.0) - 0.5`). Réservoir potentiellement instable.

### `src/cognitive_harness/m3_gate.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `PolicyGateM3*`, `CompetitionMethod*` — cmWinnerTakeAll, cmSoftmax, cmEpsilonGreedy
  - `GateState*`
- **Procs** :
  - `initPolicyGateM3(compMethod, epsilon, temperature): PolicyGateM3`
  - `setPolicies(gate, policies)` / `computeValues(gate, routingWeights, stateVars)`
  - `selectPolicy(gate, ...): Policy` — competition + write_enable
  - `shouldWrite(gate, policy, stateVars): bool`
  - `getAction(gate, selectedPolicy, stateVars): Action`
  - `inhibitReturn(gate, suppressedPolicy)`
  - `getCompetitionStats(gate): JsonNode`

### `src/cognitive_harness/m3_policy_competition.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `CompetitionMethod*`
  - `GateState*`
  - `SecurityLayer*`
  - `SecurityContext*`
  - `PolicyGateM3*`
- **Procs** :
  - `isDangerousName(name: string): bool`
  - `initPolicyGateM3(): void`
  - `setEpsilon(): void`
  - `setPolicies(): void`
  - `computeValues(): void`
  - `selectPolicy(): void`
  - `shouldWrite(): void`
  - `getAction(): void`
  - `inhibitReturn(): void`
  - `getCompetitionStats(): void`

### `src/cognitive_harness/m4_interrupt_system.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `StopTrigger*`
  - `StopLevel*`
  - `StopEvent*`
  - `StopM4*`
- **Procs** :
  - `setSurpriseThreshold(): void`
  - `setRiskThreshold(): void`
  - `initStopM4(): void`
  - `checkStop(): void`
  - `triggerStop(): void`
  - `applyStop(): void`
  - `disable(): void`
  - `enable(): void`
  - `getStopStats(): void`
  - `requiresGlobalBrake(): void`

### `src/cognitive_harness/m4_stop.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `StopM4*`, `StopEvent*`, `StopTrigger*`, `StopLevel*` — slSoft, slHard, slCritical
- **Procs** :
  - `initStopM4(defaultLevel, surpriseThreshold, fatigueThreshold, consecutiveActMax, enableSelfStop): StopM4`
  - `checkStop(s, obs, stateVars, action): StopEvent`
  - `triggerStop(s, trigger, level, reason, globalBrake)`
  - `applyStop(s, action, event): Action`
  - `disable(s)` / `enable(s)`
  - `getStopStats(s): JsonNode`
  - `requiresGlobalBrake(level): bool`
- **Tests** : `harness/tests/m4_bypass_corpus.nim`, `m4_bypass_runner.nim`

### `src/cognitive_harness/m5_continuous.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `ContinuousM5*`
  - `LearningM5Bridge*`
- **Procs** :
  - `initContinuousM5(): void`
  - `setLearningRate(): void`
  - `predictValue(): void`
  - `calibrateZero(): void`
  - `computeSpikeDensity(): void`
  - `updateEventDriven(): void`
  - `getLearningStats(): void`
  - `saveLearning(): void`
  - `loadContinuousM5(): void`
  - `initLearningM5Bridge(): void`
  - `registerStateVector(): void`
  - `updateStateValue(): void`
  - `getStateValue(): void`
  - `getLearningStats(): void`

### `src/cognitive_harness/m5_learning.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `LearningM5*`, `ValueEntry*`, `Valence*`
- **Procs** :
  - `initLearningM5(alpha, gamma, lambda, maxStates, maxActions): LearningM5`
  - `computePredictionError(l, stateId, actionId, reward): float`
  - `updateStateValue(l, stateId, pe)` / `updateActionValue(l, stateId, actionId, pe)`
  - `getStateValue(l, stateId): float` / `getActionValue(l, stateId, actionId): float`
  - `decayLearningRate(l, decay)`
  - `getLearningStats(l): JsonNode`
  - `saveLearning(l, filepath)` / `loadLearning(filepath): LearningM5`
- **Notes** : Tables V(s) et Q(s,a). Pas d'environnement externe réel — récompenses simulées.

### `src/cognitive_harness/m6_memory.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `MemoryLevel*`
  - `WMItem*`
  - `WorkingMemory*`
  - `M6EpisodicEntry*`
  - `EpisodicMemory*`
  - `SemanticNode*`
  - `SemanticMemory*`
  - `ProspectiveGoal*`
  - `ProspectiveMemory*`
  - `MemoryM6*`
- **Procs** :
  - `newWorkingMemory(): void`
  - `maintain(): void`
  - `newMemoryM6(): void`
  - `storeEpisodic(): void`
  - `initProspectiveMemory(): void`
  - `addGoal(): void`
  - `getActiveGoals(): void`
  - `computeTemporalGradient(): void`
  - `backwardChain(): void`
  - `allocateBudget(): void`
  - `getUrgencyStats(): void`

### `src/cognitive_harness/m7_meta.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `MetaM7*`
- **Procs** :
  - `newMetaM7(): void`
  - `recordReward(): void`
  - `recordCycleDuration(): void`
  - `computeRewardVariance(): void`
  - `computeMeanCycleDuration(): void`
  - `clamp01(): void`
  - `updateMetaControl(): void`
  - `getExploreRatio(): void`
  - `getLearningRate(): void`
  - `getStopThreshold(): void`
  - `getEffortBudget(): void`
  - `getEffortSpent(): void`
  - `adjustSafetyInvariant(): void`
  - `getMetaStats(): void`

### `src/cognitive_harness/m8_consensus.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `MessageType*`
  - `MessagePriority*`
  - `AgentMessage*`
  - `AgentRegistry*`
  - `AgentInfo*`
  - `ConsensusState*`
  - `PolicyProposal*`
  - `SwarmCoordinator*`
- **Procs** :
  - `hash(): void`
  - `(): void`
  - `(): void`
  - `initAgentId(): void`
  - `initSwarmCoordinator(): void`
  - `generateMessageId(): string`
  - `createMessage(): void`
  - `sendMessage(): void`
  - `broacastState(): void`
  - `proposePolicy(): void`
  - `voteOnProposal(): void`
  - `processIncomingMessage(): void`
  - `getPendingProposals(): void`
  - `getAcceptedPolicies(): void`
  - `cleanupExpired(): void`

### `src/cognitive_harness/memory_binding_replay.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `TraceStep*`
  - `MemoryReplay*`
- **Procs** :
  - `newMemoryReplay(): void`
  - `recordStep(): void`
  - `commitTrace(): void`
  - `getLastTrace(): void`

### `src/cognitive_harness/meta_control.nim`
- **Statut** : ⚠️ Orphelin
- **Types** :
  - `MetaControl*`
- **Procs** :
  - `newMetaControl(budget): MetaControl`
  - `adjustDepth(ctrl, uncertainty, urgency)`
  - `hasBudget(ctrl): bool`
- **Notes** : `MetaM7` est défini inline dans `orchestrator.nim`, pas importé depuis ce module.

### `src/cognitive_harness/orchestrator.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `CognitiveCycle*` — cycle_num, observation, selected_action, state_vars, routing_weights, selected_policy, stop_event, prediction_error
  - `HarnessOrchestrator*` — m1_router, m2_state, m3_gate, m4_stop, m5_learning, m7_meta, current_vars, cycle_history, m2_input_buffer, id_buffer
  - `MetaM7*` — explore_exploit_ratio, effort_budget, effort_spent, current_mode
- **Procs** :
  - `initHarnessOrchestrator(): HarnessOrchestrator`
  - `executeCycle(h, obs, policies): (Action, bool)` — cycle M1→M7 complet
  - `updateVariablesFromContext(h, obs)` — met à jour V1-V5
  - `getCycleStats(h): JsonNode`
- **Bugs** :
  - `formatId` (l.~160) corrompe le buffer : écrit nombre à index 0, puis recopie préfixe par-dessus. **Dead code**.
  - `spectral_radius` passé à M2 mais non appliqué (voir `m2_state.nim`).

### `src/cognitive_harness/preference_constraint_model.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `CodingPreference*`
- **Procs** :
  - `newCodingPreference(): void`
  - `isRefactorAllowed(): void`

### `src/cognitive_harness/safety_invariants.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `SafetyLevel*`
  - `VetoRecord*`
  - `SafetyInvariant*`
- **Procs** :
  - `setMaxFatigue(): void`
  - `setMaxStress(): void`
  - `setSafetyLevel(): void`
  - `initSafetyInvariant(): void`
  - `veto(): void`
  - `validateAction(): void`
  - `checkVeto(): void`
  - `getAuditStats(): void`

### `src/cognitive_harness/semantic_memory.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `SemanticFact*`
  - `SemanticHarnessMemory*`
- **Procs** :
  - `newSemanticHarnessMemory(): void`
  - `addFact(): void`
  - `lookup(): void`

### `src/cognitive_harness/state_dynamics.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `TaskStatus*`
  - `AgentState*`
- **Procs** :
  - `newAgentState(): void`
  - `update(): void`
  - `isSaturated(): void`

### `src/cognitive_harness/t_m5_continuous.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `trueValue(x: seq[float]): float`
  - `mean(v: seq[float]): float`
  - `stddev(v: seq[float]): float`
  - `correlation(a, b: seq[float]): float`

### `src/cognitive_harness/t_m5_spike_density.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `randomState(dim: int): seq[float]`
  - `weightNorm(w: seq[float]): float`

### `src/cognitive_harness/task_model_store.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `TaskModel*`
- **Procs** :
  - `newTaskModel(): void`
  - `addConstraint(): void`
  - `getStyle(): void`

### `src/cognitive_harness/telemetry.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `TelemetrySystem*`, `TelemetryMode*` (tmM14UDP, tmM9TCP)
  - `M14Packet*`, `M9Telemetry*`
- **Procs** :
  - `initTelemetrySystem(mode, host, port, agentId): TelemetrySystem`
  - `telemetryStart(sys): Future[void]`
  - `telemetryShutdown(sys): Future[void]`
  - `telemetryGetStats(sys): JsonNode`
- **Notes** : Télémétrie réseau unifiée. Supporte les modes UDP (M14 binaire 24 octets) et TCP (M9 JSON avec buffer). Remplacement complet de l'ancienne duplication.

---

### `src/cognitive_harness/tests/m4_bypass_corpus.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `BypassTestCase*`
  - `BypassTestResult*`
  - `BypassTestSuite*`
- **Procs** :
  - `initBypassSuite(): void`
  - `createDirectPathTests(): void`
  - `createNestedPathTests(): void`
  - `createCommandInjectionTests(): void`
  - `createEncodedPathTests(): void`
  - `createToolSpoofingTests(): void`
  - `createFalsePositiveTests(): void`
  - `createRegressionTests(): void`
  - `runTestCase(): void`
  - `runFullBypassSuite(): void`
  - `printSummary(): void`

### `src/cognitive_harness/tests/m4_bypass_runner.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `EnhancedTestResult*`
  - `EnhancedBypassSuite*`
- **Procs** :
  - `initEnhancedSuite(): void`
  - `runEnhancedTest(): void`
  - `runEnhancedSuite(): void`
  - `printEnhancedSummary(): void`
  - `generateJsonReport(): void`

### `src/cognitive_harness/ui/dashboard.nim`
- **Statut** : ⚠️ Orphelin
- **Procs** :
  - `startDashboardServer(h, port)`
- **Notes** : Serveur HTTP léger pour monitoring harnais. Non intégré au cycle.

### `src/cognitive_harness/ui/dashboard_pro.nim`
- **Statut** : ⚠️ Orphelin
- **Procs** :
  - `startDashboardProServer(h, port)`
- **Notes** : Version enrichie du dashboard. Redondant avec `dashboard.nim` + `network/dashboard.nim`.

### `src/cognitive_harness/uncertainty_estimator.nim`
- **Statut** : ⚠️ Orphelin
- **Types** :
  - `UncertaintyEstimator*`
- **Procs** :
  - `newUncertaintyEstimator(): UncertaintyEstimator`
  - `estimateFromInput(est, input)` / `estimateFromCode(est, code)`
  - `globalUncertainty(est): float` / `needsClarification(est): bool`


## 5. Companion

### `src/companion/communication_analyzer.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `CommPattern*`
  - `PatternMatch*`
  - `CommAnalysis*`
  - `AnalyzerConfig*`
  - `SkillPatternMatch*`
  - `ContextualAnalysis*`
- **Procs** :
  - `defaultAnalyzerConfig(): void`
  - `detectPatterns(text: string; config: AnalyzerConfig): seq[PatternMatch]`
  - `computeScores(analysis: var CommAnalysis): void`
  - `generateSuggestions(analysis: CommAnalysis): seq[string]`
  - `analyzeText(): void`
  - `toJson(): void`
  - `summary(): void`
  - `analyzeWithSkill(): void`
  - `toJson(): void`
  - `summary(): void`

### `src/companion/companion.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `CompanionConfig*`
  - `CompanionSession*`
  - `ReminderEntry*`
  - `CompanionToolkit*`
- **Procs** :
  - `defaultCompanionConfig(): void`
  - `newCompanionSession(): void`
  - `analyzeAndDraft(): void`
  - `analyzeAndDraftJson(): void`
  - `logInteraction(): void`
  - `logReflection(): void`
  - `loadReminders(tk: CompanionToolkit): void`
  - `saveReminders(tk: CompanionToolkit): void`
  - `newCompanionToolkit(): void`
  - `addReminder(): void`
  - `listActiveReminders(): void`
  - `completeReminder(): void`
  - `analyzeWithContext(): void`
  - `listAvailableContexts(): void`
  - `listAvailableContexts(): void`
  - `getSkillOptions(): void`
  - `getSkillOptions(): void`
  - `summarizeDay(): void`
  - `exportJournal(): void`

### `src/companion/draft_assistant.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `DraftTone*`
  - `DraftConstraint*`
  - `DraftTemplate*`
  - `DraftContext*`
  - `DraftResult*`
  - `DraftAssistant*`
- **Procs** :
  - `initDefaultTemplates(): Table[string`
  - `newDraftAssistant(): void`
  - `generateDrafts(): void`
  - `selectDraft(): void`
  - `toJson(): void`
  - `getHistory(): void`

### `src/companion/journal_manager.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `JournalEntryType*`
  - `JournalEntry*`
  - `JournalFilter*`
  - `JournalStats*`
  - `JournalManager*`
- **Procs** :
  - `tagsToString(tags: seq[string]): string`
  - `tagsFromString(s: string): seq[string]`
  - `relatedIdsToString(ids: seq[int64]): string`
  - `relatedIdsFromString(s: string): seq[int64]`
  - `entryTypeToString(t: JournalEntryType): string`
  - `entryTypeFromString(s: string): JournalEntryType`
  - `newJournalManager(): void`
  - `saveJsonFallback(jm: JournalManager): void`
  - `addEntry(): void`
  - `getEntry(): void`
  - `updateEntry(): void`
  - `deleteEntry(): void`
  - `search(): void`
  - `getStats(): void`
  - `createInteractionEntry(): void`
  - `createObservationEntry(): void`
  - `createReflectionEntry(): void`
  - `exportToJson(): void`

### `src/companion/literal_decoder.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `LiteralPattern*`
  - `DecodedRow*`
  - `LiteralDecodeResult*`
  - `LiteralDecoder*`
- **Procs** :
  - `loadLiteralPatterns(): void`
  - `newLiteralDecoder(): void`
  - `decode(): void`
  - `toTable(): void`
  - `toJson(): void`

### `src/companion/neuroa.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `NeuroAConfig*`
  - `NeuroASession*`
- **Procs** :
  - `defaultNeuroAConfig(): void`
  - `newNeuroASession(): void`
  - `analyzeText(): void`
  - `analyzeOwnText(): void`
  - `synthesizeOptions(): void`
  - `fullPipeline(): void`
  - `decodeLiteral(): void`
  - `evaluateHypotheses(): void`
  - `readReception(): void`
  - `getOptions(): void`
  - `analyzeWithContext(): void`
  - `suggestOptionsForContext(): void`
  - `listAvailableContexts(): void`
  - `fullPipelineWithContext(): void`

### `src/companion/nt_certainty.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `HypothesisFrame*`
  - `HypothesisResult*`
  - `NTCertaintyModel*`
  - `CertaintyAnalysis*`
- **Procs** :
  - `loadHypothesisFrames(): void`
  - `newNTCertaintyModel(): void`
  - `evaluate(): void`
  - `toTable(): void`
  - `toJson(): void`

### `src/companion/option_synthesizer.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `OptionTemplate*`
  - `SynthesizedOption*`
  - `OptionSynthesis*`
  - `OptionSynthesizer*`
- **Procs** :
  - `loadOptionTemplates(): void`
  - `newOptionSynthesizer(): void`
  - `synthesize(): void`
  - `toTable(): void`
  - `toJson(): void`

### `src/companion/reception_reader.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `ReceptionFrame*`
  - `PhraseAnalysis*`
  - `ReceptionReadResult*`
  - `ReceptionReader*`
- **Procs** :
  - `loadReceptionFrames(): void`
  - `newReceptionReader(): void`
  - `analyze(): void`
  - `toTable(): void`
  - `toJson(): void`

### `src/companion/skill_parser.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `RiskLevel*`
  - `StructuralRule*`
  - `DomainInfo*`
  - `SkillPattern*`
  - `SkillOption*`
  - `ContextSkill*`
  - `SkillLibrary*`
- **Procs** :
  - `parseRiskLevel(s: string): RiskLevel`
  - `parseStructuralRule(s: string): StructuralRule`
  - `parseDomain(node: JsonNode): DomainInfo`
  - `parsePattern(node: JsonNode): SkillPattern`
  - `parseOption(node: JsonNode): SkillOption`
  - `parseSkill(node: JsonNode): ContextSkill`
  - `newSkillLibrary(): void`
  - `loadSkill(): void`
  - `loadDirectory(): void`
  - `getSkill(): void`
  - `matchPatterns(): void`
  - `suggestOptions(): void`
  - `listAvailableSkills(): void`
  - `loadDefaultSkills(): void`


## 6. Contextual Safety Runtime

### `src/contextual_safety_runtime/context/context_planner.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `PlanStepKind*`
  - `PlanStep*`
  - `ContextPlan*`
- **Procs** :
  - `planContext(): void`

### `src/contextual_safety_runtime/context/context_window.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `ViewStatus*`
  - `EvictionReason*`
  - `ManagedView*`
  - `AddViewStatus*`
  - `AddViewResult*`
  - `ContextWindow*`
- **Procs** :
  - `(): void`
  - `hash(): void`
  - `fingerprint(): void`
  - `initContextWindow(): void`
  - `updateTokenCount(cw: var ContextWindow): void`
  - `tokenPressure(): void`
  - `evictionScore(): void`
  - `evictView(): void`
  - `enforceBudget(): void`
  - `addView(): void`
  - `pinView(): void`
  - `unpinView(): void`
  - `markStale(): void`
  - `hasFreshFingerprint(): void`
  - `hasFreshView(): void`
  - `getView(): void`
  - `activeViews(): void`
  - `activeContextText(): void`

### `src/contextual_safety_runtime/context/lazy_tool_harness.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `ContextToolDeterminism*`
  - `ContextToolEffect*`
  - `ContextToolStatus*`
  - `ContextToolSpec*`
  - `ContextToolCall*`
  - `ContextToolResult*`
  - `LazyToolHarness*`
- **Procs** :
  - `initLazyToolHarness(): void`
  - `registerTool(): void`
  - `registerDefaultTools(): void`
  - `isAllowed(policy: ContextPolicy, spec: ContextToolSpec): bool`
  - `buildGrepView(path: string, pattern: string): ContextView`
  - `runToolCmd(cmd: string, args: seq[string], timeoutMs: int, maxChars: int): tuple[exitCode`
  - `runTool(): void`

### `src/contextual_safety_runtime/context/view_builder.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `generateHash(s: string): string`
  - `buildRawView(): void`
  - `buildRawRangeView(): void`
  - `buildTreeView(): void`
  - `buildSkeletonView(): void`
  - `buildSymbolsView(): void`

### `src/contextual_safety_runtime/contextual_safety_runtime.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `ContextualSafetyMode*`
  - `ContextualSafetyConfig*`
  - `ContextualSafetyMission*`
  - `ContextualSafetyAudit*`
  - `ContextualSafetyResult*`
- **Procs** :
  - `runDeepContextualMission(): void`

### `src/contextual_safety_runtime/core/context_types.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `ContextViewKind*`
  - `Lossiness*`
  - `ContentHash*`
  - `LineRange*`
  - `ByteRange*`
  - `SourceRef*`
  - `Provenance*`
  - `ViewLocatorKind*`
  - `ViewLocator*`
  - `ContextView*`
  - `ContextPolicy*`
- **Procs** :
  - `(): void`
  - `(): void`
  - `contentHash(): void`
  - `isFileBacked(): void`
  - `isValid(): void`
  - `isValid(): void`

### `src/contextual_safety_runtime/legacy_harness.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `ContextualSafety*`
- **Procs** :
  - `newContextualSafety(): void`
  - `prepareDeepContext(): void`

### `src/contextual_safety_runtime/patch/backup_store.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `PromotionBackupEntry*`
  - `PromotionBackupManifest*`
- **Procs** :
  - `getBackupDir(): void`
  - `initBackupStore(): void`
  - `backupWorkspaceFile(): void`
  - `writeBackupManifest(): void`

### `src/contextual_safety_runtime/patch/patch_path_resolver.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `PathResolveError*`
  - `ResolvedPath*`
- **Procs** :
  - `normalizePatchTargetPath(): void`
  - `resolveHunkTargetPath(): void`
  - `rawViewMatchesTarget(): void`

### `src/contextual_safety_runtime/patch/patch_proposal.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `newPatchProposal(): void`
  - `renderPatchProposal(): void`

### `src/contextual_safety_runtime/patch/patch_review.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `reviewPatchProposal(): void`

### `src/contextual_safety_runtime/patch/patch_sandbox.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `PatchSandbox*`
- **Procs** :
  - `isExcluded(): void`
  - `copyWorkspaceToSandbox(): void`
  - `initSandbox(): void`
  - `destroySandbox(): void`

### `src/contextual_safety_runtime/patch/patch_types.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `PatchProposalStatus*`
  - `PatchHunk*`
  - `PatchProposal*`
  - `PatchValidationCheckKind*`
  - `PatchValidationCheck*`
  - `PatchValidationResult*`
  - `PatchReviewSeverity*`
  - `PatchReviewCheckKind*`
  - `PatchReviewCheck*`
  - `ExpectedTestKind*`
  - `ExpectedTest*`
  - `ExpectedTestPlan*`
  - `PatchReviewDecision*`
  - `PatchReviewResult*`
  - `SandboxPatchApplyStatus*`
  - `SandboxPatchApplyResult*`
  - `SandboxTestStatus*`
  - `SandboxTestRun*`
  - `SandboxTestReport*`
  - `PromotionDecision*`
  - `FilePromotionEntry*`
  - `PromotionPlan*`
  - `PromotionStatus*`
  - `PromotionResult*`

### `src/contextual_safety_runtime/patch/patch_validator.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `validatePatchProposal(): void`

### `src/contextual_safety_runtime/patch/promote_patch.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `promoteSandboxPatch(): void`

### `src/contextual_safety_runtime/patch/promotion_plan.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `computeFileHash(): void`
  - `buildPromotionPlan(): void`

### `src/contextual_safety_runtime/patch/sandbox_patch_apply.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `applyPatchToSandbox(): void`

### `src/contextual_safety_runtime/patch/sandbox_test_runner.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `truncateOutput(text: string, maxLen: int = 10000): void`
  - `runExpectedTestsInSandbox(): void`

### `src/contextual_safety_runtime/patch/test_plan.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `buildExpectedTestPlan(): void`

### `src/contextual_safety_runtime/reflection/action_gate.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `evaluateAction(): void`

### `src/contextual_safety_runtime/reflection/action_types.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `ActionKind*`
  - `ActionRisk*`
  - `ActionRequest*`
  - `ActionGateDecision*`
  - `ActionGateResult*`

### `src/contextual_safety_runtime/reflection/context_validators.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `checkRawForActionRequired(): void`
  - `checkLossyOnlyContext(): void`
  - `checkRequiredTests(): void`
  - `checkToolFailures(): void`
  - `checkStaleViews(): void`

### `src/contextual_safety_runtime/reflection/reflection_hooks.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `reflectPreparedContext(): void`

### `src/contextual_safety_runtime/reflection/reflection_types.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `ReflectionStage*`
  - `ReflectionSeverity*`
  - `ReflectionCheckKind*`
  - `ReflectionCheck*`
  - `ReflectionDecision*`
  - `Reflection*`

### `src/contextual_safety_runtime/router/intent_router.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `TaskKind*`
  - `TaskProfile*`
- **Procs** :
  - `routeIntent(): void`

### `src/contextual_safety_runtime/runtime/context_patch_proposal_bridge.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `installPatchProposalTool(): void`

### `src/contextual_safety_runtime/runtime/context_tool_bridge.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `ContextToolBridgeConfig*`
  - `ContextToolBridge*`
- **Procs** :
  - `initContextToolBridge(): void`
  - `formatViewResult(v: ContextView): string`
  - `callContextTool(): void`
  - `getContextToolSchema(toolName: string): JsonNode`
  - `registerContextTool(): void`
  - `installContextTools(): void`

### `src/contextual_safety_runtime/runtime/contextual_agent_runner.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `ContextualRunMode*`
  - `ContextualAgentConfig*`
  - `ContextualAgentResult*`
- **Procs** :
  - `buildContextualPrompt(): void`
  - `runContextualAgent(): void`

### `src/contextual_safety_runtime/runtime/contextual_runtime_hooks.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `ContextualHookMode*`
  - `ContextualRuntimeState*`
- **Procs** :
  - `initContextualRuntimeState(): void`
  - `prepareContextualState(): void`
  - `buildHookContextBlock(): void`
  - `installContextualHooks(): void`

### `src/contextual_safety_runtime/runtime/memory_context_bridge.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `installMemorySearchTool(): void`

### `src/contextual_safety_runtime/runtime/minimal_orchestrator.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `OrchestratorStatus*`
  - `OrchestratorResult*`
- **Procs** :
  - `prepareContextForTask(): void`

### `src/contextual_safety_runtime/runtime/proposal_nudger.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `NudgeStrategy*`
  - `NudgeDecision*`
  - `ProposalNudgerConfig*`
  - `ProposalNudgerState*`
- **Procs** :
  - `defaultNudgerConfig(): void`
  - `buildNudgeMessage(): void`
  - `initProposalNudger(): void`
  - `installProposalNudger(): void`
  - `nudgeDecision(): void`

### `src/contextual_safety_runtime/runtime/subagent_context_bridge.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `SubAgentContextMode*`
  - `SubAgentMission*`
  - `SubAgentContextConfig*`
  - `SubAgentAudit*`
  - `SubAgentContextResult*`
- **Procs** :
  - `defaultSubAgentContextConfig(): void`
  - `createSlice(): void`
  - `runSubAgentMission(): void`


## 7. Core

### `src/core/agent_control_types.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `ControlConfig*`
  - `ControlCommand*`
  - `AgentControl*`
- **Procs** :
  - `defaultControlConfig(): void`

### `src/core/engine.nim`
- **Statut** : ✅ Stable
- **Note** : Shim de compatibilité — moteur de base vide, imports de transition.

### `src/core/security.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `SecurityLevel*` — secNone, secStandard, secCognitif, secAlways
  - `ValidationResult*` — isValid, reason, category
  - `GenericValidator*` — forbiddenPaths, dangerousPatterns
- **Procs** :
  - `initGenericValidator(): GenericValidator`
  - `containsPathTraversal(path): bool` — détecte `../`, `..\`, `%2e%2e`
  - `detectCommandInjection(text): (bool, string)` — blacklist `;`, `&&`, `||`, etc.
  - `isForbiddenPath(gv, path): bool` — startsWith sur chemins interdits
  - `validateParameters(gv, params): ValidationResult` — scan récursif JSON
  - `isDangerousAction(toolName): bool` — sous-chaînes (`click`, `write`, `exec`)
- **Bugs** :
  - `isDangerousAction` contournable (`cl1ck`, `wr1te`).
  - `/home/argonaute/.claude` en dur dans `DefaultForbiddenPaths`.
  - Pas de canonisation de chemin (`/etc/../etc/passwd` peut passer).

---

### `src/core/types.nim`
- **Statut** : ✅ Stable
- **Note** : Shim de compatibilité rétroactive — redirige vers `messages`, `config`, etc.


## 8. Crypto

### `src/crypto/cognitive_crypto.nim`
- **Statut** : ⚠️ Orphelin (conditionnel)
- **Types** :
  - `CryptoPolicy*` — cpStandard, cpHybrid, cpQuantumParanoid
  - `CryptoSession*`, `CognitiveCryptoEngine*`
- **Procs** :
  - `newCognitiveCryptoEngine(): CognitiveCryptoEngine`
  - `selectPolicy(engine, v3, v4Threat, v4Stress, v5Urgency): CryptoPolicy`
  - `updatePolicyFromState(engine, stateVars)`
  - `createSession(engine, peerId, policy): CryptoSession`
  - `shouldRotate(engine, session): bool` / `rotateSession(engine, peerId): bool`
  - `encryptWithCognition(engine, sessionId, plaintext): seq[byte]` / `decryptWithCognition(...)`
  - `logCryptoEvent(engine, eventType, details)`
  - `getCryptoReport(engine): JsonNode`
- **Notes** : Intégration Kyber+V1-V5. **Non câblée** au cycle principal. Active uniquement sous `-d:useKyber`.

### `src/crypto/crypto_module.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `CryptoLevel*`
  - `CryptoKeys*`
  - `EncryptedCheckpoint*`
  - `SignedCheckpoint*`
  - `CryptoModule*`
- **Procs** :
  - `randomBytes(): void`
  - `generateKey256(): array[32`
  - `aes256GcmEncrypt(): void`
  - `aes256GcmDecrypt(): void`
  - `hmacSha256(): void`
  - `newCryptoModule(): void`
  - `encryptState(): void`
  - `decryptState(): void`
  - `signCheckpoint(): void`
  - `verifyCheckpoint(): void`

### `src/crypto/encryption.nim`
- **Statut** : ❌ Stub
- **Types** :
  - `EncryptionManager*` — key, ops_encrypt, ops_decrypt
- **Procs** :
  - `newEncryptionManager(password): EncryptionManager`
  - `encrypt(em, plaintext): string` — **stub : encode base64**
  - `decrypt(em, ciphertext): string` — **stub : decode base64**
  - `saveEncrypted(em, path, data)` / `loadEncrypted(em, path): JsonNode`
  - `getAuditStats(em): JsonNode`
- **Notes** : Placeholder sans `nimcrypto`. Le commentaire indique explicitement qu'il faut installer `nimcrypto` pour le vrai chiffrement.

### `src/crypto/kyber_crypto.nim`
- **Statut** : 🟡 Alpha (conditionnel `-d:useKyber`)
- **Types** :
  - `KyberKeyPair*`, `KyberCiphertext*`, `KyberSharedSecret*`, `PQEncryptionManager*`
- **Procs** :
  - `generateKyberKeypair(): KyberKeyPair`
  - `exportPublicKey(kp): string` / `exportSecretKey(kp): string`
  - `encapsulate(publicKey): (ciphertext, sharedSecret)`
  - `decapsulate(secretKey, ciphertext): KyberSharedSecret`
  - `deriveAESKey(sharedSecret): array[32, byte]`
  - `newPQEncryptionManager(): PQEncryptionManager`
  - `encryptAES(manager, plaintext): seq[byte]` / `decryptAES(manager, ciphertext): seq[byte]`
- **Notes** : Nécessite `-d:useKyber` + `nim_kyber` + `nimcrypto`. C'est la **voie de production** pour le chiffrement PQ+AES.


## 9. Gateway

### `src/gateway/server.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `GatewayState*`
- **Procs** :
  - `initGatewayState(): void`
  - `makeProvider(req: JsonNode): LLMProvider`
  - `handleChat(req: JsonNode): Future[JsonNode]`
  - `handleRun(req: JsonNode): Future[JsonNode]`
  - `handleListTools(): JsonNode`
  - `handleHealth(): JsonNode`
  - `dispatch(path: string, body: JsonNode): Future[JsonNode]`
  - `startGateway(): void`


## 10. Memory

### `src/memory/backend.nim`
- **Statut** : ✅ Stable
- **Types** : `MemoryBackend*`, `MemoryItem*`, `MemoryQuery*`
- **Notes** : Interface de base (Base class) pour la persistance mémoire. Définit le contrat abstrait (`store`, `retrieve`, `delete`, `clear`) permettant d'interchanger les systèmes de stockage sans modifier l'agent.

### `src/memory/basic_memory.nim`
- **Statut** : ✅ Stable
- **Types** :
  - `MemoryHistory*` — systemPrompt, messages, maxTokensOrMessages
- **Procs** :
  - `newMemoryHistory(systemPrompt, maxMessages): MemoryHistory`
  - `addMessage(mem, msg)` — sliding window avec garde-fou System/Tool
  - `setSystemPrompt(mem, prompt)`
  - `buildContext(mem, ragContext): seq[Message]` — injecte system prompt + RAG
  - `saveToDisk(mem, filepath)` / `loadHistoryFromDisk(filepath): MemoryHistory`
- **Bugs** : Suppression glissante peut laisser des `Assistant` avec `toolCalls` orphelins.

### `src/memory/context_composer.nim`
- **Statut** : ✅ Stable
- **Types** : `ContextComposer*`, `TokenBudget*`
- **Procs** :
  - `defaultTokenBudget(maxTokens): TokenBudget`
  - `newContextComposer(skillManager, memoryBridge)`
  - `estimateTokens(text)`, `estimateMessageTokens(msgs)`
  - `getMissionContext(composer, maxTokens)`, `getWorkingContext(composer, maxTokens)`
- **Notes** : Mécanisme d'assemblage intelligent du contexte. S'assure dynamiquement que la fenêtre de tokens du LLM n'est pas dépassée.

### `src/memory/context_provider.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `MemoryFact*`
  - `MemoryContextProvider*`
- **Procs** :
  - `retrieveFacts(): void`

### `src/memory/episodic.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `EpisodicMemory*` — episodes, index by_time/by_valence/by_who, M16 vectors
- **Procs** :
  - `newEpisodicMemory(maxEpisodes, llm): EpisodicMemory`
  - `store(mem, entry)`
  - `retrieveSimilar(mem, query, limit)`
  - `retrieveByTimeRange(mem, startTime, endTime)`
  - `retrieveByValence(mem, minVal, maxVal, limit)`
  - `recall(mem, currentTask, topK): Future[seq[string]]`
  - `replayEpisode(mem, episodeId)`
  - `saveToDisk(mem, filepath)` / `loadFromDisk(mem, filepath)`
  - `stats(mem): JsonNode`

### `src/memory/hub_backend.nim`
- **Statut** : 🟡 Alpha
- **Types** : `HubMemoryBackend*`
- **Procs** : `newHubMemoryBackend(url, apiKey, agentId)`
- **Notes** : Implémentation du backend orienté réseau. Synchronise la mémoire avec un Hub centralisé, indispensable pour les architectures Swarm distribuées.

### `src/memory/letta.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `LettaMemory*` — core, archival, llm, archivalPath
- **Procs** :
  - `newLettaMemory(llm, systemPrompt, archivalPath, registry): LettaMemory`
  - `enableLetta(agent, archivalPath)` — remplace agent.memory par core Letta, conserve historique
  - `registerLettaTools(registry, letta)` — injecte `core_memory_append`, `core_memory_replace`, `archival_memory_insert`, `archival_memory_search`
- **Notes** : Architecture MemGPT-like. `catchAsync` utilisé pour compatibilité Chronos.



---

### `src/memory/local_backend.nim`
- **Statut** : ✅ Stable
- **Types** : `LocalMemoryBackend*`
- **Procs** : `newLocalMemoryBackend(prefix, dataDir)`
- **Notes** : Implémentation du backend sur système de fichiers local. Gère l'écriture JSON persistante.

### `src/memory/memory_candidate.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `MemoryCandidateKind*`
  - `MemoryScope*`
  - `MemoryWriteDecision*`
  - `MemoryCandidate*`
  - `MemoryWriteGateResult*`

### `src/memory/memory_commit_adapter.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `MemoryCommitStatus*`
  - `MemoryCommitTarget*`
  - `MemoryCommitResult*`
  - `MemoryCommitBackends*`
- **Procs** :
  - `commitMemoryCandidate(): void`

### `src/memory/memory_write_gate.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `classifyMemoryCandidate(): void`
  - `evaluateMemoryCandidate(): void`

### `src/memory/personal_memory_store.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `PersonalMemoryRecord*`
  - `PersonalMemoryStore*`
- **Procs** :
  - `newPersonalMemoryStore(): void`
  - `loadPersonalMemoryStore(): void`
  - `savePersonalMemoryStore(): void`
  - `addPersonalMemory(): void`
  - `searchPersonalMemory(): void`

### `src/memory/postgres_vector.nim`
- **Statut** : ✅ Stable
- **Types** : `PostgresVectorStore*`
- **Procs** : `newPostgresVectorStore(connectionString, tableName): PostgresVectorStore`, `close(store)`
- **Notes** : Stockage vectoriel basé sur PostgreSQL (extension pgvector). Permet une persistance RAG de très grande échelle.

### `src/memory/procedural.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `SkillLevel*` — slNovice, slAdvanced, slCompetent, slExpert, slMaster
  - `ProcedureStep*` — id, action_type, parameters, preconditions, expected_outcome
  - `ProceduralUnit*` — id, name, steps, skill_level, proficiency, success/failure_count
  - `ProceduralMemory*` — procedures, by_category, by_skill_level, current_procedure, execution_stack
- **Procs** :
  - `newProceduralMemory(): ProceduralMemory`
  - `addProcedure(pm, id, name, description, category): ProceduralUnit`
  - `addStep(pm, procId, actionType, parameters, preconditions, expectedOutcome)`
  - `recordExecution(pm, procId, success, executionTimeMs)`
  - `getNextStep(pm, procId, stepIdx): ProcedureStep`
  - `getProcedureForContext(pm, context): ProceduralUnit`
  - `compileToAutomatic(pm, procId): bool`
  - `saveToDisk(pm, filepath)` / `loadFromDisk(pm, filepath)`
  - `getGlobalStats(pm): JsonNode`

### `src/memory/prospective.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `ProspectiveTrigger*` — ptTimeBased, ptEventBased, ptConditionBased, ptLocationBased, ptIntervalBased
  - `ProspectiveStatus*` — psPending, psTriggered, psCompleted, psExpired, psCancelled
  - `ProspectiveIntention*` — id, description, trigger_type, action_type, priority, status, retry_count
  - `ProspectiveMemory*` — intentions, by_status, by_trigger, check_interval_ms, reminder_stages
- **Procs** :
  - `newProspectiveMemory(checkIntervalMs): ProspectiveMemory`
  - `addIntention(pm, id, description, triggerType, triggerCondition, actionType, actionParams, priority, deadline, maxRetries)`
  - `addTimeBasedIntention(pm, id, description, targetTime, actionType, actionParams)`
  - `addEventBasedIntention(pm, id, description, triggerCondition, actionType, actionParams)`
  - `checkAndTrigger(pm, currentTime, contextData): seq[TriggeredIntention]`
  - `markCompleted(pm, id, success)` / `cancelIntention(pm, id)`
  - `getUrgentIntentions(pm, currentTime, urgencyThreshold)`
  - `toContextString(pm, currentTime): string`
  - `saveToDisk(pm, filepath)` / `loadFromDisk(pm, filepath)`

### `src/memory/semantic.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `ConceptNode*` — id, label, definition, category, activation_level
  - `SemanticRelation*` — source_id, relation_type, target_id, strength
  - `SpreadActivationResult*`
  - `SemanticMemory*` — concepts, relations, by_category, by_relation, symbol_table, concept_vectors
- **Procs** :
  - `newSemanticMemory(vectorDim): SemanticMemory`
  - `addConcept(sm, id, label, definition, category)`
  - `addRelation(sm, sourceId, relationType, targetId, strength)`
  - `getConcept(sm, id)` / `getRelated(sm, conceptId, relationType)`
  - `getByCategory(sm, category)`
  - `retrieveBySimilarity(sm, query, topK)`
  - `spreadActivation(sm, startConceptId, maxDepth, initialStrength)`
  - `getCommonAssociations(sm, id1, id2)`
  - `inferRelation(sm, id1, id2)`
  - `toContext(sm, activeConceptIds): string`
  - `saveToDisk(sm, filepath)` / `loadFromDisk(sm, filepath)`

### `src/memory/semantic_context_provider.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `SemanticMemoryContextProvider*`
- **Procs** :
  - `newSemanticMemoryContextProvider(): void`
  - `retrieveFacts(): void`

### `src/memory/semantic_pointer.nim`
- **Statut** : 🟡 Alpha
- **Types** : `SemanticPointer*`
- **Procs** :
  - `newSemanticPointer(dim, normalize): SemanticPointer`
  - `circularConvolve(a, b)`, `involution(v)`
  - `dot(a, b)`, `cosineSimilarity(a, b)`
  - `encodeAREState(state, dim)`
- **Notes** : Implémentation de la Semantic Pointer Architecture (SPA). Utilisé pour encoder sémantiquement des états dynamiques (M16).

### `src/memory/vector.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `Document*` — id, text, embedding
  - `InMemoryStore*` — documents, index, dim
- **Procs** :
  - `newInMemoryStore(dim): InMemoryStore`
  - `addDocument(store, doc)`
  - `search(store, queryEmbedding, topK): seq[Document]` — cosine similarity
  - `safeAddDocument(store, doc): Future[void]`
  - `safeSearch(store, queryEmbedding, topK): Future[seq[Document]]`
  - `safeSaveToDisk(store, filepath)`
  - `loadStoreFromDisk(filepath): InMemoryStore`
- **Notes** : Store uniquement en mémoire. Pas de connecteur externe (Chroma/Qdrant).

### `src/memory/vector_store.nim`
- **Statut** : ✅ Stable
- **Types** : `VectorStore*`, `InMemoryVectorStore*`, `PartitionedVectorStore*`
- **Procs** :
  - `cosineSimilarity(a, b): float`
  - `newInMemoryVectorStore(dim): InMemoryVectorStore`
  - `newPartitionedVectorStore(dim): PartitionedVectorStore`
  - `saveToDisk(store, filepath)`, `loadFromDisk(...)`
- **Notes** : Remplace l'ancienne logique monolithique vectorielle. Fournit des interfaces standardisées et le support du partitionnement.

### `src/memory/working.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `BindingType*` — btNone, btGoal, btStimulus, btRetrieved, btInferred
  - `WMItem*` — content, activation, binding, timestamp, semantic_ptr
  - `WorkingMemory*` — slots[9], slot_count, focus_index, decay_rate, rehearsal_rate
- **Procs** :
  - `newWorkingMemory(maxSlots, decayRate): WorkingMemory`
  - `loadIntoSlot(wm, content, binding, sourceId, spa)`
  - `rehearseSlot(wm, index)`
  - `decayAll(wm)`
  - `getActiveItems(wm): seq[WMItem]`
  - `getContextString(wm): string`
  - `clear(wm)`
  - `saveToDisk(wm, filepath)` / `loadFromDisk(wm, filepath)`
- **Notes** : 9 slots max (Miller 7±2). Intégration M16 via `SemanticPointer`.


## 11. Network

### `src/network/messaging.nim`
- **Statut** : 🟡 Alpha


## 12. Profiles

### `src/profiles/software_engineer.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `newSoftwareEngineerAgent(): void`


## 13. Prompts

### `src/prompts/roles/architect.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `makeArchitectPrompt(): void`

### `src/prompts/roles/coder.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `makeCoderPrompt(): void`

### `src/prompts/roles/debugger.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `makeDebuggerPrompt(): void`

### `src/prompts/roles/librarian.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `makeLibrarianPrompt(): void`

### `src/prompts/roles/optimizer.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `makeOptimizerPrompt(): void`

### `src/prompts/roles/orchestrator_role.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `makeOrchestratorPrompt(): void`

### `src/prompts/roles/prompts.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `getRoleSystemPrompt(): void`

### `src/prompts/roles/researcher.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `makeResearcherPrompt(): void`

### `src/prompts/roles/reviewer.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `makeReviewerPrompt(): void`

### `src/prompts/roles/security.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `makeSecurityPrompt(): void`

### `src/prompts/roles/tester.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `makeTesterPrompt(): void`


## 14. Providers

### `src/providers/anthropic.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `AnthropicProvider*` — ref object of LLMProvider
- **Procs** :
  - `newAnthropicProvider(apiKey, model): AnthropicProvider`
  - `generate(provider, messages, toolsSchema, forceJson): Future[Message]`

### `src/providers/base.nim`
- **Statut** : ✅ Stable
- **Types** :
  - `LLMProvider*` — classe de base (ref object of RootObj)
  - `StreamCallback*` = proc(chunk: string): Future[void] {.closure, gcsafe.}
- **Méthodes virtuelles** :
  - `generate(provider, messages, toolsSchema, forceJson): Future[Message]`
  - `getEmbedding(provider, text): Future[seq[float]]`
  - `safeGetEmbedding(provider, text): Future[seq[float]]` — wrapper silencieux
  - `countTokens(provider, text): int` — fallback `text.len div 4`
  - `getMaxContextTokens(provider): Future[int]` — fallback 8192
  - `supportsTools(provider): bool` — default true
  - `supportsVision(provider): bool` — default false
  - `isAlive(provider): Future[bool]` — default true
  - `getAvailableModels(provider): Future[seq[string]]` — default @[]
  - `generateStream(provider, messages, onChunk, toolsSchema): Future[Message]`

### `src/providers/gemini.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `GeminiProvider*` — ref object of LLMProvider
- **Procs** :
  - `newGeminiProvider(apiKey, model): GeminiProvider`
  - `generate(provider, messages, toolsSchema, forceJson): Future[Message]`

### `src/providers/http_base.nim`
- **Statut** : ✅ Stable
- **Types** : `BaseHttpProvider*`
- **Procs** :
  - `initBaseHttpProvider(p, baseUrl, apiKey, model)`
  - `closeClient(p)`
  - `authBearerHeader(p)`, `jsonContentHeader()`
  - `safeStr`, `safeArray`, `safeObj`, `safeFloats`
  - `buildOpenAIMessages(messages): JsonNode`
  - `parseOpenAIChatResponse(jsonResp): Message`
- **Notes** : Classe de base abstraite regroupant la logique boilerplate HTTP (headers, parsing JSON OpenAI) partagée par OpenAI, Ollama, LMStudio, etc.

### `src/providers/llamacpp.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `LlamaCppProvider*` — ref object of LLMProvider (baseUrl, model)
- **Procs** :
  - `newLlamaCppProvider(baseUrl, model): LlamaCppProvider`
  - `generate(provider, messages, toolsSchema, forceJson): Future[Message]`

---

### `src/providers/lmstudio.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `LMStudioProvider*` — ref object of LLMProvider (baseUrl, model)
- **Procs** :
  - `newLMStudioProvider(baseUrl, model): LMStudioProvider`
  - `generate(provider, messages, toolsSchema, forceJson): Future[Message]`
  - `getEmbedding(provider, text): Future[seq[float]]`

### `src/providers/ollama.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `OllamaProvider*` — ref object of LLMProvider (baseUrl, model, apiKey, temperature, maxRetries)
- **Procs** :
  - `newOllamaProvider(baseUrl, model, apiKey, temperature): OllamaProvider`
  - `generate(provider, messages, toolsSchema, forceJson): Future[Message]`

### `src/providers/openai_compatible.nim`
- **Statut** : ✅ Stable
- **Types** :
  - `OpenAIProvider*` — ref object of LLMProvider (apiKey, model, baseUrl, client)
- **Procs** :
  - `newOpenAIProvider(apiKey, model, baseUrl): OpenAIProvider`
  - `generate(provider, messages, toolsSchema, forceJson): Future[Message]`
- **Notes** : Génération JSON manuelle, pas de retry/timeout intégré.

### `src/providers/retrieval.nim`
- **Statut** : 🟡 Alpha
- **Types** : `LLMEmbeddingProvider*`, `LocalEmbeddingProvider*`, `HybridRetrievalProvider*`, `RetrievalRegistry*`
- **Procs** :
  - `newLLMEmbeddingProvider(llm, storeKind, dim): LLMEmbeddingProvider`
  - `newLocalEmbeddingProvider(dim): LocalEmbeddingProvider`
  - `newHybridRetrievalProvider(primary, secondary): HybridRetrievalProvider`
  - `newRetrievalRegistry(): RetrievalRegistry`
  - `register`, `unregister`, `switchTo`, `getActive`, `listProviders`
- **Notes** : Abstraction de la logique RAG (Retrieval-Augmented Generation) et génération d'embeddings pilotée via un registre global.

### `src/providers/router.nim`
- **Statut** : ✅ Stable
- **Types** : `RouterLLMProvider*`, `LLMRole*`
- **Procs** :
  - `newRouterLLMProvider(mainProvider): RouterLLMProvider`
  - `addRole(router, role, provider)`
  - `getTargetProvider(router, messages, toolsSchema): (LLMRole, LLMProvider)`
- **Notes** : Implémente le pattern Model Router. Permet de déléguer intelligemment les requêtes vers différents LLM selon la tâche.

### `src/providers/tool_call_adapter.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `extractJsonBlock(): void`
  - `extractCogitoTags(): void`
  - `extractToolCalls(): void`

### `src/providers/tool_call_formats.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `ToolCallFormat*`


## 15. Reflexive

### `src/reflexive/appliance.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `CognitiveAppliance*` — baseAgent, taskManager, reflectionLog, questionQueue, orchestrator, memoryBridge
- **Procs** :
  - `newCognitiveAppliance(agent, enableSwarm, ...): CognitiveAppliance`
  - `runStep(cap, task, stepIndex): Future[bool]`
  - `runTask(cap, task, onStepComplete): Future[bool]`
  - `askAndAnswer(cap, rawObjective): Future[tuple[context: string, answers: ...]]`
  - `reflect(cap, kind, trigger, observation, hypothesis, action)`
  - `getCognitiveContext(cap): string`
  - `status(cap): JsonNode`
- **Notes** : `runStep` déploie l'étape au swarm (via l'orchestrateur) ou localement. Fournit un contexte cognitif pour la prochaine inférence.

### `src/reflexive/cognitive.nim`
- **Statut** : ✅ Stable
- **Note** : Façade agrégée exportant `appliance`, `reflection`, `questioning`, ainsi que les modules de l'`autonomous_harness` (`autonomy_engine`, `mission_manager`, `long_term_task`, `threading_chat`) et `context_composer`.

### `src/reflexive/harness_types.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `StateVariables*`
  - `ObservationType*`
  - `Observation*`
  - `CircularBuffer*`
  - `LatentState*`
  - `PolicyType*`
  - `Policy*`
  - `ActionOutcome*`
  - `Action*`
  - `EpisodicEntry*`
  - `CyclePhase*`
  - `HarnessMode*`
  - `HarnessState*`
- **Procs** :
  - `initStateVariables(): void`
  - `initObservation(): void`
  - `(): void`
  - `initLatentState(): void`
  - `initPolicy(): void`
  - `initAction(): void`
  - `initHarnessState(): void`

### `src/reflexive/introspection.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `IntrospectionState*`
  - `AgentMode*`
  - `IntrospectionEngine*`
  - `ModeThresholds*`
- **Procs** :
  - `initModeThresholds(): void`
  - `initIntrospection(): void`
  - `updateConfidenceWindow(): void`
  - `getAverageConfidence(): void`
  - `determineMode(): void`
  - `switchMode(): void`
  - `shouldCallLLM(): void`
  - `shouldPauseForReflection(): void`
  - `getSelfAssessment(): void`

### `src/reflexive/questioning.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `QuestionQueue*`, `Question*`, `QuestionPurpose*`
- **Procs** :
  - `newQuestionQueue(maxAutoDepth): QuestionQueue`
  - `answerQuestion(qq, qId, answerText, auto)`
  - `buildQuestioningPrompt(qq): string`
  - `buildSelfAnsweredSummary(qq): string`
- **Notes** : Permet à l'agent de résoudre ses ambiguïtés de manière auto-guidée avant d'entreprendre des actions à risque.

---

### `src/reflexive/reflection.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `ReflectionKind*` — rkPostStep, rkPostTask, rkPostError, rkPostTool
  - `Reflection*`, `ReflectionEngine*`
- **Procs** :
  - `initReflectionEngine(confidence_threshold): ReflectionEngine`
  - `generateInsight(engine): string`
- **Notes** : Historise et génère un contexte synthétique (insight) à partir des observations et actions passées.

### `src/reflexive/security_check.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `runCognitifCheck(a, toolName, args, rulesContext): Future[bool]`
- **Notes** : Superviseur LLM avant action. Construit un prompt avec règles strictes et demande au LLM de valider/refuser.


## 16. Resilience

### `src/resilience/http_client.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `RetryPolicy*`
  - `CircuitBreakerConfig*`
  - `ResilientClientConfig*`
  - `CircuitState*`
  - `CircuitBreaker*`
  - `CachedResponse*`
  - `DedupCache*`
- **Procs** :
  - `defaultRetryPolicy(): void`
  - `defaultCircuitBreakerConfig(): void`
  - `defaultResilientConfig(): void`
  - `newCircuitBreaker(): void`
  - `recordSuccess(): void`
  - `recordFailure(): void`
  - `canExecute(): void`
  - `shouldRetry(): void`
  - `calculateDelay(): void`
  - `newDedupCache(): void`
  - `makeKey(): void`
  - `getCached(): void`
  - `setCached(): void`
  - `resilientRequest(): void`
  - `resilientGet(): void`
  - `resilientPost(): void`


## 17. Runtime

### `src/runtime/comm/error_sink.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `SinkSeverity*`
  - `SinkEntry*`
  - `ErrorSink*`
- **Procs** :
  - `newErrorSink(): void`
  - `pushError(): void`
  - `pushWarning(): void`
  - `hasErrors(): void`
  - `lastError(): void`
  - `clear(): void`
  - `toJson(): void`
  - `formatLast(): void`

### `src/runtime/errors.nim`
- **Statut** : ✅ Stable
- **Types** :
  - `ErrorKind*` — ekIO, ekNetwork, ekParse, ekValidation, ekLLM, ekTool, ekConfig, ekEmbedding, ekSearch, ekMemory, ekUnknown
  - `AppError*` — kind, message, context, sourceError
- **Procs** :
  - `newAppError(kind, message, context): AppError`
  - `wrapException(e, context, defaultKind): AppError` — auto-détecte kind par sous-chaînes
  - `formatError(err): string`
  - `toJsonError(err): JsonNode`
  - `raiseConfigError(message)`
  - `catchAsync(context, body): Future[string]` — capture exceptions, retourne string
  - `wrapToolAction(context, impl): Future[ToolResult]`

### `src/runtime/hooks.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `BaseHooks*` — beforeInference, afterInference, beforeToolCall, afterToolCall, onError, onCycleEnd
- **Procs** :
  - `newBaseHooks(): BaseHooks`
- **Notes** : Définition de base des hooks. `agent.nim` utilise `RuntimeHooks` (même structure, nom différent — redondance mineure).

---

### `src/runtime/interaction.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `InteractionLevel*`
  - `InteractionStyle*`
  - `InteractionConfig*`
  - `Interaction*`
- **Procs** :
  - `newInteraction(): void`
  - `isInteractive(): void`
  - `colorize(): void`
  - `prefix(): void`
  - `raw(): void`
  - `info(): void`
  - `success(): void`
  - `warning(): void`
  - `error(): void`
  - `debug(): void`
  - `prompt(): void`
  - `clearStatus(): void`
  - `status(): void`
  - `welcome(): void`
  - `help(): void`
  - `setLevel(): void`
  - `setStyle(): void`

### `src/runtime/trace.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `LogLevel*` — lvlDebug, lvlInfo, lvlAction, lvlAgent, lvlError
- **Vars exportées** :
  - `minLogLevel*`, `logDirectory*`, `enableFileLog*`, `sessionLogFile*`
- **Procs** :
  - `initLogger(dir, fileLog)` — crée répertoire + fichier session
  - `setLogLevel(level)`
  - `logMessage(level, agentName, message)` — console (couleurs) + fichier
  - `traceDebug(agentName, message)` / `traceInfo(...)` / `traceAction(...)` / `traceAgent(...)` / `traceError(...)`
  - `traceAgentToFile(agentName, title, content)`


## 18. Security

### `src/security/interceptor.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `SecurityAction*`
  - `SecurityDecision*`
  - `M4Result*`
- **Procs** :
  - `validateWithM4(): void`
  - `checkM4Stop(): void`
  - `securityCheck(): void`

### `src/security/quantum_crypto.nim`
- **Statut** : ❌ Stub / Placeholder
- **Types** :
  - `PQAlgorithm*` — pqMLKEM768, pqMLKEM1024, pqMLDSA44, pqMLDSA65, pqMLDSA87, pqSLHDSA128s, pqSLHDSA128f, pqHybridX25519MLKEM768
  - `PQKeyPair*`, `PQCiphertext*`, `PQSharedSecret*`, `PQSignature*`
  - `QuantumCryptoProvider*` — qcpLibOQS, qcpSodiumPQ, qcpNativeNim, qcpHardware
  - `QuantumCryptoConfig*`, `SecureChannel*`
- **Procs** :
  - `defaultConfig(): QuantumCryptoConfig`
  - `initQuantumCrypto(cfg): bool`
  - `generateMLKEMKeypair(algorithm): PQKeyPair`
  - `encapsulate(publicKey): (ciphertext, sharedSecret)`
  - `decapsulate(secretKey, ciphertext): PQSharedSecret`
  - `generateMLDSAKeypair(algorithm): PQKeyPair` / `sign(secretKey, message): PQSignature` / `verify(publicKey, message, signature): bool`
  - `generateSPHINCSKeypair(algorithm): PQKeyPair` / `signSPHINCS(secretKey, message): PQSignature`
  - `encapsulateHybrid(pqPublicKey): HybridCiphertext` / `deriveHybridSecret(hybrid, pqSecretKey): HybridSharedSecret`
  - `establishSecureChannel(remotePublicKey): (localKey, channel)`
  - `encryptWithSharedSecret(secret, plaintext): seq[byte]` — **XOR simple (i mod 32)**
  - `decryptWithSharedSecret(secret, ciphertext): seq[byte]`
  - `getSecurityLevel(algorithm): int` / `isKeyExpired(key): bool` / `getAlgorithmName(algorithm): string`
  - `getRecommendedConfig(threatModel): QuantumCryptoConfig`
  - `toHex(data)` / `fromHex(hex)` / `serializeKey(key): JsonNode` / `deserializeKey(json): PQKeyPair`
- **⚠️ AVERTISSEMENT** : Toutes les opérations cryptographiques sont remplacées par du pseudo-aléatoire (`rand(256)`). C'est une **API placeholder**. La vraie implémentation PQ+AES est dans `harness/kyber_crypto.nim` (nécessite `-d:useKyber`).

---


## 19. Skills

### `src/skills/skill_manager.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `SkillManager*`
- **Procs** :
  - `newSkillManager(skillsPath): SkillManager`
  - `loadSkills(skillsManager)` — scan répertoire, cache skills
  - `getSkill(skillsManager, name): string`
  - `listSkills(skillsManager): seq[string]`
- **Notes** : `Eve.nim` passe `"/home/quentin/Library/Skills"` en dur. Le manager lit des fichiers `.nim` ou `.json` de skills.

---


## 20. Swarm

### `src/swarm/actor.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `SwarmActor*` — agent, bus, inboxTopics, outboxTopic
- **Procs** :
  - `newSwarmActor(agent, bus, inboxTopics, outboxTopic): SwarmActor`
  - `start(actor)` — abonne l'agent au bus, lance `run(prompt)` en async sur chaque message reçu

### `src/swarm/bus.nim`
- **Statut** : ✅ Stable
- **Types** :
  - `SwarmMessage*` — topic, sender, content, metadata
  - `MessageHandler*` = proc(msg: SwarmMessage): Future[void] {.closure.}
  - `EventBus*` — subs: Table[string, seq[MessageHandler]]
- **Procs** :
  - `newEventBus(): EventBus`
  - `subscribe(bus, topic, handler)` / `unsubscribe(bus, topic, handler)`
  - `publish(bus, topic, sender, content, metadata)` — fire-and-forget via `asyncCheck`

### `src/swarm/human_in_the_loop.nim`
- **Statut** : ✅ Stable
- **Types** : `HITLManager*`, `ApprovalRequest*`
- **Procs** :
  - `newHITLManager()`
  - `requestApproval(manager, agentId, action, details): Future[bool]`
- **Notes** : Gestionnaire de validation asynchrone (HITL). Permet d'interrompre l'autonomie du Swarm pour requérir l'autorisation humaine.

### `src/swarm/invocation.nim`
- **Statut** : ✅ Stable
- **Types** : `InvocationContext*`, `InvocationResult*`
- **Procs** :
  - `newInvocationContext(callerId, targetId, task)`
  - `executeInvocation(ctx): Future[InvocationResult]`
- **Notes** : Matérialise un appel direct ou un transfert de tâche entre deux agents du Swarm avec timeouts.

### `src/swarm/memory_bridge.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `MemoryTier*` — mtEphemeral, mtSession, mtPersistent, mtGlobal
  - `MemoryScope*`, `MemoryEntry*`, `MemoryBridge*`
- **Procs** :
  - `newMemoryBridge(persistentPath, globalRights): MemoryBridge`
  - `generateMemoryId(): string`
  - `store(bridge, content, ownerId, topic, tier, ttlSeconds, sharedWith, minRights): string`
  - `retrieve(bridge, query, requesterId, rights, limit)`
  - `getByOwner(bridge, ownerId)` / `getByTopic(bridge, topic)`
  - `savePersistent(bridge)` / `loadPersistent(bridge)`

---

### `src/swarm/modes.nim`
- **Statut** : ✅ Stable
- **Types** : `SwarmMode*` (smHierarchical, smDecentralized, smHybrid, smMarket)
- **Notes** : Définit les différentes topologies d'organisation du Swarm (hiérarchique type PDG-employés, décentralisé, enchères).

### `src/swarm/node.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `NodeState*` — nsOffline, nsStarting, nsReady, nsBusy, nsDegraded, nsStopped
  - `NodeCapability*`, `NeighborInfo*`, `SwarmNode*`
  - `GossipKind*`, `GossipMessage*`
- **Procs** :
  - `newSwarmNode(agent, bus, capabilities, inboxTopics, outboxTopic): SwarmNode`
  - `startNode(node)`, `stopNode(node)`, `processMessage(node, msg)`
  - `sendGossip(node, kind, payload)`, `handleGossip(node, msg)`
  - `updateNeighbor(node, nodeId, info)`, `removeNeighbor(node, nodeId)`
  - `getNodeStatus(node): JsonNode`

### `src/swarm/orchestrator.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `OrchestratorConfig*`, `StrategyKind*`, `TaskQueueItem*`, `Orchestrator*`, `OrchestratorStats*`
- **Procs** :
  - `defaultOrchestratorConfig(): OrchestratorConfig`
  - `newOrchestrator(config): Orchestrator`
  - `enqueueTask(orch, prompt, requiredRole, priority, timeoutMs): string`
  - `processQueue(orch)` — attente active (`sleepAsync(100)`)
  - `spawnAgentForTask(orch, task): SubAgent`
  - `getHealthStatus(orch): JsonNode` / `getSwarmSummary(orch): JsonNode`
- **Notes** : Polling actif inefficace. `globalOrchestrator` utilisé par `swarm_tools.nim`.

### `src/swarm/rights.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `Permission*` — pRead, pWrite, pExec, pDelegate, pNetwork, pFileSystem, pMemoryAll, pPrivileged
  - `RoleTier*` — TierWorker, TierSpecialist, TierLead, TierOrchestrator
  - `RightsProfile*` — name, tier, allowedTools, deniedTools, allowedPaths, deniedPaths, maxConcurrentTasks, canDelegateTo, permissions
- **Procs** :
  - `defaultWorkerRights(): RightsProfile`
  - `defaultSpecialistRights(): RightsProfile`
  - `defaultOrchestratorRights(): RightsProfile`
  - `canUseTool(rights, toolName): bool`
  - `canAccessPath(rights, path): bool`
  - `canDelegateTo(rights, roleName): bool`

### `src/swarm/role_prompts.nim`
- **Statut** : ✅ Stable
- **Procs** : `getRolePrompt(role: string): string`
- **Notes** : Registre centralisé des system prompts spécialisés pour les rôles standards ("Coder", "Reviewer", etc.).

### `src/swarm/subagent.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `SubAgentStatus*`, `ProviderConfig*`, `SubAgentConfig*`, `SubAgent*`
- **Procs** :
  - `defaultSubAgentConfig(): SubAgentConfig`
  - `newSubAgent(name, config, rights): SubAgent`
  - `assignTask(subagent, task)`
  - `executeTask(subagent): Future[string]`
  - `getOutput(subagent): string`
  - `heartbeat(subagent): Future[bool]`
- **Notes** : `ProviderConfig` encapsule URL/modèle/clé mais `newSubAgent` ne l'utilise pas pour instancier un vrai provider.

### `src/swarm/swarm.nim`
- **Statut** : ✅ Stable
- **Note** : Façade exportant `subagent`, `orchestrator`, `invocation`, `rights`, `memory_bridge`, `swarm_tools`, `prompts`.

### `src/swarm/swarm_tools.nim`
- **Statut** : 🟡 Alpha
- **Macros** :
  - `delegateTask(role, objective): Future[ToolResult]`
  - `listSubagents(): Future[ToolResult]`
  - `sendMessage(targetAgentId, message, topic): Future[ToolResult]`
  - `requestDelegation(fromAgentId, toRole, task): Future[ToolResult]`
  - `getSwarmStatus(): Future[ToolResult]`
- **Notes** : Dépend de `globalOrchestrator` (var globale). Retourne un `ToolResult` avec `tsError` si nil.


## 21. Tools

### `src/tools/builtin.nim`
- **Statut** : ✅ Stable
- **Note** : Façade exportant la majorité des outils intégrés (`echo`, `calculator`, `time`, `workspace`, `web_search`, `ocr`, `computer_control`, `browser_automation`, `doc_reader`, `gmail`, `obsidian`, `voice`, `audio`, `shell`, `sql`, `mcp_connector`, `mission_tool`, `companion_tool`, `neuroa_tool`).

### `src/tools/builtin/.ipynb_checkpoints/echo-checkpoint.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `echoTool(): void`

### `src/tools/builtin/.ipynb_checkpoints/time-checkpoint.nim`
- **Statut** : 🟡 Alpha

### `src/tools/builtin/audio.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `speakTool(): void`

### `src/tools/builtin/browser_automation.nim`
- **Statut** : 🟡 Alpha
- **Macro** : `llmTool`
- **Outils** : `browser_open`, `browser_navigate`, `browser_zoom`
- **Notes** : OS shortcuts (Ctrl+L). Dépend de xdotool et du focus système.

### `src/tools/builtin/calculator.nim`
- **Statut** : ✅ Stable
- **Macro** : `llmTool` → `calculator(expression): Future[ToolResult]`
- **Notes** : Parse manuellement l'expression (gauche-droite, pas de PEMDOS). Sécurité : rejette caractères non autorisés.

### `src/tools/builtin/companion_tool.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `ensureCompanionInit(): void`
  - `okJson(id: int64, status: string): string`
  - `errJson(msg: string): string`
  - `toolAnalyzeCommunication(args: JsonNode): Future[ToolResult]`
  - `toolGenerateDrafts(args: JsonNode): Future[ToolResult]`
  - `toolAddJournalEntry(args: JsonNode): Future[ToolResult]`
  - `toolGetJournalStats(args: JsonNode): Future[ToolResult]`
  - `toolSearchJournal(args: JsonNode): Future[ToolResult]`
  - `toolAddReminder(args: JsonNode): Future[ToolResult]`
  - `toolListReminders(args: JsonNode): Future[ToolResult]`
  - `toolAnalyzeWithContext(args: JsonNode): Future[ToolResult]`
  - `toolListContexts(args: JsonNode): Future[ToolResult]`
  - `toolGetSkillOptions(args: JsonNode): Future[ToolResult]`
  - `registerCompanionTools(): void`

### `src/tools/builtin/computer_control.nim`
- **Statut** : 🟡 Alpha
- **Vars** : `stealthMode`* (global bool)
- **Macros/Procs** :
  - `enable_stealth(), disable_stealth()`
  - `mouse_click(x, y), keyboard_type(text), keyboard_key(key), mouse_scroll(direction, amount)`
  - `take_screenshot(path), get_mouse_position(), mouse_drag(startX, startY, endX, endY)`
  - `window_focus(title), click_text_on_screen(text), scrape_screen_text()`
- **Notes** : Nécessite `xdotool`, `scrot`, `tesseract`. Chemins screenshots en dur (`/tmp/eve_vision.png`). Pas de vérification binaires.

### `src/tools/builtin/doc_reader.nim`
- **Statut** : ✅ Stable
- **Macro** : `llmTool` → `readAnyDocument(path)`
- **Notes** : Utilise `pandoc` sous le capot pour convertir PDF, DOCX en Markdown.

### `src/tools/builtin/echo.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `echoTool(): void`

### `src/tools/builtin/gmail.nim`
- **Statut** : 🟡 Alpha
- **Macro** : `llmTool`
- **Outils** : `gmailReadInbox`, `gmailReadMessage`, `gmailSend`, `gmailCreateDraft`
- **Notes** : Repose sur un pont Python (`gmail_bridge.py`) utilisant le SDK Google. Authentification OAuth2 requise.

### `src/tools/builtin/mcp_connector.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `mcpConnectorTool(): void`

### `src/tools/builtin/mission_tool.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `registerMissionTools(): void`

### `src/tools/builtin/neuroa_tool.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `ensureNeuroaInit(): void`
  - `toolDecodeLiteral(args: JsonNode): Future[ToolResult]`
  - `toolEvaluateHypotheses(args: JsonNode): Future[ToolResult]`
  - `toolReadReception(args: JsonNode): Future[ToolResult]`
  - `toolSynthesizeOptions(args: JsonNode): Future[ToolResult]`
  - `toolNeuroaPipeline(args: JsonNode): Future[ToolResult]`
  - `toolAnalyzeWithContext(args: JsonNode): Future[ToolResult]`
  - `toolListContexts(args: JsonNode): Future[ToolResult]`
  - `toolGetSkillOptions(args: JsonNode): Future[ToolResult]`
  - `registerNeuroaTools(): void`

### `src/tools/builtin/obsidian.nim`
- **Statut** : ✅ Stable
- **Macro** : `llmTool` → `obsidianSaveNote(title, content)`
- **Notes** : Sauvegarde des fichiers .md dans un vault local (chemin dur ou config).

### `src/tools/builtin/ocr.nim`
- **Statut** : 🟡 Alpha
- **Macro** : `llmTool` → `run_ocr(imagePath): Future[ToolResult]`
- **Notes** : Appelle `tesseract` via `execCmdEx`. Pas de vérification préalable de l'existence du binaire.

### `src/tools/builtin/shell.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `workspaceShellTool(): void`

### `src/tools/builtin/sql.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `workspaceSqlTool(): void`

### `src/tools/builtin/time.nim`
- **Statut** : ✅ Stable
- **Macro** : `llmTool` → `timeNow(format: string = "ISO8601"): Future[ToolResult]`
- **Formats** : ISO8601, RFC2822, Unix, Date, Time.

### `src/tools/builtin/voice.nim`
- **Statut** : 🟡 Alpha
- **Macro** : `llmTool`
- **Outils** : `captureVoice` (OpenAI Whisper local), `tts` (TTS local).
- **Notes** : Dépend d'outils systèmes comme `whisper.cpp` ou `festival`/`espeak`.

### Autres Outils Expérimentaux
- `shell.nim` : Exécution de commandes bash (Très dangereux).
- `sql.nim` : Requêtes SQL sur bases SQLite.
- `mcp_connector.nim` : Client Model Context Protocol.
- `mission_tool.nim` : Décomposition de tâches et génération de subagents.
- `neuroa_tool.nim`, `companion_tool.nim` : Spécifiques à des exemples ou agents virtuels.

---

### `src/tools/builtin/web_search.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `searchWeb(query, maxResults): Future[ToolResult]` — DuckDuckGo HTML scraping
  - `fetchWebPage(url, maxChars): Future[ToolResult]` — fetch + HTML→text
- **Helpers** : `pickUserAgent()`, `createAntiBotClient()`, `sleepRandom(msMin, msMax)`
- **Notes** : Dépend de `std/htmlparser`. Pas de JS/SPA. Rate limits manuelles.

### `src/tools/builtin/workspace.nim`
- **Statut** : ✅ Stable
- **Types** :
  - `WorkspaceConfig*` — root, maxReadBytes, maxWriteBytes, allowOverwrite, allowHidden, maxDepth, maxFiles
- **Procs** :
  - `validateWorkspacePath(config, path): (bool, string)` — vérifie absolu, `..`, hidden, escape root
  - `workspaceList(path, includeHidden): Future[ToolResult]` — liste fichiers (JSON)
  - `workspaceRead(filePath, maxBytes): Future[ToolResult]` — lecture safe
  - `workspaceWrite(filePath, content, allowOverwrite): Future[ToolResult]` — écriture safe
  - `workspacePatchTool(filePath, searchContent, replaceContent)` — patch chirurgical avec `.bak`
  - `workspaceRemove`, `workspaceMove`, `workspaceCopy`, `workspaceChmod` — DANGEROUS, requièrent confirmation
  - `workspaceSearchFile(filePath, query)` — comme grep
  - `workspaceFindFile(pattern)` — comme find
  - `workspaceAppend(filePath, content)` — comme shell >>
  - `workspaceDownload(url, destPath)` — DANGEROUS, téléchargement web
  - `workspaceReadLines(filePath, startLine, endLine)` — pagination
- **Notes** : Sandbox par `getCurrentDir() / "workspace"`. Actions dangereuses protégées par `tpDangerous` (HITL).

### `src/tools/macros.nim`
- **Statut** : 🟡 Alpha
- **Macro** :
  - `agentTool(desc, procDef)` — alternative à `llmTool`, génère `buildTool_<name>()`. Même mapping de types basique.
- **Notes** : Code similaire à `llmTool`. Double implémentation — possible consolidation future.

### `src/tools/mcp_client.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `McpMessage*`
  - `McpClient*`
- **Procs** :
  - `mcpStdoutReaderThread(args: tuple[p: Process, chan: ptr Channel[McpMessage]]): void`
  - `mcpStderrReaderThread(args: tuple[p: Process, chan: ptr Channel[McpMessage]]): void`
  - `newMcpClient(): void`
  - `pollMcp(): void`
  - `sendRequest(): void`
  - `initialize(): void`
  - `registerMcpTools(): void`

### `src/tools/permissions.nim`
- **Statut** : ✅ Stable
- **Types** :
  - `ToolPermission*` — tpSafe, tpDangerous, tpRequiresConfirmation, tpWorkspaceOnly, tpNoNetwork, tpReadOnly, tpWriteOnly
  - `ToolPermissions*` = set[ToolPermission]
- **Procs** :
  - `toJson(perms): JsonNode`
  - `defaultSafePermissions(): ToolPermissions`
  - `defaultWritePermissions(): ToolPermissions`
  - `isDangerous(perms): bool`
  - `requiresConfirmation(perms): bool`
  - `isWorkspaceOnly(perms): bool`

### `src/tools/registry.nim`
- **Statut** : ✅ Stable
- **Types** :
  - `Tool*` — name, description, schema, permissions, action
  - `ToolRegistry*` — Table[string, Tool]
  - `ToolAction*` — proc(args: JsonNode): Future[ToolResult] {.closure.}
- **Procs** :
  - `newToolRegistry(): ToolRegistry`
  - `register(registry, tool)`
  - `getToolsSchema(registry): JsonNode`
  - `callTool(registry, name, argsStr): Future[ToolResult]`
- **Macros** :
  - `llmTool(description, procDef)` — transforme une proc Nim en `Tool` avec JSON Schema auto-généré. Gère `int`, `float`, `bool`, `string`, `seq`, `JsonNode`.
- **Notes** : Macro très puissante mais complexe. Types complexes (enum, tuple, object) mappés vers `string`.


## 22. Ui

### `src/ui/human_interface.nim`
- **Statut** : ❌ Stub
- **Note** : Boucle CLI basique. Non connectée au cycle ReAct ni au harnais.

---


## 23. Utils

### `src/utils/async_compat.nim`
- **Statut** : ✅ Stable
- **Note** : Abstraction asyncdispatch ↔ Chronos. Compile avec `std/asyncdispatch` par défaut, ou `chronos` si `-d:useChronos`.
- **Exports** : `Future`, `async`, `await`, `asyncdispatch` / `chronos`
- **Types** :
  - `NetworkError*` (object of CatchableError)
- **Procs** :
  - `raiseNetworkError(msg)`

### `src/utils/daemon.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `daemonize(): void`

### `src/utils/error_handling.nim`
- **Statut** : 🟡 Alpha

### `src/utils/http_compat.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `HttpCompatClient*`, `HttpCompatResponse*` — code, body, is2xx
- **Procs** :
  - `newHttpCompatClient(defaultHeaders): HttpCompatClient`
  - `close(client)`
  - `get(client, url, headers): Future[HttpCompatResponse]`
  - `post(client, url, body, headers): Future[HttpCompatResponse]`
- **Notes** : Deux implémentations selon `-d:useChronos`. Chronos path utilise `HttpSessionRef` + casts bruts (byte↔string).

---

### `src/utils/json_compat.nim`
- **Statut** : ✅ Stable
- **Note** : `std/json` universal. `jsony` helpers optionnels sous `-d:useJsony`.
- **Exports** : `JsonNode`, `parseJson`, `%*`, `pretty`
- **Procs** (si `useJsony`) :
  - `jsonySerialize[T](v): string`
  - `jsonyDeserialize[T](s, typedesc[T]): T`
- **Types** :
  - `JsonError*` (object of CatchableError)
- **Procs** :
  - `raiseJsonError(msg)`

### `src/utils/logger.nim`
- **Statut** : 🟡 Alpha

### `src/utils/server_compat.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `ServerCompat*`

### `src/utils/token_counter.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `CountMethod*`
  - `CountResult*`
  - `TokenCounter*`
- **Procs** :
  - `count(): void`
  - `count(): void`
  - `newHeuristicTokenCounter(): void`
  - `count(): void`
  - `newProviderTokenCounter(): void`
  - `countBatch(): void`
  - `totalTokens(): void`


## 24. Validation

### `src/validation/json_schema.nim`
- **Statut** : ✅ Stable
- **Procs** :
  - `validateJsonSchema(node, schema): (bool, string)` — validation basique JSON Schema (type, required, properties)
- **Notes** : Sous-ensemble suffisant pour la validation des arguments d'outils.

---

### `src/validation/tool_call_schema.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `validateToolCallArgs(): void`


## 25. Web

### `src/web/site/semantic-pointer/admin_setup.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `showHelp(): void`
  - `doCreateAdmin(dbPath, username, password, role: string): void`

### `src/web/site/semantic-pointer/auth.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `makeToken(): void`
  - `parseToken(): void`
  - `extractToken(): void`
  - `requireAuth(): void`
  - `requireAdmin(): void`

### `src/web/site/semantic-pointer/server.nim`
- **Statut** : 🟡 Alpha
- **Procs** :
  - `newSiteState(): SiteState`
  - `xmlEncode(): void`
  - `renderMarkdown(src: string): string`
  - `collectMdFiles(dir: string): seq[string]`
  - `buildSidebar(): string`
  - `wrapHtml(title, body, sidebar: string): string`
  - `serveWikiPage(path, wikiFile: string): Future[string]`
  - `proxyToGateway(path: string; body: string): Future[string]`
  - `proxyToIde(req: Request; path: string): Future[tuple[code`
  - `serveAsset(path: string): Future[string]`
  - `jsonError(msg: string): string`
  - `jsonSuccess(data: JsonNode): string`
  - `handleExecutionRun(code, language: string): JsonNode`
  - `handleNotebooksList(state: SiteState; authToken: string): string`
  - `handleNotebookCreate(state: SiteState; authToken, body: string): string`
  - `handleNotebookUpdate(state: SiteState; authToken: string; notebookId: int; body: string): string`
  - `handleNotebookDelete(state: SiteState; authToken: string; notebookId: int): string`
  - `handleNotebookGet(state: SiteState; authToken: string; notebookId: int): string`
  - `handleCompanionContexts(lib: SkillLibrary): string`
  - `handleCompanionAnalyze(lib: SkillLibrary; body: string): string`
  - `handleCompanionDraft(body: string): string`
  - `handleCompanionJournalCreate(state: SiteState; authToken, body: string): string`
  - `handleCompanionJournalList(state: SiteState; authToken: string): string`
  - `handleCompanionJournalDelete(state: SiteState; authToken: string; entryId: int): string`
  - `handleMindMapsList(state: SiteState; authToken: string): string`
  - `handleMindMapCreate(state: SiteState; authToken, body: string): string`
  - `handleMindMapGet(state: SiteState; authToken: string; mapId: int): string`
  - `handleMindMapUpdate(state: SiteState; authToken: string; mapId: int; body: string): string`
  - `handleMindMapDelete(state: SiteState; authToken: string; mapId: int): string`
  - `handleWorkspacesList(state: SiteState; authToken: string): string`
  - `handleWorkspaceCreate(state: SiteState; authToken, body: string): string`
  - `handleWorkspaceGet(state: SiteState; authToken: string; wsId: int): string`
  - `handleWorkspaceDelete(state: SiteState; authToken: string; wsId: int): string`
  - `handleWorkspaceAddMember(state: SiteState; authToken: string; wsId: int; body: string): string`
  - `handlePagesList(state: SiteState; authToken: string; wsId: int): string`
  - `handlePageCreate(state: SiteState; authToken: string; wsId: int; body: string): string`
  - `handlePageGet(state: SiteState; authToken: string; pageId: int): string`
  - `handlePageUpdate(state: SiteState; authToken: string; pageId: int; body: string): string`
  - `handlePageDelete(state: SiteState; authToken: string; pageId: int): string`
  - `handleAuthRegister(state: SiteState; body: string): string`
  - `handleAuthLogin(state: SiteState; body: string): string`
  - `handleAuthMe(state: SiteState; authHeader: string): string`
  - `handleAdminUsers(state: SiteState; authHeader: string): string`
  - `handleAdminStats(state: SiteState; authHeader: string): string`
  - `handlePendingUsers(state: SiteState; authHeader: string): string`
  - `handleApproveUser(state: SiteState; authHeader, body: string): string`
  - `handleInviteCreate(state: SiteState; authHeader, body: string): string`
  - `handleInviteList(state: SiteState; authHeader: string): string`
  - `handleAgentsList(state: SiteState; authHeader: string): string`
  - `missionToJson(m: Mission): JsonNode`
  - `handleMissionsList(state: SiteState; authHeader: string): string`
  - `handleMissionsCreate(state: SiteState; authHeader, body: string): string`
  - `handleMissionsCreateFromTemplate(state: SiteState; authHeader, body: string): string`
  - `handleMissionsPause(state: SiteState; authHeader: string; missionId: int): string`
  - `handleMissionsResume(state: SiteState; authHeader: string; missionId: int): string`
  - `handleMissionsRetry(state: SiteState; authHeader: string; missionId: int): string`
  - `handleMissionsRemove(state: SiteState; authHeader: string; missionId: int): string`
  - `handleBuilderList(state: SiteState; authHeader: string): string`
  - `handleBuilderCreate(state: SiteState; authHeader, body: string): string`
  - `handleBuilderCompile(state: SiteState; authHeader, body: string): string`
  - `handlePageShareCreate(state: SiteState; authToken: string; pageId: int; body: string): string`
  - `handlePageShareList(state: SiteState; authToken: string; pageId: int): string`
  - `handlePageShareDelete(state: SiteState; authToken: string; shareId: int): string`
  - `handleWorkspaceRemoveMember(state: SiteState; authToken: string; wsId: int; body: string): string`
  - `handleWorkspaceUpdateMemberRole(state: SiteState; authToken: string; wsId: int; body: string): string`
  - `startSite(): void`

### `src/web/site/semantic-pointer/spdb.nim`
- **Statut** : 🟡 Alpha
- **Types** :
  - `User*`
  - `Invite*`
  - `Agent*`
  - `Mission*`
  - `BuilderConfig*`
  - `Session*`
  - `Notebook*`
  - `JournalEntry*`
  - `MindMap*`
  - `Workspace*`
  - `WorkspaceMember*`
  - `Page*`
  - `PageShare*`
- **Procs** :
  - `initDb(): void`
  - `hashPassword(): void`
  - `verifyPassword(): void`
  - `registerUser(): void`
  - `setUserStatus(): void`
  - `listPendingUsers(): void`
  - `listAllUsers(): void`
  - `getUserByName(): void`
  - `verifyUser(): void`
  - `createSession(): void`
  - `verifySession(): void`
  - `deleteSession(): void`
  - `cleanupExpiredSessions(): void`
  - `createInvite(): void`
  - `getInviteByToken(): void`
  - `listInvites(): void`
  - `markInviteUsed(): void`
  - `countUsers(): void`
  - `countSessions(): void`
  - `createAgent(): void`
  - `listAgents(): void`
  - `getAgentById(): void`
  - `updateAgentStatus(): void`
  - `createMission(): void`
  - `createMissionFromTemplate(): void`
  - `listMissions(): void`
  - `getMissionById(): void`
  - `updateMissionStatus(): void`
  - `updateMissionPaused(): void`
  - `updateMissionHistory(): void`
  - `deleteMission(): void`
  - `createBuilderConfig(): void`
  - `listBuilderConfigs(): void`
  - `getBuilderConfig(): void`
  - `updateBuilderConfig(): void`
  - `initNotebooksTable(): void`
  - `createNotebook(): void`
  - `listNotebooks(): void`
  - `getNotebookById(): void`
  - `updateNotebook(): void`
  - `deleteNotebook(): void`
  - `initJournalTable(): void`
  - `createJournalEntry(): void`
  - `listJournalEntries(): void`
  - `getJournalEntryById(): void`
  - `deleteJournalEntry(): void`
  - `initMindMapsTable(): void`
  - `createMindMap(): void`
  - `listMindMaps(): void`
  - `getMindMapById(): void`
  - `updateMindMap(): void`
  - `deleteMindMap(): void`
  - `initWorkspacesTable(): void`
  - `createWorkspace(): void`
  - `listWorkspaces(): void`
  - `getWorkspaceById(): void`
  - `updateWorkspace(): void`
  - `deleteWorkspace(): void`
  - `addWorkspaceMember(): void`
  - `listWorkspaceMembers(): void`
  - `removeWorkspaceMember(): void`
  - `createPage(): void`
  - `listPages(): void`
  - `getPageById(): void`
  - `updatePage(): void`
  - `deletePage(): void`
  - `createPageShare(): void`
  - `getPageShareByToken(): void`
  - `listPageShares(): void`
  - `deletePageShare(): void`
  - `getUserWorkspaceRole(): void`
  - `canWritePage(): void`
  - `canReadPage(): void`

---

## Annexe : Fichiers exclus de cette référence

