## Autonomy Engine
## ===============
## Orchestration de missions long terme en autonomie.
## Combine MissionControl, ContextComposer, CognitiveAppliance et IntrospectionEngine
## pour executer des missions sans supervision continue.
##
## Independant du systeme de controle CLI/socket.
## Utilisable directement:
##   let engine = newAutonomyEngine(agent)
##   engine.addMission("Coder un module JSON", "")
##   await engine.runAutonomousLoop()

import std/[json, times, strutils, math, sequtils, tables, osproc, streams]
import ../agent
import ../tools/permissions
import ../tools/registry
import ../messages
import ./mission_manager
import ./mission_planner
import ../reflexive/appliance
import ../reflexive/introspection
import ./long_term_task
import ../memory/context_composer
import ../memory/episodic
import ../memory/semantic
import ../memory/working
import ../runtime/trace
import ../utils/async_compat

# ─── Types ───

type
  AutonomyMode* = enum
    amIdle,       ## Aucune mission active
    amExecuting,  ## Execution d'une etape
    amReflecting, ## Phase de reflexion post-etape
    amPaused,     ## Pause demandee
    amStopped     ## Arrete

  BackgroundJob* = ref object
    id*: string
    command*: string
    process*: Process
    outputFile*: string
    startTime*: float
    isDone*: bool
    exitCode*: int

  AutonomyConfig* = object
    missionPersistPath*: string      ## Chemin persistance missions
    contextMaxTokens*: int           ## Budget tokens pour le contexte
    enableIntrospection*: bool       ## Activer l'introspection M7
    cycleDelayMs*: int               ## Delai entre cycles (ms)
    maxConsecutiveFailures*: int     ## Arret apres N echecs consecutifs
    enableMissionPersistence*: bool  ## Sauvegarder missions a chaque cycle
    enableContextComposition*: bool  ## Injecter contexte enrichi avant inference
    autoDecompose*: bool             ## Decomposer automatiquement les missions sans etapes
    stepsPerCycle*: int              ## Nombre d'etapes a executer par cycle (1 = prudent)

  AutonomyEngine* = ref object
    agent*: Agent
    missionControl*: MissionControl
    contextComposer*: ContextComposer
    appliance*: CognitiveAppliance
    introspection*: IntrospectionEngine
    config*: AutonomyConfig
    planner*: MissionPlanner
    mode*: AutonomyMode
    running*: bool
    paused*: bool
    cycleCount*: int
    consecutiveFailures*: int
    lastStatus*: string
    currentMissionId*: string
    jobs*: Table[string, BackgroundJob]
    systemEvents*: seq[string]
    # Sauvegarde des hooks precedents pour chainage
    prevBeforeInference*: proc(agent: Agent; messages: seq[Message]): Future[seq[Message]] {.closure, async.}
    prevOnCycleEnd*: proc(agent: Agent; step: int; response: string): Future[void] {.closure, async.}

proc registerBackgroundTools*(engine: AutonomyEngine)

# ─── Configuration par defaut ───

proc defaultAutonomyConfig*(): AutonomyConfig =
  AutonomyConfig(
    missionPersistPath: "missions.json",
    contextMaxTokens: 8192,
    enableIntrospection: true,
    cycleDelayMs: 1000,
    maxConsecutiveFailures: 5,
    enableMissionPersistence: true,
    enableContextComposition: true,
    autoDecompose: true,
    stepsPerCycle: 1
  )

# ─── Construction ───

proc newAutonomyEngine*(agent: Agent;
                        config: AutonomyConfig = defaultAutonomyConfig();
                        appliance: CognitiveAppliance = nil): AutonomyEngine =
  let cap = if appliance != nil: appliance else: newCognitiveAppliance(agent)
  let mc = initMissionControl(config.missionPersistPath)
  let cc = newContextComposer(
    skillManager = agent.skills,
    episodicMem = nil,   ## L'agent peut les brancher via setter
    semanticMem = nil,
    workingMem = nil,
    missionControl = mc,
    maxTokens = config.contextMaxTokens
  )
  let intro = if config.enableIntrospection: initIntrospection() else: IntrospectionEngine()
  let engine = AutonomyEngine(
    agent: agent,
    missionControl: mc,
    contextComposer: cc,
    appliance: cap,
    introspection: intro,
    config: config,
    planner: newMissionPlanner(),
    mode: amIdle,
    running: false,
    paused: false,
    cycleCount: 0,
    consecutiveFailures: 0,
    lastStatus: "Initialized",
    currentMissionId: "",
    jobs: initTable[string, BackgroundJob](),
    systemEvents: @[],
    prevBeforeInference: nil,
    prevOnCycleEnd: nil
  )
  engine.registerBackgroundTools()
  return engine

