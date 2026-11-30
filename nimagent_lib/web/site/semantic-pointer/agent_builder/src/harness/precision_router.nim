
import std/[json, tables]
import ../core/types

type
  Priority* = enum
    Low, Normal, High, Critical

  Signal* = object
    ## Un signal est une unité d'attention brute avant traitement.
    source*: string      # Ex: "filesystem", "compiler", "user"
    content*: string
    urgency*: float      # 0.0 à 1.0
    importance*: float   # 0.0 à 1.0
    metadata*: JsonNode

  Router* = ref object
    ## Le Precision Router filtre et priorise les signaux.
    threshold*: float
    activeSignals*: seq[Signal]

proc newRouter*(threshold: float = 0.5): Router =
  Router(threshold: threshold, activeSignals: @[])

proc route*(router: Router, signals: seq[Signal]): seq[Signal] =
  ## Sélectionne les signaux qui méritent un traitement immédiat.
  result = @[]
  for s in signals:
    # Formule bayésienne simplifiée : urgence * importance
    let weight = s.urgency * s.importance
    if weight >= router.threshold:
      result.add(s)
  
  # On trie par poids décroissant
  # (Ici on pourrait plus tard injecter le moteur Semantic Pointer)
