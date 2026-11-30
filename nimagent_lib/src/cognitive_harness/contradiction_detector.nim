
import std/[json, strutils]

type
  Contradiction* = object
    sourceA*: string
    sourceB*: string
    description*: string

  ContradictionDetector* = ref object
    ## Détecte les conflits entre les différentes sources de vérité.
    activeConflicts*: seq[Contradiction]

proc newContradictionDetector*(): ContradictionDetector =
  ContradictionDetector(activeConflicts: @[])

proc checkConflict*(det: ContradictionDetector, 
                  demand: string, 
                  codeContent: string): bool =
  ## Analyse simple pour détecter une contradiction flagrante.
  if "supprimer" in demand.toLowerAscii and "créer" in codeContent.toLowerAscii:
    det.activeConflicts.add(Contradiction(
      sourceA: "Demande",
      sourceB: "Code",
      description: "Conflit entre intention de suppression et action de création"
    ))
    return true
  return false
