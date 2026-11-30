## OpenAI-Compatible Provider (OpenAI, Azure, Groq, etc.)
## ==============================================================================
## Uses BaseHttpProvider for standardised HTTP, JSON construction and parsing.

import ../utils/async_compat
import ../utils/json_compat
import ../utils/http_compat
import ./base
import ./http_base
import ../messages
import std/[strformat, strutils]

type
  OpenAIProvider* = ref object of BaseHttpProvider
    ## OpenAI-compatible provider. Inherits HTTP pipeline, retry, JSON helpers.

proc newOpenAIProvider*(apiKey: string, model: string = "gpt-3.5-turbo",
                       baseUrl: string = "https://api.openai.com/v1"): OpenAIProvider =
  result = OpenAIProvider()
  initBaseHttpProvider(result, baseUrl, apiKey, model)

# ==============================================================================
# Generation
# ==============================================================================

method generate*(provider: OpenAIProvider, messages: seq[Message],
                 toolsSchema: JsonNode = nil, forceJson: bool = false, responseSchema: JsonNode = nil): Future[Message] {.async.} =
  let body = buildOpenAIRequest(provider, messages, toolsSchema, forceJson, responseSchema)
  let jsonResp = await provider.httpPost("/chat/completions", body)
  return parseOpenAIChatResponse(jsonResp)

# ==============================================================================
# Embeddings
# ==============================================================================

method getEmbedding*(provider: OpenAIProvider, text: string): Future[seq[float]] {.async.} =
  let body = buildOpenAIEmbeddingRequest("text-embedding-3-small", text)
  let jsonResp = await provider.httpPost("/embeddings", body)
  return parseOpenAIEmbeddingResponse(jsonResp)

# ==============================================================================
# Introspection
# ==============================================================================

method isAlive*(provider: OpenAIProvider): Future[bool] {.async.} =
  try:
    discard await provider.httpGet("/models")
    return true
  except CatchableError:
    return false

method getAvailableModels*(provider: OpenAIProvider): Future[seq[string]] {.async.} =
  try:
    let jsonResp = await provider.httpGet("/models")
    result = @[]
    for m in safeArray(jsonResp, "data"):
      if m.hasKey("id") and m["id"].kind == JString:
        result.add(m["id"].getStr())
  except CatchableError:
    return @[]

method getMaxContextTokens*(provider: OpenAIProvider): Future[int] {.async.} =
  let m = provider.model
  if m.contains("gpt-4o") or m.contains("gpt-4-turbo"): return 128000
  if m.contains("gpt-4"): return 8192
  if m.contains("gpt-3.5-turbo-16k"): return 16384
  if m.contains("gpt-3.5-turbo"): return 16384
  return 8192

method supportsVision*(provider: OpenAIProvider): bool =
  return provider.model.contains("gpt-4o") or provider.model.contains("vision")