# ─── Wiring memoire (optionnel) ───

proc setEpisodicMemory*(engine: AutonomyEngine; mem: EpisodicMemory) =
  engine.contextComposer.episodicMem = mem

proc setSemanticMemory*(engine: AutonomyEngine; mem: SemanticMemory) =
  engine.contextComposer.semanticMem = mem

proc setWorkingMemory*(engine: AutonomyEngine; mem: WorkingMemory) =
  engine.contextComposer.workingMem = mem

# ─── Hooks ───

proc installHooks*(engine: AutonomyEngine) =
  ## Installe les hooks sur l'agent pour composition de contexte et suivi.
  if engine.config.enableContextComposition:
    engine.prevBeforeInference = engine.agent.hooks.beforeInferenceEnriched
    engine.agent.hooks.beforeInferenceEnriched = proc(agent: Agent; messages: seq[Message]): Future[seq[Message]] {.async.} =
      var msgs = messages
      if engine.prevBeforeInference != nil:
        msgs = await engine.prevBeforeInference(agent, msgs)
      if engine.running and engine.currentMissionId.len > 0:
        let mission = engine.missionControl.getMission(engine.currentMissionId)
        if mission != nil:
          msgs = engine.contextComposer.composeContext(mission.task.objective, msgs)
          
      if engine.systemEvents.len > 0:
        var evText = "[BACKGROUND EVENTS]\n"
        for ev in engine.systemEvents:
          evText &= "- " & ev & "\n"
        # We add the events as a system message at the end of the system context (or beginning)
        msgs.insert(Message(role: System, content: evText), 0)
        engine.systemEvents.setLen(0)
        
      return msgs

  engine.prevOnCycleEnd = engine.agent.hooks.onCycleEnd
  engine.agent.hooks.onCycleEnd = proc(agent: Agent; step: int; response: string): Future[void] {.async.} =
    if engine.prevOnCycleEnd != nil:
      await engine.prevOnCycleEnd(agent, step, response)
    engine.cycleCount += 1
    if engine.config.enableIntrospection:
      ## Mise a jour confiance heuristique (succes = 1.0, echec = 0.0)
      let conf = if engine.consecutiveFailures == 0: 0.8'f32 else: 0.3'f32
      engine.introspection.updateConfidenceWindow(conf)
    if engine.config.enableMissionPersistence and engine.cycleCount mod 10 == 0:
      engine.missionControl.save()

proc uninstallHooks*(engine: AutonomyEngine) =
  ## Restaure les hooks precedents.
  if engine.config.enableContextComposition:
    engine.agent.hooks.beforeInferenceEnriched = engine.prevBeforeInference
  engine.agent.hooks.onCycleEnd = engine.prevOnCycleEnd

# ─── Gestion des missions ───

proc addMission*(engine: AutonomyEngine; objective, context: string;
                priority: MissionPriority = mpNormal;
                recurrence: MissionRecurrence = mrOnce;
                intervalMinutes: int = 0;
                tags: seq[string] = @[];
                dependsOn: seq[MissionDependency] = @[]): string =
  ## Ajoute une mission et retourne son ID.
  result = engine.missionControl.addMission(objective, context,
    owner = engine.agent.name, priority = priority,
    recurrence = recurrence, intervalMinutes = intervalMinutes,
    tags = tags, dependsOn = dependsOn)
  engine.lastStatus = "Mission added: " & objective
  if engine.config.enableMissionPersistence:
    engine.missionControl.save()

proc addMissionFromTemplate*(engine: AutonomyEngine; templateId, objective, context: string;
                             tags: seq[string] = @[]): string =
  ## Cree une mission a partir d'un template enregistre.
  result = engine.missionControl.createFromTemplate(templateId, objective, context,
    owner = engine.agent.name, tags = tags)
  engine.lastStatus = "Mission from template [" & templateId & "]: " & objective
  if engine.config.enableMissionPersistence:
    engine.missionControl.save()

proc removeMission*(engine: AutonomyEngine; id: string) =
  engine.missionControl.removeMission(id)
  if engine.currentMissionId == id:
    engine.currentMissionId = ""
  if engine.config.enableMissionPersistence:
    engine.missionControl.save()

