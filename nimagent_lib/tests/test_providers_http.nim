## test_providers_http.nim
## Integration-style tests for provider HTTP paths using mock interception.

import std/[asyncdispatch, unittest, json]
import ../src/providers/base
import ../src/providers/openai_compatible
import ../src/providers/ollama
import ../src/messages
import ../src/utils/json_compat
import ../src/utils/async_compat

# =============================================================================
# Mock Provider with direct response injection (no real HTTP)
# =============================================================================

type
  MockResponseProvider = ref object of LLMProvider
    responses: seq[Message]
    callIndex: int
    lastBaseUrl: string
    lastApiKey: string
    lastModelSet: string
    lastEmbedText: string
    shouldFail: bool
    failCount: int
    maxRetrySim: int

method generate*(p: MockResponseProvider, messages: seq[Message],
    toolsSchema: JsonNode = nil, forceJson: bool = false): Future[Message] {.async.} =
  if p.shouldFail and p.failCount < p.maxRetrySim:
    p.failCount += 1
    raise newException(IOError, "Simulated network failure")
  let idx = p.callIndex
  p.callIndex += 1
  if idx < p.responses.len:
    return p.responses[idx]
  return Message(role: Assistant, content: "Default")

method getEmbedding*(p: MockResponseProvider, text: string): Future[seq[float]] {.async.} =
  p.lastEmbedText = text
  if p.shouldFail:
    raise newException(IOError, "embedding down")
  return @[0.1, 0.2, 0.3]

method countTokens*(p: MockResponseProvider, text: string): int =
  text.len div 4

method getMaxContextTokens*(p: MockResponseProvider): Future[int] {.async.} =
  return 8192

method setBaseUrl*(p: MockResponseProvider, url: string) =
  p.lastBaseUrl = url

method setApiKey*(p: MockResponseProvider, key: string) =
  p.lastApiKey = key

method setModel*(p: MockResponseProvider, model: string) =
  p.lastModelSet = model

method isAlive*(p: MockResponseProvider): Future[bool] {.async.} =
  return not p.shouldFail

method supportsTools*(p: MockResponseProvider): bool =
  return true

method supportsVision*(p: MockResponseProvider): bool =
  return false

proc newMockResponseProvider(responses: seq[Message] = @[],
                           shouldFail: bool = false,
                           maxRetrySim: int = 0): MockResponseProvider =
  MockResponseProvider(
    responses: responses,
    callIndex: 0,
    lastBaseUrl: "",
    lastApiKey: "",
    lastModelSet: "",
    lastEmbedText: "",
    shouldFail: shouldFail,
    failCount: 0,
    maxRetrySim: maxRetrySim
  )

# =============================================================================
# Test suite: Provider runtime configuration
# =============================================================================

suite "Provider runtime config":
  test "setBaseUrl on mock provider stores URL":
    let p = newMockResponseProvider()
    p.setBaseUrl("http://custom.local/v1")
    check p.lastBaseUrl == "http://custom.local/v1"

  test "setApiKey on mock provider stores key":
    let p = newMockResponseProvider()
    p.setApiKey("sk-test-key")
    check p.lastApiKey == "sk-test-key"

  test "setModel on mock provider stores model":
    let p = newMockResponseProvider()
    p.setModel("gpt-4o")
    check p.lastModelSet == "gpt-4o"

  test "generate returns preset response":
    let p = newMockResponseProvider(@[
      Message(role: Assistant, content: "Hello")
    ])
    let result = waitFor p.generate(@[])
    check result.content == "Hello"

  test "generate simulates retry failure then success":
    let p = newMockResponseProvider(@[
      Message(role: Assistant, content: "After retries")
    ], shouldFail = true, maxRetrySim = 2)
    expect IOError:
      discard waitFor p.generate(@[])
    check p.failCount == 1
    expect IOError:
      discard waitFor p.generate(@[])
    check p.failCount == 2
    let result = waitFor p.generate(@[])
    check result.content == "After retries"

  test "getEmbedding success records text":
    let p = newMockResponseProvider()
    let emb = waitFor p.getEmbedding("hello world")
    check emb.len == 3
    check p.lastEmbedText == "hello world"

  test "safeGetEmbedding returns empty on failure":
    let p = newMockResponseProvider(shouldFail = true)
    let emb = waitFor safeGetEmbedding(p, "test")
    check emb.len == 0

  test "safeGetEmbedding returns data on success":
    let p = newMockResponseProvider()
    let emb = waitFor safeGetEmbedding(p, "test")
    check emb.len == 3
    check emb[0] == 0.1

  test "isAlive returns true when healthy":
    let p = newMockResponseProvider()
    check waitFor p.isAlive()

  test "isAlive returns false when failing":
    let p = newMockResponseProvider(shouldFail = true)
    check not waitFor p.isAlive()

suite "OpenAI Provider specifics":
  test "newOpenAIProvider stores key and model":
    let p = newOpenAIProvider("sk-test", model = "gpt-4o")
    check p.apiKey == "sk-test"
    check p.model == "gpt-4o"
    check p.baseUrl == "https://api.openai.com/v1"

  test "setModel changes model field":
    let p = newOpenAIProvider("sk", model = "gpt-3.5-turbo")
    p.setModel("gpt-4o")
    check p.model == "gpt-4o"

suite "Ollama Provider specifics":
  test "newOllamaProvider defaults":
    let p = newOllamaProvider()
    check p.baseUrl == "http://localhost:11434"
    check p.model == "llama3"
    check p.temperature == 0.7
    check p.maxRetries == 3

  test "baseUrl strips trailing slash":
    let p = newOllamaProvider(baseUrl = "http://localhost:11434/")
    check p.baseUrl == "http://localhost:11434"

  test "setBaseUrl changes baseUrl":
    let p = newOllamaProvider()
    p.setBaseUrl("http://custom:11434")
    check p.baseUrl == "http://custom:11434"
