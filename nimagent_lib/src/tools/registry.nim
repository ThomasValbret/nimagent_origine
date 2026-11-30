import ../utils/async_compat
import ../utils/json_compat
import std/[tables, macros, strutils, sequtils]
import ./permissions

type
  ToolStatus* = enum
    tsSuccess,
    tsError,
    tsRequiresConfirmation

  ToolResult* = object
    status*: ToolStatus
    data*: string
    metadata*: JsonNode

when defined(useChronos):
  type
    ToolAction* = proc(args: JsonNode): Future[ToolResult] {.closure, raises: [].}
else:
  type
    ToolAction* = proc(args: JsonNode): Future[ToolResult] {.closure.}

type
  Tool* = object
    name*: string
    description*: string
    schema*: JsonNode ## JSON Schema of expected arguments
    permissions*: ToolPermissions
    action*: ToolAction

  ToolRegistry* = ref object
    tools*: Table[string, Tool]

proc newToolRegistry*(): ToolRegistry =
  ToolRegistry(tools: initTable[string, Tool]())

proc register*(registry: ToolRegistry, tool: Tool) =
  registry.tools[tool.name] = tool

proc getToolsSchema*(registry: ToolRegistry): JsonNode =
  ## Returns the JSON expected by the OpenAI API to declare available functions.
  if registry.tools.len == 0: return nil

  var arr = newJArray()
  for name, tool in registry.tools:
    arr.add(%*{
      "type": "function",
      "function": {
        "name": tool.name,
        "description": tool.description,
        "parameters": tool.schema
      }
    })
  return arr

proc callTool*(registry: ToolRegistry, name: string, argsStr: string): Future[ToolResult] {.async.} =
  ## Executes the tool with arguments provided as JSON by the LLM.
  if registry.tools.hasKey(name):
    let tool = registry.tools[name]
    try:
      let argsJson = if argsStr.strip().len > 0: parseJson(argsStr) else: newJObject()
      # Cast to gcsafe for the indirect call - tool actions are expected to be safe
      {.cast(noSideEffect).}:
        return await tool.action(argsJson)
    except CatchableError as e:
      return ToolResult(status: tsError, data: "Error executing tool '" & name & "': " & e.msg, metadata: nil)
  else:
    return ToolResult(status: tsError, data: "Error: Tool '" & name & "' does not exist.", metadata: nil)

# =============================================================================
# Compile-time helpers for enum support
# =============================================================================

template detectEnumFields*(T: typed): seq[string] =
  ## Returns enum field names at compile time, or empty seq for non-enums.
  ## Evaluated in the generated code's scope where the type is visible.
  when T is enum:
    var fields: seq[string] = @[]
    for f in T:
      fields.add($f)
    fields
  else:
    @[]

