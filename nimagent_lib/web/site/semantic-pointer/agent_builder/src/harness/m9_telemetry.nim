##
## M9: Télémétrie et Collecte de Données - BAS NIVEAU SOCKET
## Module OPTIONNEL - Poste de contrôle et d'observation
##
## Responsabilité:
## - Collecter les métriques cycles M1-M7 en temps réel
## - Envoyer au serveur via socket TCP binaire (pas HTTP - bas niveau)
## - Réception de commandes du serveur (re-configuration, pause, etc.)
##
## Protocole: [4 bytes: taille payload][N bytes: JSON]
## Non intrusif: si déconnecté, continue silencieusement
##

import std/[net, asyncnet, asyncdispatch, json, times, tables, strutils, options]
import harness_types, m1_router

type
  ## Niveau de détail de la télémétrie
  TelemetryLevel* = enum
    tlMinimal,      ## Seulement throughput et erreurs
    tlStandard,     ## + métriques M1-M7
    tlVerbose       ## + état complet

  ## Configuration de la connexion serveur (bas niveau socket)
  ServerConfig* = object
    host*: string
    port*: int
    agentId*: string
    useBinary*: bool           ## Si true, utilise MessagePack-like (à implémenter)
    reconnectDelayMs*: int      ## Délai entre tentatives de reconnexion

  ## Statut de connexion socket
  ConnectionStatus* = enum
    csDisconnected,
    csConnecting,
    csConnected,
    csError

  ## Données brutes à envoyer (éviter allocations dans hot path)
  TelemetryPacket* = object
    timestamp*: float
    cycleNum*: int
    agentId*: string
    payloadType*: uint8        ## 0=heartbeat, 1=cycle_metrics, 2=command_response
    jsonPayload*: string       ## Payload sérialisé

  ## Commande reçue du serveur
  ServerCommand* = enum
    scNone,
    scPause,
    scResume,
    scReconfigure,
    scShutdown,
    scPing              ## Ping/pong pour keepalive

  M9Telemetry* = ref object
    ## Module M9 - Télémétrie bas niveau
    config*: ServerConfig
    enabled*: bool
    level*: TelemetryLevel
    
    # Socket (bas niveau)
    socket*: AsyncSocket
    status*: ConnectionStatus
    readBuffer*: string        ## Buffer de lecture
    writeBuffer*: seq[string]  ## File d'attente d'envoi
    
    # Gestion connexion
    lastConnectAttempt*: float
    lastPingTime*: float
    lastPongTime*: float
    reconnectAttempts*: int
    maxReconnectAttempts*: int
    
    # Métriques
    bytesSent*: uint64
    bytesReceived*: uint64
    packetsSent*: uint64
    packetsDropped*: uint64   ## Si buffer plein
    
    # Commandes reçues
    commandQueue*: seq[ServerCommand]
    pendingReconfig*: JsonNode

# ============== Constantes du Protocole ==============

const
  PROTOCOL_VERSION = 1'u8
  PACKET_HEADER_SIZE = 5      ## 1 byte version + 4 bytes taille payload
  MAX_PACKET_SIZE = 65535     ## 64KB max
  MAX_WRITE_BUFFER = 1000     ## Max packets en attente
  HEARTBEAT_INTERVAL = 5.0    ## Secondes entre heartbeats
  RECONNECT_DELAY = 1.0       ## Secondes avant reconnexion

# ============== Initialisation ==============

proc defaultServerConfig*(agentId: string = "agent_001", 
                          host: string = "127.0.0.1",
                          port: int = 8766): ServerConfig =
  ## Configuration par défaut pour connexion socket bas niveau
  ## Note: port 8766 (différent du HTTP 8765)
  ServerConfig(
    host: host,
    port: port,
    agentId: agentId,
    useBinary: false,          ## JSON pour l'instant, MessagePack possible
    reconnectDelayMs: 1000
  )

proc initM9Telemetry*(config: ServerConfig = defaultServerConfig(),
                     level: TelemetryLevel = tlStandard): M9Telemetry =
  ## Initialise M9 avec socket TCP bas niveau
  result = M9Telemetry(
    config: config,
    enabled: true,
    level: level,
    socket: nil,
    status: csDisconnected,
    readBuffer: "",
    writeBuffer: @[],
    lastConnectAttempt: 0.0,
    lastPingTime: 0.0,
    lastPongTime: 0.0,
    reconnectAttempts: 0,
    maxReconnectAttempts: 10,
    bytesSent: 0,
    bytesReceived: 0,
    packetsSent: 0,
    packetsDropped: 0,
    commandQueue: @[],
    pendingReconfig: nil
  )

