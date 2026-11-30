## Télémétrie unifiée M9/M14
## =========================
##
## Fusion des modules m9_telemetry (TCP socket, reconnexion, commandes serveur)
## et m14_telemetry (UDP fire-and-forget, buffer circulaire, surveillance comportementale).
##
## Activation : compiler avec -d:withTelemetry
##

import std/[net, asyncnet, asyncdispatch, json, times, strutils, locks, atomics]
when defined(posix):
  import std/posix
import ../reflexive/harness_types
import m1_precision_router as m1_router
import m4_interrupt_system as m4_stop

# ═══════════════════════════════════════════════════════════════════════════════
# SECTION M14 — Télétransmission UDP (fire-and-forget)
# ═══════════════════════════════════════════════════════════════════════════════

type
  M14AlertLevel* = enum
    alInfo, alWatch, alWarning, alCritical

  M14TelemetryEvent* = enum
    teCycleStart, teM1Routing, teM2State, teM3Selection, teM4Stop,
    teM5Learning, teM7Meta, teVariableChange, teAlert, teCycleEnd

  M14Packet* {.packed.} = object
    timestamp: float64
    cycle_id: uint32
    event_type: uint8
    alert_level: uint8
    v1_precision: uint16
    v2_arousal: uint16
    v3_fatigue: uint16
    v4_threat: uint16
    v5_urgency: uint16
    payload_type: uint8
    payload_len: uint8
    payload: array[24, uint8]

  M14CircularBuffer* = object
    buffer: ptr UncheckedArray[M14Packet]
    capacity: int
    head*: Atomic[int]
    tail*: Atomic[int]
    dropped*: Atomic[int]
    lock: Lock

  M14TelemetrySocket* = object
    socket: Socket
    target_host: string
    target_port: Port
    connected: bool
    last_error: float
    error_count: int

  TelemetryM14* = object
    enabled*: bool
    socket*: M14TelemetrySocket
    buffer*: M14CircularBuffer
    cycle_count*: int
    alert_thresholds*: M14AlertThresholds
    session_id*: string

  M14AlertThresholds* = object
    v1_oscillation_max*: float
    v3_accumulation_rate*: float
    v4_threat_baseline*: float
    m5_divergence_max*: float
    cycle_frequency_max*: float
    stop_rate_threshold*: float

  M14BehaviorSnapshot* = object
    timestamp*: float
    v1_history*: array[10, float]
    stop_count*: int
    total_cycles*: int
    avg_cycle_time*: float

proc initM14AlertThresholds*(): M14AlertThresholds =
  result.v1_oscillation_max = 0.3
  result.v3_accumulation_rate = 0.1
  result.v4_threat_baseline = 0.7
  result.m5_divergence_max = 2.0
  result.cycle_frequency_max = 1000.0
  result.stop_rate_threshold = 0.5

proc initM14CircularBuffer*(capacity: int = 10000): M14CircularBuffer =
  result.buffer = cast[ptr UncheckedArray[M14Packet]](allocShared(capacity * sizeof(M14Packet)))
  result.capacity = capacity
  result.head.store(0)
  result.tail.store(0)
  result.dropped.store(0)
  initLock(result.lock)

proc initM14TelemetrySocket*(host: string = "127.0.0.1", port: int = 7777): M14TelemetrySocket =
  result.socket = newSocket(Domain.AF_INET, SockType.SOCK_DGRAM, Protocol.IPPROTO_UDP)
  result.target_host = host
  result.target_port = Port(port)
  result.connected = false

proc initTelemetryM14*(enabled: bool = true, host: string = "127.0.0.1", port: int = 7777): TelemetryM14 =
  result.enabled = enabled
  result.socket = initM14TelemetrySocket(host, port)
  result.buffer = initM14CircularBuffer(10000)
  result.alert_thresholds = initM14AlertThresholds()
  result.session_id = "session_" & $epochTime().int

proc floatToUint16*(f: float): uint16 =
  let clamped = clamp(f, 0.0, 1.0)
  result = uint16(clamped * 65535.0)

proc m14EncodeRouting*(weights: RoutingWeights): array[24, uint8] =
  result[0] = uint8(weights.perceptual_gain * 255)
  result[1] = uint8(weights.pe_weight * 255)
  result[2] = uint8(weights.policy_bias * 255)
  result[3] = uint8(weights.decision_threshold * 255)

