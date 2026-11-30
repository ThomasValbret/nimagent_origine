## LLM Provider for Anthropic (Claude 3)
## ==============================================================================
## Note: Anthropic does not have a native Embedding API.
## Uses BaseHttpProvider for HTTP pipeline and retry, but keeps its own
## message format and response parsing (Anthropic native API).

import ../utils/async_compat
import ../utils/json_compat
import ../utils/http_compat
import std/[strformat, strutils]
import ./base
import ./http_base
import ../messages

type
  AnthropicProvider* = ref object of BaseHttpProvider
    ## Anthropic provider. Inherits HTTP pipeline, retry, JSON helpers.

proc newAnthropicProvider*(apiKey: string,
    model: string = "claude-3-haiku-20240307"): AnthropicProvider =
  result = AnthropicProvider()
  initBaseHttpProvider(result, "https://api.anthropic.com/v1", apiKey, model)

# ==============================================================================
# Generation
# ==============================================================================

method generate*(provider: AnthropicProvider, messages: seq[Message],
    toolsSchema: JsonNode = nil, forceJson: bool = false, responseSchema: JsonNode = nil): Future[Message] {.async.} =
  var apiMessages = newJArray()
  var systemPrompt = ""

  for msg in messages:
    if msg.role == System:
      systemPrompt &= msg.content & "\n"
      continue

    var roleStr = if msg.role == Tool: "user" else: $msg.role
    var contentArr = newJArray()

    if msg.content.len > 0:
      contentArr.add(%*{"type": "text", "text": msg.content})

    if msg.role == User and msg.images.len > 0:
      for img in msg.images:
        var mediaType = "image/jpeg"
        var base64Data = img
        if img.startsWith("data:"):
          let parts = img.split(";")
          if parts.len >= 2:
            mediaType = parts[0].replace("data:", "")
            base64Data = parts[1].replace("base64,", "")
        contentArr.add(%*{
          "type": "image",
          "source": {
            "type": "base64",
            "media_type": mediaType,
            "data": base64Data
          }
        })

    if msg.role == Assistant and msg.toolCalls.len > 0:
      for tc in msg.toolCalls:
        let parsedArgs = try: parseJson(tc.arguments) except CatchableError: newJObject()
        contentArr.add(%*{"type": "tool_use", "id": tc.id, "name": tc.name, "input": parsedArgs})

    if msg.role == Tool:
      contentArr.add(%*{"type": "tool_result", "tool_use_id": msg.toolCallId, "content": msg.content})

    if contentArr.len > 0:
      if apiMessages.len > 0 and apiMessages[^1]["role"].getStr() == roleStr:
        # Merge consecutive identical roles to satisfy Anthropic strict alternation
        for item in contentArr:
          apiMessages[^1]["content"].add(item)
      else:
        apiMessages.add(%*{"role": roleStr, "content": contentArr})

  if not responseSchema.isNil:
    systemPrompt &= "\nIMPORTANT: You must output ONLY valid JSON matching this schema:\n" & $responseSchema & "\n"
  elif forceJson:
    systemPrompt &= "\nIMPORTANT: You must output ONLY valid JSON.\n"

  let body = %*{
    "model": provider.model,
    "max_tokens": if provider.maxOutputTokens > 0: provider.maxOutputTokens else: 4096,
    "messages": apiMessages
  }

  if systemPrompt.len > 0:
    body["system"] = %systemPrompt

  # Converting OAI schema to Anthropic format
  if not toolsSchema.isNil and toolsSchema.len > 0:
    var anthropicTools = newJArray()
    for t in toolsSchema:
      anthropicTools.add(%*{
        "name": t["function"]["name"],
        "description": t["function"]["description"],
        "input_schema": t["function"]["parameters"]
      })
    body["tools"] = anthropicTools

  let extraHeaders = @[
    ("x-api-key", provider.apiKey),
    ("anthropic-version", "2023-06-01")
  ]

  let jsonResp = await provider.httpPost("/messages", body, extraHeaders)

  let contentArr = safeArray(jsonResp, "content")
  if contentArr.len == 0:
    raise newException(JsonValidationError, "Invalid Anthropic response: missing or empty content")

  var outMsg = Message(role: Assistant, content: "")
  for blockNode in contentArr:
    if blockNode.hasKey("type") and blockNode["type"].getStr() == "text":
      outMsg.content &= blockNode["text"].getStr()
    elif blockNode.hasKey("type") and blockNode["type"].getStr() == "tool_use":
      outMsg.toolCalls.add(ToolCall(
        id: blockNode["id"].getStr(),
        name: blockNode["name"].getStr(),
        arguments: $blockNode["input"]
      ))
  return outMsg

# ==============================================================================
# Embeddings
# ==============================================================================

method getEmbedding*(provider: AnthropicProvider, text: string): Future[seq[
    float]] {.async.} =
  raise newException(ValueError, "Anthropic does not offer a public embedding model. Use OpenAI or LlamaCpp for RAG vectors.")
