##
## Swarm Network - Multi-Agent Communication
##
## 1/CONTRÔLE: Gestion du réseau mesh entre agents
## 2/FONCTION: Topologie hub/spoke, routage de messages
## 3/IMPACT: Coordination distribuée des agents
## 4/INTERDÉPENDANCE: asyncnet
## 5/AUDITABLE: Logs de tous les messages routés
##
## Note: Utilise asyncdispatch uniquement car Chronos a des APIs réseau différentes.
##

when not defined(useChronos):
  import ../utils/async_compat
  import std/[json, tables]
  import ../utils/logger

  type
    SwarmMessage* = object
      id*: string
      sender*: string
      target*: string # "all" pour broadcast, ou le nom précis d'un agent
      task*: string
      payload*: JsonNode

    SwarmCallback* = proc(msg: SwarmMessage): Future[void] {.closure, gcsafe.}

    SwarmNode* = ref object
      name*: string
      isHub*: bool
      port*: int
      hubHost*: string
      socket*: AsyncSocket
      clients*: seq[AsyncSocket]
      onMessage*: SwarmCallback

  # --- Utilitaires de conversion ---
  proc toJson*(msg: SwarmMessage): string =
    let j = %*{
      "id": msg.id,
      "sender": msg.sender,
      "target": msg.target,
      "task": msg.task,
      "payload": msg.payload
    }
    return $j & "\r\n"

  proc fromJson*(line: string): SwarmMessage =
    let j = parseJson(line)
    result.id = j["id"].getStr()
    result.sender = j["sender"].getStr()
    result.target = j["target"].getStr()
    result.task = j["task"].getStr()
    result.payload = j["payload"]

  # --- Cœur du réseau ---
  proc processLine(node: SwarmNode, line: string, client: AsyncSocket = nil) {.async.} =
    try:
      let msg = fromJson(line)

      # Si c'est pour nous ou pour tout le monde, on traite
      if msg.target == node.name or msg.target == "all":
        log(lvlAction, "SWARM-" & node.name, "Message reçu de " & msg.sender & " -> Tâche: " & msg.task)
        if not node.onMessage.isNil:
          asyncCheck node.onMessage(msg)

      # Si on est le Hub, on retransmet aux autres (Routage basique)
      if node.isHub and msg.target != node.name:
        for c in node.clients:
          if c != client: # On ne renvoie pas à l'envoyeur
            asyncCheck c.send(msg.toJson())
    except Exception as e:
      log(lvlError, "SWARM", "Erreur parsing message : " & e.msg)

  proc processClient(node: SwarmNode, client: AsyncSocket) {.async.} =
    while not client.isClosed:
      let line = await client.recvLine()
      if line.len == 0: break
      await node.processLine(line, client)

    if node.isHub:
      let idx = node.clients.find(client)
      if idx >= 0: node.clients.delete(idx)

  proc startHub*(node: SwarmNode) {.async.} =
    node.socket = newAsyncSocket()
    node.socket.setSockOpt(OptReuseAddr, true)
    node.socket.bindAddr(Port(node.port))
    node.socket.listen()

    log(lvlInfo, "SWARM-HUB", "Hub démarré sur le port " & $node.port)

    while true:
      let client = await node.socket.accept()
      node.clients.add(client)
      asyncCheck node.processClient(client)

  proc startNode*(node: SwarmNode) {.async.} =
    node.socket = newAsyncSocket()
    await node.socket.connect(node.hubHost, Port(node.port))
    log(lvlInfo, "SWARM-" & node.name, "Connecté au Hub (" & node.hubHost & ":" & $node.port & ")")

    # Lecture de la socket
    while not node.socket.isClosed:
      let line = await node.socket.recvLine()
      if line.len == 0: break
      await node.processLine(line)

  proc sendMessage*(node: SwarmNode, msg: SwarmMessage) {.async.} =
    let data = msg.toJson()
    if node.isHub:
      # Si c'est le hub qui envoie, il broadcast à tous les clients concernés
      for c in node.clients:
        await c.send(data)
      # Si c'est pour lui-même ou "all", il le traite aussi
      if msg.target == node.name or msg.target == "all":
        await node.processLine(data)
    else:
      # Le node envoie tout au Hub
      await node.socket.send(data)

else:
  ## Mode Chronos - Placeholder
  import ../utils/async_compat
  import ../utils/json_compat
  import ../utils/logger

  type
    SwarmMessage* = object
      id*: string
      sender*: string
      target*: string
      task*: string
      payload*: JsonNode

    SwarmCallback* = proc(msg: SwarmMessage): Future[void] {.closure, gcsafe.}

    SwarmNode* = ref object
      name*: string
      isHub*: bool
      port*: int
      hubHost*: string
      onMessage*: SwarmCallback

  proc toJson*(msg: SwarmMessage): string =
    let j = %*{
      "id": msg.id,
      "sender": msg.sender,
      "target": msg.target,
      "task": msg.task,
      "payload": msg.payload
    }
    return $j & "\r\n"

  proc fromJson*(line: string): SwarmMessage =
    let j = parseJson(line)
    result.id = j["id"].getStr()
    result.sender = j["sender"].getStr()
    result.target = j["target"].getStr()
    result.task = j["task"].getStr()
    result.payload = j["payload"]

  proc startHub*(node: SwarmNode) {.async.} =
    ## Placeholder pour Chronos
    log(lvlInfo, "SWARM-HUB", "Mode Chronos - Hub TCP non implémenté")
    await sleepAsync(100.milliseconds)

  proc startNode*(node: SwarmNode) {.async.} =
    ## Placeholder pour Chronos
    log(lvlInfo, "SWARM-" & node.name, "Mode Chronos - Node TCP non implémenté")
    await sleepAsync(100.milliseconds)

  proc sendMessage*(node: SwarmNode, msg: SwarmMessage) {.async.} =
    ## Placeholder pour Chronos
    log(lvlInfo, "SWARM", "Mode Chronos - sendMessage non implémenté")
    await sleepAsync(100.milliseconds)
