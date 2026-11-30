# Chapter 52 – Réseau Swarm : Routage mesh multi-agents

## 🎓 Guide du débutant

Le module `network/swarm.nim` gère la **communication directe** entre agents via TCP.

Contrairement au EventBus (Ch. 28) qui est local à un seul processus, le réseau swarm permet à des agents sur des **machines différentes** de communiquer.

### 52.1. Topologie hub-and-spoke

```
        ┌───────┐
        │  Hub  │ ← Centralise les messages
        └───┬───┘
            │
    ┌───────┼───────┐
    │       │       │
┌───▼───┐ ┌─▼───┐ ┌─▼───┐
│Agent A│ │Agent B│ │Agent C│
└───────┘ └───────┘ └───────┘
```

- Le **Hub** reçoit tous les messages et les retransmet aux destinataires
- Les agents se connectent au Hub
- Si un agent envoie un message à "all", le Hub le diffuse à tout le monde

### 52.2. Message swarm

```nim
type SwarmMessage = object
  id*: string
  sender*: string
  target*: string   # "all" = broadcast, ou nom d'un agent
  task*: string
  payload*: JsonNode
```

Chaque message a un ID unique, un expéditeur, un destinataire et un payload JSON.

### 52.3. Démarrage rapide

```nim
import nimagent/network/swarm

# Créer un Hub
let hub = newSwarmNode("hub_01", isHub = true)
hub.onMessage = proc(msg: SwarmMessage) {.async.}:
  echo "Hub a reçu : ", msg.task

# Créer un agent
let agent = newSwarmNode("agent_A", isHub = false)
agent.onMessage = proc(msg: SwarmMessage) {.async.}:
  echo "Agent A a reçu : ", msg.task
```

---

## 🔧 Guide du développeur

### Routage intelligent

Quand le Hub reçoit un message :

```nim
if node.isHub and msg.target != node.name:
  for c in node.clients:
    if c != client:  # Ne pas renvoyer à l'envoyeur
      asyncCheck c.send(msg.toJson())
```

Le Hub filtre l'envoyeur pour éviter les boucles infinies.

### Conversion JSON

```nim
proc toJson*(msg: SwarmMessage): string
proc fromJson*(line: string): SwarmMessage
```

Les messages sont sérialisés en JSON avec `\r\n` comme séparateur (protocole ligne).

### Démarrer un serveur Hub

```nim
await startSwarmNode(hub, host = "0.0.0.0", port = 9000)
```

Le Hub écoute sur `0.0.0.0:9000` et accepte les connexions entrantes.

### Se connecter en tant qu'agent

```nim
await connectToHub(agent, host = "hub.example.com", port = 9000)
```

L'agent ouvre une connexion TCP persistante vers le Hub.

---

## 🔬 Expert Corner

### Implémentation interne (`src/network/swarm.nim`)

#### Types principaux (lignes 20–35)

```nim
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
    host*: string
    port*: int
    hubHost*: string
    socket*: AsyncSocket
    clients*: seq[AsyncSocket]
    onMessage*: SwarmCallback
```

**Pourquoi `SwarmCallback` est marqué `{.gcsafe.}` ?** En Nim, les closures asynchrones capturant des variables globales doivent être thread-safe. Le marqueur `gcsafe` promet au compilateur que la closure n'accède pas à des données globales non protégées.

#### Routage (`processLine`, ligne 48)

```nim
proc processLine(node: SwarmNode, line: string, client: AsyncSocket = nil) {.async.} =
  let msg = fromJson(line)

  # Traiter si le message nous concerne
  if msg.target == node.name or msg.target == "all":
    if not node.onMessage.isNil:
      asyncCheck node.onMessage(msg)

  # Retransmettre si on est le Hub
  if node.isHub and msg.target != node.name:
    for c in node.clients:
      if c != client:
        asyncCheck c.send(msg.toJson())
```

**Anti-loop** : `if c != client` empêche le Hub de renvoyer un message à l'agent qui vient de l'envoyer. Sans cette garde, un broadcast créerait une boucle infinie.

#### Gestion des clients (`processClient`, ligne 71)

```nim
proc processClient(node: SwarmNode, client: AsyncSocket) {.async.} =
  while not client.isClosed:
    let line = await client.recvLine()
    if line.len == 0: break  # Déconnexion propre
    await node.processLine(line, client)
```

`recvLine()` lit jusqu'au `\r\n`. Si la socket se ferme, `recvLine()` retourne `""` (0 caractères) au lieu de lever une exception.

#### Démarrage serveur (`startSwarmNode`, ligne 80)

```nim
proc startSwarmNode*(node: SwarmNode, host: string, port: int) {.async.} =
  node.host = host
  node.port = port
  node.socket = newAsyncSocket()
  node.socket.setSockOpt(OptReuseAddr, true)
  node.socket.bindAddr(Port(port), host)
  node.socket.listen()

  while true:
    let client = await node.socket.accept()
    node.clients.add(client)
    asyncCheck processClient(node, client)
```

`OptReuseAddr` permet de redémarrer immédiatement le serveur après un crash sans attendre que le port soit libéré par le système d'exploitation (état TIME_WAIT).

#### Connexion client (`connectToHub`, ligne 100)

```nim
proc connectToHub*(node: SwarmNode, host: string, port: int) {.async.} =
  node.hubHost = host
  node.socket = newAsyncSocket()
  await node.socket.connect(host, Port(port))
  asyncCheck processClient(node, node.socket)
```

Le client réutilise `processClient` pour lire les messages du Hub. La socket est la même pour envoyer et recevoir (connexion full-duplex).

### Idées d'amélioration (non implémentées)

1. **Mesh décentralisé** : Au lieu d'un Hub centralisé, chaque agent se connecte à 3–5 voisins (small-world network). Les messages sont routés via propagation par rumeur (gossip) sans point unique de défaillance.
2. **Heartbeat et détection de panne** : Envoyer un ping toutes les 5 secondes. Si un agent ne répond pas dans les 15 secondes, le Hub le marque comme "down" et ne lui envoie plus de messages.
3. **Chiffrement de transport** : Chaque connexion TCP swarm utilise TLS (via `asyncnet` + `openssl`). Les certificats sont distribués via le module `kyber_crypto` (Ch. 48).
4. **Compression** : Les payloads JSON peuvent être compressés avec `zlib` quand la taille dépasse 1KB, réduisant la bande passante réseau de 60–80%.
5. **Priorité QoS** : Implémenter une file d'attente avec plusieurs niveaux de priorité (comme `MessagePriority` dans M8, Ch. 50) pour que les messages critiques (arrêt d'urgence) soient traités avant les mises à jour de statut.

---

*Voir aussi : Chapitre 28 (EventBus), Chapitre 31 (SwarmNode), Chapitre 40 (Swarm Patterns), Chapitre 42 (Network Architecture).*