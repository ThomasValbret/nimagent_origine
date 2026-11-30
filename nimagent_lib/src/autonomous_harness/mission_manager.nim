## Mission Manager
## ================
## Orchestration de missions long terme multi-agents avec scheduling,
## persistance, templates, dependances, evenements, et resume utilisateur.
##
## Independant du systeme de controle CLI/socket.
## Utilisable directement: let mm = initMissionControl(agent)

import std/[json, os, strutils, times, tables, sequtils]
import ./long_term_task
import ../runtime/trace
import ../utils/json_compat

# ─── Types ───

type
  MissionPriority* = enum
    mpLow, mpNormal, mpHigh, mpCritical

  MissionRecurrence* = enum
    mrOnce, mrIntervalMinutes, mrIntervalHours, mrDaily, mrOnBoot

  MissionEvent* = enum
    meCreated, meStarted, meStepStarted, meStepCompleted, meStepFailed,
    meStepSkipped, meStepRetrying, mePaused, meResumed, meCompleted,
    meFailed, meCancelled, meDependencyMet, meDependencyBlocked

  MissionEventHandler* = proc(event: MissionEvent; missionId: string;
                               detail: JsonNode) {.closure.}

  MissionDependency* = object
    missionId*: string
    requiredStatus*: TaskStatus         ## Default: Completed

  MissionHistoryEntry* = object
    timestamp*: Time
    event*: MissionEvent
    detail*: string

  MissionTemplate* = object
    id*: string
    name*: string
    description*: string
    defaultSteps*: seq[tuple[desc: string; deps: seq[string]; tags: seq[string]]]
    defaultPriority*: MissionPriority
    defaultRecurrence*: MissionRecurrence
    defaultIntervalMinutes*: int
    defaultTags*: seq[string]

  MissionState* = ref object
    task*: LongTermTask
    priority*: MissionPriority
    recurrence*: MissionRecurrence
    intervalMinutes*: int           ## For mrIntervalMinutes/Hours
    lastRunAt*: Time
    nextRunAt*: Time
    enabled*: bool
    notes*: string                  ## Human-readable status notes
    autoStart*: bool                ## Start immediately when scheduled
    templateId*: string             ## Which template this mission came from
    tags*: seq[string]              ## Mission-level tags
    dependsOn*: seq[MissionDependency] ## Inter-mission dependencies
    paused*: bool                 ## Per-mission pause
    history*: seq[MissionHistoryEntry]
    localEventHandler*: MissionEventHandler ## Optional handler for this mission only

  MissionControl* = ref object
    missions*: Table[string, MissionState]
    activeMissionId*: string
    defaultPriority*: MissionPriority
    persistPath*: string
    historyLimit*: int              ## Max completed missions to keep
    templates*: Table[string, MissionTemplate]
    globalEventHandlers*: seq[MissionEventHandler]

# ─── Priority helpers ───

proc priorityValue(p: MissionPriority): int =
  case p:
  of mpLow: 1
  of mpNormal: 2
  of mpHigh: 3
  of mpCritical: 4

proc `>`*(a, b: MissionPriority): bool =
  priorityValue(a) > priorityValue(b)

# ─── Event emission ───

proc emitEvent*(mc: MissionControl; ms: MissionState; event: MissionEvent;
               detail: string = "") =
  ## Emit a mission event to all handlers and history.
  let entry = MissionHistoryEntry(
    timestamp: getTime(),
    event: event,
    detail: detail
  )
  ms.history.add(entry)
  ## Trim history if too long
  if ms.history.len > 500:
    ms.history = ms.history[^500 .. ^1]

  let node = if detail.len > 0: %*{"detail": detail} else: newJObject()
  for handler in mc.globalEventHandlers:
    handler(event, ms.task.id, node)
  if ms.localEventHandler != nil:
    ms.localEventHandler(event, ms.task.id, node)

  ## Also forward step events to the task's step event handler
  if ms.task.onStepEvent != nil:
    let stepEvent = case event:
      of meStepStarted: seStarted
      of meStepCompleted: seCompleted
      of meStepFailed: seFailed
      of meStepSkipped: seSkipped
      of meStepRetrying: seRetrying
      else: seStarted
    if event in {meStepStarted, meStepCompleted, meStepFailed, meStepSkipped, meStepRetrying}:
      ms.task.onStepEvent("", stepEvent, node)

# ─── Templates ───

