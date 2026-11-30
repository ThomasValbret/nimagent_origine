## BaseHttpProvider — Pipeline HTTP standardisé pour les providers LLM
## ==============================================================================
##
## Factorise: client HTTP, retry avec backoff, validation JSON sécurisée,
## construction de messages format OpenAI, parsing de réponses/embeddings.
##
## Usage:
##   type MyProvider = ref object of BaseHttpProvider
##   method generate*(p: MyProvider, messages, toolsSchema, forceJson): Future[Message] {.async.} =
##     let body = buildOpenAIRequest(p, messages, toolsSchema, forceJson)
##     let resp = await p.httpPost("/chat/completions", body)
##     return parseOpenAIChatResponse(resp)

import ../utils/async_compat
import ../utils/json_compat
import ../utils/http_compat
import ../messages
import ./base
import ./tool_call_adapter
import std/[strformat, strutils, math]

# ==============================================================================
# Type Base
# ==============================================================================

type
  BaseHttpProvider* = ref object of LLMProvider
    ## Provider HTTP avec pipeline standardisé.
    baseUrl*: string
    apiKey*: string
    model*: string
    client*: HttpCompatClient
    maxRetries*: int
    retryDelayMs*: int
    timeoutMs*: int

  HttpRequestError* = object of CatchableError
    ## Erreur HTTP structurée (code, body)
    httpCode*: int
    responseBody*: string

  JsonValidationError* = object of CatchableError
    ## Réponse JSON invalide ou inattendue

# ==============================================================================
# Constructeur / Lifecycle
# ==============================================================================

proc initBaseHttpProvider*(p: BaseHttpProvider, baseUrl, apiKey, model: string) =
  ## Initialise les champs communs. A appeler dans le constructeur des dérivés.
  p.baseUrl = baseUrl.strip(chars = {'/'})
  p.apiKey = apiKey
  p.model = model
  p.client = newHttpCompatClient()
  p.maxRetries = 3
  p.retryDelayMs = 1000
  p.timeoutMs = 120000
  p.alive = true

proc closeClient*(p: BaseHttpProvider) =
  ## Ferme le client HTTP (idempotent).
  if p.client != nil:
    p.client.close()

# ==============================================================================
# Headers helpers
# ==============================================================================

proc authBearerHeader*(p: BaseHttpProvider): seq[(string, string)] =
  ## Retourne le header Authorization Bearer si apiKey est présente.
  if p.apiKey.len > 0:
    return @[("Authorization", "Bearer " & p.apiKey)]
  return @[]

proc jsonContentHeader*(): seq[(string, string)] =
  ## Content-Type: application/json
  return @[("Content-Type", "application/json")]

# ==============================================================================
# Retry / HTTP Pipeline
# ==============================================================================

proc httpPost*(p: BaseHttpProvider, endpoint: string, body: JsonNode,
               extraHeaders: seq[(string, string)] = @[]): Future[JsonNode] {.async.} =
  ## POST JSON avec retry exponentiel et validation HTTP.
  ## Lance HttpRequestError si le status n'est pas 2xx après tous les retries.
  let url = p.baseUrl & endpoint
  var headers = jsonContentHeader()
  for h in p.authBearerHeader(): headers.add(h)
  for h in extraHeaders: headers.add(h)

  var lastError = ""
  for attempt in 0..<p.maxRetries:
    try:
      let response = await p.client.post(url, $body, headers)
      if response.is2xx:
        return parseJson(response.body)
      else:
        lastError = fmt"HTTP {response.code}: {response.body[0..<min(200, response.body.len)]}"
        if response.code >= 400 and response.code < 500:
          # Erreur client: ne pas retry (sauf 429 rate limit)
          if response.code != 429:
            raise newException(HttpRequestError, lastError)
    except CatchableError as e:
      lastError = e.msg

    if attempt < p.maxRetries - 1:
      let delay = p.retryDelayMs * (2 ^ attempt)
      await sleepAsync(delay)

  raise newException(HttpRequestError, "POST failed after " & $p.maxRetries & " attempts: " & lastError)

