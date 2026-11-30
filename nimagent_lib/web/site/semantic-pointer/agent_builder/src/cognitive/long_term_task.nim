## Long-Term Task Representation
## Handles decomposition, checkpointing, and progress tracking of multi-step goals.

import ../utils/json_compat
import std/[json, tables, times, random, os, streams, strutils, sequtils]

type
  TaskStatus* = enum
    Idle, Active, Paused, Completed, Failed, Cancelled, Retrying

  TaskStep* = object
    id*: string
    description*: string
    status*: TaskStatus
    dependsOn*: seq[string]          # Step IDs this step depends on
    output*: string                   # Result of this step
    toolUsed*: string                # Main tool used
    retriesRemaining*: int
    createdAt*: Time
    completedAt*: Time
    reflection*: string              # Post-execution reflection

  TaskCheckpoint* = object
    stepIndex*: int
    stateJson*: string               # Serialized task state
    messagesDigest*: string           # Hash of memory state at checkpoint
    timestamp*: Time

  LongTermTask* = ref object
    id*: string
    objective*: string               # Original user objective
    context*: string                 # Additional context
    status*: TaskStatus
    steps*: seq[TaskStep]
    currentStepIndex*: int
    checkpoints*: seq[TaskCheckpoint]
    memorySnapshotId*: string        # Link to memory at creation time
    createdAt*: Time
    updatedAt*: Time
    maxRetries*: int
    ownerAgentId*: string            # Which agent owns this task

proc generateTaskId*(): string =
  ## Simple ID generator. In production, use UUID.
  $getTime().toUnix() & "_" & $rand(9999)

proc newLongTermTask*(objective, context: string; ownerAgentId: string;
                      maxRetries: int = 3): LongTermTask =
  result = LongTermTask(
    id: generateTaskId(),
    objective: objective,
    context: context,
    status: Idle,
    steps: @[],
    currentStepIndex: 0,
    checkpoints: @[],
    memorySnapshotId: "",
    createdAt: getTime(),
    updatedAt: getTime(),
    maxRetries: maxRetries,
    ownerAgentId: ownerAgentId
  )

proc addStep*(task: LongTermTask; description: string;
              dependsOn: seq[string] = @[]) =
  ## Add a new step to the task plan.
  let step = TaskStep(
    id: $task.steps.len & "_" & $rand(9999),
    description: description,
    status: Idle,
    dependsOn: dependsOn,
    output: "",
    toolUsed: "",
    retriesRemaining: task.maxRetries,
    createdAt: getTime()
  )
  task.steps.add(step)

proc canExecuteStep*(task: LongTermTask; stepIndex: int): bool =
  ## Check if a step's dependencies are all completed.
  if stepIndex < 0 or stepIndex >= task.steps.len:
    return false
  let step = task.steps[stepIndex]
  for depId in step.dependsOn:
    var depCompleted = false
    for s in task.steps:
      if s.id == depId and s.status == Completed:
        depCompleted = true
        break
    if not depCompleted:
      return false
  return true

proc getNextExecutableStepIndex*(task: LongTermTask): int =
  ## Find the index of the next step whose deps are satisfied and not yet completed.
  for i, step in task.steps:
    if step.status in [Idle, Failed, Retrying] and task.canExecuteStep(i):
      return i
  return -1

proc updateStepStatus*(task: LongTermTask; stepId: string; 
                       newStatus: TaskStatus; output: string = ""; reflection: string = "") =
  ## Update a step's outcome.
  for i, step in task.steps.mpairs:
    if step.id == stepId:
      step.status = newStatus
      step.output = output
      step.reflection = reflection
      if newStatus == Completed:
        step.completedAt = getTime()
      elif newStatus == Failed:
        step.retriesRemaining.dec
        if step.retriesRemaining > 0:
          step.status = Retrying
      task.updatedAt = getTime()
      break

proc createCheckpoint*(task: LongTermTask; memoryId: string) =
  ## Save a recoverable checkpoint.
  let cp = TaskCheckpoint(
    stepIndex: task.currentStepIndex,
    stateJson: $ %*{
      "status": $task.status,
      "stepsDone": task.currentStepIndex
    },
    messagesDigest: memoryId,
    timestamp: getTime()
  )
  task.checkpoints.add(cp)

proc restoreCheckpoint*(task: LongTermTask; checkpointIndex: int): bool =
  ## Rewind the task to a checkpoint. Returns true if successful.
  if checkpointIndex < 0 or checkpointIndex >= task.checkpoints.len:
    return false
  let cp = task.checkpoints[checkpointIndex]
  task.currentStepIndex = cp.stepIndex
  task.status = Active
  return true