proc registerTemplate*(mc: MissionControl; tmpl: MissionTemplate) =
  mc.templates[tmpl.id] = tmpl

proc loadDefaultTemplates*(mc: MissionControl) =
  ## Charge des templates courants utiles.
  mc.registerTemplate(MissionTemplate(
    id: "code",
    name: "Code Task",
    description: "Developpement, refactor, ou debug de code.",
    defaultSteps: @[
      ("Analyser le probleme et les contraintes", @[], @["analysis"]),
      ("Concevoir la solution", @[], @["design"]),
      ("Implementer le code", @[], @["impl"]),
      ("Tester et valider", @["2_"], @["test"])
    ],
    defaultPriority: mpNormal,
    defaultRecurrence: mrOnce,
    defaultIntervalMinutes: 0,
    defaultTags: @["dev"]
  ))
  mc.registerTemplate(MissionTemplate(
    id: "research",
    name: "Research Task",
    description: "Recherche d'information, veille, ou documentation.",
    defaultSteps: @[
      ("Definir la question de recherche", @[], @[]),
      ("Collecter les sources", @[], @[]),
      ("Synthetiser les findings", @["1_"], @[]),
      ("Rediger le rapport", @["2_"], @[])
    ],
    defaultPriority: mpNormal,
    defaultRecurrence: mrOnce,
    defaultIntervalMinutes: 0,
    defaultTags: @["research"]
  ))
  mc.registerTemplate(MissionTemplate(
    id: "monitor",
    name: "Monitoring Task",
    description: "Surveillance d'une metrique ou d'un service.",
    defaultSteps: @[
      ("Verifier l'etat actuel", @[], @[]),
      ("Comparer avec les seuils", @[], @[]),
      ("Escalader si necessaire", @[], @[])
    ],
    defaultPriority: mpHigh,
    defaultRecurrence: mrIntervalMinutes,
    defaultIntervalMinutes: 5,
    defaultTags: @["infra", "monitoring"]
  ))
  mc.registerTemplate(MissionTemplate(
    id: "review",
    name: "Review Task",
    description: "Revue de code, PR, ou document.",
    defaultSteps: @[
      ("Lire le contenu a reviewer", @[], @[]),
      ("Identifier les problemes", @[], @[]),
      ("Rediger les commentaires", @["1_"], @[]),
      ("Valider la reponse", @["2_"], @[])
    ],
    defaultPriority: mpNormal,
    defaultRecurrence: mrOnce,
    defaultIntervalMinutes: 0,
    defaultTags: @["review"]
  ))

# ─── Construction ───

proc initMissionControl*(persistPath: string = "missions.json",
                         historyLimit: int = 100): MissionControl =
  result = MissionControl(
    missions: initTable[string, MissionState](),
    activeMissionId: "",
    defaultPriority: mpNormal,
    persistPath: persistPath,
    historyLimit: historyLimit,
    templates: initTable[string, MissionTemplate](),
    globalEventHandlers: @[]
  )
  result.loadDefaultTemplates()
  if fileExists(persistPath):
    try:
      let data = parseFile(persistPath)
      if data.kind == JArray:
        for node in data:
          if node.hasKey("task"):
            let task = fromJsonTask(node{"task"})
            let ms = MissionState(
              task: task,
              priority: parseEnum[MissionPriority](node{"priority"}.getStr("mpNormal")),
              recurrence: parseEnum[MissionRecurrence](node{"recurrence"}.getStr("mrOnce")),
              intervalMinutes: node{"intervalMinutes"}.getInt(0),
              lastRunAt: fromUnix(node{"lastRunAt"}.getInt(0)),
              nextRunAt: fromUnix(node{"nextRunAt"}.getInt(0)),
              enabled: node{"enabled"}.getBool(true),
              notes: node{"notes"}.getStr(""),
              autoStart: node{"autoStart"}.getBool(true),
              templateId: node{"templateId"}.getStr(""),
              tags: if node.hasKey("tags"): node{"tags"}.mapIt(it.getStr()) else: @[],
              dependsOn: @[],
              paused: node{"paused"}.getBool(false),
              history: @[],
              localEventHandler: nil
            )
            ## Rebuild dependencies
            if node.hasKey("dependsOn") and node{"dependsOn"}.kind == JArray:
              for depNode in node{"dependsOn"}:
                ms.dependsOn.add(MissionDependency(
                  missionId: depNode{"missionId"}.getStr(),
                  requiredStatus: parseEnum[TaskStatus](depNode{"requiredStatus"}.getStr("Completed"))
                ))
            ## Rebuild history
            if node.hasKey("history") and node{"history"}.kind == JArray:
              for hnode in node{"history"}:
                ms.history.add(MissionHistoryEntry(
                  timestamp: fromUnix(hnode{"timestamp"}.getInt(0)),
                  event: parseEnum[MissionEvent](hnode{"event"}.getStr("meCreated")),
                  detail: hnode{"detail"}.getStr("")
                ))
            result.missions[task.id] = ms
            if result.activeMissionId.len == 0 and task.status in [Idle, Active, Retrying]:
              result.activeMissionId = task.id
    except:
      traceInfo("mission_manager", "Failed to load missions from " & persistPath)

