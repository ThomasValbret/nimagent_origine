# Chapter 46 – Télémétrie M9 : Observation bas niveau

## 🎓 Guide du débutant

**Télémétrie** = envoyer des données de santé de l'agent à un serveur de monitoring.

| Niveau | Ce qui est envoyé | Usage |
|---|---|---|
| `tlMinimal` | Erreurs seulement | Production (faible bande passante) |
| `tlStandard` | Métriques M1–M7 + erreurs | Développement |
| `tlVerbose` | État complet en JSON | Débogage |

### 46.1. Pourquoi des sockets TCP bas niveau ?

Au lieu d'HTTP (lourd, avec headers), M9 utilise **TCP brut** avec un protocole binaire simple :

```
[version:1 octet] [type:1 octet] [taille:4 octets] [payload:N octets]
```

- **Compact** : pas de headers HTTP
- **Rapide** : pas de parsing d'en-têtes
- **Bidirectionnel** : le serveur peut envoyer des commandes en retour

### 46.2. Démarrage rapide

```nim
import nimagent/harness/m9_telemetry

let config = defaultServerConfig(
  agentId = "agent_prod_01",
  host = "127.0.0.1",
  port = 8766
)
let m9 = initM9Telemetry(config, tlStandard)
```

L'agent se connecte au serveur, envoie son identité, et commence à transmettre.

### 46.3. Commandes reçues du serveur

Le serveur distant peut contrôler l'agent :

| Commande | Effet |
|---|---|
| `pause` | Arrête temporairement les cycles |
| `resume` | Reprend les cycles |
| `shutdown` | Arrête l'agent proprement |
| `reconfigure` | Met à jour la configuration |

---

## 🔧 Guide du développeur

### Protocole binaire : encoder un packet

```nim
proc encodePacket(payload: string, payloadType: uint8 = 1): string
# Retourne: [version][type][size 4 bytes][payload]
```

```
Exemple avec payload = '{"type": "ping"}' :
┌─────────┬─────────┬─────────────────┬──────────────┐
│ version │  type   │  size (big-end.) │   payload    │
│    1    │   0     │  00 00 00 12     │ {"type":"ping"}│
└─────────┴─────────┴─────────────────┴──────────────┘
```

**Pourquoi big-endian ?** C'est la convention réseau (network byte order). Big-endian place l'octet le plus significatif en premier, ce qui permet à n'importe quel système de décoder correctement la taille sans ambiguïté.

### Déconnexion gracieuse

```nim
proc disconnect(m9: M9Telemetry) =
  if m9.socket != nil:
    try:
      m9.socket.close()
    except:
      discard
  m9.socket = nil
  m9.status = csDisconnected
```

La clause `try/except` est obligatoire car `socket.close()` peut lever une exception si la socket est déjà fermée ou corrompue.

### Heartbeat

```nim
if now - m9.lastPingTime > HEARTBEAT_INTERVAL:  # 5 secondes
  let ping = %*{"type": "ping", "timestamp": now}
  await m9.socket.send(encodePacket($ping, 0))
```

Si le serveur ne répond pas `pong` dans les 30 secondes, M9 considère la connexion morte et se reconnecte.

---

## 🔬 Expert Corner

### Implémentation interne (`src/harness/m9_telemetry.nim`)

#### Types principaux (lignes 12–56)

```nim
type
  TelemetryLevel* = enum
    tlMinimal,      ## Seulement throughput et erreurs
    tlStandard,     ## + métriques M1–M7
    tlVerbose       ## + état complet

  ServerConfig* = object
    host*: string
    port*: int
    agentId*: string
    useBinary*: bool
    reconnectDelayMs*: int

  ConnectionStatus* = enum
    csDisconnected, csConnecting, csConnected, csError

  TelemetryPacket* = object
    timestamp*: float
    cycleNum*: int
    agentId*: string
    payloadType*: uint8   ## 0=heartbeat, 1=cycle_metrics, 2=command_response
    jsonPayload*: string

  ServerCommand* = enum
    scNone, scPause, scResume, scReconfigure, scShutdown, scPing
```

**Architecture en deux threads** : M9 tourne en fond (via `async`). Une boucle `readLoop` lit les données en continu, et `maintainConnection` gère les heartbeats et reconnexions.

#### Encodage binaire (`encodePacket`, ligne 129)

