## Swarm Execution Modes
## Implements high-level swarm patterns: chain, parallel, map-reduce.

import ../utils/async_compat
import ./orchestrator
import ./invocation
import ./subagent
import std/[strutils]

type
  SwarmMode* = enum
    smChain       ## Sequential pipeline: output[i] → context[i+1]
    smParallel    ## Fan-out: all tasks run simultaneously
    smMapReduce   ## Fan-out then aggregate (reduce step is user-defined)
    smDebate      ## Multiple agents discuss a topic; first convergence wins
    smAdaptive    ## Runtime selection based on workload

  TaskPipe* = object
    prompt*: string
    requiredRole*: string
    timeoutMs*: int

proc runChain*(orc: Orchestrator;
               pipe: seq[TaskPipe];
               sharedCtx: string = ""): Future[string] {.async.} =
  ## Execute a sequential chain of tasks. Each agent receives the prior agent's
  ## output as part of its shared context. Returns the final output.
  var ctx = sharedCtx
  var lastOutput = ""
  for step in pipe:
    let agent = orc.spawnAgent(step.requiredRole)
    let inv = InvocationContext(
      callerId: "orchestrator",
      taskId: generateTaskQId(),
      mode: imSync,
      timeoutMs: step.timeoutMs,
      sharedContext: ctx
    )
    lastOutput = await invokeSync(agent, step.prompt, inv)
    ctx = ctx & "\n\n## Step output\n" & lastOutput
    orc.retireAgent(agent.config.id)
  result = lastOutput

proc runParallel*(orc: Orchestrator;
                 tasks: seq[TaskPipe];
                 sharedCtx: string = ""): Future[seq[string]] {.async.} =
  ## Execute all tasks in parallel by spawning one agent per task.
  ## Returns outputs in task order (not completion order).
  var agents: seq[SubAgent] = @[]
  var futures: seq[Future[string]] = @[]

  for t in tasks:
    let agent = orc.spawnAgent(t.requiredRole)
    agents.add(agent)
    let inv = InvocationContext(
      callerId: "orchestrator",
      taskId: generateTaskQId(),
      mode: imSync,
      timeoutMs: t.timeoutMs,
      sharedContext: sharedCtx
    )
    futures.add(invokeSync(agent, t.prompt, inv))

  var results: seq[string] = @[]
  for i in 0 ..< futures.len:
    results.add(await futures[i])

  for a in agents:
    orc.retireAgent(a.config.id)

  result = results

proc runMapReduce*(orc: Orchestrator;
                  tasks: seq[TaskPipe];
                  reducerPrompt: string;
                  sharedCtx: string = ""): Future[string] {.async.} =
  ## Fan-out tasks in parallel, then feed all outputs to a single "reducer"
  ## agent for synthesis. Returns the reduced output.
  let partials = await orc.runParallel(tasks, sharedCtx)
  let combined = partials.join("\n---\n")
  let reducer = orc.spawnAgent("coordinator")
  let inv = InvocationContext(
    callerId: "orchestrator",
    taskId: generateTaskQId(),
    mode: imSync,
    timeoutMs: 60000,
    sharedContext: sharedCtx & "\n\n## Partial results\n" & combined
  )
  result = await invokeSync(reducer, reducerPrompt, inv)
  orc.retireAgent(reducer.config.id)
