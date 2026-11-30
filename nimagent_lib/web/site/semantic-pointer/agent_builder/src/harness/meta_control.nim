
import std/[json]

type
  DepthLevel* = enum
    Surface,   # Rapide, peu de contexte
    Normal,    # Équilibre standard
    Deep,      # Analyse exhaustive
    Recursive  # Analyse avec sous-tâches

  MetaControl* = ref object
    ## Gère l'allocation des ressources et la profondeur d'analyse.
    budgetTokens*: int
    usedTokens*: int
    currentDepth*: DepthLevel

proc newMetaControl*(budget: int = 50000): MetaControl =
  MetaControl(
    budgetTokens: budget,
    usedTokens: 0,
    currentDepth: Normal
  )

proc adjustDepth*(ctrl: MetaControl, uncertainty: float, urgency: float) =
  ## Aligne la profondeur de réflexion sur le besoin.
  if urgency > 0.9:
    ctrl.currentDepth = Surface # On n'a plus le temps de réfléchir
  elif uncertainty > 0.6:
    ctrl.currentDepth = Deep    # On a besoin de comprendre mieux
  else:
    ctrl.currentDepth = Normal

proc hasBudget*(ctrl: MetaControl): bool =
  ctrl.usedTokens < ctrl.budgetTokens