macro llmTool*(description: static[string], procDefNode: untyped): untyped =
  ## Macro that transforms a Nim procedure into a complete LLM Tool.
  ## Supports: int, float, bool, string, seq, JsonNode, Option[T], and enum types.
  ## Generates a function `procNameTool()` that returns the configured `Tool` object.
  var procDef = procDefNode
  if procDef.kind == nnkStmtList and procDef.len > 0:
    procDef = procDef[0]

  procDef.expectKind(nnkProcDef)

  let procName = procDef.name
  let procNameStr = procName.strVal

  let formalParams = procDef.params
  let retType = formalParams[0]
  let isAsync = retType.kind == nnkBracketExpr and retType[0].kind ==
      nnkIdent and retType[0].strVal == "Future"

  var actionBody = newNimNode(nnkStmtList)
  var callNode = newCall(procName)

  var propsStmtList = newNimNode(nnkStmtList)
  var reqAst = newNimNode(nnkBracket)

  let argsJsonIdent = ident("argsJson")
  let propsIdent = ident("props")

  var needsOptionsImport = false
  var needsStrutilsImport = false

  for i in 1 ..< formalParams.len:
    let identDefs = formalParams[i]
    let paramType = identDefs[^2]

    for j in 0 .. identDefs.len - 3:
      let paramName = identDefs[j]
      let paramNameStr = paramName.strVal
      let hasDefault = identDefs[^1].kind != nnkEmpty

      # ===================================================================
      # Option[T] detection
      # ===================================================================
      if paramType.kind == nnkBracketExpr and paramType[0].strVal == "Option":
        let innerType = paramType[1]
        let innerTypeStr = if innerType.kind == nnkIdent: innerType.strVal
                          elif innerType.kind == nnkBracketExpr: innerType[0].strVal
                          else: "string"

        let innerJsonType = case innerTypeStr
          of "int": "integer"
          of "float", "float64", "float32": "number"
          of "bool": "boolean"
          of "string": "string"
          of "seq": "array"
          of "JsonNode": "object"
          else: "string"

        # Schema: type only, not required (Option is always optional)
        propsStmtList.add(quote do:
          `propsIdent`[`paramNameStr`] = %*{"type": `innerJsonType`}
        )

        let keyLit = newLit(paramNameStr)
        let getMethodIdent = case innerTypeStr
          of "int": ident("getInt")
          of "float", "float64", "float32": ident("getFloat")
          of "bool": ident("getBool")
          of "string": ident("getStr")
          of "seq", "JsonNode": ident("identity")
          else: ident("getStr")

        var someExpr: NimNode
        var elseExpr: NimNode

        if innerTypeStr == "seq":
          someExpr = quote do:
            options.some[`innerType`](`argsJsonIdent`[`keyLit`].items.toSeq.mapIt(it.getStr()))
          elseExpr = quote do:
            options.none[`innerType`]()
        elif innerTypeStr == "JsonNode":
          someExpr = quote do:
            options.some[`innerType`](`argsJsonIdent`[`keyLit`])
          elseExpr = quote do:
            options.none[`innerType`]()
        else:
          someExpr = quote do:
            options.some[`innerType`](`argsJsonIdent`[`keyLit`].`getMethodIdent`())
          elseExpr = quote do:
            options.none[`innerType`]()

        if hasDefault:
          let defaultVal = identDefs[^1]
          actionBody.add(quote do:
            let `paramName` = if `argsJsonIdent`.hasKey(`keyLit`):
              `someExpr`
            else:
              `defaultVal`
          )
        else:
          actionBody.add(quote do:
            let `paramName` = if `argsJsonIdent`.hasKey(`keyLit`):
              `someExpr`
            else:
              `elseExpr`
          )

        needsOptionsImport = true
        callNode.add(paramName)
        continue

      # ===================================================================
      # Determine type string for all other parameters
      # ===================================================================
      let typeStr = if paramType.kind == nnkIdent: paramType.strVal
                    elif paramType.kind == nnkBracketExpr: paramType[0].strVal
                    else: "string"

      let isPrimitive = typeStr in ["int", "float", "float64", "float32", "bool", "string", "seq", "JsonNode"]

      if isPrimitive:
        # ===============================================================
        # Known primitive types: existing logic
        # ===============================================================
        let jsonType = case typeStr
          of "int": "integer"
          of "float", "float64", "float32": "number"
          of "bool": "boolean"
          of "string": "string"
          of "seq": "array"
          of "JsonNode": "object"
          else: "string"

        propsStmtList.add(quote do:
          `propsIdent`[`paramNameStr`] = %*{"type": `jsonType`}
        )

        if not hasDefault:
          reqAst.add(newLit(paramNameStr))

        let getMethodIdent = case typeStr
          of "int": ident("getInt")
          of "float", "float64", "float32": ident("getFloat")
          of "bool": ident("getBool")
          of "string": ident("getStr")
          of "seq", "JsonNode": ident("identity")
          else: ident("getStr")

        if not hasDefault:
          if typeStr == "seq":
            actionBody.add(quote do:
              let `paramName` = `argsJsonIdent`[`paramNameStr`].items.toSeq.mapIt(it.getStr())
            )
          elif typeStr == "JsonNode":
            actionBody.add(quote do:
              let `paramName` = `argsJsonIdent`[`paramNameStr`]
            )
          else:
            actionBody.add(quote do:
              let `paramName` = `argsJsonIdent`[`paramNameStr`].`getMethodIdent`()
            )
        else:
          let defaultVal = identDefs[^1]
          if typeStr == "seq":
            actionBody.add(quote do:
              let `paramName` = if `argsJsonIdent`.hasKey(`paramNameStr`): `argsJsonIdent`[`paramNameStr`].items.toSeq.mapIt(it.getStr()) else: `defaultVal`
            )
          elif typeStr == "JsonNode":
            actionBody.add(quote do:
              let `paramName` = if `argsJsonIdent`.hasKey(`paramNameStr`): `argsJsonIdent`[`paramNameStr`] else: `defaultVal`
            )
          else:
            actionBody.add(quote do:
              let `paramName` = if `argsJsonIdent`.hasKey(`paramNameStr`): `argsJsonIdent`[`paramNameStr`].`getMethodIdent`() else: `defaultVal`
            )

        callNode.add(paramName)
      else:
        # ===============================================================
        # Unknown / custom type: enum detection at macro-time via bindSym
        # ===============================================================
        let typeNode = paramType
        let keyLit = newLit(paramNameStr)

        # Schema construction: enum detection deferred to generated code
        propsStmtList.add(quote do:
          const fields = detectEnumFields(`typeNode`)
          if fields.len > 0:
            `propsIdent`[`paramNameStr`] = %*{"type": "string", "enum": %fields}
          else:
            `propsIdent`[`paramNameStr`] = %*{"type": "string"}
        )

        if not hasDefault:
          reqAst.add(newLit(paramNameStr))

        # Action extraction: enum or string fallback, evaluated at generated-code compile time
        if not hasDefault:
          actionBody.add(quote do:
            when `typeNode` is enum:
              let `paramName` = strutils.parseEnum[`typeNode`](`argsJsonIdent`[`keyLit`].getStr())
            else:
              let `paramName` = `argsJsonIdent`[`keyLit`].getStr()
          )
        else:
          let defaultVal = identDefs[^1]
          actionBody.add(quote do:
            when `typeNode` is enum:
              let `paramName` = if `argsJsonIdent`.hasKey(`keyLit`):
                strutils.parseEnum[`typeNode`](`argsJsonIdent`[`keyLit`].getStr())
              else:
                `defaultVal`
            else:
              let `paramName` = if `argsJsonIdent`.hasKey(`keyLit`):
                `argsJsonIdent`[`keyLit`].getStr()
              else:
                `defaultVal`
          )

        needsStrutilsImport = true
        callNode.add(paramName)

  var callValueNode = if isAsync: newTree(nnkCommand, ident("await"), callNode) else: callNode
  let dollarCall = newCall(ident("$"), callValueNode)
  
  let resStrIdent = ident("resStr")
  actionBody.add(newLetStmt(resStrIdent, dollarCall))
  
  let returnStmtAst = quote do:
    let status = if `resStrIdent`.startsWith("Error:"): tsError else: tsSuccess
    return ToolResult(status: status, data: `resStrIdent`, metadata: nil)
    
  actionBody.add(returnStmtAst)

  let toolGenName = ident(procNameStr & "Tool")

  # Build final result via result = quote do: directly.
  # This is the original pattern that works; storing quote in let variables
  # breaks backtick substitution for proc names.
  # Imports are unconditional (harmless if unused).
  result = quote do:
    import std/options
    import std/strutils
    `procDef`
    proc `toolGenName`*(): Tool =
      var `propsIdent` = newJObject()
      `propsStmtList`
      var schema = newJObject()
      schema["type"] = %"object"
      schema["properties"] = `propsIdent`
      schema["required"] = %`reqAst`
      Tool(
        name: `procNameStr`,
        description: `description`,
        schema: schema,
        permissions: defaultSafePermissions(),
        action: proc(`argsJsonIdent`: JsonNode): Future[ToolResult] {.async, closure.} =
          `actionBody`
      )
