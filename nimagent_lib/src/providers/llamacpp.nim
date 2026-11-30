## Integration module for llama.cpp
## ==============================================================================
## Enables agents to run 100% offline and locally
## using llama.cpp's native OpenAI-compatible server.
## Uses BaseHttpProvider for standardised HTTP, retry and JSON helpers.

import ../utils/async_compat
import ../utils/json_compat
import ../utils/http_compat
import std/[strformat, strutils]
import ./base
import ./http_base
import ../messages

type
  LlamaCppProvider* = ref object of BaseHttpProvider
    ## llama.cpp provider. Inherits HTTP pipeline, retry, JSON helpers.

proc newLlamaCppProvider*(baseUrl: string = "http://localhost:8080",
                         model: string = "local-model"): LlamaCppProvider =
  ## Initializes the LLM provider for a local llama.cpp server.
  result = LlamaCppProvider()
  initBaseHttpProvider(result, baseUrl, "", model)

# ==============================================================================
# Generation
# ==============================================================================

method generate*(provider: LlamaCppProvider, messages: seq[Message],
                 toolsSchema: JsonNode = nil, forceJson: bool = false, responseSchema: JsonNode = nil): Future[Message] {.async.} =
  let body = buildOpenAIRequest(provider, messages, toolsSchema, forceJson, responseSchema)
  let jsonResp = await provider.httpPost("/v1/chat/completions", body)
  return parseOpenAIChatResponse(jsonResp)

# ==============================================================================
# Embeddings
# ==============================================================================

method getEmbedding*(provider: LlamaCppProvider, text: string): Future[seq[float]] {.async.} =
  let body = buildOpenAIEmbeddingRequest(provider.model, text)
  let jsonResp = await provider.httpPost("/v1/embeddings", body)
  return parseOpenAIEmbeddingResponse(jsonResp)

# ==============================================================================
# Introspection
# ==============================================================================

method isAlive*(provider: LlamaCppProvider): Future[bool] {.async.} =
  try:
    let response = await provider.client.get(provider.baseUrl & "/health")
    return response.is2xx
  except CatchableError:
    return false

method getAvailableModels*(provider: LlamaCppProvider): Future[seq[string]] {.async.} =
  try:
    let jsonResp = await provider.httpGet("/v1/models")
    result = @[]
    for m in safeArray(jsonResp, "data"):
      if m.hasKey("id") and m["id"].kind == JString:
        result.add(m["id"].getStr())
  except CatchableError:
    return @[]

method getMaxContextTokens*(provider: LlamaCppProvider): Future[int] {.async.} =
  try:
    let response = await provider.client.get(provider.baseUrl & "/props")
    if response.is2xx:
      let jsonResp = parseJson(response.body)
      let settings = safeObj(jsonResp, "default_generation_settings")
      if settings.hasKey("n_ctx") and settings["n_ctx"].kind == JInt:
        return settings["n_ctx"].getInt()
  except CatchableError:
    discard
  return 8192

method supportsVision*(provider: LlamaCppProvider): bool =
  # Llama.cpp requires a specific mmproj file to support vision.
  # Returning false safely by default unless explicitly configured.
  return false