proc toJson*(task: LongTermTask): JsonNode =
  ## Serialize task for persistence or messaging.
  var stepsArr = newJArray()
  for s in task.steps:
    stepsArr.add(%*{
      "id": s.id,
      "description": s.description,
      "status": $s.status,
      "dependsOn": s.dependsOn,
      "output": s.output,
      "reflection": s.reflection,
      "toolUsed": s.toolUsed,
      "retriesRemaining": s.retriesRemaining,
      "createdAt": s.createdAt.toUnix(),
      "completedAt": if s.completedAt != Time(): s.completedAt.toUnix() else: 0
    })
  result = %*{
    "id": task.id,
    "objective": task.objective,
    "context": task.context,
    "status": $task.status,
    "steps": stepsArr,
    "currentStep": task.currentStepIndex,
    "owner": task.ownerAgentId,
    "memorySnapshotId": task.memorySnapshotId,
    "maxRetries": task.maxRetries,
    "created": task.createdAt.toUnix(),
    "updated": task.updatedAt.toUnix()
  }

proc `$`*(task: LongTermTask): string =
  $task.toJson()

## ── Persistence helpers ──

proc fromJsonTask*(node: JsonNode): LongTermTask =
  ## Deserialize a task from its JSON representation.
  result = LongTermTask(
    id: node{"id"}.getStr(),
    objective: node{"objective"}.getStr(),
    context: node{"context"}.getStr(),
    status: parseEnum[TaskStatus](node{"status"}.getStr("Idle")),
    currentStepIndex: node{"currentStep"}.getInt(0),
    ownerAgentId: node{"owner"}.getStr(),
    memorySnapshotId: node{"memorySnapshotId"}.getStr(""),
    maxRetries: node{"maxRetries"}.getInt(3),
    createdAt: fromUnix(node{"created"}.getInt(0)),
    updatedAt: fromUnix(node{"updated"}.getInt(0)),
    checkpoints: @[]
  )
  if node.hasKey("steps") and node{"steps"}.kind == JArray:
    for snode in node{"steps"}:
      result.steps.add(TaskStep(
        id: snode{"id"}.getStr(),
        description: snode{"description"}.getStr(),
        status: parseEnum[TaskStatus](snode{"status"}.getStr("Idle")),
        dependsOn: if snode.hasKey("dependsOn") and snode{"dependsOn"}.kind == JArray:
                     snode{"dependsOn"}.mapIt(it.getStr())
                   else:
                     @[],
        output: snode{"output"}.getStr(""),
        reflection: snode{"reflection"}.getStr(""),
        toolUsed: snode{"toolUsed"}.getStr(""),
        retriesRemaining: snode{"retriesRemaining"}.getInt(3),
        createdAt: fromUnix(snode{"createdAt"}.getInt(0)),
        completedAt: fromUnix(snode{"completedAt"}.getInt(0))
      ))

## ── Task Manager (persist multiple tasks) ──

type
  TaskManager* = ref object
    tasks*: Table[string, LongTermTask]
    activeTaskId*: string            # The currently executing task

proc newTaskManager*(): TaskManager =
  TaskManager(tasks: initTable[string, LongTermTask](), activeTaskId: "")

proc registerTask*(mgr: TaskManager; task: LongTermTask) =
  mgr.tasks[task.id] = task
  if mgr.activeTaskId.len == 0:
    mgr.activeTaskId = task.id

proc getActiveTask*(mgr: TaskManager): LongTermTask =
  if mgr.activeTaskId.len > 0 and mgr.tasks.hasKey(mgr.activeTaskId):
    return mgr.tasks[mgr.activeTaskId]
  return nil

proc setActiveTask*(mgr: TaskManager; taskId: string) =
  if mgr.tasks.hasKey(taskId):
    mgr.activeTaskId = taskId

proc saveToFile*(mgr: TaskManager; path: string) =
  ## Persist all tasks to a JSON Lines file (one task per line).
  let dir = parentDir(path)
  if dir.len > 0 and not dirExists(dir):
    createDir(dir)
  var s = newFileStream(path, fmWrite)
  if s.isNil:
    raise newException(IOError, "Cannot open task file for writing: " & path)
  for task in mgr.tasks.values:
    s.writeLine($task)
  s.close()

proc loadFromFile*(mgr: TaskManager; path: string) =
  ## Load tasks from a JSON Lines file.
  if not fileExists(path):
    return
  var s = newFileStream(path, fmRead)
  if s.isNil:
    return
  while not s.atEnd():
    let line = s.readLine()
    if line.len == 0:
      continue
    try:
      let node = parseJson(line)
      let task = fromJsonTask(node)
      mgr.tasks[task.id] = task
    except CatchableError as e:
      stderr.writeLine("[TaskManager] Skipping malformed line: ", e.msg)
  s.close()