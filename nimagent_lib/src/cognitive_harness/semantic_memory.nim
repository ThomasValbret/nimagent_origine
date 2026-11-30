
import std/[tables, json, strutils]

type
  SemanticFact* = object
    key*: string
    value*: string
    category*: string # Ex: "API", "Style", "Invariant"

  SemanticHarnessMemory* = ref object
    ## Bibliothèque de faits techniques et conventions.
    facts*: Table[string, SemanticFact]

proc newSemanticHarnessMemory*(): SemanticHarnessMemory =
  SemanticHarnessMemory(facts: initTable[string, SemanticFact]())

proc addFact*(mem: SemanticHarnessMemory, key, value, category: string) =
  mem.facts[key] = SemanticFact(key: key, value: value, category: category)

proc lookup*(mem: SemanticHarnessMemory, query: string): seq[SemanticFact] =
  ## Recherche simple par mot-clé (on pourra ajouter du vectoriel plus tard).
  result = @[]
  for k, v in mem.facts:
    if query.toLowerAscii in k.toLowerAscii:
      result.add(v)
