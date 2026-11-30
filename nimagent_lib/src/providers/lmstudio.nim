## LM Studio Provider
## ==============================================================================
## LM Studio exposes a 100% OpenAI-compatible API (usually on port 1234).
## Uses BaseHttpProvider for standardised HTTP, JSON construction and parsing.

import ../utils/async_compat
import ../utils/json_compat
import ../utils/http_compat
import std/[strformat, strutils]
import ./base
import ./http_base
import ../messages

type
  LMStudioProvider* = ref object of BaseHttpProvider
    ## LMStudio provider. Inherits HTTP pipeline, retry, JSON helpers.

proc newLMStudioProvider*(baseUrl: string = "http://localhost:1234/v1",
                         model: string = "local-model"): LMStudioProvider =
  result = LMStudioProvider()
  initBaseHttpProvider(result, baseUrl, "", model)

# ==============================================================================
# Generation
# ==============================================================================

method generate*(provider: LMStudioProvider, messages: seq[Message],
                 toolsSchema: JsonNode = nil, forceJson: bool = false, responseSchema: JsonNode = nil): Future[Message] {.async.} =
  ## LMStudio utilise le format OpenAI-compatible avec une nuance:
  ## les résultats d'outils virtuels (txt_*) sont remappés en user.
  var apiMessages = newJArray()
  for msg in messages:
    var roleStr = case msg.role:
      of System: "system"
      of User: "user"
      of Assistant: "assistant"
      of Tool: "tool"

    var isVirtualTool = false
    if msg.role == Tool and msg.toolCallId.startsWith("txt_"):
      isVirtualTool = true
      roleStr = "user"

    var obj = newJObject()
    obj["role"] = %roleStr

    let contentStr = if isVirtualTool:
                       "🔧 [RÉSULTAT DE L'OUTIL] :\n" & msg.content
                     else:
                       msg.content

    if msg.images.len > 0:
      var contentArr = newJArray()
      contentArr.add(%*{"type": "text", "text": contentStr})
      for img in msg.images:
        let imgUrl = if img.startsWith("http") or img.startsWith("data:image"): img
                     else: "data:image/jpeg;base64," & img
        contentArr.add(%*{"type": "image_url", "image_url": {"url": imgUrl}})
      obj["content"] = contentArr
    else:
      obj["content"] = if contentStr.len > 0: %contentStr else: newJNull()

    if msg.role == Tool and not isVirtualTool and msg.toolCallId.len > 0:
      obj["tool_call_id"] = %msg.toolCallId

    if msg.toolCalls.len > 0:
      var hasVirtualCall = false
      for tc in msg.toolCalls:
        if tc.id.startsWith("txt_"):
          hasVirtualCall = true
          break
      if not hasVirtualCall:
        var tcArr = newJArray()
        for tc in msg.toolCalls:
          tcArr.add(%*{"id": tc.id, "type": "function", "function": {"name": tc.name, "arguments": tc.arguments}})
        obj["tool_calls"] = tcArr

    apiMessages.add(obj)

  let body = %*{"model": provider.model, "messages": apiMessages}
  if not responseSchema.isNil:
    body["response_format"] = %*{
      "type": "json_schema",
      "json_schema": {
        "name": "strict_response",
        "schema": responseSchema,
        "strict": true
      }
    }
  elif forceJson:
    body["response_format"] = %*{"type": "json_object"}
  if not toolsSchema.isNil and toolsSchema.kind == JArray and toolsSchema.len > 0:
    body["tools"] = toolsSchema
    body["tool_choice"] = %"auto"

  let jsonResp = await provider.httpPost("/chat/completions", body)
  return parseOpenAIChatResponse(jsonResp)

# ==============================================================================
# Embeddings
# ==============================================================================

method getEmbedding*(provider: LMStudioProvider, text: string): Future[seq[float]] {.async.} =
  let body = buildOpenAIEmbeddingRequest(provider.model, text)
  let jsonResp = await provider.httpPost("/embeddings", body)
  return parseOpenAIEmbeddingResponse(jsonResp)

# ==============================================================================
# Introspection
# ==============================================================================

method isAlive*(provider: LMStudioProvider): Future[bool] {.async.} =
  try:
    discard await provider.httpGet("/models")
    return true
  except CatchableError:
    return false

method getAvailableModels*(provider: LMStudioProvider): Future[seq[string]] {.async.} =
  try:
    let jsonResp = await provider.httpGet("/models")
    result = @[]
    for m in safeArray(jsonResp, "data"):
      if m.hasKey("id") and m["id"].kind == JString:
        result.add(m["id"].getStr())
  except CatchableError:
    return @[]
