## Chat Autonomous Module
## ======================
## Combine un agent conversationnel (chat) avec un moteur d'autonomie
## en arriere-plan. Permet de donner des ordres par chat pendant que
## l'agent travaille en autonomie sur des missions.
##
## Usage:
##   import nimagent
##   let agent = newAgent("Codeur", provider)
##   await agent.startThreadingChat()           # Niveau 1: simple
##   await agent.startThreadingChat(config)     # Niveau 2: configurable
##   await agent.startThreadingChat(ui=ui)        # Niveau 3: interaction custom

import std/[json, strutils, tables, times]
import ../agent
import ./autonomy_engine
import ../runtime/interaction
import ../utils/async_compat
import ../tools/registry
import ../tools/permissions

# ─── Types ───

type
  ThreadingChatConfig* = object
    ## Configuration du mode chat autonome
    autonomyConfig*: AutonomyConfig
    interactionLevel*: InteractionLevel
    agentName*: string
    prompt*: string

  ThreadingChat* = ref object
    engine*: AutonomyEngine
    agent*: Agent
    commsAgent*: Agent
    running*: bool
    waitingForTool*: bool
    lastStatus*: string
    ui*: Interaction
    pendingComms*: seq[tuple[id, msg: string]]
    pendingAnswers*: Table[string, string]

proc defaultThreadingChatConfig*(): ThreadingChatConfig =
  ThreadingChatConfig(
    autonomyConfig: defaultAutonomyConfig(),
    interactionLevel: ilCompact,
    agentName: "Agent",
    prompt: "> "
  )

# ─── Command processing ───

proc processCommand*(ca: ThreadingChat; line: string): Future[bool] {.async.} =
  ## Traite une commande speciale. Retourne true si c'est une commande,
  ## false si c'est un message de chat normal.
  let cmd = line.strip().toLowerAscii()

  case cmd:
  of "help", "?":
    ca.ui.help()
    return true
  of "pause":
    ca.engine.pause()
    ca.ui.info("Pause demandee")
    return true
  of "resume":
    ca.engine.resume()
    ca.ui.info("Reprise demandee")
    return true
  of "status":
    ca.ui.info(ca.engine.getStatus().pretty())
    return true
  of "stop":
    ca.engine.stop()
    ca.running = false
    ca.ui.warning("Arret demande")
    return true
  of "quit", "exit":
    ca.engine.stop()
    ca.running = false
    ca.ui.info("Au revoir.")
    return true
  else:
    if cmd.startsWith("mission:"):
      let objective = line[8..^1].strip()
      if objective.len == 0:
        ca.ui.error("Usage: mission:<objectif>")
      else:
        let id = ca.engine.addMission(objective, "")
        ca.ui.success("Mission ajoutee: " & id)
      return true
    elif cmd.startsWith("note:"):
      let info = line[5..^1].strip()
      if info.len > 0:
        ca.agent.memory.messages.add(Message(role: User, content: "[NOTE UTILISATEUR ASYNCHRONE] : " & info))
        ca.ui.success("Note ajoutée silencieusement au contexte. L'agent la verra à son prochain cycle.")
      else:
        ca.ui.error("Usage: note:<information>")
      return true
    return false

# ─── Status update loop ───

proc statusLoop*(ca: ThreadingChat) {.async.} =
  ## Boucle d'affichage du statut en arriere-plan.
  while ca.running:
    if ca.engine.isRunning() and ca.ui.config.level != ilSilent:
      let status = ca.engine.getStatus()
      let mode = status["mode"].getStr("idle")
      let cycles = status["cycleCount"].getInt(0)
      let objective = status["currentMissionObjective"].getStr("")
      let paused = status["paused"].getBool(false)

      var parts: seq[string] = @[]
      parts.add "mode=" & mode
      parts.add "cycles=" & $cycles
      if paused: parts.add "PAUSED"
      if objective.len > 0: parts.add "mission=\"" & objective & "\""

      ca.ui.status(parts)
    await sleepAsync(2000)

# ─── Main entry point ───

