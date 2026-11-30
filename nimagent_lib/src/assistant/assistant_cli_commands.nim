import std/[strutils, asyncdispatch, options, sequtils, os]
import assistant_daemon, conversation_history, mission_workspace, assistant_config
import ../memory/[personal_memory_store, memory_candidate]

type
  CliCommandResult* = object
    handled*: bool
    shouldExit*: bool
    output*: string

proc handleCliCommand*(daemon: AssistantDaemon, input: string): CliCommandResult =
  let cmd = input.strip().toLowerAscii()
  result = CliCommandResult(handled: true, shouldExit: false, output: "")
  
  if cmd == "/help":
    result.output = """
Commandes disponibles :
  /help      : Affiche ce message
  /memory    : Affiche un résumé de la mémoire personnelle (sans secrets)
  /history   : Affiche l'historique conversationnel récent
  /workspace : Affiche le résumé du dernier espace de travail
  /audit     : Affiche les décisions du dernier tour
  /clear     : Efface l'historique conversationnel (la mémoire reste intacte)
  /exit      : Quitte l'assistant
"""
  elif cmd == "/exit" or cmd == "/quit":
    result.shouldExit = true
    result.output = "Fermeture de l'assistant..."
  elif cmd == "/clear":
    daemon.history.turns = @[]
    result.output = "Historique conversationnel effacé."
  elif cmd == "/history":
    if daemon.history.turns.len == 0:
      result.output = "L'historique est vide."
    else:
      result.output = daemon.history.getRecentContextBlock()
  elif cmd == "/workspace":
    if daemon.history.turns.len == 0:
      result.output = "Aucun tour n'a encore été joué."
    else:
      result.output = daemon.history.turns[^1].workspaceSummary
  elif cmd == "/audit":
    if daemon.history.turns.len == 0:
      result.output = "Aucun tour n'a encore été joué."
    else:
      let last = daemon.history.turns[^1]
      result.output = "--- Audit du dernier tour (" & last.turnId & ") ---\n" &
                      "Mode : " & last.mode & "\n" &
                      "Memory Gate : " & last.gateDecision & "\n" &
                      "Commit Status : " & last.commitStatus
  elif cmd.startsWith("/memory"):
    if daemon.deps.memoryBackends.isSome and daemon.deps.memoryBackends.get().personal.isSome:
      let pms = daemon.deps.memoryBackends.get().personal.get()
      var query = ""
      if cmd.startsWith("/memory search "):
        query = input.strip()[15..^1].strip()
      
      let allRecords = pms.searchPersonalMemory(query, maxResults = 10)
      var memStrs: seq[string] = @[]
      for r in allRecords:
        if r.kind != mckSecret and r.kind != mckSensitive:
          memStrs.add("- [" & $r.kind & "] " & r.content)
      
      if memStrs.len == 0:
        result.output = "Mémoire personnelle vide ou aucun résultat."
      else:
        result.output = "--- Mémoire Personnelle (Safe) ---\n" & memStrs.join("\n")
    else:
      result.output = "Aucun backend de mémoire personnelle n'est attaché."
  elif cmd == "/status":
    let pmsCount = if daemon.deps.memoryBackends.isSome and daemon.deps.memoryBackends.get().personal.isSome:
      daemon.deps.memoryBackends.get().personal.get().records.len
    else: 0
    let lastMode = if daemon.history.turns.len > 0: daemon.history.turns[^1].mode else: "N/A"
    
    result.output = "--- System Status ---\n" &
                    "Session ID : Active\n" &
                    "Turn Count : " & $daemon.turnCount & "\n" &
                    "Provider : " & daemon.config.providerName & "\n" &
                    "Model : " & daemon.config.modelName & "\n" &
                    "Memory Records : " & $pmsCount & "\n" &
                    "History Turns : " & $daemon.history.turns.len & "\n" &
                    "Last Mode : " & lastMode & "\n" &
                    "Patch Pipeline Armed : " & $daemon.config.enablePatchPipeline & "\n" &
                    "Promotion Attempted : " & $daemon.config.enablePromotion
  elif cmd == "/config":
    result.output = renderConfigSafe(daemon.config)
  elif cmd.startsWith("/provider"):
    let parts = input.strip().split(" ", 1)
    if parts.len == 2:
      daemon.config.providerName = parts[1].strip()
      result.output = "Provider changed to: " & daemon.config.providerName
    else:
      result.output = "Current Provider: " & daemon.config.providerName
  elif cmd.startsWith("/model"):
    let parts = input.strip().split(" ", 1)
    if parts.len == 2:
      daemon.config.modelName = parts[1].strip()
      result.output = "Model changed to: " & daemon.config.modelName
    else:
      result.output = "Current Model: " & daemon.config.modelName
  elif cmd == "/export-audit":
    # Just a mock export for now
    result.output = "Audit exported securely (mocked)."
  elif cmd == "/workspace last" or cmd == "/workspace":
    if daemon.history.turns.len == 0:
      result.output = "Aucun tour n'a encore été joué."
    else:
      result.output = daemon.history.turns[^1].workspaceSummary
  elif cmd == "/doctor":
    var ok = true
    var msgs: seq[string] = @["--- Doctor Report ---"]
    
    if daemon.config.providerName == "":
      msgs.add("[FAIL] Provider not configured")
      ok = false
    else:
      msgs.add("[OK] Provider: " & daemon.config.providerName)
      
    if getEnv(daemon.config.apiKeyEnvVar, "") == "":
      msgs.add("[WARN] API Key Env Var (" & daemon.config.apiKeyEnvVar & ") is empty")
    else:
      msgs.add("[OK] API Key is present")
      
    if not fileExists(daemon.config.memoryPath):
      msgs.add("[WARN] Memory path does not exist yet: " & daemon.config.memoryPath)
    else:
      msgs.add("[OK] Memory path accessible")
      
    if daemon.config.enablePromotion:
      msgs.add("[WARN] Promotions are ENABLED. (Should be disabled by default)")
      ok = false
    else:
      msgs.add("[OK] Promotions disabled by default")
      
    result.output = msgs.join("\n")
  else:
    result.handled = false