proc getMissionSummary*(engine: AutonomyEngine): string =
  engine.missionControl.getSummary()

proc pauseMission*(engine: AutonomyEngine; id: string): bool =
  engine.missionControl.pauseMission(id)

proc resumeMission*(engine: AutonomyEngine; id: string): bool =
  engine.missionControl.resumeMission(id)

proc retryMission*(engine: AutonomyEngine; id: string): bool =
  engine.missionControl.retryMission(id)

proc skipStep*(engine: AutonomyEngine; missionId, stepId: string): bool =
  engine.missionControl.skipStep(missionId, stepId)

proc retryStep*(engine: AutonomyEngine; missionId, stepId: string): bool =
  engine.missionControl.retryStep(missionId, stepId)

proc onMissionEvent*(engine: AutonomyEngine; handler: MissionEventHandler) =
  ## Register a global mission event handler.
  engine.missionControl.onEvent(handler)

proc listTemplates*(engine: AutonomyEngine): seq[tuple[id, name, description: string]] =
  ## List all registered mission templates.
  engine.missionControl.listTemplates()

# ─── Decomposition intelligente ───

proc ensureDecomposed(engine: AutonomyEngine; mission: MissionState): Future[void] {.async.} =
  ## S'assure que la mission a des etapes. Decompose si necessaire.
  if mission.task.steps.len == 0 and mission.task.status in [Idle, Active] and engine.config.autoDecompose:
    traceInfo(engine.agent.name, "Decomposing mission: " & mission.task.objective)
    let steps = await engine.planner.generatePlan(engine.agent, mission.task.objective, mission.task.context)
    mission.task.decomposeStrategyUsed = $engine.planner.decomposeStrategy
    if steps.len > 0:
      mission.task.steps = steps
      mission.task.status = Active
      ## Enregistre aussi dans l'appliance pour le contexte cognitif
      engine.appliance.taskManager.registerTask(mission.task)
    else:
      traceError(engine.agent.name, "Decomposition failed for: " & mission.task.objective)
      mission.task.status = Failed
      mission.notes = "Decomposition failed"

# ─── Cycle unique ───