# ─── Event handlers ───

proc onEvent*(mc: MissionControl; handler: MissionEventHandler) =
  ## Register a global event handler.
  mc.globalEventHandlers.add(handler)

proc onEvent*(ms: MissionState; handler: MissionEventHandler) =
  ## Register a local event handler for this mission only.
  ms.localEventHandler = handler

# ─── CRUD ───

proc addMission*(mc: MissionControl; objective, context: string;
                 owner: string = "agent"; priority: MissionPriority = mpNormal;
                 recurrence: MissionRecurrence = mrOnce;
                 intervalMinutes: int = 0; autoStart: bool = true;
                 tags: seq[string] = @[];
                 dependsOn: seq[MissionDependency] = @[]): string =
  let task = newLongTermTask(objective, context, owner, tags = tags)
  let ms = MissionState(
    task: task,
    priority: priority,
    recurrence: recurrence,
    intervalMinutes: intervalMinutes,
    lastRunAt: Time(),
    nextRunAt: if recurrence == mrOnBoot: getTime() else: Time(),
    enabled: true,
    notes: "Created",
    autoStart: autoStart,
    templateId: "",
    tags: tags,
    dependsOn: dependsOn,
    paused: false,
    history: @[],
    localEventHandler: nil
  )
  mc.missions[task.id] = ms
  if mc.activeMissionId.len == 0:
    mc.activeMissionId = task.id
  mc.emitEvent(ms, meCreated, "owner=" & owner)
  result = task.id

proc createFromTemplate*(mc: MissionControl; templateId, objective, context: string;
                         owner: string = "agent"; autoStart: bool = true;
                         tags: seq[string] = @[]): string =
  ## Create a mission from a registered template.
  if not mc.templates.hasKey(templateId):
    raise newException(ValueError, "Template not found: " & templateId)
  let tmpl = mc.templates[templateId]
  let mergedTags = tmpl.defaultTags & tags
  let task = newLongTermTask(objective, context, owner, tags = mergedTags)
  ## Add default steps from template
  for i, stepDef in tmpl.defaultSteps:
    var deps: seq[string] = @[]
    for depPattern in stepDef.deps:
      ## depPattern like "0_" means depends on step 0
      ## Find step with that prefix
      for j in 0 ..< i:
        if task.steps[j].id.startsWith(depPattern):
          deps.add(task.steps[j].id)
          break
    task.addStep(stepDef.desc, dependsOn = deps, tags = stepDef.tags)
  let ms = MissionState(
    task: task,
    priority: tmpl.defaultPriority,
    recurrence: tmpl.defaultRecurrence,
    intervalMinutes: tmpl.defaultIntervalMinutes,
    lastRunAt: Time(),
    nextRunAt: if tmpl.defaultRecurrence == mrOnBoot: getTime() else: Time(),
    enabled: true,
    notes: "Created from template: " & templateId,
    autoStart: autoStart,
    templateId: templateId,
    tags: mergedTags,
    dependsOn: @[],
    paused: false,
    history: @[],
    localEventHandler: nil
  )
  mc.missions[task.id] = ms
  if mc.activeMissionId.len == 0:
    mc.activeMissionId = task.id
  mc.emitEvent(ms, meCreated, "template=" & templateId)
  result = task.id

proc getMission*(mc: MissionControl; id: string): MissionState =
  if mc.missions.hasKey(id): result = mc.missions[id]
  else: result = nil

proc getActiveMission*(mc: MissionControl): MissionState =
  if mc.activeMissionId.len > 0 and mc.missions.hasKey(mc.activeMissionId):
    return mc.missions[mc.activeMissionId]
  return nil

