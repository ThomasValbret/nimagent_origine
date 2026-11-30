## test_tools.nim
## Unit tests for the ToolRegistry and llmTool macro.

import std/[json, asyncdispatch, unittest, tables, strutils, options]
import ../src/tools/registry
import ../src/tools/permissions
import ../src/utils/json_compat
import ../src/utils/async_compat

# =============================================================================
# llmTool macro definitions — must be at top level
# =============================================================================

llmTool "Returns the sum of two integers.":
  proc testAdd*(a: int, b: int): string =
    return $(a + b)

llmTool "Greets someone, optionally with a suffix.":
  proc testGreet*(name: string, suffix: string = "!"): string =
    return "Hello " & name & suffix

type
  LogLevel* = enum
    debug, info, warn, error

llmTool "Returns the selected color as a string.":
  proc testColor*(color: string): string =
    return "Color: " & color

llmTool "Sets the log level using an enum.":
  proc testSetLogLevel*(level: LogLevel): string =
    return "Log level set to: " & $level

llmTool "Adds an optional offset to a value.":
  proc testOptionalOffset*(value: int, offset: Option[int]): string =
    let final = value + offset.get(0)
    return $(final)

llmTool "Greets with an optional title.":
  proc testOptionalTitle*(name: string, title: Option[string] = some("Mr.")): string =
    return title.get() & " " & name

# =============================================================================
# Test suites
# =============================================================================

suite "ToolRegistry":
  test "newToolRegistry creates empty registry":
    let reg = newToolRegistry()
    check len(reg.tools) == 0
    check isNil(reg.getToolsSchema())

  test "register and getToolsSchema":
    let reg = newToolRegistry()
    reg.register(Tool(
      name: "echo",
      description: "Echoes input",
      schema: %*{"type": "object", "properties": {"msg": {"type": "string"}}},
      permissions: defaultSafePermissions(),
      action: proc(args: JsonNode): Future[ToolResult] {.async.} =
        return ToolResult(status: tsSuccess, data: args["msg"].getStr(), metadata: newJNull())
    ))
    check len(reg.tools) == 1
    let schema = reg.getToolsSchema()
    check schema.kind == JArray
    check schema.len == 1
    check schema[0]["function"]["name"].getStr() == "echo"

  test "callTool success":
    let reg = newToolRegistry()
    reg.register(Tool(
      name: "add",
      description: "Add two numbers",
      schema: %*{"type": "object", "properties": {"a": {"type": "integer"}, "b": {"type": "integer"}}},
      permissions: defaultSafePermissions(),
      action: proc(args: JsonNode): Future[ToolResult] {.async.} =
        let a = args["a"].getInt()
        let b = args["b"].getInt()
        return ToolResult(status: tsSuccess, data: $(a + b), metadata: newJNull())
    ))
    let result = waitFor reg.callTool("add", "{\"a\": 2, \"b\": 3}")
    check result.data == "5"

  test "callTool missing tool":
    let reg = newToolRegistry()
    let result = waitFor reg.callTool("missing", "{}")
    check result.status == tsError
    check "does not exist" in result.data

  test "callTool action error":
    let reg = newToolRegistry()
    reg.register(Tool(
      name: "fail",
      description: "Always fails",
      schema: newJObject(),
      permissions: defaultSafePermissions(),
      action: proc(args: JsonNode): Future[ToolResult] {.async.} =
        raise newException(ValueError, "boom")
    ))
    let result = waitFor reg.callTool("fail", "{}")
    check result.status == tsError
    check "Error executing tool" in result.data
    check "boom" in result.data

suite "llmTool macro":
  test "macro generates Tool with correct schema":
    let tool = testAddTool()
    check tool.name == "testAdd"
    check tool.description == "Returns the sum of two integers."
    check tool.schema["type"].getStr() == "object"
    check tool.schema["properties"].hasKey("a")
    check tool.schema["properties"].hasKey("b")
    check tool.schema["required"].len == 2

    let result = waitFor tool.action(%*{"a": 10, "b": 20})
    check result.data == "30"

  test "macro handles optional parameters":
    let tool = testGreetTool()
    let r1 = waitFor tool.action(%*{"name": "Nim"})
    check r1.data == "Hello Nim!"
    let r2 = waitFor tool.action(%*{"name": "Nim", "suffix": "?"})
    check r2.data == "Hello Nim?"

  test "macro handles Option[int] parameter":
    let tool = testOptionalOffsetTool()
    check tool.name == "testOptionalOffset"
    # Schema: offset should have type "integer" and NOT be in required
    check tool.schema["properties"].hasKey("value")
    check tool.schema["properties"].hasKey("offset")
    check tool.schema["properties"]["offset"]["type"].getStr() == "integer"
    var reqList = tool.schema["required"]
    var hasOffset = false
    for r in reqList:
      if r.getStr() == "offset":
        hasOffset = true
    check hasOffset == false

    # With offset provided
    let r1 = waitFor tool.action(%*{"value": 5, "offset": 3})
    check r1.data == "8"
    # Without offset (should use none = 0)
    let r2 = waitFor tool.action(%*{"value": 5})
    check r2.data == "5"

  test "macro handles Option[string] with default":
    let tool = testOptionalTitleTool()
    check tool.name == "testOptionalTitle"
    # Schema: title should have type "string" and NOT be in required
    check tool.schema["properties"]["title"]["type"].getStr() == "string"
    var reqList = tool.schema["required"]
    var hasTitle = false
    for r in reqList:
      if r.getStr() == "title":
        hasTitle = true
    check hasTitle == false

    # With title provided
    let r1 = waitFor tool.action(%*{"name": "Smith", "title": "Dr."})
    check r1.data == "Dr. Smith"
    # Without title (should use default "Mr.")
    let r2 = waitFor tool.action(%*{"name": "Smith"})
    check r2.data == "Mr. Smith"

  test "macro handles unknown type as string fallback":
    let tool = testColorTool()
    check tool.name == "testColor"
    # Schema: color should have type "string" (no enum array since string is not an enum)
    check tool.schema["properties"]["color"]["type"].getStr() == "string"
    let result = waitFor tool.action(%*{"color": "red"})
    check result.data == "Color: red"

  test "macro handles enum type with JSON Schema enum":
    let tool = testSetLogLevelTool()
    check tool.name == "testSetLogLevel"
    # Schema: level should have type "string" and enum ["debug", "info", "warn", "error"]
    check tool.schema["properties"]["level"]["type"].getStr() == "string"
    check tool.schema["properties"]["level"].hasKey("enum")
    let enumArr = tool.schema["properties"]["level"]["enum"]
    check enumArr.kind == JArray
    check enumArr.len == 4
    var hasDebug = false
    for e in enumArr:
      if e.getStr() == "debug": hasDebug = true
    check hasDebug == true
    # Action parses string to enum
    let result = waitFor tool.action(%*{"level": "warn"})
    check result.data == "Log level set to: warn"
