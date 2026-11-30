
import std/[times]

type
  InternalRegulation* = ref object
    ## Gère la "charge mentale" et la saturation de l'agent.
    pressure*: float     # 0.0 à 1.0
    effort*: float       # Énergie dépensée sur la tâche actuelle
    startTime*: float

proc newInternalRegulation*(): InternalRegulation =
  InternalRegulation(
    pressure: 0.0,
    effort: 0.0,
    startTime: epochTime()
  )

proc updateRegulation*(reg: InternalRegulation, loopCount: int, errorCount: int) =
  ## Calcule la pression interne basée sur la répétition et les échecs.
  reg.effort = loopCount.float * 0.1
  reg.pressure = (errorCount.float * 0.2) + (reg.effort * 0.5)
  
  if reg.pressure > 1.0: reg.pressure = 1.0

proc needsCoolDown*(reg: InternalRegulation): bool =
  ## Détecte si l'agent doit s'arrêter pour "respirer" (résumer/reset).
  reg.pressure > 0.8