proc startThreadingChat*(agent: Agent;
                          config: ThreadingChatConfig = defaultThreadingChatConfig();
                          ui: Interaction = nil;
                          engine: AutonomyEngine = nil) {.async.} =
  ## Lance le mode chat + autonomie combine.
  ## Niveaux de granularite:
  ##   1. Simple        : `await agent.startThreadingChat()`
  ##   2. Configurable  : `await agent.startThreadingChat(config)`
  ##   3. Complet       : `await agent.startThreadingChat(config, ui=myUi)`
  ##   4. Avec Engine   : `await agent.startThreadingChat(config, engine=myEngine)`

  let myUi = if ui != nil: ui else: newInteraction(
    level = config.interactionLevel,
    agentName = agent.name
  )

  let finalEngine = if engine != nil: engine else: newAutonomyEngine(agent, config.autonomyConfig)
  
  # Instanciation du CommsAgent (l'officier de communication)
  let commsAgent = newAgent("CommsOfficer", agent.provider)
  commsAgent.setSystemPrompt("Tu es l'Officier de Communication. Tu fais le pont entre l'Orchestrateur (qui travaille en fond) et l'Humain. Tu dois interroger l'humain poliment quand on te le demande.")
  
  let ca = ThreadingChat(
    engine: finalEngine,
    agent: agent,
    commsAgent: commsAgent,
    running: true,
    waitingForTool: false,
    lastStatus: "",
    ui: myUi,
    pendingComms: @[],
    pendingAnswers: initTable[string, string]()
  )

  # Installer un hook pour rafraichir le statut apres chaque cycle
  let prevOnCycleEnd = agent.hooks.onCycleEnd
  agent.hooks.onCycleEnd = proc(agent: Agent; step: int; response: string): Future[void] {.async.} =
    if prevOnCycleEnd != nil:
      await prevOnCycleEnd(agent, step, response)
    if ca.ui.config.level != ilSilent:
      ca.ui.status(@[ca.engine.getStatus()["mode"].getStr("idle")])

  # --- Threaded Stdin Reader ---
  # Prevents stdin.readLine() from blocking the Nim asyncdispatch event loop
  var inputChannel: Channel[string]
  inputChannel.open()
  
  var inputThread: Thread[ptr Channel[string]]
  createThread(inputThread, proc(ch: ptr Channel[string]) {.thread.} =
    while true:
      let line = stdin.readLine()
      ch[].send(line)
  , addr inputChannel)

  # --- Enregistrement de l'outil ask_user ---
  agent.tools.register(Tool(
    name: "ask_user",
    description: "Pose une question à l'utilisateur humain et attend sa réponse. Utilisez cet outil lorsque vous avez besoin de précisions ou d'une validation pendant une mission autonome.",
    schema: %*{
      "type": "object",
      "properties": {
        "question": {
          "type": "string",
          "description": "La question claire et précise à poser à l'humain."
        }
      },
      "required": ["question"]
    },
    permissions: defaultSafePermissions(),
    action: proc(params: JsonNode): Future[ToolResult] {.async, closure.} =
      let q = params["question"].getStr()
      ca.ui.raw("\n🤖 [Agent a besoin de vous] : " & q)
      ca.ui.prompt("Votre réponse > ")
      
      ca.waitingForTool = true
      defer: ca.waitingForTool = false
      
      while true:
        let (ok, line) = inputChannel.tryRecv()
        if ok:
          return ToolResult(status: tsSuccess, data: line, metadata: nil)
        await sleepAsync(50)
  ))

  agent.tools.register(Tool(
    name: "notify_user",
    description: "Envoie un message informatif à l'utilisateur humain pendant votre travail autonome, SANS bloquer ni attendre de réponse. Idéal pour faire un compte-rendu ou annoncer une étape.",
    schema: %*{
      "type": "object",
      "properties": {
        "message": {
          "type": "string",
          "description": "Le message à afficher à l'utilisateur."
        }
      },
      "required": ["message"]
    },
    permissions: defaultSafePermissions(),
    action: proc(params: JsonNode): Future[ToolResult] {.async, closure.} =
      let msg = params["message"].getStr()
      ca.ui.raw("\n🔔 [Info Agent] : " & msg)
      ca.ui.prompt(config.prompt)
      return ToolResult(status: tsSuccess, data: "Message affiché à l'utilisateur avec succès.", metadata: nil)
  ))

  agent.tools.register(Tool(
    name: "delegate_to_user_via_comms",
    description: "Délègue une question à poser à l'humain via l'Officier de Communication, de façon ASYNCHRONE. Ne bloque pas la mission en cours. Retourne un com_id. Vous pourrez continuer à travailler sur autre chose puis vérifier la réponse plus tard avec check_user_answer.",
    schema: %*{
      "type": "object",
      "properties": {
        "question": {"type": "string", "description": "La question pour l'humain."}
      },
      "required": ["question"]
    },
    permissions: defaultSafePermissions(),
    action: proc(params: JsonNode): Future[ToolResult] {.async, closure.} =
      let q = params["question"].getStr()
      let comId = "com_" & $getTime().toUnix()
      ca.pendingComms.add((id: comId, msg: q))
      return ToolResult(status: tsSuccess, data: "Question déléguée à l'officier de comm. ID: " & comId & ". Utilisez check_user_answer pour vérifier s'il a répondu.", metadata: nil)
  ))

  agent.tools.register(Tool(
    name: "check_user_answer",
    description: "Vérifie si l'utilisateur a répondu à une question déléguée via delegate_to_user_via_comms.",
    schema: %*{
      "type": "object",
      "properties": {
        "com_id": {"type": "string"}
      },
      "required": ["com_id"]
    },
    permissions: defaultSafePermissions(),
    action: proc(params: JsonNode): Future[ToolResult] {.async, closure.} =
      let cid = params["com_id"].getStr()
      if ca.pendingAnswers.hasKey(cid):
        let ans = ca.pendingAnswers[cid]
        return ToolResult(status: tsSuccess, data: "L'utilisateur a répondu : " & ans, metadata: nil)
      return ToolResult(status: tsSuccess, data: "Pas encore de réponse.", metadata: nil)
  ))

  commsAgent.tools.register(Tool(
    name: "send_answer_to_orchestrator",
    description: "Transmet la réponse de l'utilisateur à l'Orchestrateur pour clore une demande. Utilisez le com_id que l'Orchestrateur vous a donné.",
    schema: %*{
      "type": "object",
      "properties": {
        "com_id": {"type": "string"},
        "answer": {"type": "string"}
      },
      "required": ["com_id", "answer"]
    },
    permissions: defaultSafePermissions(),
    action: proc(params: JsonNode): Future[ToolResult] {.async, closure.} =
      let cid = params["com_id"].getStr()
      let ans = params["answer"].getStr()
      ca.pendingAnswers[cid] = ans
      return ToolResult(status: tsSuccess, data: "Réponse envoyée avec succès à l'Orchestrateur.", metadata: nil)
  ))

  # Lancer l'autonomie en arriere-plan
  asyncCheck finalEngine.runAutonomousLoop()
  asyncCheck ca.statusLoop()

  ca.ui.welcome(agent.name)
  ca.ui.prompt(config.prompt)

  while ca.running:
    if ca.waitingForTool:
      await sleepAsync(50)
      continue

    let (dataAvailable, lineMsg) = inputChannel.tryRecv()
    
    if dataAvailable:
      let line = lineMsg
      let isCommand = await ca.processCommand(line)
      if isCommand:
        ca.ui.prompt(config.prompt)
        continue

      if line.strip().len > 0:
        let response = await ca.commsAgent.chat(line)
        ca.ui.raw("\n" & ca.commsAgent.name & " : " & response)
    elif ca.pendingComms.len > 0:
      let com = ca.pendingComms.pop()
      let instruction = "L'Orchestrateur te demande de poser cette question à l'utilisateur : '" & com.msg & "'. Formule-la poliment. L'ID de la demande est " & com.id & ". Utilise ton outil send_answer_to_orchestrator une fois que tu auras sa réponse."
      let response = await ca.commsAgent.chat(instruction)
      ca.ui.raw("\n" & ca.commsAgent.name & " : " & response)
    else:
      await sleepAsync(50)
      continue
      
    if ca.running and not ca.waitingForTool:
      ca.ui.prompt(config.prompt)

  finalEngine.stop()
  ca.ui.info("Chat autonome arrete.")

# ─── Convenience ───

proc startAutonomousLoop*(agent: Agent;
                          config: AutonomyConfig = defaultAutonomyConfig()) {.async.} =
  ## Lance uniquement la boucle autonome (sans chat).
  ## Pour usage headless ou programme.
  let engine = newAutonomyEngine(agent, config)
  await engine.runAutonomousLoop()

proc runThreadingChat*(agent: Agent;
                        config: ThreadingChatConfig = defaultThreadingChatConfig()) =
  ## Version synchrone (bloquante) pour usage direct.
  waitFor agent.startThreadingChat(config)