# ============== Protocole Binaire ==============

proc encodePacket(payload: string, payloadType: uint8 = 1): string =
  ## Encode un packet: [version:1][type:1][size:4][payload:N]
  ## Retourne la chaîne complète prête à envoyer
  let size = payload.len
  if size > MAX_PACKET_SIZE:
    return ""  ## Trop grand
  
  result = newString(PACKET_HEADER_SIZE + size)
  result[0] = char(PROTOCOL_VERSION)
  result[1] = char(payloadType)
  ## Big-endian size encoding
  result[2] = char((size shr 24) and 0xFF)
  result[3] = char((size shr 16) and 0xFF)
  result[4] = char((size shr 8) and 0xFF)
  result[5] = char(size and 0xFF)
  copyMem(addr result[6], unsafeAddr payload[0], size)

proc decodeHeader(data: string): tuple[version, ptype: uint8, size: int] =
  ## Décode l'en-tête d'un packet
  if data.len < PACKET_HEADER_SIZE:
    return (0'u8, 0'u8, -1)
  
  result.version = uint8(data[0])
  result.ptype = uint8(data[1])
  result.size = (int(data[2]) shl 24) or
                (int(data[3]) shl 16) or
                (int(data[4]) shl 8) or
                int(data[5])

# ============== Gestion Connexion ==============

proc tryConnect(m9: M9Telemetry) {.async.} =
  ## Tente de se connecter au serveur
  if m9.status == csConnected or m9.status == csConnecting:
    return
  
  if epochTime() - m9.lastConnectAttempt < RECONNECT_DELAY:
    return
  
  m9.status = csConnecting
  m9.lastConnectAttempt = epochTime()
  m9.reconnectAttempts += 1
  
  try:
    m9.socket = newAsyncSocket()
    # Mode non-bloquant avec timeout
    await m9.socket.connect(m9.config.host, Port(m9.config.port))
    m9.status = csConnected
    m9.reconnectAttempts = 0
    m9.lastPongTime = epochTime()
    echo "[M9] Connected to server at ", m9.config.host, ":", m9.config.port
    
    # Envoi identification initiale
    let handshake = %*{
      "type": "agent_hello",
      "agent_id": m9.config.agentId,
      "protocol_version": PROTOCOL_VERSION.int,
      "timestamp": epochTime(),
      "level": $m9.level
    }
    let packet = encodePacket($handshake, 0)
    if packet.len > 0:
      await m9.socket.send(packet)
      m9.bytesSent += uint64(packet.len)
      
  except:
    m9.status = csDisconnected
    m9.socket = nil
    if m9.reconnectAttempts >= m9.maxReconnectAttempts:
      echo "[M9] Max reconnection attempts reached, disabling"
      m9.enabled = false

proc disconnect(m9: M9Telemetry) =
  ## Déconnexion propre
  if m9.socket != nil:
    try:
      m9.socket.close()
    except OSError:
      let _ = "Socket already closed"
  m9.socket = nil
  m9.status = csDisconnected

proc maintainConnection(m9: M9Telemetry) {.async.} =
  ## Maintient la connexion vivante (auto-reconnect + heartbeat)
  if not m9.enabled:
    return
  
  let now = epochTime()
  
  # Vérifier si toujours connecté
  if m9.status == csConnected:
    # Check ping timeout
    if now - m9.lastPongTime > 30.0:
      echo "[M9] Server ping timeout, reconnecting..."
      m9.disconnect()
    
    # Envoi heartbeat périodique
    if now - m9.lastPingTime > HEARTBEAT_INTERVAL:
      let ping = %*{
        "type": "ping",
        "timestamp": now,
        "agent_id": m9.config.agentId
      }
      let packet = encodePacket($ping, 0)
      if packet.len > 0:
        try:
          await m9.socket.send(packet)
          m9.lastPingTime = now
          m9.bytesSent += uint64(packet.len)
        except:
          m9.disconnect()
  
  # Reconnexion si nécessaire
  if m9.status == csDisconnected and m9.enabled:
    await m9.tryConnect()

# ============== Réception Commandes ==============