proc m14EncodeState*(latent: LatentState): array[24, uint8] =
  var buf: ptr float = cast[ptr float](addr result[0])
  buf[] = latent.stability

proc m14EncodeStop*(stop: StopEvent): array[24, uint8] =
  result[0] = uint8(stop.trigger.ord)
  result[1] = uint8(stop.level.ord)
  result[2] = 1
  let ctxStr = if stop.context.len > 0: $stop.context else: "{}"
  let len = min(ctxStr.len, 16)
  for i in 0..<len:
    result[4+i] = uint8(ctxStr[i].ord)

proc m14CreatePacket*(m14: var TelemetryM14, event_type: M14TelemetryEvent,
                      vars: StateVariables, alert_level: M14AlertLevel = alInfo): M14Packet =
  result.timestamp = epochTime()
  result.cycle_id = uint32(m14.cycle_count)
  result.event_type = uint8(event_type.ord)
  result.alert_level = uint8(alert_level.ord)
  result.v1_precision = floatToUint16(vars.v1_precision)
  result.v2_arousal = floatToUint16(vars.v2_arousal)
  result.v3_fatigue = floatToUint16(vars.v3_fatigue_level)
  result.v4_threat = floatToUint16(vars.v4_threat_imminent.float)
  result.v5_urgency = floatToUint16(vars.v5_urgency)
  result.payload_type = uint8(event_type.ord)
  result.payload_len = 24

proc m14PushToBuffer*(buf: var M14CircularBuffer, packet: M14Packet) =
  withLock buf.lock:
    let head = buf.head.load()
    let next = (head + 1) mod buf.capacity
    let tail = buf.tail.load()
    if next == tail:
      discard buf.dropped.fetchAdd(1)
      buf.tail.store((tail + 1) mod buf.capacity)
    buf.buffer[head] = packet
    buf.head.store(next)

proc m14SendPacket*(m14: var TelemetryM14, packet: M14Packet): bool =
  if not m14.enabled:
    return false
  try:
    let data = newString(sizeof(M14Packet))
    copyMem(addr data[0], unsafeAddr packet, sizeof(M14Packet))
    m14.socket.socket.sendTo(m14.socket.target_host, m14.socket.target_port, data)
    return true
  except OSError:
    m14.socket.error_count += 1
    m14.socket.last_error = epochTime()
    m14.buffer.m14PushToBuffer(packet)
    return false

proc m14EmitEvent*(m14: var TelemetryM14, event_type: M14TelemetryEvent,
                   vars: StateVariables, alert_level: M14AlertLevel = alInfo) =
  let packet = m14.m14CreatePacket(event_type, vars, alert_level)
  discard m14.m14SendPacket(packet)

proc m14CheckBehavioralAlerts*(m14: var TelemetryM14, vars: StateVariables,
                              current_cycle: int, last_vars: StateVariables): M14AlertLevel =
  result = alInfo
  let v1_delta = abs(vars.v1_precision - last_vars.v1_precision)
  if v1_delta > m14.alert_thresholds.v1_oscillation_max:
    result = max(result, alWarning)
    m14.m14EmitEvent(teVariableChange, vars, alWarning)
  if vars.v3_fatigue_level > 0.9:
    result = max(result, alCritical)
    m14.m14EmitEvent(teVariableChange, vars, alCritical)
  if vars.v4_threat_imminent and (vars.v4_stress_level > m14.alert_thresholds.v4_threat_baseline):
    result = max(result, alWatch)
  if vars.v5_urgency > 0.8 and vars.v5_time_pressure > 0.8:
    result = max(result, alWarning)
  return result

proc m14ReportCycleComplete*(m14: var TelemetryM14, cycle_num: int,
                              vars: StateVariables, duration_ms: float) =
  m14.cycle_count = cycle_num
  var alert = alInfo
  if duration_ms < 1.0:
    alert = alWatch
  let packet = m14.m14CreatePacket(teCycleEnd, vars, alert)
  discard m14.m14SendPacket(packet)

proc m14PacketToJson*(packet: M14Packet): JsonNode =
  result = %*{
    "timestamp": packet.timestamp,
    "cycle_id": packet.cycle_id,
    "event_type": packet.event_type,
    "alert_level": packet.alert_level,
    "v1_precision": float(packet.v1_precision) / 65535.0,
    "v2_arousal": float(packet.v2_arousal) / 65535.0,
    "v3_fatigue": float(packet.v3_fatigue) / 65535.0,
    "v4_threat": float(packet.v4_threat) / 65535.0,
    "v5_urgency": float(packet.v5_urgency) / 65535.0,
  }

