import std/[strutils, sequtils, terminal, asyncdispatch, options]
import assistant_daemon, assistant_cli_commands, assistant_config, conversation_history, assistant_mission

proc drawBox(title, content: string, width = 80): string =
  var res = ""
  res.add("┌─ " & title & " " & repeat("─", max(0, width - title.len - 4)) & "┐\n")
  for line in content.splitLines():
    var l = line
    if l.len > width - 4:
      l = l[0 .. width - 7] & "..."
    res.add("│ " & l & repeat(" ", max(0, width - l.len - 3)) & "│\n")
  res.add("└" & repeat("─", width - 2) & "┘\n")
  return res

proc renderTuiState*(daemon: AssistantDaemon): string =
  var output = "\n"
  
  # Status
  let statusRes = daemon.handleCliCommand("/status")
  let statusLines = statusRes.output.splitLines().filterIt(not it.startsWith("---"))
  output.add(drawBox("Status", statusLines.join("\n")))
  
  # Audit & Workspace (Dernier tour)
  var auditContent = "Aucun tour joué."
  var wsContent = "Aucun tour joué."
  if daemon.history.turns.len > 0:
    let auditRes = daemon.handleCliCommand("/audit")
    auditContent = auditRes.output.splitLines().filterIt(not it.startsWith("---")).join("\n")
    
    let wsRes = daemon.handleCliCommand("/workspace last")
    wsContent = wsRes.output
  
  output.add(drawBox("Dernier Audit", auditContent))
  output.add(drawBox("Dernier Workspace", wsContent))
  
  # Memory
  let memRes = daemon.handleCliCommand("/memory")
  let memLines = memRes.output.splitLines().filterIt(not it.startsWith("---"))
  output.add(drawBox("Mémoire Active", memLines.join("\n")))
  
  # Chat
  var chatContent = ""
  if daemon.history.turns.len == 0:
    chatContent = "Aucun échange."
  else:
    # Affiche les 3 derniers tours
    let startIdx = max(0, daemon.history.turns.len - 3)
    for i in startIdx ..< daemon.history.turns.len:
      let t = daemon.history.turns[i]
      chatContent.add("[User] " & t.userPrompt & "\n")
      chatContent.add("[Assistant] " & t.assistantResponse & "\n")
      if i < daemon.history.turns.len - 1:
        chatContent.add("\n")
  
  output.add(drawBox("Chat (Récent)", chatContent))
  
  return output

proc runTuiLoop*(daemon: AssistantDaemon) {.async.} =
  echo "Démarrage de la console TUI Interactive..."
  
  while true:
    stdout.write("\e[H\e[2J") # Clear screen ANSI
    echo renderTuiState(daemon)
    
    stdout.write("\n(TUI) >>> ")
    stdout.flushFile()
    
    var line = ""
    try:
      line = stdin.readLine()
    except EOFError:
      break
      
    line = line.strip()
    if line.len == 0: continue
    
    if line.startsWith("/"):
      let res = daemon.handleCliCommand(line)
      echo "\n[Système] " & res.output
      if res.shouldExit:
        break
      # Pause pour lire la commande
      echo "\nAppuyez sur Entrée pour continuer..."
      discard stdin.readLine()
    else:
      # Process turn
      echo "\n[Traitement en cours...]"
      discard await daemon.processTurn(line)