proc processOneCycle*(engine: AutonomyEngine): Future[bool] {.async.} =
  ## Execute un cycle : choisit une mission, execute une ou plusieurs etapes.
  ## Retourne true si du travail a ete fait.
  
  # --- Verifier les taches de fond (Background Jobs) ---
  var finishedJobs: seq[BackgroundJob] = @[]
  for id, job in engine.jobs:
    if not job.isDone and not running(job.process):
      job.isDone = true
      job.exitCode = waitForExit(job.process)
      job.process.close()
      finishedJobs.add(job)
      
  for job in finishedJobs:
    engine.systemEvents.add("Le processus d'arrière-plan '" & job.id & "' (commande: " & job.command & ") s'est terminé avec le code " & $job.exitCode & ". Lisez son fichier de sortie avec readAnyDocumentTool pour voir les résultats : " & job.outputFile)

  if not engine.running or engine.paused:
    return false

  let mission = engine.missionControl.pickNextMission()
  if mission == nil:
    engine.mode = amIdle
    return false

  engine.mode = amExecuting
  engine.currentMissionId = mission.task.id
  let activeOk = engine.missionControl.setActiveMission(mission.task.id)
  if not activeOk:
    traceError(engine.agent.name, "Failed to set active mission: " & mission.task.id)
  engine.missionControl.emitEvent(mission, meStarted, "cycle=" & $engine.cycleCount)

  ## Decomposition si necessaire
  if mission.task.steps.len == 0:
    await engine.ensureDecomposed(mission)
    if mission.task.status == Failed:
      engine.consecutiveFailures += 1
      engine.missionControl.emitEvent(mission, meFailed, "decomposition failed")
      if engine.config.enableMissionPersistence:
        engine.missionControl.save()
      return true

  ## Execute jusqu'a stepsPerCycle ou jusqu'a epuisement
  var stepsDone = 0
  var anySuccess = false
  while stepsDone < engine.config.stepsPerCycle:
    let nextIdx = mission.task.getNextExecutableStepIndex()
    if nextIdx < 0:
      ## Mission terminee
      mission.task.status = Completed
      if mission.task.decomposeStrategyUsed.len > 0:
        let strat = parseEnum[DecomposeStrategy](mission.task.decomposeStrategyUsed)
        engine.planner.creditTracker.recordOutcome(strat, true, 1.0)
      mission.lastRunAt = getTime()
      scheduleNext(mission)
      engine.currentMissionId = ""
      engine.lastStatus = "Mission completed: " & mission.task.objective
      engine.consecutiveFailures = 0
      engine.mode = amReflecting
      engine.missionControl.emitEvent(mission, meCompleted, "steps=" & $mission.task.steps.len)
      ## Verifie les dependances des autres missions
      engine.missionControl.checkDependencies(mission.task.id)
      if engine.config.enableMissionPersistence:
        engine.missionControl.save()
      return true

    let step = mission.task.steps[nextIdx]
    engine.missionControl.emitEvent(mission, meStepStarted, "step=" & step.id & " desc=" & step.description)

    let ok = await engine.appliance.runStep(mission.task, nextIdx)
    stepsDone += 1
    
    let updatedStep = mission.task.steps[nextIdx]
    let obs = if updatedStep.output.len > 0: updatedStep.output else: updatedStep.reflection
    let replanOk = await replan(engine.agent, mission.task, nextIdx, obs)
    if not replanOk:
      traceError(engine.agent.name, "Replan failed for mission: " & mission.task.objective)
    
    if ok:
      anySuccess = true
      engine.consecutiveFailures = 0
      engine.missionControl.emitEvent(mission, meStepCompleted, "step=" & step.id)
    else:
      engine.consecutiveFailures += 1
      engine.missionControl.emitEvent(mission, meStepFailed, "step=" & step.id & " consecutive=" & $engine.consecutiveFailures)
      traceError(engine.agent.name, "Step failed in mission: " & mission.task.objective)
      if engine.consecutiveFailures >= engine.config.maxConsecutiveFailures:
        mission.task.status = Failed
        if mission.task.decomposeStrategyUsed.len > 0:
          let strat = parseEnum[DecomposeStrategy](mission.task.decomposeStrategyUsed)
          engine.planner.creditTracker.recordOutcome(strat, false, 0.0)
        mission.notes = "Failed after " & $engine.consecutiveFailures & " consecutive failures"
        engine.currentMissionId = ""
        engine.lastStatus = "Mission failed: " & mission.task.objective
        engine.mode = amPaused
        engine.missionControl.emitEvent(mission, meFailed, "max consecutive failures reached")
        if engine.config.enableMissionPersistence:
          engine.missionControl.save()
        return true

  if anySuccess:
    engine.lastStatus = "Progress: " & mission.task.objective &
                        " (" & $mission.task.currentStepIndex & "/" & $mission.task.steps.len & ")"

  if engine.config.enableMissionPersistence:
    engine.missionControl.save()

  return true

# ─── Boucle principale ───

proc runAutonomousLoop*(engine: AutonomyEngine): Future[void] {.async.} =
  ## Boucle autonome continue. S'arrete quand engine.running devient false.
  engine.running = true
  engine.paused = false
  engine.installHooks()
  traceInfo(engine.agent.name, "Autonomy loop started")

  while engine.running:
    if engine.paused:
      engine.mode = amPaused
      await sleepAsync(engine.config.cycleDelayMs)
      continue

    try:
      let didWork = await engine.processOneCycle()
      if not didWork:
        engine.mode = amIdle
        await sleepAsync(engine.config.cycleDelayMs)
      else:
        ## Courte pause entre etapes pour laisser respirer les I/O
        await sleepAsync(max(100, engine.config.cycleDelayMs div 4))
    except CatchableError as e:
      traceError(engine.agent.name, "Autonomy cycle error: " & e.msg)
      engine.consecutiveFailures += 1
      if engine.consecutiveFailures >= engine.config.maxConsecutiveFailures:
        traceError(engine.agent.name, "Max failures reached. Pausing autonomy.")
        engine.paused = true
      await sleepAsync(engine.config.cycleDelayMs)

  engine.mode = amStopped
  engine.uninstallHooks()
  traceInfo(engine.agent.name, "Autonomy loop stopped")

# ─── Controle ───

proc stop*(engine: AutonomyEngine) =
  ## Demande un arret propre.
  engine.running = false

proc pause*(engine: AutonomyEngine) =
  engine.paused = true
  engine.mode = amPaused

