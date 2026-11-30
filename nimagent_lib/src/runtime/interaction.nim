## Interaction Module
## ==================
## Gestion de l'affichage console pour les agents.
## Decouple l'affichage utilisateur du systeme de logging (trace.nim).
## Permet trois niveaux de verbosite : Silent, Compact, Verbose.
##
## Usage:
##   import nimagent/runtime/interaction
##   let ui = newInteraction(level = ilCompact)
##   ui.info("Agent demarre")
##   ui.prompt("> ")
##   ui.status("mode=executing | cycles=5")

import std/[strutils, terminal, times]

type
  InteractionLevel* = enum
    ilSilent   ## Aucune sortie console (headless, tests)
    ilCompact  ## Statut + prompt uniquement (par defaut)
    ilVerbose  ## Tout : statut, prompt, commandes, debug

  InteractionStyle* = enum
    isPlain    ## Texte brut (redirection, fichiers)
    isAnsi     ## Couleurs ANSI (terminal interactif)

  InteractionConfig* = object
    level*: InteractionLevel
    style*: InteractionStyle
    showTimestamp*: bool
    agentName*: string

  Interaction* = ref object
    config*: InteractionConfig
    lastStatusLines*: int
    enabled*: bool

# ─── Construction ───

proc newInteraction*(level: InteractionLevel = ilCompact;
                   style: InteractionStyle = isAnsi;
                   showTimestamp: bool = false;
                   agentName: string = "Agent"): Interaction =
  Interaction(
    config: InteractionConfig(
      level: level,
      style: style,
      showTimestamp: showTimestamp,
      agentName: agentName
    ),
    lastStatusLines: 0,
    enabled: true
  )

# ─── Helpers ───

proc isInteractive*(ui: Interaction): bool =
  ui.enabled and ui.config.level != ilSilent

proc colorize*(ui: Interaction; text, colorCode: string): string =
  if ui.config.style == isAnsi:
    return "\e[" & colorCode & "m" & text & "\e[0m"
  return text

proc prefix*(ui: Interaction): string =
  var parts: seq[string] = @[]
  if ui.config.showTimestamp:
    parts.add $now().format("HH:mm:ss")
  if ui.config.agentName.len > 0:
    parts.add "[" & ui.config.agentName & "]"
  if parts.len > 0:
    return parts.join(" ") & " "
  return ""

# ─── Output methods ───

proc raw*(ui: Interaction; text: string) =
  if not ui.isInteractive: return
  echo text

proc info*(ui: Interaction; text: string) =
  if ui.config.level == ilSilent: return
  let colored = ui.colorize(ui.prefix() & text, "36")  # Cyan
  echo colored

proc success*(ui: Interaction; text: string) =
  if ui.config.level == ilSilent: return
  let colored = ui.colorize(ui.prefix() & text, "32")  # Green
  echo colored

proc warning*(ui: Interaction; text: string) =
  if ui.config.level == ilSilent: return
  let colored = ui.colorize(ui.prefix() & text, "33")  # Yellow
  echo colored

proc error*(ui: Interaction; text: string) =
  if ui.config.level == ilSilent: return
  let colored = ui.colorize(ui.prefix() & text, "31")  # Red
  echo colored

proc debug*(ui: Interaction; text: string) =
  if ui.config.level != ilVerbose: return
  let colored = ui.colorize(ui.prefix() & "[DEBUG] " & text, "90")  # Gray
  echo colored

# ─── Prompt ───

proc prompt*(ui: Interaction; text: string = "> ") =
  if not ui.isInteractive: return
  stdout.write(text)
  stdout.flushFile()

# ─── Status display ───

proc clearStatus*(ui: Interaction) =
  if ui.config.style != isAnsi or ui.lastStatusLines == 0: return
  for i in 0..<ui.lastStatusLines:
    stdout.write("\x1B[1A\x1B[2K")
  stdout.flushFile()
  ui.lastStatusLines = 0

proc status*(ui: Interaction; parts: seq[string]) =
  if not ui.isInteractive or ui.config.level == ilSilent: return
  ui.clearStatus()
  let line = ui.colorize("[AUTO] " & parts.join(" | "), "35")  # Magenta
  echo line
  ui.lastStatusLines = 1

# ─── Welcome / Help ───

proc welcome*(ui: Interaction; agentName: string) =
  if not ui.isInteractive: return
  ui.info("=== Chat Autonome ===")
  ui.info(agentName & " est en ligne avec autonomie active.")
  ui.info("Tapez 'help' pour la liste des commandes.")
  ui.raw("")

proc help*(ui: Interaction) =
  if not ui.isInteractive: return
  ui.raw("--- Commandes Chat Autonome ---")
  ui.raw("  mission:<objectif>  Ajouter une mission a l'autonomie")
  ui.raw("  pause               Mettre l'autonomie en pause")
  ui.raw("  resume              Reprendre l'autonomie")
  ui.raw("  status              Afficher le statut de l'autonomie")
  ui.raw("  stop                Arreter l'autonomie et quitter")
  ui.raw("  quit / exit         Quitter le chat autonome")
  ui.raw("  help                Afficher cette aide")
  ui.raw("  <message>           Envoyer un message a l'agent (chat normal)")
  ui.raw("--------------------------------")

# ─── Level switching ───

proc setLevel*(ui: Interaction; level: InteractionLevel) =
  ui.config.level = level

proc setStyle*(ui: Interaction; style: InteractionStyle) =
  ui.config.style = style