```nim
proc encodePacket(payload: string, payloadType: uint8 = 1): string =
  let size = payload.len
  if size > MAX_PACKET_SIZE:  ## 65535
    return ""  ## Trop grand — on droppe

  result = newString(PACKET_HEADER_SIZE + size)  ## 5 + size
  result[0] = char(PROTOCOL_VERSION)  ## '1'
  result[1] = char(payloadType)
  ## Big-endian encoding de la taille
  result[2] = char((size shr 24) and 0xFF)
  result[3] = char((size shr 16) and 0xFF)
  result[4] = char((size shr 8) and 0xFF)
  result[5] = char(size and 0xFF)
  copyMem(addr result[6], unsafeAddr payload[0], size)
```

**Pourquoi `copyMem` au lieu d'affectation ?** `result[6..^1] = payload` créerait une copie intermédiaire. `copyMem` copie directement depuis `payload[0]` vers `result[6]` en mémoire. C'est plus rapide car c'est un `memcpy` système.

#### Handshake initial (`tryConnect`, ligne 155)

```nim
proc tryConnect(m9: M9Telemetry) {.async.} =
  if m9.status == csConnected or m9.status == csConnecting:
    return
  if epochTime() - m9.lastConnectAttempt < RECONNECT_DELAY:
    return  ## Évite le reconnection storm

  m9.status = csConnecting
  m9.lastConnectAttempt = epochTime()
  m9.reconnectAttempts += 1

  try:
    m9.socket = newAsyncSocket()
    await m9.socket.connect(m9.config.host, Port(m9.config.port))
    m9.status = csConnected
    m9.reconnectAttempts = 0
    echo "[M9] Connected to ", m9.config.host, ":", m9.config.port

    let handshake = %*{
      "type": "agent_hello",
      "agent_id": m9.config.agentId,
      "protocol_version": PROTOCOL_VERSION.int,
      "timestamp": epochTime(),
      "level": $m9.level
    }
    await m9.socket.send(encodePacket($handshake, 0))
  except:
    m9.status = csDisconnected
    if m9.reconnectAttempts >= m9.maxReconnectAttempts:
      m9.enabled = false  ## Abandon après 10 tentatives
```

**Anti reconnection storm** : La garde `epochTime() - lastConnectAttempt < RECONNECT_DELAY` empêche de boucler à 1000 tentatives/seconde quand le serveur est down. C'est le même mécanisme que le backoff dans `resilience/http_client.nim` mais en dur ici.

#### Boucle de lecture (`readLoop`, ligne 260)

```nim
proc readLoop(m9: M9Telemetry) {.async.} =
  while m9.enabled:
    if m9.status != csConnected or m9.socket == nil:
      await sleepAsync(100)
      continue

    try:
      let data = await m9.socket.recv(4096)
      if data.len == 0:
        m9.disconnect()  ## Déconnexion propre
        continue

      m9.readBuffer.add(data)
      ## Décoder les packets accumulés
      while m9.readBuffer.len >= PACKET_HEADER_SIZE:
        let header = decodeHeader(m9.readBuffer)
        if header.size < 0: break
        let packetEnd = PACKET_HEADER_SIZE + header.size
        if m9.readBuffer.len < packetEnd: break

        let payload = m9.readBuffer[PACKET_HEADER_SIZE .. packetEnd - 1]
        processReceivedPacket(m9, payload, header.ptype)
        m9.readBuffer = m9.readBuffer[packetEnd .. ^1]
    except:
      m9.disconnect()
```

**Buffering asynchrone** : Le buffer peut accumuler plusieurs packets entre deux itérations de la boucle. La boucle `while` interne décode tous les packets disponibles d'un coup. Sans cela, un `recv(4096)` qui reçoit 3 packets en même temps en traiterait qu'un seul, bloquant les deux suivants jusqu'au prochain `recv`.

### Idées d'amélioration (non implémentées)

1. **Protocol Buffers / Cap'n Proto** : Remplacer le protocole JSON binaire par un format binaire véritable (pas juste du JSON dans un header). Réduction de taille 50–70%.
2. **Compression** : Activer `zlib` sur le payload pour les gros états (`tlVerbose`).
3. **Chiffrement** : Ajouter un TLS-like pour les sockets TCP (même si le réseau est "trusted", un sniff réseau interne est possible).
4. **Batching** : Au lieu d'envoyer un packet par métrique, accumuler 10–50 métriques et les envoyer en un seul gros packet. Réduit le coût du header et améliore le throughput.
5. **Store-and-forward** : Si déconnecté, écrire les packets sur disque (fichier local) et les rejouer quand la connexion revient. Évite la perte de données pendant les pannes.

---

*Voir aussi : Chapitre 36 (Harness), Chapitre 38 (Dashboard), Chapitre 39 (Active Inference), Chapitre 44 (Résilience).*