proc resume*(engine: AutonomyEngine) =
  engine.paused = false
  if engine.running:
    engine.mode = amExecuting

proc isRunning*(engine: AutonomyEngine): bool =
  engine.running and not engine.paused

# ─── Statut ───

proc getStatus*(engine: AutonomyEngine): JsonNode =
  let mission = if engine.currentMissionId.len > 0:
                    engine.missionControl.getMission(engine.currentMissionId)
                  else: nil
  %*{
    "mode": $engine.mode,
    "running": engine.running,
    "paused": engine.paused,
    "cycleCount": engine.cycleCount,
    "consecutiveFailures": engine.consecutiveFailures,
    "lastStatus": engine.lastStatus,
    "currentMissionId": engine.currentMissionId,
    "currentMissionObjective": if mission != nil: mission.task.objective else: "",
    "missions": engine.missionControl.getJsonSummary(),
    "introspection": if engine.config.enableIntrospection: engine.introspection.getSelfAssessment() else: "disabled",
    "templates": engine.missionControl.listTemplates().mapIt(%*{"id": it.id, "name": it.name, "description": it.description})
  }

# ─── Background Tools ───

proc registerBackgroundTools*(engine: AutonomyEngine) =
  engine.agent.tools.register(Tool(
    name: "run_background_command",
    description: "Execute une commande shell en arrière-plan. Ne bloque pas l'agent. Retourne immédiatement un job_id. Le résultat sera injecté asynchronement dans le contexte quand la commande sera terminée. Utilisez cet outil pour toute compilation, installation, ou tâche longue.",
    schema: %*{
      "type": "object",
      "properties": {
        "command": {"type": "string", "description": "La commande shell à exécuter."}
      },
      "required": ["command"]
    },
    permissions: {tpDangerous, tpRequiresConfirmation},
    action: proc(params: JsonNode): Future[ToolResult] {.async, closure.} =
      let cmd = params["command"].getStr()
      let jobId = "job_" & $getTime().toUnix()
      let outputFile = "/tmp/nimagent_" & jobId & ".log"
      try:
        # Lancement du processus en redirigeant stderr et stdout vers le fichier de log
        let p = startProcess("sh", args = ["-c", cmd & " > " & outputFile & " 2>&1"], options = {poUsePath})
        let job = BackgroundJob(
          id: jobId,
          command: cmd,
          process: p,
          outputFile: outputFile,
          startTime: epochTime(),
          isDone: false
        )
        engine.jobs[jobId] = job
        return ToolResult(status: tsSuccess, data: "Background job started. ID: " & jobId & ". Output will be logged to " & outputFile, metadata: nil)
      except CatchableError as e:
        return ToolResult(status: tsError, data: "Failed to start background job: " & e.msg, metadata: nil)
  ))

  engine.agent.tools.register(Tool(
    name: "check_background_job",
    description: "Vérifie le statut d'un job en arrière-plan et lit les 50 dernières lignes de sa sortie. Utile pour surveiller une tâche longue sans attendre sa fin.",
    schema: %*{
      "type": "object",
      "properties": {
        "job_id": {"type": "string", "description": "L'ID du job à vérifier (ex: job_123)."}
      },
      "required": ["job_id"]
    },
    permissions: defaultSafePermissions(),
    action: proc(params: JsonNode): Future[ToolResult] {.async, closure.} =
      let jid = params["job_id"].getStr()
      if not engine.jobs.hasKey(jid):
        return ToolResult(status: tsError, data: "Job ID not found: " & jid, metadata: nil)
      let job = engine.jobs[jid]
      let statusStr = if job.isDone: "Finished (Exit code: " & $job.exitCode & ")" else: "Running"
      
      # Lire les dernieres lignes du fichier de sortie
      var outputTail = ""
      try:
        let tailProc = startProcess("sh", args = ["-c", "tail -n 50 " & job.outputFile], options = {poUsePath, poStdErrToStdOut})
        outputTail = tailProc.outputStream.readAll()
        let tailExit = tailProc.waitForExit()
        if tailExit != 0:
          traceError(engine.agent.name, "tail command failed with exit code: " & $tailExit)
        tailProc.close()
      except CatchableError:
        outputTail = "[Could not read output file]"
        
      let data = "Job ID: " & jid & "\nStatus: " & statusStr & "\nCommand: " & job.command & "\nOutput Tail:\n" & outputTail
      return ToolResult(status: tsSuccess, data: data, metadata: nil)
  ))
