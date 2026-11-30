
import std/[json, times]

type
  TaskStatus* = enum
    Idle, Planning, Executing, Verifying, Success, Failure

  AgentState* = ref object
    ## Représente la dynamique interne de l'agent à un instant T.
    currentGoal*: string
    status*: TaskStatus
    stepIndex*: int
    energy*: float       # 1.0 (frais) à 0.0 (épuisé/saturé)
    lastUpdate*: float
    data*: JsonNode      # Données volatiles (ex: chemin du fichier en cours)

proc newAgentState*(): AgentState =
  AgentState(
    currentGoal: "Veille passive",
    status: Idle,
    stepIndex: 0,
    energy: 1.0,
    lastUpdate: epochTime(),
    data: newJObject()
  )

proc update*(state: AgentState, goal: string, status: TaskStatus) =
  state.currentGoal = goal
  state.status = status
  state.lastUpdate = epochTime()

proc isSaturated*(state: AgentState): bool =
  ## Détecte si l'agent est en surcharge cognitive.
  state.energy < 0.2