proc processReceivedPacket(m9: M9Telemetry, payload: string, ptype: uint8) =
  ## Traite un packet reçu du serveur
  try:
    let json = parseJson(payload)
    
    case ptype:
    of 0:  ## Control/command packet
      if json.hasKey("command"):
        let cmd = json["command"].getStr
        case cmd:
        of "pause": m9.commandQueue.add(scPause)
        of "resume": m9.commandQueue.add(scResume)
        of "shutdown": m9.commandQueue.add(scShutdown)
        of "reconfigure": 
          m9.commandQueue.add(scReconfigure)
          if json.hasKey("config"):
            m9.pendingReconfig = json["config"]
        of "pong": 
          m9.lastPongTime = epochTime()
        else: discard
    
    of 3:  ## Config update
      if json.hasKey("config"):
        m9.pendingReconfig = json["config"]
    
    else: discard
    
    m9.bytesReceived += uint64(payload.len)
  except ValueError:
    ## Packet invalide, ignorer
    let _ = "Invalid packet skipped"

proc readLoop(m9: M9Telemetry) {.async.} =
  ## Boucle de lecture asynchrone (tourne en fond)
  while m9.enabled:
    if m9.status != csConnected or m9.socket == nil:
      await sleepAsync(100)
      continue
    
    try:
      # Lire tant qu'il y a des données
      let data = await m9.socket.recv(4096)
      if data.len == 0:
        # Déconnexion
        m9.disconnect()
        continue
      
      m9.readBuffer.add(data)
      
      # Parser les packets complets
      while m9.readBuffer.len >= PACKET_HEADER_SIZE:
        let (version, ptype, size) = decodeHeader(m9.readBuffer)
        
        if version != PROTOCOL_VERSION:
          # Version mismatch, skip byte
          m9.readBuffer = m9.readBuffer[1..^1]
          continue
        
        if size < 0 or size > MAX_PACKET_SIZE:
          # Header invalide, skip byte
          m9.readBuffer = m9.readBuffer[1..^1]
          continue
        
        if m9.readBuffer.len >= PACKET_HEADER_SIZE + size:
          # Packet complet disponible
          let payload = m9.readBuffer[PACKET_HEADER_SIZE..<PACKET_HEADER_SIZE+size]
          m9.readBuffer = m9.readBuffer[PACKET_HEADER_SIZE+size..^1]
          m9.processReceivedPacket(payload, ptype)
        else:
          # Attendre plus de données
          break
          
    except:
      m9.disconnect()
      await sleepAsync(100)

# ============== Envoi Données ==============

proc sendPacket*(m9: M9Telemetry, payload: string, ptype: uint8 = 1): bool =
  ## Envoie un packet au serveur (fire-and-forget, non bloquant)
  ## Retourne true si mis en file d'attente, false si drop
  if not m9.enabled or m9.isNil:
    return false
  
  if m9.status != csConnected:
    # Bufferiser si pas connecté
    if m9.writeBuffer.len < MAX_WRITE_BUFFER:
      let encoded = encodePacket(payload, ptype)
      if encoded.len > 0:
        m9.writeBuffer.add(encoded)
      return true
    else:
      m9.packetsDropped += 1
      return false
  
  # Envoi immédiat si connecté
  let encoded = encodePacket(payload, ptype)
  if encoded.len == 0:
    return false
  
  try:
    asyncCheck m9.socket.send(encoded)
    m9.bytesSent += uint64(encoded.len)
    m9.packetsSent += 1
    return true
  except:
    # Échec, bufferiser pour retry
    if m9.writeBuffer.len < MAX_WRITE_BUFFER:
      m9.writeBuffer.add(encoded)
    else:
      m9.packetsDropped += 1
    return false

proc flushWriteBuffer*(m9: M9Telemetry) {.async.} =
  ## Vide la file d'attente d'envoi
  if m9.status != csConnected or m9.writeBuffer.len == 0:
    return
  
  var toRemove: seq[int] = @[]
  for i, packet in m9.writeBuffer:
    try:
      await m9.socket.send(packet)
      m9.bytesSent += uint64(packet.len)
      toRemove.add(i)
    except:
      break  ## Arrêter au premier échec, retry plus tard
  
  # Retirer les packets envoyés
  for i in countdown(toRemove.high, 0):
    m9.writeBuffer.delete(toRemove[i])

# ============== Interface Haut Niveau ==============

