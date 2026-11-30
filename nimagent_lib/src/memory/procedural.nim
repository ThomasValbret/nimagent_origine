## M6d - Procedural Memory (Memoire Procedurale)
## =============================================
##
# Habitudes et competences compilees (apprentissage par renforcement)
# Sequences d'actions en memoire musculaire
# Integration avec M5 Learning pour consolidation
##

import std/[tables, times, json, math, algorithm, strutils, os, sequtils]
import ../cognitive_harness/harness_types
import ../cognitive_harness/m16_semantic_pointers

type
  SkillLevel* = enum
    # Niveau de maîtrise d'une procedure
    slNovice      ## 0-25% - Apprentissage declaratif explicite
    slAdvanced    ## 25-50% - Debut d'automatisation
    slCompetent   ## 50-75% - Execution fluide
    slExpert      ## 75-90% - Maîtrise
    slMaster      ## 90-100% - Automatisation totale

  ProcedureStep* = object
    # Etape dans une procedure sequentielle
    id*: string
    action_type*: PolicyType     ## Type d'action (ptAct, ptThink, etc.)
    parameters*: JsonNode         ## Parametres specifiques
    preconditions*: seq[string]  ## Conditions requises
    expected_outcome*: string     ## Resultat attendu

  ProceduralUnit* = object
    # Unite procedurale (habitude ou competence)
    id*: string
    name*: string
    description*: string
    category*: string             ## "motor", "cognitive", "social", "tool"

    steps*: seq[ProcedureStep]
    step_count*: int
    skill_level*: SkillLevel
    proficiency*: float
    success_count*: int
    failure_count*: int
    execution_count*: int

    # Metriques
    avg_execution_time*: float   ## Temps moyen d'execution (ms)
    last_execution*: float       ## Dernier usage

    procedure_vector*: SemanticPointer

  ProceduralMemory* = ref object
    # Memoire procedurale type "habiletes"
    procedures*: Table[string, ProceduralUnit]

    # Indexation
    by_category*: Table[string, seq[string]]
    by_skill_level*: Table[SkillLevel, seq[string]]

    # Contexte d'execution
    current_procedure*: string    ## Procedure en cours d'execution
    current_step_idx*: int        ## Etape actuelle
    execution_stack*: seq[string] ## Pile d'appel (sous-procedures)

    # Compilation
    compilation_threshold*: int   ## Nb executions pour compiler
    min_practice_interval*: float ## Temps min entre pratiques

proc newProceduralMemory*(): ProceduralMemory =
  # Cree une nouvelle memoire procedurale
  ProceduralMemory(
    procedures: initTable[string, ProceduralUnit](),
    by_category: initTable[string, seq[string]](),
    by_skill_level: initTable[SkillLevel, seq[string]](),
    current_procedure: "",
    current_step_idx: 0,
    execution_stack: @[],
    compilation_threshold: 5,
    min_practice_interval: 60.0  # 1 minute
  )

proc addProcedure*(pm: ProceduralMemory, id, name, description, category: string): ProceduralUnit =
  # Ajoute une nouvelle procedure (mode declaratif initial)
  var proc_unit = ProceduralUnit(
    id: id,
    name: name,
    description: description,
    category: category,
    steps: @[],
    step_count: 0,
    skill_level: slNovice,
    proficiency: 0.0,
    success_count: 0,
    failure_count: 0,
    execution_count: 0,
    avg_execution_time: 0.0,
    last_execution: 0.0
  )

  pm.procedures[id] = proc_unit

  # Indexation
  if not pm.by_category.hasKey(category):
    pm.by_category[category] = @[]
  pm.by_category[category].add(id)

  if not pm.by_skill_level.hasKey(slNovice):
    pm.by_skill_level[slNovice] = @[]
  pm.by_skill_level[slNovice].add(id)

  return proc_unit

