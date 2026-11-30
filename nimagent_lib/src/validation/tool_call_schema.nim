import std/[json, strutils]

proc validateToolCallArgs*(schema: JsonNode, args: string): tuple[valid: bool, msg: string] =
  var j: JsonNode
  try:
    j = parseJson(args)
  except JsonParsingError as e:
    return (false, "Invalid JSON: " & e.msg)
  except Exception as e:
    return (false, "Invalid JSON: " & e.msg)

  if j.kind != JObject:
    return (false, "Arguments must be a JSON object")

  if schema == nil or schema.kind != JObject:
    return (true, "")

  if schema.hasKey("required") and schema["required"].kind == JArray:
    for req in schema["required"].getElems():
      let reqStr = req.getStr()
      if not j.hasKey(reqStr):
        return (false, "Missing required argument: " & reqStr)

  return (true, "")
