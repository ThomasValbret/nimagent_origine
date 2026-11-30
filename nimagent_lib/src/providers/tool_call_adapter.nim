import std/[json, strutils]
import ../messages
import tool_call_formats

proc findTag(text: string, start: int, keywords: seq[string]): tuple[first, last: int] =
  var idx = start
  while true:
    let pos = text.find("<|tool", idx)
    if pos == -1: return (-1, -1)
    let endPos = text.find("|>", pos)
    if endPos == -1: return (-1, -1)
    let tagContent = text[pos + 6 ..< endPos]
    var matched = true
    for kw in keywords:
      if kw notin tagContent:
        matched = false
        break
    if matched:
      return (pos, endPos + 2)
    idx = pos + 6

proc extractJsonBlock*(text: string): seq[ToolCall] =
  result = @[]
  var start = 0
  while true:
    let openIdx = text.find("```json", start)
    if openIdx == -1: break
    let closeIdx = text.find("```", openIdx + 7)
    if closeIdx == -1: break
    let jsonStr = text[openIdx + 7 ..< closeIdx].strip()
    try:
      let j = parseJson(jsonStr)
      if j.hasKey("name") and j.hasKey("arguments"):
        let name = j["name"].getStr()
        let args = if j["arguments"].kind == JObject: $j["arguments"] else: j["arguments"].getStr()
        result.add(ToolCall(id: "call_" & $result.len, name: name, arguments: args))
    except:
      discard
    start = closeIdx + 3

proc extractCogitoTags*(text: string): seq[ToolCall] =
  result = @[]
  
  # Format 1 (DeepSeek style class/function)
  var start = 0
  while true:
    let funcBegin = findTag(text, start, @["function", "begin"])
    if funcBegin.first == -1: break
    
    let sep = findTag(text, funcBegin.last, @["sep"])
    if sep.first == -1:
      start = funcBegin.last
      continue
    
    let funcEnd = findTag(text, sep.last, @["function", "end"])
    if funcEnd.first == -1:
      start = sep.last
      continue
    
    let name = text[funcBegin.last ..< sep.first].strip()
    let args = text[sep.last ..< funcEnd.first].strip()
    result.add(ToolCall(id: "call_" & $result.len, name: name, arguments: args))
    start = funcEnd.last

  # Format 2 (Alternate cogito format with ```json)
  start = 0
  while true:
    let callBegin = findTag(text, start, @["call", "begin"])
    if callBegin.first == -1: break
    
    if callBegin.last + 8 > text.len or text[callBegin.last ..< callBegin.last + 8] != "function":
      start = callBegin.last
      continue
      
    let sep = findTag(text, callBegin.last + 8, @["sep"])
    if sep.first == -1:
      start = callBegin.last
      continue
      
    let nameStart = sep.last
    let codeBlockStart = text.find("```json", nameStart)
    if codeBlockStart == -1:
      start = callBegin.last
      continue
      
    let name = text[nameStart ..< codeBlockStart].strip()
    
    let codeBlockEnd = text.find("```", codeBlockStart + 7)
    if codeBlockEnd == -1:
      start = callBegin.last
      continue
      
    let args = text[codeBlockStart + 7 ..< codeBlockEnd].strip()
    
    let callEnd = findTag(text, codeBlockEnd + 3, @["call", "end"])
    if callEnd.first == -1:
      start = callBegin.last
      continue
      
    result.add(ToolCall(id: "call_" & $result.len, name: name, arguments: args))
    start = callEnd.last

proc extractToolCalls*(text: string): seq[ToolCall] =
  result = extractCogitoTags(text)
  if result.len == 0:
    result = extractJsonBlock(text)