proc addStep*(pm: ProceduralMemory, procId: string, actionType: PolicyType,
              params: JsonNode, preconditions: seq[string] = @[]): ProcedureStep =
  # Ajoute une etape a une procedure
  if not pm.procedures.hasKey(procId):
    return ProcedureStep()

  let step = ProcedureStep(
    id: procId & "_step" & $pm.procedures[procId].steps.len,
    action_type: actionType,
    parameters: params,
    preconditions: preconditions,
    expected_outcome: ""
  )

  pm.procedures[procId].steps.add(step)
  pm.procedures[procId].step_count = pm.procedures[procId].steps.len

  return step

proc updateSkillLevel*(pm: ProceduralMemory, procId: string) =
  # Met a jour le niveau de competence base sur les statistiques
  if not pm.procedures.hasKey(procId): return

  var procUnit = pm.procedures[procId]
  let total = procUnit.success_count + procUnit.failure_count
  if total == 0: return

  let success_rate = procUnit.success_count.float / total.float
  let execution_factor = min(1.0, procUnit.execution_count.float / 20.0)  ## 20 executions = max

  # Calcul proficience combinee
  procUnit.proficiency = success_rate * 0.7 + execution_factor * 0.3

  # Determination niveau
  let old_level = procUnit.skill_level
  if procUnit.proficiency >= 0.90:
    procUnit.skill_level = slMaster
  elif procUnit.proficiency >= 0.75:
    procUnit.skill_level = slExpert
  elif procUnit.proficiency >= 0.50:
    procUnit.skill_level = slCompetent
  elif procUnit.proficiency >= 0.25:
    procUnit.skill_level = slAdvanced
  else:
    procUnit.skill_level = slNovice

  # Mise a jour index si changement
  if procUnit.skill_level != old_level:
    # Retirer de l'ancien niveau
    if pm.by_skill_level.hasKey(old_level):
      pm.by_skill_level[old_level] = pm.by_skill_level[old_level].filterIt(it != procId)
    # Ajouter au nouveau
    if not pm.by_skill_level.hasKey(procUnit.skill_level):
      pm.by_skill_level[procUnit.skill_level] = @[]
    pm.by_skill_level[procUnit.skill_level].add(procId)

proc recordExecution*(pm: ProceduralMemory, procId: string, success: bool,
                     executionTimeMs: float) =
  # Enregistre le resultat d'une execution
  if not pm.procedures.hasKey(procId): return

  var procUnit = pm.procedures[procId]
  procUnit.execution_count += 1
  procUnit.last_execution = epochTime()

  if success:
    procUnit.success_count += 1
  else:
    procUnit.failure_count += 1

  # Moyenne mobile pour temps d'execution
  let alpha = 0.3  ## Learning rate
  procUnit.avg_execution_time = procUnit.avg_execution_time * (1.0 - alpha) + executionTimeMs * alpha

  # Mise a jour niveau
  updateSkillLevel(pm, procId)

proc getNextStep*(pm: ProceduralMemory, procId: string, stepIdx: int): ProcedureStep =
  # Recupere la prochaine etape d'une procedure
  if not pm.procedures.hasKey(procId): return ProcedureStep()

  let procUnit = pm.procedures[procId]
  if stepIdx >= 0 and stepIdx < procUnit.steps.len:
    return procUnit.steps[stepIdx]
  return ProcedureStep()

proc isProcedureCompiled*(pm: ProceduralMemory, procId: string): bool =
  # Verifie si une procedure est compilee (maîtrisee)
  if not pm.procedures.hasKey(procId): return false
  let procUnit = pm.procedures[procId]
  return procUnit.skill_level >= slCompetent and procUnit.execution_count >= pm.compilation_threshold

proc getProcedureForContext*(pm: ProceduralMemory, context: string,
                              category: string = ""): seq[ProceduralUnit] =
  # Recherche les procedures pertinentes pour un contexte
  result = @[]

  for id, p in pm.procedures:
    # Filtrage categorie si specifiee
    if category != "" and p.category != category:
      continue

    # Recherche par nom ou description (simple)
    if context.toLower() in p.name.toLower() or
       context.toLower() in p.description.toLower():
      result.add(p)

  # Tri par competence (meilleures d'abord)
  result.sort(proc (a, b: ProceduralUnit): int =
    cmp(ord(b.skill_level), ord(a.skill_level))
  )

