
import std/[json, tables]

type
  TaskModel* = ref object
    ## Définit le cadre et les contraintes d'une tâche spécifique.
    goal*: string
    constraints*: seq[string]
    techPreferences*: Table[string, string] # Ex: "language" -> "nim"
    safetyLevel*: int # 1 (souple) à 5 (strict)

proc newTaskModel*(goal: string): TaskModel =
  TaskModel(
    goal: goal,
    constraints: @[],
    techPreferences: initTable[string, string](),
    safetyLevel: 3
  )

proc addConstraint*(model: TaskModel, constraint: string) =
  model.constraints.add(constraint)

proc getStyle*(model: TaskModel): string =
  if model.techPreferences.hasKey("style"):
    return model.techPreferences["style"]
  return "standard"
