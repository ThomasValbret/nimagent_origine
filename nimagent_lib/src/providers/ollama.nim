## Ollama Provider
## ==============================================================================
## Ollama exposes an OpenAI-compatible API (/v1/chat/completions).
## Uses BaseHttpProvider for standardised HTTP, retry and JSON helpers.

import ../utils/async_compat
import ../utils/json_compat
import std/[strutils, net, os]
import ../messages
import ./http_base

type
  OllamaMode* = enum
    omLocal
    omCloud

  OllamaProvider* = ref object of BaseHttpProvider
    ## Ollama provider. Inherits HTTP pipeline, retry, JSON helpers.
    temperature*: float
    mode*: OllamaMode

proc newOllamaProvider*(apiKey: string = getEnv("OLLAMA_API_KEY"),
                        model: string = "deepseek-v4-flash",
                        baseUrl: string = "",
                        temperature: float = 0.7,
                        mode: OllamaMode = omCloud): OllamaProvider =
  result = OllamaProvider(temperature: temperature, mode: mode)
  var finalUrl = baseUrl
  if finalUrl == "":
    finalUrl = if mode == omCloud: "https://ollama.com" else: "http://localhost:11434"
  initBaseHttpProvider(result, finalUrl, apiKey, model)

method getAvailableModels*(provider: OllamaProvider): Future[seq[string]] {.async.} =
  try:
    let jsonResp = await provider.httpGet("/api/tags")
    var models: seq[string] = @[]
    if jsonResp.hasKey("models"):
      for m in jsonResp["models"]:
        models.add(m["name"].getStr())
    return models
  except CatchableError:
    return @[]

# ==============================================================================
# Generation
# ==============================================================================

method generate*(provider: OllamaProvider, messages: seq[Message],
                 toolsSchema: JsonNode = nil, forceJson: bool = false, responseSchema: JsonNode = nil): Future[Message] {.async.} =
  ## Generates a response via the Ollama API.
  ## Cloud mode uses OpenAI compatible /v1/chat/completions. Local mode uses /v1/chat/completions as well.
  
  let body = buildOpenAIRequest(provider, messages, toolsSchema, forceJson, responseSchema)
  body["temperature"] = %provider.temperature
  body["stream"] = %false

  let endpoint = if provider.mode == omCloud: "/v1/chat/completions" else: "/v1/chat/completions"

  try:
    let jsonResp = await provider.httpPost(endpoint, body)
    if jsonResp.hasKey("error") and jsonResp["error"].kind == JObject:
      let errMsg = jsonResp["error"]{"message"}.getStr("Ollama API error")
      return Message(role: Assistant, content: "[Ollama Error: " & errMsg & "]")
    return parseOpenAIChatResponse(jsonResp)
  except CatchableError as e:
    return Message(role: Assistant, content: "[LLM Error: " & e.msg & "]")

# ==============================================================================
# Embeddings
# ==============================================================================

method getEmbedding*(provider: OllamaProvider, text: string): Future[seq[float]] {.async.} =
  let body = buildOpenAIEmbeddingRequest(provider.model, text)
  let endpoint = if provider.mode == omCloud: "/v1/embeddings" else: "/v1/embeddings"
  try:
    let jsonResp = await provider.httpPost(endpoint, body)
    return parseOpenAIEmbeddingResponse(jsonResp)
  except CatchableError:
    return @[]

# ==============================================================================
# Runtime setters
# ==============================================================================

method setBaseUrl*(provider: OllamaProvider, url: string) =
  provider.baseUrl = url.strip(chars = {'/'})

method setApiKey*(provider: OllamaProvider, key: string) =
  provider.apiKey = key

method setModel*(provider: OllamaProvider, model: string) =
  provider.model = model

# ==============================================================================
# Introspection
# ==============================================================================

method getMaxContextTokens*(provider: OllamaProvider): Future[int] {.async.} =
  return 8192

method supportsTools*(provider: OllamaProvider): bool =
  return true

method supportsVision*(provider: OllamaProvider): bool =
  return false

const
  OLLAMA_CLOUD_URL* = "https://ollama.com/api"
  OLLAMA_CLOUD_KEY* = ""
