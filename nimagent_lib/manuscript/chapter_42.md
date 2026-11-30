# Chapter 42 – Network Architecture — Server, Messaging, and Distributed Swarm

## 🎓 Guide du débutant

Jusqu'ici, vos agents tournaient sur une **seule machine**. Ce chapitre couvre ce qui existe actuellement dans nimagent pour la communication réseau, et les concepts pour aller plus loin.

### 42.1. Dashboard HTTP local (`src/network/dashboard.nim`)

Chaque agent du swarm peut exposer un **dashboard HTTP** pour le monitoring. Il répond sur `/status` et `/health`.

```nim
import nimagent/network/dashboard
import std/json

proc statusProvider(): JsonNode =
  return %*{
    "agent": "monAgent",
    "running": true,
    "memory_len": 42
  }

# Démarre sur le premier port libre entre 8080 et 8089
waitFor startDashboardServer(statusProvider, 8080)
```

**Test :**
```bash
curl http://localhost:8080/health
# → {"status":"ok"}

curl http://localhost:8080/status
# → {"agent":"monAgent","running":true,"memory_len":42}
```

### 42.2. Messagerie chiffrée entre agents (`src/network/messaging.nim`)

Deux agents sur des machines différentes peuvent s'envoyer des messages via **TCP chiffré** (AES-GCM via `EncryptionManager`).

**Agent récepteur (Machine A) :**
```nim
import nimagent/network/messaging
import nimagent/security/encryption

var enc = newEncryptionManager("ma-cle-secrete-32-caracteres!")

proc handleMessage(msg: SwarmMessage) {.async.} =
  echo "Reçu de " & msg.sender & ": " & $msg.payload

let server = waitFor startSwarmServer(9001, enc, handleMessage)
echo "Serveur swarm sur le port 9001"
```

**Agent émetteur (Machine B) :**
```nim
import nimagent/network/messaging

var enc = newEncryptionManager("ma-cle-secrete-32-caracteres!")

let msg = SwarmMessage(
  sender: "agent-paris",
  payload: %*{"command": "search", "query": "Nim lang"},
  timestamp: epochTime()
)

let ok = waitFor sendEncryptedMessage("192.168.1.10", 9001, msg, enc)
if ok:
  echo "Message envoyé avec succès"
else:
  echo "Échec de l'envoi"
```

**Protocole réel :**
1. Connexion TCP au port cible
2. Sérialisation JSON du message
3. Chiffrement AES-GCM
4. Envoi terminé par `\n`
5. Le récepteur déchiffre et appelle le handler

---

## 💻 Référence API

### Types réels

| Type | Module | Champs | Description |
|---|---|---|---|
| `AgentServer` | `network/server` | `host`, `port`, `running` | **Stub :** serveur HTTP (pas encore implémenté) |
| `SwarmMessage` | `network/messaging` | `sender`, `payload`, `timestamp` | Message TCP |
| `SwarmServer` | `network/messaging` | `socket`, `port`, `messagesReceived` | Serveur TCP chiffré |
| `DashboardHandler` | `network/dashboard` | `statusFn`, `requestCount` | Handler HTTP dashboard |

### Procédures réelles

```nim
# Dashboard
proc startDashboardServer*(statusProvider: proc(): JsonNode {.gcsafe.},
                           initialPort: int = 8080) {.async.}

# Messaging
proc startSwarmServer*(port: int, enc: var EncryptionManager,
                       handler: proc(msg: SwarmMessage): Future[void] {.async, gcsafe.})
                       : Future[SwarmServer] {.async.}

proc sendEncryptedMessage*(host: string, port: int, msg: SwarmMessage,
                           enc: var EncryptionManager): Future[bool] {.async.}
```

---

## 🔬 Expert Corner — Deep Dive

### Implémentation interne — Réseau (`src/network/messaging.nim` et `src/network/server.nim`)

#### Messaging chiffré TCP (`src/network/messaging.nim`, lignes 18–78)

```nim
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
                       handler: proc(msg: SwarmMessage): Future[void] {.async, gcsafe.})
                       : Future[SwarmServer] {.async.} =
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
        discard
      client.close()

  asyncCheck serve()
  return swarmServer
```

**Architecture du serveur :**
1. **Socket TCP réutilisable** (`OptReuseAddr`) : permet de redémarrer sans attendre le TIME_WAIT.
2. **Accept par connexion** : Chaque client se connecte, envoie UNE ligne (terminée par `\n`), le serveur déchiffre, parse, appelle le handler, puis ferme la connexion.
3. **`recvLine`** : Attend un `\n`. Si le client ne termine pas par newline, le serveur bloque indéfiniment → risque DoS.

#### Envoi chiffré (`src/network/messaging.nim`, lignes 80–106)

```nim
proc sendEncryptedMessage*(host: string, port: int, msg: SwarmMessage,
                           enc: var EncryptionManager): Future[bool] {.async.} =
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
```

**Détail important :** `socket.close()` est appelé immédiatement après l'envoi. Il n'y a **pas** d'attente de réponse. C'est du **fire-and-forget** : le sender ne sait pas si le receiver a traité le message.

#### Serveur HTTP (`src/network/server.nim`)

```nim
type
  AgentServer* = object
    host*: string
    port*: int
    running*: bool

proc initAgentServer*(host: string = "0.0.0.0", port: int = 8765): AgentServer =
  result.host = host
  result.port = port
  result.running = false

proc start*(server: var AgentServer) {.async.} =
  server.running = true
  ## Implémentation réelle avec routes API

proc stop*(server: var AgentServer) =
  server.running = false
```

**État actuel :** Le serveur HTTP est un **squelette**. Les routes API, le parsing des requêtes, et la gestion des WebSockets ne sont pas implémentés. C'est un module prévu mais incomplet.

### Idées d'amélioration (non implémentées)

- **Serveur HTTP complet** : Implémenter `start()` avec `asynchttpserver` pour gérer les routes `/chat`, `/status`, `/memory`, etc.
- **Binary protocol** : Remplacer JSON+TCP par MessagePack ou Protobuf pour réduire la taille des messages.
- **Persistent connections** : Maintenir les sockets ouverts au lieu de les fermer après chaque message.
- **mTLS** : Authentification mutuelle TLS pour empêcher un agent non autorisé de rejoindre le swarm.
- **Gossip protocol** : Pour les swarms >100 nœuds, abandonner le hub central. Chaque nœud communique avec 5–7 voisins.
- **Heartbeat et détection de panne** : Envoyer un ping toutes les 5 secondes. Si aucune réponse pendant 15s, marquer le nœud comme défaillant.

---

*Ce chapitre est le ciment entre les Parties VI (Swarm) et VII (Avancé). Il montre ce qui existe réellement en réseau, et les possibilités futures.*

---

*Voir aussi : Chapitre 28 (EventBus), Chapitre 31 (SwarmNode), Chapitre 40 (Swarm Patterns).*
