##
## Network Messaging - Encrypted TCP Communication
##
## 1/CONTRÔLE: Envoi/réception de messages chiffrés entre agents
## 2/FONCTION: Transport TCP, sérialisation JSON, chiffrement AES-GCM
## 3/IMPACT: Communication inter-agents sur le réseau
## 4/INTERDÉPENDANCE: asyncnet, harness/encryption
## 5/AUDITABLE: compteur de messages envoyés/reçus
##
## Note: Utilise asyncdispatch uniquement car Chronos a des APIs réseau différentes.
## Une adaptation spécifique sera nécessaire pour la migration complète.
##

when not defined(useChronos):
  import ../utils/async_compat
  import std/[json, strutils]
  import ../harness/encryption

  type
    SwarmMessage* = object
      sender*: string
      payload*: JsonNode
      timestamp*: float

    SwarmServer* = ref object
      socket*: AsyncSocket
      port*: int
      messagesReceived*: int

  proc startSwarmServer*(port: int, enc: var EncryptionManager,
                         handler: proc(msg: SwarmMessage): Future[void] {.async,
                             gcsafe.}): Future[SwarmServer] {.async.} =
    ## Démarre un serveur TCP chiffré pour recevoir des messages
    let server = newAsyncSocket()
    server.setSockOpt(OptReuseAddr, true)
    server.bindAddr(Port(port))
    server.listen()

    let swarmServer = SwarmServer(socket: server, port: port, messagesReceived: 0)

    proc serve() {.async.} =
      while true:
        let client = await server.accept()
        try:
          let data = await client.recvLine()
          if data.len > 0:
            let decrypted = enc.decrypt(data)
            if decrypted != "":
              let msgJson = parseJson(decrypted)
              let msg = SwarmMessage(
                sender: msgJson{"sender"}.getStr("unknown"),
                payload: msgJson{"payload"},
                timestamp: msgJson{"timestamp"}.getFloat(0.0)
              )
              swarmServer.messagesReceived += 1
              await handler(msg)
        except:
          # Intentionally resilient: malformed messages are dropped silently
          let _ = getCurrentExceptionMsg()
        client.close()

    asyncCheck serve()
    return swarmServer

  proc sendEncryptedMessage*(host: string, port: int, msg: SwarmMessage,
                             enc: var EncryptionManager): Future[bool] {.async.} =
    ## Envoie un message chiffré à un agent distant
    try:
      let socket = newAsyncSocket()
      await socket.connect(host, Port(port))
      let data = $(%*{
        "sender": msg.sender,
        "payload": msg.payload,
        "timestamp": msg.timestamp
      })
      let encrypted = enc.encrypt(data)
      await socket.send(encrypted & "\n")
      socket.close()
      return true
    except:
      return false

else:
  ## Mode Chronos - Placeholder
  import ../utils/async_compat
  import ../utils/json_compat
  import ../harness/encryption

  type
    SwarmMessage* = object
      sender*: string
      payload*: JsonNode
      timestamp*: float

    SwarmServer* = ref object
      port*: int
      messagesReceived*: int

  proc startSwarmServer*(port: int, enc: var EncryptionManager,
                         handler: proc(msg: SwarmMessage): Future[void] {.async,
                             gcsafe.}): Future[SwarmServer] {.async.} =
    ## Placeholder pour Chronos
    echo "[MESSAGING] Mode Chronos - serveur TCP non implémenté"
    echo "[MESSAGING] Chronos utilise StreamTransport, nécessite adaptation"
    await sleepAsync(100.milliseconds)
    return SwarmServer(port: port, messagesReceived: 0)

  proc sendEncryptedMessage*(host: string, port: int, msg: SwarmMessage,
                             enc: var EncryptionManager): Future[bool] {.async.} =
    ## Placeholder pour Chronos
    echo "[MESSAGING] Mode Chronos - envoi TCP non implémenté"
    await sleepAsync(100.milliseconds)
    return false
