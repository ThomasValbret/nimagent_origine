##
## Harness / Agent Bridge — Secure Cognitive Integration
## =======================================================
##
## Règle absolue : le harnais ne désactive JAMAIS la sécurité du SDK.
## Le harnais s'empile au-dessus du SDK, pas dedans.
##
## Architecture :
##   - Compilation conditionnelle : deep (withHarness) / light (default)
##   - Hooks enrichis (mutables) pour injection sémantique et mutation résultats
##   - Sécurité en couches : SDK → Harness → Cognitive → HITL
##   - Persistance M5/M6/M16 à la fin de chaque cycle
##

import std/[asyncdispatch, json, times, os, strutils, tables, options]
import ../agent
import ./harness_types
import ../core/security
import ../reflexive/security_check
import ./m16_semantic_pointers
import ./episodic_memory
import ../memory/semantic
import ./action_validator
import ./safety_invariants
import ./hard_stop
import ./telemetry

when defined(withHarness):
  import ./cognitive_cycle as contextual_safety_runtime
  import ./m5_continuous as deep_m5
  import ./m3_policy_competition
else:
  import ./orchestrator as light_harness

type
  AgentHarness* = ref object
    ## Contexte complet du harnais pour un Agent
    when defined(withHarness):
      orchestrator*: contextual_safety_runtime.HarnessOrchestrator
    else:
      orchestrator*: light_harness.HarnessOrchestrator

    m16*: SemanticPointerM16
    m6_episodic*: EpisodicHarnessMemory
    semantic*: SemanticMemory
    telemetrySys*: TelemetrySystem
    pending_action*: Action  ## Dernière action générée par le cycle M1-M7

# ═══════════════════════════════════════════════════════════════════════════════
# CONSTRUCTEUR
# ═══════════════════════════════════════════════════════════════════════════════

proc initAgentHarness*(agentName: string = "default"): AgentHarness =
  ## Initialise le contexte complet : M1-M7, M16 (SPA) et M6 (Episodic)
  result = AgentHarness()
  when defined(withHarness):
    result.orchestrator = contextual_safety_runtime.initHarnessOrchestrator()
  else:
    result.orchestrator = light_harness.newHarnessOrchestrator(agentName)
  result.m16 = initSemanticPointerM16()
  result.m6_episodic = newEpisodicHarnessMemory()
  result.semantic = newSemanticMemory()
  result.telemetrySys = initTelemetrySystem()

  let harnessFile = agentName & "_harness_weights.json"
  when defined(withHarness):
    if fileExists(harnessFile):
      result.orchestrator.m5_learning = deep_m5.loadContinuousM5(harnessFile)
      echo "[HARNESS] 🧠 Poids cognitifs M5 chargés pour ", agentName

  let m6File = agentName & "_m6_episodic.json"
  if fileExists(m6File):
    result.m6_episodic = loadMemory(m6File)
    echo "[HARNESS] 📓 Mémoire épisodique M6 chargée pour ", agentName

  let m16File = agentName & "_m16_symbols.json"
  if fileExists(m16File):
    result.m16.loadSymbols(m16File)
    echo "[HARNESS] 🌌 Espace vectoriel M16 chargé pour ", agentName

  let semFile = agentName & "_semantic_graph.json"
  if fileExists(semFile):
    result.semantic.loadFromDisk(semFile)
    echo "[HARNESS] 🕸️ Graphe de connaissances Sémantique chargé pour ", agentName

# ═══════════════════════════════════════════════════════════════════════════════
# INSTALLATION DU HARNAIS SUR UN AGENT
# ═══════════════════════════════════════════════════════════════════════════════