proc httpGet*(p: BaseHttpProvider, endpoint: string,
              extraHeaders: seq[(string, string)] = @[]): Future[JsonNode] {.async.} =
  ## GET JSON avec retry. Lance HttpRequestError si échec.
  let url = p.baseUrl & endpoint
  var headers: seq[(string, string)] = @[]
  for h in p.authBearerHeader(): headers.add(h)
  for h in extraHeaders: headers.add(h)

  var lastError = ""
  for attempt in 0..<p.maxRetries:
    try:
      let response = await p.client.get(url, headers)
      if response.is2xx:
        return parseJson(response.body)
      else:
        lastError = fmt"HTTP {response.code}: {response.body[0..<min(200, response.body.len)]}"
        if response.code >= 400 and response.code < 500 and response.code != 429:
          raise newException(HttpRequestError, lastError)
    except CatchableError as e:
      lastError = e.msg

    if attempt < p.maxRetries - 1:
      let delay = p.retryDelayMs * (2 ^ attempt)
      await sleepAsync(delay)

  raise newException(HttpRequestError, "GET failed after " & $p.maxRetries & " attempts: " & lastError)

proc httpPostAbsolute*(p: BaseHttpProvider, absoluteUrl: string, body: JsonNode,
                       extraHeaders: seq[(string, string)] = @[]): Future[JsonNode] {.async.} =
  ## POST JSON vers une URL absolue (utile pour Gemini qui encode la clé dans l'URL).
  var headers = jsonContentHeader()
  for h in extraHeaders: headers.add(h)

  var lastError = ""
  for attempt in 0..<p.maxRetries:
    try:
      let response = await p.client.post(absoluteUrl, $body, headers)
      if response.is2xx:
        return parseJson(response.body)
      else:
        lastError = fmt"HTTP {response.code}: {response.body[0..<min(200, response.body.len)]}"
        if response.code >= 400 and response.code < 500 and response.code != 429:
          raise newException(HttpRequestError, lastError)
    except CatchableError as e:
      lastError = e.msg

    if attempt < p.maxRetries - 1:
      let delay = p.retryDelayMs * (2 ^ attempt)
      await sleepAsync(delay)

  raise newException(HttpRequestError, "POST failed after " & $p.maxRetries & " attempts: " & lastError)

proc httpGetAbsolute*(p: BaseHttpProvider, absoluteUrl: string,
                      extraHeaders: seq[(string, string)] = @[]): Future[JsonNode] {.async.} =
  ## GET JSON vers une URL absolue.
  var headers: seq[(string, string)] = @[]
  for h in extraHeaders: headers.add(h)

  var lastError = ""
  for attempt in 0..<p.maxRetries:
    try:
      let response = await p.client.get(absoluteUrl, headers)
      if response.is2xx:
        return parseJson(response.body)
      else:
        lastError = fmt"HTTP {response.code}: {response.body[0..<min(200, response.body.len)]}"
        if response.code >= 400 and response.code < 500 and response.code != 429:
          raise newException(HttpRequestError, lastError)
    except CatchableError as e:
      lastError = e.msg

    if attempt < p.maxRetries - 1:
      let delay = p.retryDelayMs * (2 ^ attempt)
      await sleepAsync(delay)

  raise newException(HttpRequestError, "GET failed after " & $p.maxRetries & " attempts: " & lastError)

# ==============================================================================
# JSON Safe Access Helpers
# ==============================================================================

proc safeStr*(node: JsonNode, key: string, default: string = ""): string =
  ## Accès sécurisé à une string dans un JObject.
  if node.hasKey(key) and node[key].kind == JString:
    return node[key].getStr()
  return default

proc safeArray*(node: JsonNode, key: string): seq[JsonNode] =
  ## Retourne les éléments d'un tableau JSON, ou seq vide.
  if node.hasKey(key) and node[key].kind == JArray:
    return node[key].getElems()
  return @[]

proc safeObj*(node: JsonNode, key: string): JsonNode =
  ## Retourne un objet JSON ou un JObject vide.
  if node.hasKey(key) and node[key].kind == JObject:
    return node[key]
  return newJObject()

proc safeFloats*(node: JsonNode, key: string): seq[float] =
  ## Extrait un tableau de floats.
  result = @[]
  if node.hasKey(key) and node[key].kind == JArray:
    for v in node[key]:
      if v.kind == JFloat:
        result.add(v.getFloat())
      elif v.kind == JInt:
        result.add(v.getInt().float)

# ==============================================================================
# OpenAI-Compatible Message Builder
# ==============================================================================

