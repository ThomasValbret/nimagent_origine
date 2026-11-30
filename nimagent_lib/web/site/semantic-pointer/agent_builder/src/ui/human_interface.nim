## Interface de Contrôle Humain (Human Interface Hub)
## Regroupe les outils de monitoring CLI, le Dashboard et les outils de supervision.

import std/[strutils, asyncdispatch, json, terminal]
import ../agent
import ../core/security

proc drawHeader*(title: string) =
  eraseScreen()
  setCursorPos(0, 0)
  styledWriteLine(fgCyan, "=========================================================")
  styledWriteLine(fgWhite, "   ", title)
  styledWriteLine(fgCyan, "=========================================================")

proc displayStatus*(agent: Agent) =
  ## Affiche l'état actuel de l'agent de manière élégante
  styledWriteLine(fgYellow, "\n[AGENT STATUS] ", agent.name)
  echo " > Modèle : ", agent.config.model
  echo " > Sécurité : ", $agent.securityLevel
  echo " > Étapes : ", agent.memory.messages.len div 2
  echo "---------------------------------------------------------"

proc humanInteractionLoop*(agent: Agent) {.async.} =
  ## Une boucle CLI simplifiée pour le contrôle direct
  drawHeader("DEEP AGENT CONTROL INTERFACE")
  displayStatus(agent)

  while true:
    stdout.styledWrite(fgGreen, agent.name & " > ")
    let input = stdin.readLine().strip()

    if input.toLowerAscii() in ["quit", "exit"]:
      break

    if input.startsWith("/config"):
      # Exemple de commande de contrôle
      echo "Menu configuration (Modèle, Sécurité, etc.) - À implémenter"
      continue

    let response = await agent.chat(input)
    styledWriteLine(fgBlue, "\n" & agent.name & " : ", response, "\n")

proc monitorHarness*() =
  ## Interface spécifique pour surveiller le Harnais (M1-M7)
  drawHeader("HARNESS MONITORING (M1-M7)")
  echo "En attente de données du graphe sémantique..."
  # Ici on pourrait brancher une lecture du fichier de log du harnais