proc getAutomaticProcedures*(pm: ProceduralMemory): seq[ProceduralUnit] =
  # Recupere les procedures automatiques (expert/master)
  result = @[]
  for id, p in pm.procedures:
    if p.skill_level >= slExpert:
      result.add(p)

proc compileToAutomatic*(pm: ProceduralMemory, procId: string): bool =
  # Tente de compiler une procedure en habitudes automatiques
  # Retourne true si compilation reussie
  if not isProcedureCompiled(pm, procId):
    return false

  let procUnit = pm.procedures[procId]

  # La procedure est maintenant "muscle memory"
  # Elle peut s'executer sans supervision cognitive
  return true

proc getExecutionStats*(pm: ProceduralMemory, procId: string): JsonNode =
  # Statistiques d'execution d'une procedure
  if not pm.procedures.hasKey(procId):
    return %*{"error": "procedure_not_found"}

  let procUnit = pm.procedures[procId]
  let total = procUnit.success_count + procUnit.failure_count
  let success_rate = if total > 0: procUnit.success_count.float / total.float else: 0.0

  %*{
    "procedure_id": procId,
    "name": procUnit.name,
    "skill_level": $procUnit.skill_level,
    "proficiency": procUnit.proficiency,
    "executions": procUnit.execution_count,
    "successes": procUnit.success_count,
    "failures": procUnit.failure_count,
    "success_rate": success_rate,
    "avg_execution_time_ms": procUnit.avg_execution_time,
    "steps": procUnit.step_count,
    "is_compiled": isProcedureCompiled(pm, procId)
  }

proc saveToDisk*(pm: ProceduralMemory, filepath: string) =
  # Persiste la memoire procedurale
  var procsJson = newJArray()

  for id, p in pm.procedures:
    procsJson.add(%*{
      "id": p.id,
      "name": p.name,
      "description": p.description,
      "category": p.category,
      "skill_level": $p.skill_level,
      "proficiency": p.proficiency,
      "success_count": p.success_count,
      "failure_count": p.failure_count,
      "execution_count": p.execution_count,
      "avg_execution_time": p.avg_execution_time,
      "steps": p.step_count
    })

  let data = %*{"procedures": procsJson}
  writeFile(filepath, data.pretty())

proc loadFromDisk*(pm: ProceduralMemory, filepath: string) =
  # Charge la memoire procedurale
  if not fileExists(filepath): return

  let data = parseFile(filepath)
  if not data.hasKey("procedures"): return

  for j in data["procedures"]:
    let id = j["id"].getStr()
    let name = j["name"].getStr()
    let desc = j["description"].getStr()
    let cat = j["category"].getStr()

    discard addProcedure(pm, id, name, desc, cat)

    if pm.procedures.hasKey(id):
      pm.procedures[id].proficiency = j["proficiency"].getFloat()
      pm.procedures[id].success_count = j["success_count"].getInt()
      pm.procedures[id].failure_count = j["failure_count"].getInt()
      pm.procedures[id].execution_count = j["execution_count"].getInt()
      pm.procedures[id].avg_execution_time = j["avg_execution_time"].getFloat()

      # Restaurer niveau
      let levelStr = j["skill_level"].getStr()
      for level in SkillLevel:
        if $level == levelStr:
          pm.procedures[id].skill_level = level
          break

proc getGlobalStats*(pm: ProceduralMemory): JsonNode =
  # Statistiques globales
  var by_cat = newJObject()
  for cat, ids in pm.by_category:
    by_cat[cat] = %ids.len

  var by_level = newJObject()
  for level, ids in pm.by_skill_level:
    by_level[$level] = %ids.len

  var total_execs = 0
  var compiled_count = 0
  for id, p in pm.procedures:
    total_execs += p.execution_count
    if isProcedureCompiled(pm, id):
      compiled_count += 1

  %*{
    "total_procedures": pm.procedures.len,
    "compiled_procedures": compiled_count,
    "total_executions": total_execs,
    "by_category": by_cat,
    "by_skill_level": by_level
  }

