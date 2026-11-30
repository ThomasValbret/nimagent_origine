
import std/[json]
import ../core/types

type
  Policy* = enum
    Observe,   # Lire le code, explorer
    Think,     # Analyser, chercher des patterns
    Action,    # Patcher, modifier
    Test,      # Lancer les tests/compilation
    Ask,       # Demander clarification à l'humain
    Summarize  # Consolider la mémoire

  PolicyGate* = ref object
    ## Décide de la prochaine politique à adopter en fonction de l'état.
    history*: seq[Policy]

proc newPolicyGate*(): PolicyGate =
  PolicyGate(history: @[])

proc decideNext*(gate: PolicyGate, 
                urgency: float, 
                uncertainty: float, 
                lastError: bool): Policy =
  ## Logique de décision pour la boucle ReAct.
  
  if lastError:
    return Observe # En cas d'erreur, on retourne à l'observation
    
  if uncertainty > 0.7:
    return Ask # Si on est trop perdu, on demande à l'humain
    
  if uncertainty > 0.4:
    return Think # Si on a un doute raisonnable, on réfléchit
    
  if urgency > 0.8:
    return Action # Si c'est critique, on agit vite
    
  result = Observe # Par défaut, on observe
  gate.history.add(result)
