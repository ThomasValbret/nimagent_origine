
import std/[os, json, strutils]

type
  VetoReason* = enum
    BudgetExceeded,
    DangerousAction,
    IncoherentState,
    UserInterruption

  HardStop* = ref object
    ## Disjoncteur de sécurité.
    maxFileChanges*: int
    forbiddenPaths*: seq[string]

proc newHardStop*(maxChanges: int = 5): HardStop =
  HardStop(
    maxFileChanges: maxChanges,
    forbiddenPaths: @["/etc", "/boot", "/root"]
  )

proc checkAction*(stop: HardStop, actionType: string, target: string): (bool, string) =
  ## Renvoie (Autorisé, Raison si refusé).
  for path in stop.forbiddenPaths:
    if target.startsWith(path):
      return (false, "Accès à un chemin système interdit : " & target)
  
  if actionType == "delete" and target == "/home/argonaute":
    return (false, "Tentative de suppression massive du dossier home !")
    
  return (true, "OK")

proc triggerVeto*(reason: VetoReason) {.noreturn.} =
  ## Arrêt d'urgence immédiat.
  echo "[VETO HARD STOP] Cause : ", reason
  quit(1)