proc setActiveMission*(mc: MissionControl; id: string): bool =
  if mc.missions.hasKey(id):
    mc.activeMissionId = id
    return true
  return false

proc removeMission*(mc: MissionControl; id: string) =
  if mc.missions.hasKey(id):
    let ms = mc.missions[id]
    mc.emitEvent(ms, meCancelled, "removed by user")
    mc.missions.del(id)
    if mc.activeMissionId == id:
      mc.activeMissionId = ""
      for k, ms2 in mc.missions:
        if ms2.enabled and ms2.task.status in [Idle, Active, Retrying, Paused]:
          mc.activeMissionId = k
          break

# ─── Dependencies ───

proc canStart*(mc: MissionControl; ms: MissionState): bool =
  ## Check if all dependencies are satisfied.
  for dep in ms.dependsOn:
    if not mc.missions.hasKey(dep.missionId):
      return false
    let depTask = mc.missions[dep.missionId].task
    if depTask.status != dep.requiredStatus:
      return false
  return true

proc checkDependencies*(mc: MissionControl; completedId: string) =
  ## After a mission completes, check if any waiting missions can start.
  for ms in mc.missions.values:
    for dep in ms.dependsOn:
      if dep.missionId == completedId:
        if mc.canStart(ms):
          mc.emitEvent(ms, meDependencyMet, "unblocked by " & completedId)
        else:
          mc.emitEvent(ms, meDependencyBlocked, "still blocked after " & completedId)

# ─── Per-mission control ───

proc pauseMission*(mc: MissionControl; id: string): bool =
  ## Pause a specific mission (does not affect others).
  if not mc.missions.hasKey(id): return false
  let ms = mc.missions[id]
  ms.paused = true
  ms.task.status = Paused
  ms.notes = "Paused"
  mc.emitEvent(ms, mePaused, "")
  return true

proc resumeMission*(mc: MissionControl; id: string): bool =
  ## Resume a paused mission.
  if not mc.missions.hasKey(id): return false
  let ms = mc.missions[id]
  ms.paused = false
  if ms.task.status == Paused:
    ms.task.status = Idle
  ms.notes = "Resumed"
  mc.emitEvent(ms, meResumed, "")
  return true

proc skipStep*(mc: MissionControl; missionId, stepId: string): bool =
  ## Skip a step in a mission.
  if not mc.missions.hasKey(missionId): return false
  let ms = mc.missions[missionId]
  let ok = ms.task.skipStep(stepId)
  if ok:
    mc.emitEvent(ms, meStepSkipped, "step=" & stepId)
  return ok

proc retryStep*(mc: MissionControl; missionId, stepId: string): bool =
  ## Retry a step in a mission.
  if not mc.missions.hasKey(missionId): return false
  let ms = mc.missions[missionId]
  let ok = ms.task.retryStep(stepId)
  if ok:
    mc.emitEvent(ms, meStepRetrying, "step=" & stepId)
  return ok

proc retryMission*(mc: MissionControl; id: string): bool =
  ## Reset a failed mission to Idle and retry all steps.
  if not mc.missions.hasKey(id): return false
  let ms = mc.missions[id]
  ms.task.status = Idle
  ms.task.currentStepIndex = 0
  for i, step in ms.task.steps.mpairs:
    step.status = Idle
    step.retriesRemaining = ms.task.maxRetries
    step.output = ""
  ms.enabled = true
  ms.paused = false
  ms.notes = "Retrying"
  mc.emitEvent(ms, meStepRetrying, "full retry")
  return true

# ─── Scheduler ───

proc shouldRun*(ms: MissionState): bool =
  if not ms.enabled: return false
  if ms.paused: return false
  if ms.task.status in [Completed, Cancelled, Failed]:
    if ms.recurrence == mrOnce: return false
    ## Recurring: check if enough time passed
    let now = getTime()
    let elapsed = if ms.lastRunAt != Time(): (now - ms.lastRunAt).inMinutes.int else: int.high
    case ms.recurrence:
    of mrIntervalMinutes: return elapsed >= ms.intervalMinutes
    of mrIntervalHours: return elapsed >= ms.intervalMinutes * 60
    of mrDaily: return elapsed >= 1440
    of mrOnBoot: return false  ## Only runs once per boot
    of mrOnce: return false
  return ms.task.status in [Idle, Active, Retrying]