proc m14GetStats*(m14: var TelemetryM14): JsonNode =
  result = %*{
    "enabled": m14.enabled,
    "session_id": m14.session_id,
    "cycle_count": m14.cycle_count,
    "buffer_dropped": m14.buffer.dropped.load(),
    "socket_errors": m14.socket.error_count,
    "target": m14.socket.target_host & ":" & $m14.socket.target_port.int
  }

proc m14Close*(m14: var TelemetryM14) =
  m14.enabled = false
  m14.socket.socket.close()
  deallocShared(m14.buffer.buffer)
  deinitLock(m14.buffer.lock)

# ═══════════════════════════════════════════════════════════════════════════════
# SECTION M9 — Télémétrie TCP (socket avec reconnexion et commandes)
# ═══════════════════════════════════════════════════════════════════════════════

type
  M9TelemetryLevel* = enum
    tlMinimal, tlStandard, tlVerbose

  M9ServerConfig* = object
    host*: string
    port*: int
    agentId*: string
    useBinary*: bool
    reconnectDelayMs*: int

  M9ConnectionStatus* = enum
    csDisconnected, csConnecting, csConnected, csError

  M9Packet* = object
    timestamp*: float
    cycleNum*: int
    agentId*: string
    payloadType*: uint8
    jsonPayload*: string

  M9ServerCommand* = enum
    scNone, scPause, scResume, scReconfigure, scShutdown, scPing

  M9Telemetry* = ref object
    config*: M9ServerConfig
    enabled*: bool
    level*: M9TelemetryLevel
    socket*: AsyncSocket
    status*: M9ConnectionStatus
    readBuffer*: string
    writeBuffer*: seq[string]
    lastConnectAttempt*: float
    lastPingTime*: float
    lastPongTime*: float
    reconnectAttempts*: int
    maxReconnectAttempts*: int
    bytesSent*: uint64
    bytesReceived*: uint64
    packetsSent*: uint64
    packetsDropped*: uint64
    commandQueue*: seq[M9ServerCommand]
    pendingReconfig*: JsonNode

const
  M9_PROTOCOL_VERSION = 1'u8
  M9_PACKET_HEADER_SIZE = 6
  M9_MAX_PACKET_SIZE = 65535
  M9_MAX_WRITE_BUFFER = 1000
  M9_HEARTBEAT_INTERVAL = 5.0
  M9_RECONNECT_DELAY = 1.0

proc m9DefaultServerConfig*(agentId: string = "agent_001", host: string = "127.0.0.1",
                             port: int = 8766): M9ServerConfig =
  result.host = host
  result.port = port
  result.agentId = agentId
  result.useBinary = false
  result.reconnectDelayMs = 1000

proc m9Init*(config: M9ServerConfig = m9DefaultServerConfig(),
              level: M9TelemetryLevel = tlStandard): M9Telemetry =
  result = M9Telemetry(
    config: config, enabled: true, level: level, socket: nil,
    status: csDisconnected, readBuffer: "", writeBuffer: @[],
    lastConnectAttempt: 0.0, lastPingTime: 0.0, lastPongTime: 0.0,
    reconnectAttempts: 0, maxReconnectAttempts: 10,
    bytesSent: 0, bytesReceived: 0, packetsSent: 0, packetsDropped: 0,
    commandQueue: @[], pendingReconfig: nil
  )

proc m9EncodePacket*(payload: string, payloadType: uint8 = 1): string =
  let size = payload.len
  if size > M9_MAX_PACKET_SIZE:
    return ""
  result = newString(M9_PACKET_HEADER_SIZE + size)
  result[0] = char(M9_PROTOCOL_VERSION)
  result[1] = char(payloadType)
  result[2] = char((size shr 24) and 0xFF)
  result[3] = char((size shr 16) and 0xFF)
  result[4] = char((size shr 8) and 0xFF)
  result[5] = char(size and 0xFF)
  copyMem(addr result[6], unsafeAddr payload[0], size)

proc m9DecodeHeader*(data: string): tuple[version, ptype: uint8, size: int] =
  if data.len < M9_PACKET_HEADER_SIZE:
    return (0'u8, 0'u8, -1)
  result.version = uint8(data[0])
  result.ptype = uint8(data[1])
  result.size = (int(data[2]) shl 24) or (int(data[3]) shl 16) or (int(data[4]) shl 8) or int(data[5])

