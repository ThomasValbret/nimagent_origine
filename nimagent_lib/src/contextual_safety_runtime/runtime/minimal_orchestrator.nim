import std/[tables, strutils, options]
import ../core/context_types
import ../router/intent_router
import ../context/context_planner
import ../context/context_window
import ../context/lazy_tool_harness
import ../reflection/[reflection_types, reflection_hooks]

type
  OrchestratorStatus* = enum
    osOk,
    osPartial,
    osDenied,
    osFailed,
    osStopped

  OrchestratorResult* = object
    status*: OrchestratorStatus
    plan*: ContextPlan
    cw*: ContextWindow
    toolResults*: seq[ContextToolResult]
    contextText*: string
    reflection*: Option[Reflection]
    warnings*: seq[string]

proc prepareContextForTask*(prompt: string, root: string, policy: ContextPolicy): OrchestratorResult =
  var res = OrchestratorResult(
    status: osOk,
    toolResults: @[],
    warnings: @[],
    contextText: "",
    reflection: none(Reflection)
  )
  
  let profile = routeIntent(prompt)
  let plan = planContext(prompt, profile, root)
  res.plan = plan
  
  var cw = initContextWindow(policy)
  var harness = initLazyToolHarness()
  harness.registerDefaultTools()
  
  var callIdx = 1
  for step in plan.steps:
    if step.kind == psToolCall:
      let call = ContextToolCall(
        id: "orch_" & $callIdx,
        toolName: step.toolName,
        args: step.args,
        reason: step.reason
      )
      
      let toolRes = harness.runTool(cw, call)
      res.toolResults.add(toolRes)
      
      if toolRes.status == ctsDenied:
        if step.required:
          res.warnings.add("Required tool " & step.toolName & " was denied.")
          res.status = osPartial
      elif toolRes.status != ctsOk:
        res.warnings.add("Tool " & step.toolName & " failed with status: " & $toolRes.status)
        if step.required:
          res.status = osPartial
          
      callIdx.inc()
      
    elif step.kind == psAddWarning:
      res.warnings.add(step.reason)
      
    elif step.kind == psStop:
      res.status = osStopped
      break
      
  res.contextText = cw.activeContextText()
  res.cw = cw
  res.reflection = some(reflectPreparedContext(prompt, profile, plan, cw, res.toolResults))
  return res
