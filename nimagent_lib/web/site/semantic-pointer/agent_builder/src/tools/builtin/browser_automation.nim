import ../../tools/macros
import std/[osproc, os, strutils]

@agent_tool
proc open_browser*(url: string, browserName: string = "firefox"): string =
  ## Ouvre le navigateur web (firefox, google-chrome) sur une URL spécifique.
  ## Il s'ouvrira au premier plan.
  let cmd = browserName & " " & quoteShell(url) & " &"
  discard execCmdEx(cmd)
  # On attend un peu que la fenêtre s'ouvre
  sleep(2000)
  return "Navigateur (" & browserName & ") ouvert sur : " & url

@agent_tool
proc browser_go_to*(url: string): string =
  ## Navigue vers une nouvelle URL dans le navigateur DÉJÀ OUVERT.
  ## Utilise les raccourcis OS : Ctrl+L (barre d'adresse) -> Tape l'URL -> Entrée.
  let cleanUrl = url.replace("'", "%27")
  let cmd = "xdotool key ctrl+l && sleep 0.5 && xdotool type --delay 20 '" & cleanUrl & "' && sleep 0.5 && xdotool key Return"
  let (outp, code) = execCmdEx(cmd)
  if code == 0: return "Navigation vers : " & url
  return "Erreur lors de la navigation: " & outp

@agent_tool
proc browser_zoom*(level: string = "reset"): string =
  ## Change le zoom du navigateur pour mieux voir les éléments.
  ## level peut être: "in" (Zoom +), "out" (Zoom -), ou "reset" (Zoom 100%).
  var keys = "ctrl+0"
  if level == "in": keys = "ctrl+plus"
  elif level == "out": keys = "ctrl+minus"
  
  let cmd = "xdotool key " & keys
  discard execCmdEx(cmd)
  return "Zoom du navigateur réglé sur : " & level