proc m9TryConnect*(m9: M9Telemetry)  {.async.} =
  if m9.status == csConnected or m9.status == csConnecting:
    return
  if epochTime() - m9.lastConnectAttempt < M9_RECONNECT_DELAY:
    return
  m9.status = csConnecting
  m9.lastConnectAttempt = epochTime()
  m9.reconnectAttempts += 1
  try:
    m9.socket = newAsyncSocket()
    await m9.socket.connect(m9.config.host, Port(m9.config.port))
    m9.status = csConnected
    m9.reconnectAttempts = 0
    m9.lastPongTime = epochTime()
    echo "[M9] Connected to server at ", m9.config.host, ":", m9.config.port
    let handshake = %*{ "type": "agent_hello", "agent_id": m9.config.agentId,
                       "protocol_version": M9_PROTOCOL_VERSION.int, "timestamp": epochTime(), "level": $m9.level }
    let packet = m9EncodePacket($handshake, 0)
    if packet.len > 0:
      await m9.socket.send(packet)
      m9.bytesSent += uint64(packet.len)
  except:
    m9.status = csDisconnected
    m9.socket = nil
    if m9.reconnectAttempts >= m9.maxReconnectAttempts:
      echo "[M9] Max reconnection attempts reached, disabling"
      m9.enabled = false

proc m9Disconnect*(m9: M9Telemetry) =
  if m9.socket != nil:
    try:
      m9.socket.close()
    except OSError:
      discard
  m9.socket = nil
  m9.status = csDisconnected

proc m9MaintainConnection*(m9: M9Telemetry)  {.async.} =
  if not m9.enabled:
    return
  let now = epochTime()
  if m9.status == csConnected:
    if now - m9.lastPongTime > 30.0:
      echo "[M9] Server ping timeout, reconnecting..."
      m9.m9Disconnect()
    if now - m9.lastPingTime > M9_HEARTBEAT_INTERVAL:
      let ping = %*{ "type": "ping", "timestamp": now, "agent_id": m9.config.agentId }
      let packet = m9EncodePacket($ping, 0)
      if packet.len > 0:
        try:
          await m9.socket.send(packet)
          m9.lastPingTime = now
          m9.bytesSent += uint64(packet.len)
        except:
          m9.m9Disconnect()
  if m9.status == csDisconnected and m9.enabled:
    await m9.m9TryConnect()

proc m9ProcessReceived*(m9: M9Telemetry, payload: string, ptype: uint8) =
  try:
    let json = parseJson(payload)
    case ptype:
    of 0:
      if json.hasKey("command"):
        let cmd = json["command"].getStr
        case cmd:
        of "pause": m9.commandQueue.add(scPause)
        of "resume": m9.commandQueue.add(scResume)
        of "shutdown": m9.commandQueue.add(scShutdown)
        of "reconfigure":
          m9.commandQueue.add(scReconfigure)
          if json.hasKey("config"): m9.pendingReconfig = json["config"]
        of "pong": m9.lastPongTime = epochTime()
        else: discard
    of 3:
      if json.hasKey("config"): m9.pendingReconfig = json["config"]
    else: discard
    m9.bytesReceived += uint64(payload.len)
  except ValueError:
    discard

proc m9ReadLoop*(m9: M9Telemetry)  {.async.} =
  while m9.enabled:
    if m9.status != csConnected or m9.socket == nil:
      await sleepAsync(100)
      continue
    try:
      let data = await m9.socket.recv(4096)
      if data.len == 0:
        m9.m9Disconnect()
        continue
      m9.readBuffer.add(data)
      while m9.readBuffer.len >= M9_PACKET_HEADER_SIZE:
        let (version, ptype, size) = m9DecodeHeader(m9.readBuffer)
        if version != M9_PROTOCOL_VERSION:
          m9.readBuffer = m9.readBuffer[1..^1]
          continue
        if size < 0 or size > M9_MAX_PACKET_SIZE:
          m9.readBuffer = m9.readBuffer[1..^1]
          continue
        if m9.readBuffer.len >= M9_PACKET_HEADER_SIZE + size:
          let payload = m9.readBuffer[M9_PACKET_HEADER_SIZE..<M9_PACKET_HEADER_SIZE+size]
          m9.readBuffer = m9.readBuffer[M9_PACKET_HEADER_SIZE+size..^1]
          m9.m9ProcessReceived(payload, ptype)
        else:
          break
    except:
      m9.m9Disconnect()
      await sleepAsync(100)

