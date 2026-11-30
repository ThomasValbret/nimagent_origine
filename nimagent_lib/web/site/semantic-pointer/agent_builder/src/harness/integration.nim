import std/[asyncdispatch, json, times, os, strutils, tables]
import ../agent
import ./harness_types
import ./orchestrator
import ./m16_semantic_pointers
import ./episodic_memory
import ../memory/semantic
import ./m5_learning
import ./action_validator
import ../core/security
import ../cognitive/security_check
type
  AgentHarness* = ref object
    ## Contexte complet du harnais pour un Agent
    orchestrator*: HarnessOrchestrator
    m16*: SemanticPointerM16
    m6_episodic*: EpisodicHarnessMemory
    semantic*: SemanticMemory

proc initAgentHarness*(agentName: string = "default"): AgentHarness =
  ## Initialise le contexte complet : M1-M7, M16 (SPA) et M6 (Episodic)
  result = AgentHarness(
    orchestrator: initHarnessOrchestrator(),
    m16: initSemanticPointerM16(),
    m6_episodic: newEpisodicHarnessMemory(),
    semantic: newSemanticMemory()
  )
  let harnessFile = agentName & "_harness_weights.json"
  if fileExists(harnessFile):
    result.orchestrator.m5_learning = loadLearning(harnessFile)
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

proc enableHarness*(agent: Agent, harnessCtx: AgentHarness = nil) =
  ## Installe le harnais cognitif sur l'Agent
  let ctx = if harnessCtx != nil: harnessCtx else: initAgentHarness(agent.name)

  # Sauvegarde des hooks existants (ex: Swarm, Letta, Sécurité générique)
  let oldBeforeInference = agent.hooks.beforeInference
  let oldOnCycleEnd = agent.hooks.onCycleEnd
  let oldBeforeTool = agent.hooks.beforeToolCall

  # On désactive la sécurité générique du SDK pour laisser le Harnais gérer la sécurité cognitive
  let savedLevel = agent.securityLevel
  agent.securityLevel = secNone

  # Hook AVANT l'inférence (Router M1, Gate M3, Stop M4)
  agent.hooks.beforeInference = proc(a: Agent, messages: seq[Message]): Future[
      bool] {.async.} =
    let lastMsg = if messages.len > 0: messages[^1].content else: ""

    # 1. Convertir la requête LLM en Observation
    var obsPayload = %*{"text": lastMsg}

    # -- INJECTION SÉMANTIQUE ÉLÉGANTE --
    # On vérifie si le message de l'utilisateur contient des concepts connus du graphe
    var activeConceptIds: seq[string] = @[]
    let lowerMsg = lastMsg.toLowerAscii()
    for id, c in ctx.semantic.concepts:
      if c.label.toLowerAscii() in lowerMsg:
        activeConceptIds.add(id)
        # Propagation de l'activation (Spreading Activation)
        discard ctx.semantic.spreadActivation(id, maxDepth = 2)

    if activeConceptIds.len > 0:
      let semContext = ctx.semantic.toContext(activeConceptIds)
      obsPayload["semantic_associations"] = %semContext
      echo "\n[HARNESS] 🕸️ Graphe Sémantique activé : ",
          activeConceptIds.len, " concept(s) reconnu(s)."

    var obs = initObservation(otPerceptual, "llm_context", obsPayload)
    obs.salience = 0.6 # Saliance par défaut

    var policies = @[
      initPolicy(ptThink, "llm_inference"),
      initPolicy(ptAct, "tool_call")
    ]

    # 2. Exécution du Cycle Cognitif (M1 à M7)
    let (action, should_continue) = ctx.orchestrator.executeCycle(obs, policies)

    if not should_continue:
      # M4 a déclenché un Hard Stop
      echo "\n[HARNESS] 🛑 Inférence bloquée par le module M4 (Hard Stop)."
      ctx.m6_episodic.logEpisode(Diagnostic,
          "Inférence bloquée par sécurité/contexte.", false)
      return false

    if oldBeforeInference != nil:
      return await oldBeforeInference(a, messages)
    return true

  # Hook de SÉCURITÉ COGNITIVE (Le Harnais remplace le SDK)

  agent.hooks.beforeToolCall = proc(a: Agent, toolName: string,
      args: JsonNode): Future[bool] {.async.} =

    # 1. Validation technique (Règles Strictes) via le core
    let action = initAction(toolName, ptAct, args)
    let validation = validateActionEnhanced(action, ctx.orchestrator.current_vars)

    if not validation.isValid:
      echo "\n🛡️ [HARNESS] Action bloquée par règles strictes : ",
          validation.reason
      ctx.m6_episodic.logEpisode(SecurityViolation, "Violation technique bloquée : " &
          validation.reason, false)
      return false

    # 2. Mode Cognitif Proactif (Anticipation)
    if savedLevel == secCognitif:
      # On construit un contexte de règles strictes pour le superviseur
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
        return false

    # 3. HITL si nécessaire (basé sur le niveau de sécurité original de l'agent)
    let needsHitl = (savedLevel == secAlways) or
                    (savedLevel == secStandard and isDangerousAction(
                        toolName)) or
                    (savedLevel == secCognitif and isDangerousAction(toolName))

    if needsHitl:
      echo "\n⚠️  [HITL/HARNESS] Autoriser l'action : ", toolName, " (",
          $args, ")"
      stdout.write "   Confirmer ? (y/N) : "
      stdout.flushFile()
      if stdin.readLine().toLowerAscii() != "y":
        return false

    if oldBeforeTool != nil:
      return await oldBeforeTool(a, toolName, args)
    return true

  # Hook APRÈS le cycle (Apprentissage M5, Mémoire M6, Pointeurs M16)
  agent.hooks.onCycleEnd = proc(a: Agent, step: int, response: string): Future[
      void] {.async.} =
    if ctx.orchestrator.cycle_history.len > 0:
      let lastCycle = ctx.orchestrator.cycle_history[^1]
      let valence = if lastCycle.selected_action.stopped: -1.0 else: 1.0

      # 3. M6 : Journalisation de l'épisode
      ctx.m6_episodic.logEpisode(Success, "Cycle LLM terminé", true)

      # 4. M16 : Encodage de l'épisode dans la Semantic Pointer Architecture (SPA)
      discard ctx.m16.encodeEpisode(
        who = "agent_" & a.name,
        what = $lastCycle.selected_action.policy_type,
        where = "harness_runtime",
        valence = valence
      )

      # 5. M16 : Encodage de l'état émotionnel/cognitif (V1-V5) en hypervecteur
      discard ctx.m16.encodeStateVariables(ctx.orchestrator.current_vars)

      # 6. Sauvegardes sur disque pour la résilience
      let harnessFile = a.name & "_harness_weights.json"
      ctx.orchestrator.m5_learning.saveLearning(harnessFile)

      let m6File = a.name & "_m6_episodic.json"
      ctx.m6_episodic.saveMemory(m6File)

      let m16File = a.name & "_m16_symbols.json"
      ctx.m16.saveSymbols(m16File)

      let semFile = a.name & "_semantic_graph.json"
      ctx.semantic.saveToDisk(semFile)

    if oldOnCycleEnd != nil:
      await oldOnCycleEnd(a, step, response)
