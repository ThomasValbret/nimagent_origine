import std/[tables, options, json, strutils, asyncdispatch]
import ../../agent
import ../core/context_types
import ../context/[lazy_tool_harness, context_window]
import ../reflection/[reflection_types, reflection_hooks]
import ../router/intent_router
import ./contextual_runtime_hooks
import ./minimal_orchestrator
import ../../tools/registry

type
  ContextToolBridgeConfig* = object
    exposeReadOnlyTools*: bool
    exposeGitTools*: bool
    exposeExecTools*: bool
    prefix*: string
    maxToolOutputChars*: int
    updateReflectionAfterTool*: bool

  ContextToolBridge* = ref object
    state*: ContextualRuntimeState
    harness*: LazyToolHarness
    config*: ContextToolBridgeConfig

proc initContextToolBridge*(state: ContextualRuntimeState, config: ContextToolBridgeConfig): ContextToolBridge =
  var harness = initLazyToolHarness()
  harness.registerDefaultTools()
  return ContextToolBridge(state: state, harness: harness, config: config)

proc formatViewResult(v: ContextView): string =
  var res = "View added/updated:\n- id: " & v.id & "\n- kind: " & $v.kind & "\n- lossiness: " & $v.lossiness
  if v.provenance.sources.len > 0:
    res &= "\n- source: " & v.provenance.sources[0].path
  if v.locator.isSome:
    let loc = v.locator.get()
    res &= "\n- locator: " & loc.toolName
  if v.warnings.len > 0:
    res &= "\n- warnings: " & v.warnings.join(", ")
  res &= "\n\n=== Content ===\n" & v.content & "\n================="
  return res

proc callContextTool*(bridge: ContextToolBridge, toolName: string, args: Table[string, string]): string =
  let prefixLen = bridge.config.prefix.len
  let originalToolName = toolName[prefixLen..^1]
  
  let call = ContextToolCall(id: "ctx_" & originalToolName, toolName: originalToolName, args: args)
  
  if not bridge.state.prepared.isSome:
    return "Error: Contextual state not prepared."
    
  # Update cw
  var p = bridge.state.prepared.get()
  
  let toolRes = bridge.harness.runTool(p.cw, call)
  
  if toolRes.status != ctsOk:
    return "Error executing context tool: " & $toolRes.status
    
  # Save back the updated state to persist cw modifications
  bridge.state.prepared = some(p)
  
  if bridge.config.updateReflectionAfterTool:
    let profile = routeIntent(bridge.state.originalPrompt)
    let refn = reflectPreparedContext(bridge.state.originalPrompt, profile, p.plan, p.cw, @[toolRes])
    bridge.state.lastReflection = some(refn)
    
  if toolRes.producedViews.len > 0:
    return formatViewResult(toolRes.producedViews[^1])
  
  return "Tool executed successfully, but no view was added."

proc getContextToolSchema(toolName: string): JsonNode =
  case toolName:
    of "read_raw_range":
      return %*{
        "type": "object",
        "properties": {
          "path": {"type": "string", "description": "Path to the file"},
          "lineStart": {"type": "string", "description": "Starting line number"},
          "lineEnd": {"type": "string", "description": "Ending line number"}
        },
        "required": ["path", "lineStart", "lineEnd"]
      }
    of "read_raw", "read_skeleton", "read_symbols":
      return %*{
        "type": "object",
        "properties": {
          "path": {"type": "string", "description": "Path to the file"}
        },
        "required": ["path"]
      }
    of "list_project":
      return %*{
        "type": "object",
        "properties": {
          "root": {"type": "string", "description": "Root directory path"}
        },
        "required": ["root"]
      }
    of "grep_text":
      return %*{
        "type": "object",
        "properties": {
          "pattern": {"type": "string", "description": "Text pattern to search"},
          "path": {"type": "string", "description": "Path to the file"}
        },
        "required": ["pattern", "path"]
      }
    of "grep_errors":
      return %*{
        "type": "object",
        "properties": {
          "path": {"type": "string", "description": "Path to the file"}
        },
        "required": ["path"]
      }
    of "read_diff":
      return %*{
        "type": "object",
        "properties": {
          "root": {"type": "string", "description": "Root directory path"}
        },
        "required": ["root"]
      }
    of "run_tests":
      return %*{
        "type": "object",
        "properties": {
          "root": {"type": "string", "description": "Root directory path"}
        },
        "required": ["root"]
      }
    else:
      return %*{"type": "object", "properties": {}}

proc registerContextTool*(agent: Agent, bridge: ContextToolBridge, originalName, contextualName: string) =
  let schema = getContextToolSchema(originalName)
  agent.tools.register(
    Tool(
      name: contextualName,
      description: "Contextual wrapper for " & originalName & ". Results will populate your ContextWindow.",
      schema: schema,
      action: proc(args: JsonNode): Future[ToolResult] {.async.} =
        var parsedArgs = initTable[string, string]()
        try:
          if args.kind == JObject:
            for k, v in args.pairs:
              if v.kind == JString:
                parsedArgs[k] = v.getStr()
              else:
                parsedArgs[k] = $v
        except Exception as e:
          return ToolResult(status: tsError, data: "Failed to parse arguments: " & e.msg)
          
        let res = callContextTool(bridge, contextualName, parsedArgs)
        return ToolResult(status: tsSuccess, data: res)
    )
  )

proc installContextTools*(agent: Agent, bridge: ContextToolBridge) =
  let prefix = bridge.config.prefix
  
  var toolsToExpose: seq[string] = @[]
  
  if bridge.config.exposeReadOnlyTools:
    toolsToExpose.add(["list_project", "read_skeleton", "read_symbols", "read_raw_range", "grep_text", "grep_errors"])
    if bridge.state.policy.allowGitRead:
      toolsToExpose.add("read_raw")
      
  if bridge.config.exposeGitTools and bridge.state.policy.allowGitRead:
    toolsToExpose.add("read_diff")
    
  if bridge.config.exposeExecTools and bridge.state.policy.allowExec:
    toolsToExpose.add("run_tests")
    
  for t in toolsToExpose:
    let contextualName = prefix & t
    registerContextTool(agent, bridge, t, contextualName)