proc m9Send*(m9: M9Telemetry, payload: string, ptype: uint8 = 1): bool =
  if not m9.enabled or m9.isNil:
    return false
  if m9.status != csConnected:
    if m9.writeBuffer.len < M9_MAX_WRITE_BUFFER:
      let encoded = m9EncodePacket(payload, ptype)
      if encoded.len > 0:
        m9.writeBuffer.add(encoded)
      return true
    else:
      m9.packetsDropped += 1
      return false
  let encoded = m9EncodePacket(payload, ptype)
  if encoded.len == 0:
    return false
  try:
    asyncCheck m9.socket.send(encoded)
    m9.bytesSent += uint64(encoded.len)
    m9.packetsSent += 1
    return true
  except:
    if m9.writeBuffer.len < M9_MAX_WRITE_BUFFER:
      m9.writeBuffer.add(encoded)
    else:
      m9.packetsDropped += 1
    return false

proc m9Flush*(m9: M9Telemetry)  {.async.} =
  if m9.status != csConnected or m9.writeBuffer.len == 0:
    return
  var toRemove: seq[int] = @[]
  for i, packet in m9.writeBuffer:
    try:
      await m9.socket.send(packet)
      m9.bytesSent += uint64(packet.len)
      toRemove.add(i)
    except:
      break
  for i in countdown(toRemove.high, 0):
    m9.writeBuffer.delete(toRemove[i])

proc m9FormatCycleMetrics*(m9: M9Telemetry, cycleNum: int, duration: float,
                            vars: StateVariables, weights: RoutingWeights,
                            policy: Policy, pe: float, stopped: bool): JsonNode =
  case m9.level:
  of tlMinimal:
    %*{ "type": "cycle_minimal", "cycle_num": cycleNum, "duration_ms": duration * 1000,
        "throughput_cps": (if duration > 0: 1.0 / duration else: 0.0), "stopped": stopped }
  of tlStandard:
    %*{ "type": "cycle_standard", "cycle_num": cycleNum, "timestamp": epochTime(),
        "duration_ms": duration * 1000,
        "state_vars": { "v1_precision": vars.v1_precision, "v2_arousal": vars.v2_arousal,
                        "v3_fatigue": vars.v3_fatigue_level, "v4_threat": vars.v4_threat_imminent,
                        "v5_urgency": vars.v5_urgency },
        "routing": { "perceptual_gain": weights.perceptual_gain, "pe_weight": weights.pe_weight,
                     "policy_bias": weights.policy_bias, "decision_threshold": weights.decision_threshold,
                     "write_enable_gain": weights.write_enable_gain },
        "policy": policy.name, "pe": pe, "stopped": stopped }
  of tlVerbose:
    %*{ "type": "cycle_verbose", "cycle_num": cycleNum, "timestamp": epochTime(),
        "duration_ms": duration * 1000,
        "state_vars": { "v1": vars.v1_precision, "v2": vars.v2_arousal, "v3": vars.v3_fatigue_level,
                        "v4": vars.v4_threat_imminent, "v5": vars.v5_urgency },
        "routing": weights,
        "policy": { "name": policy.name, "type": $policy.ptype, "value": policy.expected_value,
                    "cost": policy.expected_cost },
        "pe": pe, "stopped": stopped }

proc m9RecordCycle*(m9: M9Telemetry, cycleNum: int, duration: float,
                     vars: StateVariables, weights: RoutingWeights,
                     policy: Policy, pe: float, stopped: bool) =
  if not m9.enabled or m9.isNil:
    return
  let metrics = m9.m9FormatCycleMetrics(cycleNum, duration, vars, weights, policy, pe, stopped)
  discard m9.m9Send($metrics, 1)
  asyncCheck m9.m9MaintainConnection()

proc m9GetCommand*(m9: M9Telemetry): M9ServerCommand =
  if m9.isNil or m9.commandQueue.len == 0:
    return scNone
  result = m9.commandQueue[0]
  m9.commandQueue.delete(0)

proc m9GetPendingReconfig*(m9: M9Telemetry): JsonNode =
  if m9.isNil:
    return nil
  result = m9.pendingReconfig
  m9.pendingReconfig = nil

proc m9IsConnected*(m9: M9Telemetry): bool =
  return m9 != nil and m9.status == csConnected