proc buildOpenAIMessages*(messages: seq[Message]): JsonNode =
  ## Convertit seq[Message] au format JSON OpenAI-compatible.
  ## Gère: roles, content texte/images, toolCalls, toolCallId.
  var arr = newJArray()
  for msg in messages:
    var roleStr = case msg.role:
      of System: "system"
      of User: "user"
      of Assistant: "assistant"
      of Tool: "tool"

    var obj = newJObject()
    obj["role"] = %roleStr

    # Content texte + images
    if msg.images.len > 0:
      var contentArr = newJArray()
      contentArr.add(%*{"type": "text", "text": msg.content})
      for img in msg.images:
        let imgUrl = if img.startsWith("http") or img.startsWith("data:image"): img
                     else: "data:image/jpeg;base64," & img
        contentArr.add(%*{"type": "image_url", "image_url": {"url": imgUrl}})
      obj["content"] = contentArr
    else:
      obj["content"] = if msg.content.len > 0: %msg.content else: newJNull()

    if msg.role == Tool and msg.toolCallId.len > 0:
      obj["tool_call_id"] = %msg.toolCallId

    if msg.toolCalls.len > 0:
      var tcArr = newJArray()
      for tc in msg.toolCalls:
        tcArr.add(%*{
          "id": tc.id,
          "type": "function",
          "function": {"name": tc.name, "arguments": tc.arguments}
        })
      obj["tool_calls"] = tcArr

    arr.add(obj)
  return arr

proc buildOpenAIRequest*(p: BaseHttpProvider, messages: seq[Message],
                       toolsSchema: JsonNode = nil, forceJson: bool = false, responseSchema: JsonNode = nil): JsonNode =
  ## Construit le corps JSON d'une requête chat OpenAI-compatible.
  let body = %*{
    "model": p.model,
    "messages": buildOpenAIMessages(messages)
  }
  if p.maxOutputTokens > 0:
    body["max_tokens"] = %p.maxOutputTokens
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
  return body

# ==============================================================================
# OpenAI-Compatible Response Parser
# ==============================================================================

proc parseOpenAIChatResponse*(jsonResp: JsonNode): Message =
  ## Extrait un Message depuis une réponse OpenAI-compatible.
  ## Lance JsonValidationError si la structure est invalide.
  let choices = safeArray(jsonResp, "choices")
  if choices.len == 0:
    raise newException(JsonValidationError, "OpenAI response: missing or empty 'choices'")

  let msgNode = safeObj(choices[0], "message")
  var outMsg = Message(role: Assistant, content: "")

  if msgNode.hasKey("content") and msgNode["content"].kind != JNull:
    outMsg.content = msgNode["content"].getStr()

  let toolCallsArr = safeArray(msgNode, "tool_calls")
  for tc in toolCallsArr:
    if tc.hasKey("function") and tc["function"].kind == JObject:
      let fn = tc["function"]
      outMsg.toolCalls.add(ToolCall(
        id: safeStr(tc, "id"),
        name: safeStr(fn, "name"),
        arguments: safeStr(fn, "arguments")
      ))

  # Fallback to ProviderToolCallAdapter if no native tool calls but content contains them
  if outMsg.toolCalls.len == 0 and outMsg.content.len > 0:
    let extracted = extractToolCalls(outMsg.content)
    if extracted.len > 0:
      outMsg.toolCalls = extracted
      # We could Optionally strip the tool calls from content or leave it.

  return outMsg

proc parseOpenAIEmbeddingResponse*(jsonResp: JsonNode): seq[float] =
  ## Extrait un embedding depuis une réponse OpenAI-compatible.
  let dataArr = safeArray(jsonResp, "data")
  if dataArr.len == 0:
    raise newException(JsonValidationError, "OpenAI embedding: missing or empty 'data'")
  let embNode = safeObj(dataArr[0], "embedding")
  if embNode.kind == JArray:
    return safeFloats(dataArr[0], "embedding")
  raise newException(JsonValidationError, "OpenAI embedding: invalid embedding array")

# ==============================================================================
# Embedding Request Builder (OpenAI-compatible)
# ==============================================================================

proc buildOpenAIEmbeddingRequest*(model, text: string): JsonNode =
  %*{
    "model": model,
    "input": text
  }

# ==============================================================================
# Runtime setters (override LLMProvider base)
# ==============================================================================

method setBaseUrl*(provider: BaseHttpProvider, url: string) =
  provider.baseUrl = url.strip(chars = {'/'})

method setApiKey*(provider: BaseHttpProvider, key: string) =
  provider.apiKey = key

method setModel*(provider: BaseHttpProvider, model: string) =
  provider.model = model
