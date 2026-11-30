## Agent Control Module
## ====================
## Embedded control interface for nimagent agents.
## Always imported; active only when configured via AgentConfig.control.
##
## Modes:
##   - File: polls agent_control.json each cycle
##   - Shell: interactive stdin command loop (--control flag or config.cli=true)
##   - Socket: TCP server for remote control (-d:withSocketControl + config.socket=true)
##
## Configuration via AgentConfig.control:
##   socket=false, cli=false  → no control (default)
##   socket=true              → TCP server
##   cli=true                 → shell interface (can be toggled via env/cmd)
##   port=9876, ip="localhost", crypto=false

import std/[json, os, strutils, tables, times, locks]
import agent
import core/agent_control_types
import runtime/trace
import tools/registry
import tools/permissions
import memory/basic_memory
import providers/base
import providers/retrieval
import core/security
import crypto/crypto_module

when defined(withHarness) and defined(withTelemetry):
  import cognitive_harness/telemetry

import std/asyncdispatch

when defined(withSocketControl):
  import std/asyncnet

# ─── AgentControl Implementation ───

type
  AgentControlImpl* = ref object of AgentControl
    agent*: Agent
    config*: ControlConfig
    controlFile*: string
    envFile*: string
    enabled*: bool
    pendingShutdown*: bool
    lastPollTime*: float
    commandQueue*: seq[JsonNode]
    lock*: Lock
    when defined(withHarness) and defined(withTelemetry):
      telemetry*: TelemetrySystem
    when defined(withSocketControl):
      tcpSocket*: AsyncSocket
      tcpClients*: seq[AsyncSocket]

const
  DEFAULT_CONTROL_FILE = "agent_control.json"
  DEFAULT_ENV_FILE = "agent_env.ini"

# ─── Env File Helpers ───

proc getEnvFilePath*(ctl: AgentControlImpl, agentDir: string = "."): string =
  if ctl.config.envPath.len > 0:
    return ctl.config.envPath
  if existsEnv("NIMAGENT_ENV_PATH"):
    return getEnv("NIMAGENT_ENV_PATH")
  return agentDir / DEFAULT_ENV_FILE

proc ensureEnvFile*(path: string) =
  ## Creates agent_env.ini with defaults if it doesn't exist.
  if fileExists(path):
    return
  let defaultContent = """# nimagent environment configuration
# Auto-generated on first agent launch

# Provider settings
NIMAGENT_MODEL=
NIMAGENT_SECURITY=standard
NIMAGENT_VISION=false
NIMAGENT_HEARTBEAT=0

# Logging
NIMAGENT_LOG_LEVEL=info

# Workspace
NIMAGENT_WORKSPACE=./workspace
"""
  writeFile(path, defaultContent)
  traceInfo("agent_control", "Created default env file: " & path)

proc loadEnvOverrides*(path: string): Table[string, string] =
  result = initTable[string, string]()
  if not fileExists(path):
    return
  for line in readFile(path).splitLines():
    let t = line.strip()
    if t.len == 0 or t[0] == '#': continue
    let eq = t.find('=')
    if eq > 0:
      result[t[0 ..< eq].strip()] = t[eq+1 .. ^1].strip()

proc applyEnvOverrides*(agent: Agent, env: Table[string, string]) =
  for key, value in env:
    case key.toUpperAscii():
    of "NIMAGENT_MODEL":
      if not agent.provider.isNil:
        agent.provider.setModel(value)
        traceInfo(agent.name, "Model updated via env: " & value)
    of "NIMAGENT_SECURITY":
      agent.securityLevel = case value.toLowerAscii():
        of "none": secNone
        of "standard": secStandard
        of "cognitif": secCognitif
        of "always": secAlways
        else: agent.securityLevel
      traceInfo(agent.name, "Security updated via env: " & $agent.securityLevel)
    of "NIMAGENT_VISION":
      if value.toLowerAscii() == "true": agent.modalities.incl(modVision)
      else: agent.modalities.excl(modVision)
    of "NIMAGENT_HEARTBEAT":
      agent.config.heartbeatMs = parseInt(value)
    of "NIMAGENT_LOG_LEVEL":
      setLogLevel case value.toLowerAscii():
        of "debug": lvlDebug
        of "info": lvlInfo
        of "action": lvlAction
        of "agent": lvlAgent
        of "error": lvlError
        else: lvlInfo
    else: discard