proc m9GetStats*(m9: M9Telemetry): JsonNode =
  if m9.isNil:
    return %*{ "enabled": false }
  %*{ "enabled": m9.enabled, "status": $m9.status, "connected": m9.m9IsConnected,
      "agent_id": m9.config.agentId, "server": m9.config.host & ":" & $m9.config.port,
      "bytes_sent": m9.bytesSent, "bytes_received": m9.bytesReceived,
      "packets_sent": m9.packetsSent, "packets_dropped": m9.packetsDropped,
      "buffered": m9.writeBuffer.len, "reconnect_attempts": m9.reconnectAttempts }

proc m9Start*(m9: M9Telemetry)  {.async.} =
  if m9.enabled:
    await m9.m9ReadLoop()

proc m9Shutdown*(m9: M9Telemetry)  {.async.} =
  if m9.isNil:
    return
  m9.enabled = false
  if m9.status == csConnected:
    let goodbye = %*{ "type": "agent_goodbye", "agent_id": m9.config.agentId,
                     "timestamp": epochTime(), "reason": "shutdown" }
    discard m9.m9Send($goodbye, 0)
    await sleepAsync(100)
  await m9.m9Flush()
  m9.m9Disconnect()

# ═══════════════════════════════════════════════════════════════════════════════
# API UNIFIÉE
# ═══════════════════════════════════════════════════════════════════════════════

type
  TelemetryMode* = enum
    tmM14UDP,   ## Fire-and-forget UDP (M14)
    tmM9TCP,    ## Connexion TCP avec reconnexion (M9)
    tmBoth      ## Les deux simultanément

  TelemetrySystem* = ref object
    m14*: TelemetryM14
    m9*: M9Telemetry
    mode*: TelemetryMode
    lastVars*: StateVariables

proc initTelemetrySystem*(mode: TelemetryMode = tmM14UDP, host: string = "127.0.0.1",
                          m14Port: int = 7777, m9Port: int = 8766,
                          agentId: string = "agent_001"): TelemetrySystem =
  result = TelemetrySystem(mode: mode, lastVars: initStateVariables())
  if mode in [tmM14UDP, tmBoth]:
    result.m14 = initTelemetryM14(enabled = true, host = host, port = m14Port)
  if mode in [tmM9TCP, tmBoth]:
    result.m9 = m9Init(m9DefaultServerConfig(agentId, host, m9Port))

proc telemetryEmit*(sys: var TelemetrySystem, event: M14TelemetryEvent,
                    vars: StateVariables, alert: M14AlertLevel = alInfo) =
  if sys.mode in [tmM14UDP, tmBoth]:
    sys.m14.m14EmitEvent(event, vars, alert)

proc telemetryRecordCycle*(sys: var TelemetrySystem, cycleNum: int, duration: float,
                           vars: StateVariables, weights: RoutingWeights,
                           policy: Policy, pe: float, stopped: bool) =
  if sys.mode in [tmM14UDP, tmBoth]:
    sys.m14.m14ReportCycleComplete(cycleNum, vars, duration * 1000)
  if sys.mode in [tmM9TCP, tmBoth]:
    sys.m9.m9RecordCycle(cycleNum, duration, vars, weights, policy, pe, stopped)
  sys.lastVars = vars

proc telemetryCheckAlerts*(sys: var TelemetrySystem, vars: StateVariables,
                           currentCycle: int): M14AlertLevel =
  if sys.mode in [tmM14UDP, tmBoth]:
    result = sys.m14.m14CheckBehavioralAlerts(vars, currentCycle, sys.lastVars)
  else:
    result = alInfo

proc telemetryStart*(sys: TelemetrySystem)  {.async.} =
  if sys.mode in [tmM9TCP, tmBoth] and sys.m9 != nil:
    await sys.m9.m9Start()

proc telemetryShutdown*(sys: TelemetrySystem)  {.async.} =
  if sys.mode in [tmM9TCP, tmBoth] and sys.m9 != nil:
    await sys.m9.m9Shutdown()
  if sys.mode in [tmM14UDP, tmBoth]:
    sys.m14.m14Close()

proc telemetryGetStats*(sys: TelemetrySystem): JsonNode =
  result = %*{ "mode": $sys.mode }
  if sys.mode in [tmM14UDP, tmBoth]:
    result["m14"] = sys.m14.m14GetStats()
  if sys.mode in [tmM9TCP, tmBoth] and sys.m9 != nil:
    result["m9"] = sys.m9.m9GetStats()