proc enableHarness*(agent: Agent, harnessCtx: AgentHarness = nil): AgentHarness {.discardable.} =
  ## Installe le harnais cognitif sur l'Agent.
  ## Les hooks existants sont chaînés (pas écrasés).
  let ctx = if harnessCtx != nil: harnessCtx else: initAgentHarness(agent.name)

  # Sauvegarde des anciens hooks pour chaînage
  let oldBeforeInferenceEnriched = agent.hooks.beforeInferenceEnriched
  let oldOnCycleEnd = agent.hooks.onCycleEnd
  let oldBeforeTool = agent.hooks.beforeToolCall
  let oldAfterToolCallEnriched = agent.hooks.afterToolCallEnriched
  let oldAfterInferenceEnriched = agent.hooks.afterInferenceEnriched

  # ---------------------------------------------------------------------------
  # Hook enrichi AVANT inférence : injection sémantique + cycle M1-M7
  # ---------------------------------------------------------------------------
  agent.hooks.beforeInferenceEnriched = proc(a: Agent,
      messages: seq[Message]): Future[seq[Message]] {.async.} =
    var enriched = messages

    # Trouver le dernier message utilisateur
    var lastUserIdx = -1
    for i in countdown(messages.len - 1, 0):
      if messages[i].role == User:
        lastUserIdx = i
        break

    if lastUserIdx >= 0:
      let lastMsg = messages[lastUserIdx].content

      # -- INJECTION SÉMANTIQUE ÉLÉGANTE --
      var obsPayload = %*{"text": lastMsg}
      var activeConceptIds: seq[string] = @[]
      let lowerMsg = lastMsg.toLowerAscii()
      for id, c in ctx.semantic.concepts:
        if c.label.toLowerAscii() in lowerMsg:
          activeConceptIds.add(id)
          discard ctx.semantic.spreadActivation(id, maxDepth = 2)

      if activeConceptIds.len > 0:
        let semContext = ctx.semantic.toContext(activeConceptIds)
        obsPayload["semantic_associations"] = %semContext
        # Injection dans le contexte LLM sous forme de message système temporaire
        let injection = Message(role: System,
            content: "[SEMANTIC CONTEXT]\n" & semContext)
        enriched = messages[0 ..< lastUserIdx] & @[injection] &
            messages[lastUserIdx .. ^1]
        echo "\n[HARNESS] 🕸️ Graphe Sémantique activé : ", activeConceptIds.len,
            " concept(s) reconnu(s)."

      # -- CYCLE COGNITIF M1-M7 --
      var obs = initObservation(otPerceptual, "llm_context", obsPayload)
      obs.salience = 1.0

      when defined(withHarness):
        var policies = @[
          initPolicy(ptThink, "llm_inference"),
          initPolicy(ptAct, "tool_call"),
          initPolicy(ptPlan, "long_horizon_plan")
        ]
        let (action, shouldContinue) = ctx.orchestrator.executeCycle(obs, policies)
        ctx.pending_action = action
        
        if ctx.telemetrySys != nil and ctx.orchestrator.cycle_history.len > 0:
          let c = ctx.orchestrator.cycle_history[^1]
          telemetryRecordCycle(ctx.telemetrySys, c.cycle_num, c.duration, c.state_vars, c.routing_weights, c.selected_policy, c.prediction_error, action.stopped)

        if not shouldContinue:
          echo "\n[HARNESS] 🛑 Inférence bloquée par M4 (Hard Stop)."
          ctx.m6_episodic.logEpisode(SecurityViolation,
              "Inférence bloquée par sécurité/contexte.", false)
          return @[]

        # Décision de mode autonome (deep)
        let prevMode = ctx.orchestrator.current_mode
        let vars = ctx.orchestrator.current_vars
        if vars.v4_threat_imminent and ctx.orchestrator.m3_gate.security_context.activeLayers != {}:
          ctx.orchestrator.current_mode = hmAutonomous
        elif vars.v3_fatigue_level > 0.8:
          ctx.orchestrator.current_mode = hmAutonomous
        elif vars.v2_arousal < 0.3 and vars.v5_urgency < 0.2:
          ctx.orchestrator.current_mode = hmObserveOnly
        elif vars.v1_precision < 0.3 and ctx.orchestrator.autonomous_success_count < 3:
          ctx.orchestrator.current_mode = hmLLMOnly
        else:
          ctx.orchestrator.current_mode = hmMixed

        if ctx.orchestrator.current_mode != prevMode:
          ctx.orchestrator.mode_history.add(prevMode)
          echo "\n[HARNESS] 🔄 Mode cognitif : ", $prevMode, " → ", $ctx.orchestrator.current_mode

        # -- INJECTION ÉTAT INTERNE (Intéroception) --
        # Permet au modèle d'ajuster son propre maxOutputTokens et son style
        let stateVarsStr = """
[ETAT COGNITIF INTERNE (V1-V5)]
- V1 (Precision/Confidence) : $1
- V2 (Arousal/Vigilance)    : $2
- V3 (Fatigue/Cost)         : $3
- V4 (Stress Level)         : $4
- V5 (Urgency/Pressure)     : $5

*Instruction* : Vous ressentez ces variables. Si V3 (Fatigue) est élevé (> 0.7), raccourcissez vos réponses drastiquement ou ajustez la verbosité via votre provider (max_tokens). Si V4 (Stress) est élevé, soyez direct et sûr.
""" % [
          $vars.v1_precision,
          $vars.v2_arousal,
          $vars.v3_fatigue_level,
          $vars.v4_stress_level,
          $vars.v5_urgency
        ]

        if enriched.len > 0 and enriched[0].role == System:
          enriched[0].content &= "\n\n" & stateVarsStr
        elif enriched.len > 0:
          let intMessage = Message(role: System, content: stateVarsStr)
          enriched.insert(intMessage, 0)
      else:
        let (expertAction, stopResult) = ctx.orchestrator.executeCycle(obs)
        ctx.pending_action = initAction("light_action", ptAct, newJObject())
        ctx.pending_action.stopped = stopResult.should_stop
        if stopResult.should_stop:
          echo "\n[HARNESS] 🛑 Inférence bloquée par M4 (Hard Stop)."
          ctx.m6_episodic.logEpisode(SecurityViolation,
              "Inférence bloquée par sécurité/contexte.", false)
          return @[]

        # Décision de mode (light — limité)
        let prevMode = ctx.orchestrator.current_mode
        let vars = ctx.orchestrator.vars
        if vars.v2_arousal < 0.3 and vars.v5_urgency < 0.2:
          ctx.orchestrator.current_mode = hmObserveOnly
        else:
          ctx.orchestrator.current_mode = hmMixed

        if ctx.orchestrator.current_mode != prevMode:
          ctx.orchestrator.mode_history.add(prevMode)
          echo "\n[HARNESS] 🔄 Mode cognitif : ", $prevMode, " → ", $ctx.orchestrator.current_mode

    # Chaînage avec l'ancien hook enrichi
    if oldBeforeInferenceEnriched != nil:
      enriched = await oldBeforeInferenceEnriched(a, enriched)

    return enriched

  # ---------------------------------------------------------------------------
  # Hook enrichi APRÈS inférence : annotation cognitive possible
  # ---------------------------------------------------------------------------
  agent.hooks.afterInferenceEnriched = proc(a: Agent,
      response: ref Message): Future[void] {.async.} =
    # Le harnais peut réécrire toolCalls ou contenu selon V1-V5
    # TODO: implémenter réécriture conditionnelle si V1 faible
    if oldAfterInferenceEnriched != nil:
      await oldAfterInferenceEnriched(a, response)

  # ---------------------------------------------------------------------------
  # Hook de SÉCURITÉ COGNITIVE avant tool call (layered security)
  # ---------------------------------------------------------------------------
  agent.hooks.beforeToolCall = proc(a: Agent, toolName: string,
      args: JsonNode): Future[bool] {.async.} =

    # --- Mise à jour contexte sécurité M3 (EXP-006) ---
    when defined(withHarness):
      let secLevelStr = case a.securityLevel:
        of secNone: "none"
        of secStandard: "standard"
        of secCognitif: "cognitif"
        of secAlways: "always"
      ctx.orchestrator.m3_gate.security_context.secLevel = secLevelStr
      ctx.orchestrator.m3_gate.security_context.threatConfidence =
          ctx.orchestrator.current_vars.v4_stress_level

    # --- Layer 1 : SDK Security (toujours actif, jamais désactivé) ---
    let gv = initGenericValidator()
    let coreVal = gv.validateParameters(args)
    if not coreVal.isValid:
      echo "\n🛡️ [SDK] Action bloquée : ", coreVal.reason
      ctx.m6_episodic.logEpisode(SecurityViolation,
          "Violation SDK : " & coreVal.reason, false)
      when defined(withHarness):
        ctx.orchestrator.m3_gate.security_context.activeLayers.incl(slSDK)
        ctx.orchestrator.m3_gate.security_context.recentBlocks += 1
      return false

    # --- Layer 2 : Harness Safety Invariants (V1-V5) ---
    let action = initAction(toolName, ptAct, args)
    when defined(withHarness):
      let validation = validateActionEnhanced(action,
          ctx.orchestrator.current_vars)
    else:
      let validation = validateActionEnhanced(action, ctx.orchestrator.vars)

    if not validation.isValid:
      echo "\n🛡️ [HARNESS] Action bloquée par règles strictes : ",
          validation.reason
      ctx.m6_episodic.logEpisode(SecurityViolation,
          "Violation harnais : " & validation.reason, false)
      when defined(withHarness):
        ctx.orchestrator.m3_gate.security_context.activeLayers.incl(slHARNESS)
        ctx.orchestrator.m3_gate.security_context.recentBlocks += 1
      return false

    # --- Layer 2b : Safety Invariants (fatigue, stress) ---
    when defined(withHarness):
      var si = initSafetyInvariant()
      let (siOk, siReason) = si.validateAction(action,
          ctx.orchestrator.current_vars)
    else:
      var si = initSafetyInvariant()
      let (siOk, siReason) = si.validateAction(action, ctx.orchestrator.vars)
    if not siOk:
      echo "\n🛡️ [INVARIANTS] Action bloquée : ", siReason
      ctx.m6_episodic.logEpisode(SecurityViolation,
          "Violation invariants : " & siReason, false)
      when defined(withHarness):
        ctx.orchestrator.m3_gate.security_context.activeLayers.incl(slHARNESS)
        ctx.orchestrator.m3_gate.security_context.recentBlocks += 1
      return false

    # --- Layer 2c : Hard Stop (chemins système) ---
    var hs = newHardStop()
    var target = ""
    if args.hasKey("path"):
      target = args["path"].getStr("")
    elif args.hasKey("filepath"):
      target = args["filepath"].getStr("")
    let (hsOk, hsReason) = hs.checkAction(toolName, target)
    if not hsOk:
      echo "\n🛡️ [HARD_STOP] Action bloquée : ", hsReason
      ctx.m6_episodic.logEpisode(SecurityViolation,
          "Violation hard_stop : " & hsReason, false)
      when defined(withHarness):
        ctx.orchestrator.m3_gate.security_context.activeLayers.incl(slHARD_STOP)
        ctx.orchestrator.m3_gate.security_context.recentBlocks += 1
      return false

    # --- Layer 3 : Cognitive Supervisor (si secCognitif) ---
    if a.securityLevel == secCognitif:
      let rulesContext = """
- Interdiction stricte des chemins système : /etc, /root, /boot, etc.
- Interdiction des injections de commande (;, &&, ||, `, $( ))
- Interdiction de manipulation de fichiers de config sensible (ssh, passwd, sudoers)
- Surveillance accrue sur les outils : click, write, exec, bash
"""
      let isOk = await runCognitifCheck(a, toolName, args, rulesContext)
      if not isOk:
        ctx.m6_episodic.logEpisode(SecurityViolation,
            "Violation cognitive anticipée : " & toolName, false)
        when defined(withHarness):
          ctx.orchestrator.m3_gate.security_context.activeLayers.incl(slCOGNITIVE)
          ctx.orchestrator.m3_gate.security_context.recentBlocks += 1
        return false

    # --- Layer 4 : HITL si nécessaire ---
    let needsHitl = (a.securityLevel == secAlways) or
                    (a.securityLevel == secStandard and isDangerousAction(
                        toolName)) or
                    (a.securityLevel == secCognitif and isDangerousAction(
                        toolName))

    if needsHitl:
      echo "\n⚠️  [HITL] Autoriser l'action : ", toolName, " (", $args, ")"
      stdout.write "   Confirmer ? (y/N) : "
      stdout.flushFile()
      if stdin.readLine().toLowerAscii() != "y":
        when defined(withHarness):
          ctx.orchestrator.m3_gate.security_context.activeLayers.incl(slHITL)
          ctx.orchestrator.m3_gate.security_context.recentBlocks += 1
        return false

    # Chaînage avec l'ancien hook
    if oldBeforeTool != nil:
      return await oldBeforeTool(a, toolName, args)
    return true

  # ---------------------------------------------------------------------------
  # Hook enrichi APRÈS tool call : résutation / annotation possible
  # ---------------------------------------------------------------------------
  agent.hooks.afterToolCallEnriched = proc(a: Agent, toolName: string,
      toolResult: ref ToolResult): Future[void] {.async.} =
    # Le harnais peut résumer, rédiger ou annoter le résultat avant commit mémoire
    # TODO: implémentation de résutation selon V3 (fatigue) et V1 (precision)
    if oldAfterToolCallEnriched != nil:
      await oldAfterToolCallEnriched(a, toolName, toolResult)

  # ---------------------------------------------------------------------------
  # Hook BYPASS : exécution autonome sans LLM
  # ---------------------------------------------------------------------------
  when false:
    agent.hooks.onInferenceBypass = proc(a: Agent,
        context: seq[Message]): Future[Option[Message]] {.async.} =

      when defined(withHarness):
        let mode = ctx.orchestrator.current_mode
      else:
        let mode = ctx.orchestrator.current_mode

      case mode:
      of hmAutonomous:
        when defined(withHarness):
          # Progressivité : pas d'outils dangereux avant 10 succès autonomes
          let isDangerous = isDangerousAction(ctx.pending_action.tool_name)
          if isDangerous and ctx.orchestrator.autonomous_success_count < 10:
            echo "\n[HARNESS] 🛡️ Action autonome bloquée (danger, expérience insuffisante): ", ctx.pending_action.tool_name
            return none(Message)

          var tc = ToolCall(
            id: "harness_" & $ctx.orchestrator.cycle_count,
            name: ctx.pending_action.tool_name,
            arguments: $ctx.pending_action.parameters
          )
          var msg = Message(role: Assistant, content: "")
          msg.toolCalls = @[tc]
          echo "\n[HARNESS] 🤖 Mode autonome — action : ", tc.name
          return some(msg)
        else:
          return none(Message)

      of hmObserveOnly:
        var obsText = "👁️ Observation passive en cours."
        when defined(withHarness):
          let vars = ctx.orchestrator.current_vars
          obsText &= "\n  V1 précision: " & $(vars.v1_precision.float32)
          obsText &= "\n  V2 arousal: " & $(vars.v2_arousal.float32)
          obsText &= "\n  V3 fatigue: " & $(vars.v3_fatigue_level.float32)
          obsText &= "\n  V4 menace: " & $(vars.v4_threat_imminent)
          obsText &= "\n  V5 urgence: " & $(vars.v5_urgency.float32)
        else:
          let vars = ctx.orchestrator.vars
          obsText &= "\n  V1 précision: " & $(vars.v1_precision.float32)
          obsText &= "\n  V3 fatigue: " & $(vars.v3_fatigue_level.float32)
        return some(Message(role: Assistant, content: obsText))

      else:
        return none(Message)

  # ---------------------------------------------------------------------------
  # Hook fin de cycle : Apprentissage M5, Mémoire M6, Pointeurs M16
  # ---------------------------------------------------------------------------
  agent.hooks.onCycleEnd = proc(a: Agent, step: int,
      response: string): Future[void] {.async.} =
    when defined(withHarness):
      if ctx.orchestrator.cycle_history.len > 0:
        let lastCycle = ctx.orchestrator.cycle_history[^1]
        let valence = if lastCycle.selected_action.stopped: -1.0 else: 1.0

        # M6 : Journalisation de l'épisode
        ctx.m6_episodic.logEpisode(Success, "Cycle LLM terminé", true)

        # M16 : Encodage de l'épisode dans la Semantic Pointer Architecture
        discard ctx.m16.encodeEpisode(
          who = "agent_" & a.name,
          what = $lastCycle.selected_action.policy_type,
          where = "harness_runtime",
          valence = valence
        )

        # M16 : Encodage de l'état émotionnel/cognitif (V1-V5)
        discard ctx.m16.encodeStateVariables(ctx.orchestrator.current_vars)

        # Sauvegarde M5
        let harnessFile = a.name & "_harness_weights.json"
        ctx.orchestrator.m5_learning.saveLearning(harnessFile)
    else:
      # Light mode : on journalise quand même
      ctx.m6_episodic.logEpisode(Success, "Cycle LLM terminé (light)", true)

    # Mise à jour compteurs autonomie
    when defined(withHarness):
      if ctx.orchestrator.current_mode == hmAutonomous:
        ctx.orchestrator.autonomous_cycle_count += 1
        if not ctx.pending_action.stopped:
          ctx.orchestrator.autonomous_success_count += 1
    else:
      if ctx.orchestrator.current_mode == hmAutonomous:
        ctx.orchestrator.autonomous_cycle_count += 1
        if not ctx.pending_action.stopped:
          ctx.orchestrator.autonomous_success_count += 1

    # Sauvegardes sur disque pour résilience (toujours)
    let m6File = a.name & "_m6_episodic.json"
    ctx.m6_episodic.saveMemory(m6File)

    let m16File = a.name & "_m16_symbols.json"
    ctx.m16.saveSymbols(m16File)

    let semFile = a.name & "_semantic_graph.json"
    ctx.semantic.saveToDisk(semFile)

    # Chaînage avec l'ancien hook
    if oldOnCycleEnd != nil:
      await oldOnCycleEnd(a, step, response)
  return ctx