# ─── Command Execution ───

proc executeCommand*(ctl: AgentControlImpl, cmd: JsonNode): JsonNode =
  result = %*{ "ok": false, "error": "unknown command" }
  if not cmd.hasKey("command"):
    result["error"] = %"missing 'command' field"
    return

  let cs = cmd["command"].getStr().toLowerAscii()
  case cs:
  of "provider":
    if cmd.hasKey("name") and not ctl.agent.provider.isNil:
      ctl.agent.provider.setModel(cmd["name"].getStr())
    if cmd.hasKey("url") and not ctl.agent.provider.isNil:
      ctl.agent.provider.setBaseUrl(cmd["url"].getStr())
    if cmd.hasKey("key") and not ctl.agent.provider.isNil:
      ctl.agent.provider.setApiKey(cmd["key"].getStr())
    result = %*{ "ok": true, "message": "Provider updated" }

  of "retrieval":
    let action = if cmd.hasKey("action"): cmd["action"].getStr().toLowerAscii() else: "status"
    case action:
    of "status":
      if ctl.agent.retrievalEngine == nil:
        result = %*{ "ok": true, "active": false }
      else:
        result = %*{
          "ok": true,
          "active": true,
          "kind": $ctl.agent.retrievalEngine.kind,
          "model_family": $ctl.agent.retrievalEngine.modelFamily,
          "dim": ctl.agent.retrievalEngine.dim,
          "alive": ctl.agent.retrievalEngine.alive
        }
    of "backend":
      if ctl.agent.retrievalEngine == nil:
        result = %*{ "ok": false, "error": "No retrieval engine set" }
      elif cmd.hasKey("kind"):
        let kindStr = cmd["kind"].getStr().toLowerAscii()
        let kind = case kindStr:
          of "llm": ebkLLM
          of "local": ebkLocal
          of "hybrid": ebkHybrid
          of "null": ebkNull
          else: ctl.agent.retrievalEngine.kind
        ctl.agent.retrievalEngine.setBackendKind(kind)
        result = %*{ "ok": true, "kind": $kind }
      else:
        result = %*{ "ok": false, "error": "backend requires 'kind'" }
    of "model":
      if ctl.agent.retrievalEngine == nil:
        result = %*{ "ok": false, "error": "No retrieval engine set" }
      elif cmd.hasKey("name"):
        ctl.agent.retrievalEngine.setModel(cmd["name"].getStr())
        result = %*{ "ok": true, "model": cmd["name"].getStr() }
      else:
        result = %*{ "ok": false, "error": "model requires 'name'" }
    of "inject_provider":
      if ctl.agent.retrievalEngine == nil:
        result = %*{ "ok": false, "error": "No retrieval engine set" }
      elif ctl.agent.provider == nil:
        result = %*{ "ok": false, "error": "No LLM provider to inject" }
      else:
        ctl.agent.retrievalEngine.setLLMProvider(ctl.agent.provider)
        result = %*{ "ok": true, "message": "Injected LLM provider into retrieval engine" }
    of "flush":
      if ctl.agent.retrievalEngine == nil:
        result = %*{ "ok": false, "error": "No retrieval engine set" }
      else:
        ctl.agent.retrievalEngine.flushCache()
        result = %*{ "ok": true, "message": "Retrieval cache flushed" }
    else:
      result = %*{ "ok": false, "error": "Unknown retrieval action: " & action }

  of "telemetry":
    when defined(withHarness) and defined(withTelemetry):
      let action = if cmd.hasKey("action"): cmd["action"].getStr().toLowerAscii() else: "stats"
      case action:
      of "stats", "status":
        if ctl.telemetry != nil:
          result = telemetryGetStats(ctl.telemetry)
          result["ok"] = %true
        else:
          result = %*{ "ok": false, "error": "Telemetry not initialized" }
      of "enable", "on":
        if ctl.telemetry != nil:
          ctl.telemetry.m14.enabled = true
          if ctl.telemetry.m9 != nil: ctl.telemetry.m9.enabled = true
        result = %*{ "ok": true, "message": "Telemetry enabled" }
      of "disable", "off":
        if ctl.telemetry != nil:
          ctl.telemetry.m14.enabled = false
          if ctl.telemetry.m9 != nil: ctl.telemetry.m9.enabled = false
        result = %*{ "ok": true, "message": "Telemetry disabled" }
      else:
        result = %*{ "ok": false, "error": "Unknown telemetry action" }
    else:
      result = %*{ "ok": false, "error": "Telemetry not compiled (needs -d:withHarness -d:withTelemetry)" }

  of "crypto":
    let levelStr = if cmd.hasKey("level"): cmd["level"].getStr().toLowerAscii() else: "none"
    let level: CryptoLevel = case levelStr:
      of "none": clNone
      of "kyber": clKyber
      of "full": clFull
      else: clNone
    result = %*{ "ok": true, "message": "Crypto set to " & $level, "level": $level }

  of "tool":
    let action = if cmd.hasKey("action"): cmd["action"].getStr().toLowerAscii() else: "list"
    let tname = if cmd.hasKey("name"): cmd["name"].getStr() else: ""
    if ctl.agent.tools == nil:
      return %*{ "ok": false, "error": "No tool registry" }
    case action:
    of "disable":
      if ctl.agent.tools.tools.hasKey(tname):
        ctl.agent.tools.tools.del(tname)
        result = %*{ "ok": true, "message": "Disabled: " & tname }
      else:
        result = %*{ "ok": false, "error": "Tool not found: " & tname }
    of "list":
      var arr = newJArray()
      for n in ctl.agent.tools.tools.keys: arr.add(%n)
      result = %*{ "ok": true, "tools": arr }
    else:
      result = %*{ "ok": false, "error": "Unknown tool action" }

  of "logs":
    if cmd.hasKey("level"):
      let lvl = case cmd["level"].getStr().toLowerAscii():
        of "debug": lvlDebug
        of "info": lvlInfo
        of "action": lvlAction
        of "agent": lvlAgent
        of "error": lvlError
        else: lvlInfo
      setLogLevel(lvl)
      result = %*{ "ok": true, "level": cmd["level"].getStr() }
    else:
      result = %*{ "ok": true, "level": $currentTraceMode, "logFile": sessionLogFile }

  of "memory":
    let action = if cmd.hasKey("action"): cmd["action"].getStr().toLowerAscii() else: "dump"
    case action:
    of "dump":
      var msgs = newJArray()
      if ctl.agent.memory != nil:
        for i, m in ctl.agent.memory.messages:
          msgs.add(%*{ "index": i, "role": $m.role, "preview": m.content[0..<min(80,m.content.len)] })
      result = %*{ "ok": true, "count": ctl.agent.memory.messages.len, "messages": msgs }
    of "flush":
      if ctl.agent.memory != nil:
        ctl.agent.memory.messages = @[]
        result = %*{ "ok": true, "message": "Memory flushed" }
      else:
        result = %*{ "ok": false, "error": "No memory" }
    of "inject":
      let roleStr = if cmd.hasKey("role"): cmd["role"].getStr() else: "system"
      let content = if cmd.hasKey("content"): cmd["content"].getStr() else: ""
      let confirmed = if cmd.hasKey("confirm"): cmd["confirm"].getBool() else: false
      if not confirmed:
        return %*{ "ok": false, "error": "Injection requires confirm:true" }
      var role = System
      case roleStr.toLowerAscii():
        of "user": role = User
        of "assistant": role = Assistant
        of "tool": role = Tool
        else: role = System
      if ctl.agent.memory != nil:
        ctl.agent.memory.addMessage(Message(role: role, content: content))
        result = %*{ "ok": true, "message": "Injected " & roleStr }
      else:
        result = %*{ "ok": false, "error": "No memory" }
    else:
      result = %*{ "ok": false, "error": "Unknown memory action" }

  of "workspace":
    if cmd.hasKey("path"):
      let path = cmd["path"].getStr()
      var env = loadEnvOverrides(ctl.envFile)
      env["NIMAGENT_WORKSPACE"] = path
      var lines: seq[string] = @[]
      for k,v in env: lines.add(k & "=" & v)
      writeFile(ctl.envFile, lines.join("\n") & "\n")
      result = %*{ "ok": true, "path": path }
    else:
      result = %*{ "ok": false, "error": "workspace requires 'path'" }

  of "permissions":
    var arr = newJArray()
    if ctl.agent.tools != nil:
      for n,t in ctl.agent.tools.tools:
        arr.add(%*{ "tool": n, "perms": t.permissions.toJson() })
    result = %*{ "ok": true, "permissions": arr }

  of "env":
    if not cmd.hasKey("key") or not cmd.hasKey("value"):
      return %*{ "ok": false, "error": "env requires 'key' and 'value'" }
    let key = cmd["key"].getStr()
    let value = cmd["value"].getStr()
    var env = loadEnvOverrides(ctl.envFile)
    env[key] = value
    var lines: seq[string] = @[]
    for k,v in env: lines.add(k & "=" & v)
    writeFile(ctl.envFile, lines.join("\n") & "\n")
    applyEnvOverrides(ctl.agent, env)
    result = %*{ "ok": true, "message": key & "=" & value }

  of "status":
    var st = %*{
      "name": ctl.agent.name,
      "security": $ctl.agent.securityLevel,
      "modalities": $ctl.agent.modalities,
      "max_steps": ctl.agent.config.maxSteps,
      "log_level": $currentTraceMode,
      "tools": if ctl.agent.tools != nil: ctl.agent.tools.tools.len else: 0,
      "messages": if ctl.agent.memory != nil: ctl.agent.memory.messages.len else: 0,
      "retrieval": if ctl.agent.retrievalEngine != nil: %*{ "kind": $ctl.agent.retrievalEngine.kind, "alive": ctl.agent.retrievalEngine.alive, "dim": ctl.agent.retrievalEngine.dim } else: %false,
    }
    when defined(withHarness): st["harness"] = %true
    else: st["harness"] = %false
    result = %*{ "ok": true, "status": st }

  of "reload":
    let env = loadEnvOverrides(ctl.envFile)
    applyEnvOverrides(ctl.agent, env)
    result = %*{ "ok": true, "message": "Config reloaded" }

  of "shutdown":
    ctl.pendingShutdown = true
    result = %*{ "ok": true, "message": "Shutdown requested" }

  of "set":
    if not cmd.hasKey("field"):
      return %*{ "ok": false, "error": "set requires 'field'" }
    let field = cmd["field"].getStr()
    let value = if cmd.hasKey("value"): cmd["value"].getStr() else: ""
    case field.toLowerAscii():
    of "name":
      ctl.agent.name = value
      result = %*{ "ok": true, "field": "name", "value": value }
    of "config.maxsteps":
      ctl.agent.config.maxSteps = parseInt(value)
      result = %*{ "ok": true, "field": "config.maxSteps", "value": ctl.agent.config.maxSteps }
    of "config.systemprompt":
      ctl.agent.config.systemPrompt = value
      ctl.agent.memory.systemPrompt = value
      result = %*{ "ok": true, "field": "config.systemPrompt", "value": value }
    of "config.heartbeatms":
      ctl.agent.config.heartbeatMs = parseInt(value)
      result = %*{ "ok": true, "field": "config.heartbeatMs", "value": ctl.agent.config.heartbeatMs }
    of "config.control.cli":
      ctl.agent.config.control.cli = parseBool(value)
      result = %*{ "ok": true, "field": "config.control.cli", "value": ctl.agent.config.control.cli }
    of "config.control.socket":
      ctl.agent.config.control.socket = parseBool(value)
      result = %*{ "ok": true, "field": "config.control.socket", "value": ctl.agent.config.control.socket }
    of "config.control.port":
      ctl.agent.config.control.port = parseInt(value)
      result = %*{ "ok": true, "field": "config.control.port", "value": ctl.agent.config.control.port }
    of "config.control.ip":
      ctl.agent.config.control.ip = value
      result = %*{ "ok": true, "field": "config.control.ip", "value": value }
    of "config.autosavememory":
      ctl.agent.config.autoSaveMemory = parseBool(value)
      result = %*{ "ok": true, "field": "config.autoSaveMemory", "value": ctl.agent.config.autoSaveMemory }
    of "config.swarmenabled":
      ctl.agent.config.swarmEnabled = parseBool(value)
      result = %*{ "ok": true, "field": "config.swarmEnabled", "value": ctl.agent.config.swarmEnabled }
    of "config.maxsubagents":
      ctl.agent.config.maxSubAgents = parseInt(value)
      result = %*{ "ok": true, "field": "config.maxSubAgents", "value": ctl.agent.config.maxSubAgents }
    of "config.subagentmodel":
      ctl.agent.config.subAgentModel = value
      result = %*{ "ok": true, "field": "config.subAgentModel", "value": ctl.agent.config.subAgentModel }
    of "config.autonomyenabled":
      ctl.agent.config.autonomyEnabled = parseBool(value)
      result = %*{ "ok": true, "field": "config.autonomyEnabled", "value": ctl.agent.config.autonomyEnabled }
    of "securitylevel":
      let newLevel: SecurityLevel = case value.toLowerAscii():
        of "none": secNone
        of "standard": secStandard
        of "cognitif": secCognitif
        of "always": secAlways
        else: ctl.agent.securityLevel
      ctl.agent.securityLevel = newLevel
      result = %*{ "ok": true, "field": "securityLevel", "value": $newLevel }
    else:
      result = %*{ "ok": false, "error": "Unknown field: " & field }

  of "shell":
    let action = if cmd.hasKey("action"): cmd["action"].getStr().toLowerAscii() else: "status"
    case action:
    of "on", "enable":
      ctl.config.cli = true
      result = %*{ "ok": true, "message": "Shell enabled" }
    of "off", "disable":
      ctl.config.cli = false
      result = %*{ "ok": true, "message": "Shell disabled" }
    else:
      result = %*{ "ok": true, "shell": ctl.config.cli }

  of "mission":
    let action = if cmd.hasKey("action"): cmd["action"].getStr().toLowerAscii() else: "list"
    case action:
    of "list":
      ## Note: requires autonomy engine to be attached via registerMissionTools
      ## This command is a stub that returns a hint if no engine is present.
      result = %*{ "ok": true, "message": "Use list_missions tool or attach AutonomyEngine", "hint": "registerMissionTools(agent, engine)" }
    of "add":
      let objective = if cmd.hasKey("objective"): cmd["objective"].getStr() else: ""
      if objective.len == 0:
        result = %*{ "ok": false, "error": "mission add requires 'objective'" }
      else:
        let ctx = if cmd.hasKey("context"): cmd["context"].getStr() else: ""
        result = %*{ "ok": true, "message": "Mission queued (inject via add_mission tool)", "objective": objective, "context": ctx }
    else:
      result = %*{ "ok": false, "error": "Unknown mission action: " & action }

  else:
    result = %*{ "ok": false, "error": "Unknown command: " & cs }

