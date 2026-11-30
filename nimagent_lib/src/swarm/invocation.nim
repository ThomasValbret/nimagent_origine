## Invocation Patterns
## Defines how subagents are called: sync, async, pipeline, fan-out, map-reduce.

import ../utils/async_compat
import ../utils/json_compat
import subagent
import bus
import std/[tables, strutils, times]

type
  InvocationMode* = enum
    imSync,         # Wait for completion, return result
    imAsync,        # Fire and forget; result delivered via event bus
    imPipeline,     # Sequential A → B → C
    imFanOut,       # Parallel split, then gather
    imMapReduce     # Map: split task across N agents, Reduce: collect & synthesize

  InvocationContext* = object
    callerId*: string
    taskId*: string
    mode*: InvocationMode
    timeoutMs*: int
    priority*: int        # 1 = urgent
    requiredRoles*: seq[string]  # For fan-out / map-reduce
    sharedContext*: string       # Prompt context passed to all agents
    reducePrompt*: string        # For map-reduce: synthesis instruction

  InvocationResult* = object
    success*: bool
    outputs*: Table[string, string]  # agentId -> output
    errors*: Table[string, string]
    combinedOutput*: string          # For pipeline / map-reduce
    durationMs*: int

proc invokeSync*(target: SubAgent; prompt: string;
                ctx: InvocationContext): Future[string] {.async.} =
  ## Synchronous invocation: block until the subagent completes.
  let start = getTime()
  let result = await target.execute(prompt, ctx.sharedContext)
  let dur = int((getTime() - start).inMilliseconds)
  if target.status == saFailed:
    return $ %*{"error": result, "durationMs": dur}
  return $ %*{"output": result, "durationMs": dur}

proc invokeAsync*(bus: SwarmBus; target: SubAgent; prompt: string;
                ctx: InvocationContext) {.async.} =
  ## Asynchronous invocation: publish result on bus when done.
  let result = await target.execute(prompt, ctx.sharedContext)
  bus.publish("subagent.result", target.config.id, result, %*{
    "taskId": ctx.taskId,
    "callerId": ctx.callerId,
    "success": target.status != saFailed
  })

proc invokePipeline*(agents: seq[SubAgent]; initialPrompt: string;
                    ctx: InvocationContext): Future[InvocationResult] {.async.} =
  ## Chain agents sequentially: output of N becomes input of N+1.
  var currentInput = initialPrompt
  var outputs = initTable[string, string]()
  var errors = initTable[string, string]()
  let start = getTime()

  for agent in agents:
    let outStr = await agent.execute(currentInput, ctx.sharedContext)
    outputs[agent.config.id] = outStr
    if agent.status == saFailed:
      errors[agent.config.id] = outStr
      result = InvocationResult(
        success: false,
        outputs: outputs,
        errors: errors,
        combinedOutput: outStr,
        durationMs: int((getTime() - start).inMilliseconds)
      )
      return result
    currentInput = outStr

  result = InvocationResult(
    success: true,
    outputs: outputs,
    errors: errors,
    combinedOutput: currentInput,
    durationMs: int((getTime() - start).inMilliseconds)
  )

proc invokeFanOut*(agents: seq[SubAgent]; prompt: string;
                  ctx: InvocationContext): Future[InvocationResult] {.async.} =
  ## Run all agents in parallel with the same prompt, then gather results.
  var futures: seq[Future[string]]
  let start = getTime()

  for agent in agents:
    futures.add(agent.execute(prompt, ctx.sharedContext))

  var outputs = initTable[string, string]()
  var errors = initTable[string, string]()
  var allOk = true

  for i, fut in futures:
    let outStr = await fut
    outputs[agents[i].config.id] = outStr
    if agents[i].status == saFailed:
      errors[agents[i].config.id] = outStr
      allOk = false

  # Build combined output
  var combined: seq[string]
  for id, outStr in outputs:
    combined.add("--- " & id & " ---\n" & outStr)

  result = InvocationResult(
    success: allOk,
    outputs: outputs,
    errors: errors,
    combinedOutput: combined.join("\n\n"),
    durationMs: int((getTime() - start).inMilliseconds)
  )

proc invokeMapReduce*(agents: seq[SubAgent]; items: seq[string];
                     mapPrompt: string; ctx: InvocationContext;
                     reducer: SubAgent): Future[InvocationResult] {.async.} =
  ## Map: distribute items across agents in parallel.
  ## Reduce: feed all outputs into a single reducer agent.
  if agents.len == 0:
    raise newException(ValueError, "invokeMapReduce: agents list is empty")
  let start = getTime()
  var mapFutures: seq[Future[string]]

  for i, item in items:
    let agent = agents[i mod agents.len]
    let fullPrompt = mapPrompt & "\n\n--- ITEM ---\n" & item
    mapFutures.add(agent.execute(fullPrompt, ctx.sharedContext))

  var mappedOutputs: seq[string]
  for fut in mapFutures:
    mappedOutputs.add(await fut)

  # Reduce
  let reduceInput = ctx.reducePrompt & "\n\n--- MAPPED RESULTS ---\n" &
                    mappedOutputs.join("\n\n--- NEXT ---\n")
  let reduced = await reducer.execute(reduceInput, ctx.sharedContext)

  var outputs = initTable[string, string]()
  for i, outStr in mappedOutputs:
    outputs[agents[i mod agents.len].config.id & "_" & $i] = outStr
  outputs["reducer"] = reduced

  result = InvocationResult(
    success: reducer.status != saFailed,
    outputs: outputs,
    errors: initTable[string, string](),
    combinedOutput: reduced,
    durationMs: int((getTime() - start).inMilliseconds)
  )