proc formatCycleMetrics*(m9: M9Telemetry,
                         cycleNum: int,
                         duration: float,
                         vars: StateVariables,
                         weights: RoutingWeights,
                         policy: Policy,
                         pe: float,
                         stopped: bool): JsonNode =
  ## Formate les métriques d'un cycle
  case m9.level:
  of tlMinimal:
    %*{
      "type": "cycle_minimal",
      "cycle_num": cycleNum,
      "duration_ms": duration * 1000,
      "throughput_cps": if duration > 0: 1.0 / duration else: 0.0,
      "stopped": stopped
    }
  of tlStandard:
    %*{
      "type": "cycle_standard",
      "cycle_num": cycleNum,
      "timestamp": epochTime(),
      "duration_ms": duration * 1000,
      "state_vars": {
        "v1_precision": vars.v1_precision,
        "v2_arousal": vars.v2_arousal,
        "v3_fatigue": vars.v3_fatigue_level,
        "v4_threat": vars.v4_threat_imminent,
        "v5_urgency": vars.v5_urgency
      },
      "routing": {
        "perceptual_gain": weights.perceptual_gain,
        "pe_weight": weights.pe_weight,
        "policy_bias": weights.policy_bias,
        "decision_threshold": weights.decision_threshold,
        "write_enable_gain": weights.write_enable_gain
      },
      "policy": policy.name,
      "pe": pe,
      "stopped": stopped
    }
  of tlVerbose:
    %*{
      "type": "cycle_verbose",
      "cycle_num": cycleNum,
      "timestamp": epochTime(),
      "duration_ms": duration * 1000,
      "state_vars": {
        "v1": vars.v1_precision,
        "v2": vars.v2_arousal,
        "v3": vars.v3_fatigue_level,
        "v4": vars.v4_threat_imminent,
        "v5": vars.v5_urgency
      },
      "routing": weights,
      "policy": {
        "name": policy.name,
        "type": $policy.ptype,
        "value": policy.expected_value,
        "cost": policy.expected_cost
      },
      "pe": pe,
      "stopped": stopped
    }

proc recordCycle*(m9: M9Telemetry,
                  cycleNum: int,
                  duration: float,
                  vars: StateVariables,
                  weights: RoutingWeights,
                  policy: Policy,
                  pe: float,
                  stopped: bool) =
  ## Enregistre un cycle et l'envoie au serveur
  ## Appel depuis l'orchestrateur - doit être rapide !
  if not m9.enabled or m9.isNil:
    return
  
  let metrics = m9.formatCycleMetrics(cycleNum, duration, vars, weights, policy, pe, stopped)
  discard m9.sendPacket($metrics, 1)
  
  # Maintenance connexion (non-bloquant)
  asyncCheck m9.maintainConnection()

proc getCommand*(m9: M9Telemetry): ServerCommand =
  ## Récupère la prochaine commande du serveur (FIFO)
  if m9.isNil or m9.commandQueue.len == 0:
    return scNone
  result = m9.commandQueue[0]
  m9.commandQueue.delete(0)

proc getPendingReconfig*(m9: M9Telemetry): JsonNode =
  ## Récupère la configuration en attente
  if m9.isNil:
    return nil
  result = m9.pendingReconfig
  m9.pendingReconfig = nil

proc isConnected*(m9: M9Telemetry): bool =
  return m9 != nil and m9.status == csConnected

proc getStats*(m9: M9Telemetry): JsonNode =
  ## Statistiques de connexion
  if m9.isNil:
    return %*{"enabled": false}
  
  %*{
    "enabled": m9.enabled,
    "status": $m9.status,
    "connected": m9.isConnected,
    "agent_id": m9.config.agentId,
    "server": m9.config.host & ":" & $m9.config.port,
    "bytes_sent": m9.bytesSent,
    "bytes_received": m9.bytesReceived,
    "packets_sent": m9.packetsSent,
    "packets_dropped": m9.packetsDropped,
    "buffered": m9.writeBuffer.len,
    "reconnect_attempts": m9.reconnectAttempts
  }

proc start*(m9: M9Telemetry) {.async.} =
  ## Démarre la boucle de lecture
  if m9.enabled:
    await m9.readLoop()

proc shutdown*(m9: M9Telemetry) {.async.} =
  ## Arrêt propre
  if m9.isNil:
    return
  
  m9.enabled = false
  
  # Envoi message de fin si connecté
  if m9.status == csConnected:
    let goodbye = %*{
      "type": "agent_goodbye",
      "agent_id": m9.config.agentId,
      "timestamp": epochTime(),
      "reason": "shutdown"
    }
    discard m9.sendPacket($goodbye, 0)
    await sleepAsync(100)  ## Donner le temps d'envoyer
  
  await m9.flushWriteBuffer()
  m9.disconnect()