# ─── File Polling ───

proc pollControlFile*(ctl: AgentControlImpl) {.async.} =
  if not fileExists(ctl.controlFile):
    return
  let mtime = getFileInfo(ctl.controlFile).lastWriteTime.toUnix.float
  if mtime <= ctl.lastPollTime:
    return
  ctl.lastPollTime = mtime
  var data: string
  try:
    data = readFile(ctl.controlFile)
  except: return
  var cmds: seq[JsonNode]
  try:
    let j = parseJson(data)
    if j.kind == JArray:
      for c in j: cmds.add(c)
    elif j.kind == JObject:
      cmds.add(j)
  except:
    traceError(ctl.agent.name, "Invalid control file JSON")
    return
  var results = newJArray()
  for c in cmds:
    results.add(executeCommand(ctl, c))
  let rf = ctl.controlFile.changeFileExt("result.json")
  writeFile(rf, pretty(%results))
  removeFile(ctl.controlFile)

# ─── Shell Interface ───

proc printShellHelp*() =
  echo """
nimagent shell control
======================
Commands:
  provider <name> [url] [key]  Switch provider
  telemetry [stats|on|off]     Query or toggle telemetry
  crypto <none|kyber|full>     Set crypto level
  tool disable|list <name>     Manage tools
  logs [level]                 Get/set log level
  retrieval [action]           Retrieval engine control
  set <field> <value>          Modify agent variable
  memory dump|flush|inject     Memory operations
  workspace <path>             Set workspace
  permissions                  List permissions
  env <key> <value>            Set env var
  status                       Show agent status
  reload                       Reload config
  shell on|off                 Toggle this shell
  shutdown                     Shutdown agent
  help                         Show this help
  quit                         Exit shell (agent keeps running)

Config (agent.config.control):
  envPath    — Path to env file (default: agent_env.ini)
  configPath — Path to control file (default: agent_control.json)
"""

