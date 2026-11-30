## LLM Provider for Google Gemini (native API)
## ==============================================================================
## Uses BaseHttpProvider for HTTP pipeline and retry, but keeps its own
## message format and response parsing (Gemini native API).

import ../utils/async_compat
import ../utils/json_compat
import ../utils/http_compat
import std/[strformat, strutils]
import ./base
import ./http_base
import ../messages

type
  GeminiProvider* = ref object of BaseHttpProvider
    ## Gemini provider. Inherits HTTP pipeline, retry, JSON helpers.

proc newGeminiProvider*(apiKey: string, model: string = "gemini-1.5-flash-latest"): GeminiProvider =
  result = GeminiProvider()
  initBaseHttpProvider(result, "https://generativelanguage.googleapis.com/v1beta", apiKey, model)

# ==============================================================================
# Generation
# ==============================================================================

method generate*(provider: GeminiProvider, messages: seq[Message], toolsSchema: JsonNode = nil, forceJson: bool = false, responseSchema: JsonNode = nil): Future[Message] {.async.} =
  var contents = newJArray()
  var systemInstruction: JsonNode = nil

  for msg in messages:
    if msg.role == System:
      systemInstruction = %*{"role": "user", "parts": [{"text": msg.content}]}
    elif msg.role == User:
      var parts = newJArray()
      parts.add(%*{"text": msg.content})
      for img in msg.images:
        var mimeType = "image/jpeg"
        var b64 = img
        if img.startsWith("data:"):
          let sParts = img.split(";")
          if sParts.len >= 2:
            mimeType = sParts[0].replace("data:", "")
            b64 = sParts[1].replace("base64,", "")
        parts.add(%*{"inlineData": {"mimeType": mimeType, "data": b64}})
      contents.add(%*{"role": "user", "parts": parts})
    elif msg.role == Assistant:
      var parts = newJArray()
      if msg.content.len > 0:
        parts.add(%*{"text": msg.content})
      for tc in msg.toolCalls:
        parts.add(%*{"functionCall": {"name": tc.name, "args": parseJson(tc.arguments)}})
      contents.add(%*{"role": "model", "parts": parts})
    elif msg.role == Tool:
      let funcName = if msg.toolCallId.startsWith("gemini_"): msg.toolCallId.replace("gemini_", "")
                     elif msg.toolCallId.len > 0: msg.toolCallId
                     else: "tool"
      contents.add(%*{"role": "user", "parts": [{"functionResponse": {"name": funcName, "response": {"content": msg.content}}}]})

  let body = %*{"contents": contents}
  if systemInstruction != nil: body["systemInstruction"] = systemInstruction
  if not responseSchema.isNil:
    body["generationConfig"] = %*{
      "responseMimeType": "application/json",
      "responseSchema": responseSchema
    }
  elif forceJson:
    body["generationConfig"] = %*{"responseMimeType": "application/json"}

  if not toolsSchema.isNil and toolsSchema.len > 0:
    var funcDecls = newJArray()
    for t in toolsSchema:
      funcDecls.add(%*{
        "name": t["function"]["name"],
        "description": t["function"]["description"],
        "parameters": t["function"]["parameters"]
      })
    body["tools"] = %*{"functionDeclarations": funcDecls}

  let apiUrl = fmt"https://generativelanguage.googleapis.com/v1beta/models/{provider.model}:generateContent?key={provider.apiKey}"

  let jsonResp = await provider.httpPostAbsolute(apiUrl, body)

  var outMsg = Message(role: Assistant, content: "")
  let candidates = safeArray(jsonResp, "candidates")
  if candidates.len > 0:
    let candidate = candidates[0]
    let parts = safeArray(safeObj(candidate, "content"), "parts")
    for p in parts:
      if p.hasKey("text"): outMsg.content &= p["text"].getStr()
      if p.hasKey("functionCall"):
        outMsg.toolCalls.add(ToolCall(
          id: "gemini_" & p["functionCall"]["name"].getStr(),
          name: p["functionCall"]["name"].getStr(),
          arguments: $p["functionCall"]["args"]
        ))
  return outMsg

# ==============================================================================
# Embeddings
# ==============================================================================

method getEmbedding*(provider: GeminiProvider, text: string): Future[seq[float]] {.async.} =
  let body = %*{"model": "models/text-embedding-004", "content": {"parts": [{"text": text}]}}
  let apiUrl = fmt"https://generativelanguage.googleapis.com/v1beta/models/text-embedding-004:embedContent?key={provider.apiKey}"

  let jsonResp = await provider.httpPostAbsolute(apiUrl, body)
  let embObj = safeObj(jsonResp, "embedding")
  return safeFloats(embObj, "values")