proc scheduleNext*(ms: MissionState) =
  if ms.recurrence in [mrIntervalMinutes, mrIntervalHours, mrDaily]:
    let mins = case ms.recurrence:
      of mrIntervalMinutes: ms.intervalMinutes
      of mrIntervalHours: ms.intervalMinutes * 60
      of mrDaily: 1440
      else: 0
    ms.nextRunAt = getTime() + initDuration(minutes = mins)
  else:
    ms.nextRunAt = Time()

proc pickNextMission*(mc: MissionControl): MissionState =
  ## Returns the highest-priority runnable mission whose deps are satisfied, or nil.
  var best: MissionState = nil
  for ms in mc.missions.values:
    if not ms.shouldRun(): continue
    if not mc.canStart(ms): continue
    if best == nil or ms.priority > best.priority:
      best = ms
  return best

# ─── Persistence ───

proc save*(mc: MissionControl) =
  var arr = newJArray()
  for ms in mc.missions.values:
    var depsArr = newJArray()
    for dep in ms.dependsOn:
      depsArr.add(%*{
        "missionId": dep.missionId,
        "requiredStatus": $dep.requiredStatus
      })
    var histArr = newJArray()
    for h in ms.history:
      histArr.add(%*{
        "timestamp": h.timestamp.toUnix(),
        "event": $h.event,
        "detail": h.detail
      })
    arr.add(%*{
      "task": ms.task.toJson(),
      "priority": $ms.priority,
      "recurrence": $ms.recurrence,
      "intervalMinutes": ms.intervalMinutes,
      "lastRunAt": ms.lastRunAt.toUnix(),
      "nextRunAt": ms.nextRunAt.toUnix(),
      "enabled": ms.enabled,
      "notes": ms.notes,
      "autoStart": ms.autoStart,
      "templateId": ms.templateId,
      "tags": ms.tags,
      "dependsOn": depsArr,
      "paused": ms.paused,
      "history": histArr
    })
  let dir = parentDir(mc.persistPath)
  if dir.len > 0 and not dirExists(dir):
    createDir(dir)
  writeFile(mc.persistPath, pretty(arr))

# ─── Summary ───

proc getSummary*(mc: MissionControl): string =
  ## Returns a human-readable summary of all missions.
  var lines: seq[string] = @[]
  lines.add("=== Missions ===")
  var total = 0
  var completed = 0
  var active = 0
  for ms in mc.missions.values:
    total += 1
    if ms.task.status == Completed: completed += 1
    elif ms.task.status == Active: active += 1
    let stepInfo = if ms.task.steps.len > 0:
                     " (" & $ms.task.currentStepIndex & "/" & $ms.task.steps.len & ")"
                   else: ""
    let flag = if ms.task.id == mc.activeMissionId: " [ACTIVE]" else: ""
    let pauseFlag = if ms.paused: " [PAUSED]" else: ""
    lines.add("  " & $ms.priority & " | " & ms.task.objective & stepInfo &
              " | " & $ms.task.status & flag & pauseFlag)
    if ms.notes.len > 0:
      lines.add("    Notes: " & ms.notes)
  lines.add("  Total: " & $total & " | Active: " & $active & " | Done: " & $completed)
  result = lines.join("\n")

proc getJsonSummary*(mc: MissionControl): JsonNode =
  var arr = newJArray()
  for ms in mc.missions.values:
    let stepInfo = if ms.task.steps.len > 0:
                     %*{"current": ms.task.currentStepIndex, "total": ms.task.steps.len}
                   else: %*{"current": 0, "total": 0}
    arr.add(%*{
      "id": ms.task.id,
      "objective": ms.task.objective,
      "status": $ms.task.status,
      "priority": $ms.priority,
      "recurrence": $ms.recurrence,
      "steps": stepInfo,
      "enabled": ms.enabled,
      "notes": ms.notes,
      "isActive": ms.task.id == mc.activeMissionId,
      "paused": ms.paused,
      "tags": ms.tags,
      "templateId": ms.templateId,
      "completionRatio": ms.task.completionRatio()
    })
  result = arr

# ─── List templates ───

proc listTemplates*(mc: MissionControl): seq[tuple[id, name, description: string]] =
  ## List all registered templates.
  for id, tmpl in mc.templates:
    result.add((id: id, name: tmpl.name, description: tmpl.description))