proc runShellControl*(ctl: AgentControlImpl) {.async.} =
  ## Interactive shell control loop. Runs in a separate async task.
  if not ctl.config.cli:
    return
  echo "[CONTROL] Shell active. Type 'help' for commands, 'quit' to exit."
  while ctl.config.cli and not ctl.pendingShutdown:
    stdout.write("nimagent> ")
    stdout.flushFile()
    let line = stdin.readLine().strip()
    if line.len == 0: continue
    let parts = line.splitWhitespace()
    if parts.len == 0: continue

    let cmdStr = parts[0].toLowerAscii()
    if cmdStr == "quit":
      echo "[CONTROL] Shell exited."
      break
    if cmdStr == "help":
      printShellHelp()
      continue

    var cmdJson = %*{ "command": cmdStr }
    case cmdStr:
    of "provider":
      if parts.len > 1: cmdJson["name"] = %parts[1]
      if parts.len > 2: cmdJson["url"] = %parts[2]
      if parts.len > 3: cmdJson["key"] = %parts[3]
    of "telemetry":
      if parts.len > 1: cmdJson["action"] = %parts[1]
      else: cmdJson["action"] = %"stats"
    of "crypto":
      if parts.len > 1: cmdJson["level"] = %parts[1]
    of "tool":
      if parts.len > 1: cmdJson["action"] = %parts[1]
      if parts.len > 2: cmdJson["name"] = %parts[2]
    of "logs":
      if parts.len > 1: cmdJson["level"] = %parts[1]
    of "retrieval":
      if parts.len > 1: cmdJson["action"] = %parts[1]
      if parts.len > 2: cmdJson["kind"] = %parts[2]
      if parts.len > 2 and parts[1].toLowerAscii() == "model": cmdJson["name"] = %parts[2]
    of "memory":
      if parts.len > 1: cmdJson["action"] = %parts[1]
      if parts.len > 2: cmdJson["role"] = %parts[2]
      if parts.len > 3: cmdJson["content"] = %parts[3]
      if parts.len > 4 and parts[4] == "--confirm": cmdJson["confirm"] = %true
    of "workspace":
      if parts.len > 1: cmdJson["path"] = %parts[1]
    of "env":
      if parts.len > 2:
        cmdJson["key"] = %parts[1]
        cmdJson["value"] = %parts[2..^1].join(" ")
    of "set":
      if parts.len > 1: cmdJson["field"] = %parts[1]
      if parts.len > 2: cmdJson["value"] = %parts[2..^1].join(" ")
    of "shell":
      if parts.len > 1: cmdJson["action"] = %parts[1]
    else:
      discard

    let res = executeCommand(ctl, cmdJson)
    if res.hasKey("ok") and res["ok"].getBool():
      if res.hasKey("message"): echo "  ✓ ", res["message"].getStr()
      if res.hasKey("status"): echo pretty(res["status"])
      if res.hasKey("tools"):
        for t in res["tools"]: echo "    - ", t.getStr()
      if res.hasKey("messages"):
        for m in res["messages"]:
          echo "    [", m["index"].getInt(), "] ", m["role"].getStr(), ": ", m["preview"].getStr()
    else:
      echo "  ✗ ", res["error"].getStr()

