
import std/[json, sets]

type
  CodingPreference* = ref object
    ## Définit le "caractère" technique de l'agent.
    language*: string
    allowedDependencies*: HashSet[string]
    forbiddenPatterns*: seq[string]
    refactorTolerance*: float # 0.0 (strict) à 1.0 (agressif)
    indentationStyle*: string

proc newCodingPreference*(lang: string = "nim"): CodingPreference =
  CodingPreference(
    language: lang,
    allowedDependencies: initHashSet[string](),
    forbiddenPatterns: @[],
    refactorTolerance: 0.2,
    indentationStyle: "spaces"
  )

proc isRefactorAllowed*(pref: CodingPreference, changeScope: float): bool =
  ## Décide si l'agent a le droit de refactoriser une telle portion de code.
  changeScope <= pref.refactorTolerance
