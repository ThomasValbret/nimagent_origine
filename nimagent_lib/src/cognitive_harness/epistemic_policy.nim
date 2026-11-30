
import std/[json]

type
  EpistemicGoal* = enum
    VerifySpec,    # Vérifier les exigences
    TraceCode,     # Suivre l'exécution
    CheckContext,  # Lire les fichiers environnants
    IdentifyRisk   # Évaluer les effets de bord

  EpistemicPolicy* = ref object
    ## Gère les actions destinées à réduire l'incertitude.
    uncertaintyThreshold*: float

proc newEpistemicPolicy*(threshold: float = 0.4): EpistemicPolicy =
  EpistemicPolicy(uncertaintyThreshold: threshold)

proc suggestInvestigation*(policy: EpistemicPolicy, uncertainty: float): seq[EpistemicGoal] =
  ## Suggère des actions si l'incertitude dépasse le seuil.
  result = @[]
  if uncertainty > policy.uncertaintyThreshold:
    result.add(VerifySpec)
    result.add(CheckContext)
  
  if uncertainty > 0.8:
    result.add(TraceCode)