# ─── TCP Socket (optional, -d:withSocketControl) ───

when defined(withSocketControl):
  proc handleTcpClient*(ctl: AgentControlImpl, client: AsyncSocket) {.async.} =
    while not client.isClosed():
      try:
        let line = await client.recvLine()
        if line.len == 0: break
        var cmd: JsonNode
        try:
          cmd = parseJson(line)
        except:
          await client.send($(%*{ "ok": false, "error": "Invalid JSON" }) & "\n")
          continue
        let res = executeCommand(ctl, cmd)
        await client.send($res & "\n")
      except:
        break
    client.close()

  proc tcpServerLoop*(ctl: AgentControlImpl) {.async.} =
    if not ctl.config.socket: return
    ctl.tcpSocket = newAsyncSocket()
    ctl.tcpSocket.setSockOpt(OptReuseAddr, true)
    ctl.tcpSocket.bindAddr(Port(ctl.config.port), ctl.config.ip)
    ctl.tcpSocket.listen()
    echo "[CONTROL] TCP server on ", ctl.config.ip, ":", ctl.config.port
    while ctl.enabled and not ctl.pendingShutdown:
      let client = await ctl.tcpSocket.accept()
      ctl.tcpClients.add(client)
      asyncCheck handleTcpClient(ctl, client)

  proc startTcpServer*(ctl: AgentControlImpl) {.async.} =
    if ctl.config.socket and ctl.tcpSocket == nil:
      asyncCheck tcpServerLoop(ctl)

  proc stopTcpServer*(ctl: AgentControlImpl) =
    ctl.enabled = false
    if ctl.tcpSocket != nil:
      ctl.tcpSocket.close()
      ctl.tcpSocket = nil
    for c in ctl.tcpClients:
      if not c.isClosed(): c.close()
    ctl.tcpClients = @[]

# ─── Lifecycle ───

proc initAgentControl*(agent: Agent, agentDir: string = "."): AgentControl =
  ## Creates control interface using agent.config.control settings.
  let cfg = agent.config.control
  let ef = if cfg.envPath.len > 0: cfg.envPath else: agentDir / DEFAULT_ENV_FILE
  let cf = if cfg.configPath.len > 0: cfg.configPath else: agentDir / DEFAULT_CONTROL_FILE

  # Charger les overrides env uniquement si le fichier existe ou si auto-create est active
  var envOverrides = initTable[string, string]()
  if cfg.autoCreateEnvFile:
    ensureEnvFile(ef)
    envOverrides = loadEnvOverrides(ef)
    applyEnvOverrides(agent, envOverrides)
  elif fileExists(ef):
    envOverrides = loadEnvOverrides(ef)
    applyEnvOverrides(agent, envOverrides)

  let impl = AgentControlImpl(
    agent: agent,
    config: cfg,
    controlFile: cf,
    envFile: ef,
    enabled: cfg.socket or cfg.cli,
    pendingShutdown: false,
    lastPollTime: 0.0,
    commandQueue: @[]
  )
  initLock(impl.lock)

  when defined(withHarness) and defined(withTelemetry):
    impl.telemetry = nil

  when defined(withSocketControl):
    impl.tcpSocket = nil
    impl.tcpClients = @[]

  if envOverrides.len > 0:
    traceInfo(agent.name, "Loaded " & $envOverrides.len & " env overrides")

  # Install callbacks
  impl.pollProc = proc(ctl: AgentControl) {.async.} =
    let self = cast[AgentControlImpl](ctl)
    if not self.enabled: return
    await pollControlFile(self)

  impl.startProc = proc(ctl: AgentControl) {.async.} =
    let self = cast[AgentControlImpl](ctl)
    when defined(withSocketControl):
      if self.config.socket:
        await startTcpServer(self)
    if self.config.cli:
      asyncCheck runShellControl(self)

  impl.stopProc = proc(ctl: AgentControl) =
    let self = cast[AgentControlImpl](ctl)
    when defined(withSocketControl):
      stopTcpServer(self)
    discard self

  impl.shutdownCheck = proc(ctl: AgentControl): bool =
    let self = cast[AgentControlImpl](ctl)
    return self.pendingShutdown

  result = impl
