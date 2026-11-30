## nimagent – Resilient HTTP Client
## ================================
## A resilient HTTP client wrapper with exponential backoff,
## circuit breaker, and request deduplication.
## Wraps raw HTTP calls to survive transient network or API failures.

import ../utils/async_compat
import std/[httpclient, asyncdispatch, times, math, strutils, hashes, tables]

# ---------------------------------------------------------------------------
# Configuration
# ---------------------------------------------------------------------------

type
  RetryPolicy* = object
    maxRetries*: int           ## Maximum number of retry attempts (default: 3)
    baseDelayMs*: int          ## First retry delay in milliseconds (default: 500)
    maxDelayMs*: int           ## Ceiling for retry delay (default: 8000)
    exponentialBase*: float    ## Multiplier between retries (default: 2.0)

  CircuitBreakerConfig* = object
    failureThreshold*: int     ## Opens circuit after N consecutive failures
    resetTimeoutMs*: int       ## Half-open probe after N ms

  ResilientClientConfig* = object
    retryPolicy*: RetryPolicy
    circuitBreaker*: CircuitBreakerConfig
    timeout*: int              ## Per-request timeout in seconds

  CircuitState* = enum
    Closed,      ## Normal operation ; requests pass through
    Open,        ## Circuit tripped ; requests fail fast
    HalfOpen     ## Probing ; one request allowed to test recovery

  CircuitBreaker* = ref object
    state*: CircuitState
    failures*: int
    lastFailure*: float        ## Epoch time
    config*: CircuitBreakerConfig

proc defaultRetryPolicy*(): RetryPolicy =
  RetryPolicy(
    maxRetries: 3,
    baseDelayMs: 500,
    maxDelayMs: 8000,
    exponentialBase: 2.0
  )

proc defaultCircuitBreakerConfig*(): CircuitBreakerConfig =
  CircuitBreakerConfig(
    failureThreshold: 5,
    resetTimeoutMs: 30000
  )

proc defaultResilientConfig*(): ResilientClientConfig =
  ResilientClientConfig(
    retryPolicy: defaultRetryPolicy(),
    circuitBreaker: defaultCircuitBreakerConfig(),
    timeout: 30
  )

# ---------------------------------------------------------------------------
# Circuit Breaker Logic
# ---------------------------------------------------------------------------

proc newCircuitBreaker*(config: CircuitBreakerConfig = defaultCircuitBreakerConfig()): CircuitBreaker =
  CircuitBreaker(state: Closed, failures: 0, lastFailure: 0.0, config: config)

proc recordSuccess*(cb: CircuitBreaker) =
  cb.failures = 0
  if cb.state == HalfOpen:
    cb.state = Closed

proc recordFailure*(cb: CircuitBreaker) =
  cb.failures += 1
  cb.lastFailure = epochTime()
  if cb.failures >= cb.config.failureThreshold:
    cb.state = Open

proc canExecute*(cb: CircuitBreaker): bool =
  case cb.state:
    of Closed:
      return true
    of Open:
      let elapsed = (epochTime() - cb.lastFailure) * 1000
      if elapsed >= float(cb.config.resetTimeoutMs):
        cb.state = HalfOpen
        return true
      return false
    of HalfOpen:
      return true

proc shouldRetry*(code: int): bool =
  ## Retry on 5xx server errors, 429 rate-limit, and 0 (network failure).
  return code >= 500 or code == 429 or code == 0 or code == 408 or code == 502 or code == 503 or code == 504

# ---------------------------------------------------------------------------
# Retry Logic
# ---------------------------------------------------------------------------

proc calculateDelay*(policy: RetryPolicy, attempt: int): int =
  ## Exponential backoff with jitter.
  let base = float(policy.baseDelayMs) * pow(policy.exponentialBase, float(attempt - 1))
  let capped = min(base, float(policy.maxDelayMs))
  let jitter = float(rand(100)) / 100.0 * capped * 0.2  # ±20% jitter
  result = int(capped + jitter)

# ---------------------------------------------------------------------------
# Deduplication Cache (in-memory, time-bounded)
# ---------------------------------------------------------------------------

type
  CachedResponse* = object
    body*: string
    code*: int
    timestamp*: float

  DedupCache* = ref object
    entries*: Table[string, CachedResponse]
    ttlSeconds*: int

proc newDedupCache*(ttlSeconds: int = 60): DedupCache =
  DedupCache(entries: initTable[string, CachedResponse](), ttlSeconds: ttlSeconds)

proc makeKey*(methodName, url, body: string): string =
  ## Deterministic cache key from request parameters.
  result = $hash(methodName & "|" & url & "|" & body)

proc getCached*(cache: DedupCache, key: string): Option[CachedResponse] =
  if cache.entries.hasKey(key):
    let entry = cache.entries[key]
    if (epochTime() - entry.timestamp) <= float(cache.ttlSeconds):
      return some(entry)
    else:
      cache.entries.del(key)
  return none(CachedResponse)

proc setCached*(cache: DedupCache, key: string, body: string, code: int) =
  cache.entries[key] = CachedResponse(body: body, code: code, timestamp: epochTime())

# ---------------------------------------------------------------------------
# Main Resilient Request Procedure
# ---------------------------------------------------------------------------

proc resilientRequest*(
  methodName: string,
  url: string,
  body: string = "",
  extraHeaders: seq[(string, string)] = @[],
  config: ResilientClientConfig = defaultResilientConfig(),
  breaker: CircuitBreaker = nil,
  cache: DedupCache = nil
): Future[tuple[code: int, body: string]] {.async.} =
  ## Performs an HTTP request with retries, circuit breaker, optional deduplication, and timeout.
  ## Returns the HTTP status code and response body.

  # Circuit breaker check
  if breaker != nil and not breaker.canExecute():
    return (code: 503, body: "{\"error\": \"Circuit breaker is OPEN\"}")

  # Deduplication check
  let cacheKey = if cache != nil and methodName == "GET": makeKey(methodName, url, body) else: ""
  if cache != nil and methodName == "GET" and cacheKey != "":
    let cached = cache.getCached(cacheKey)
    if cached.isSome:
      return (code: cached.get.code, body: cached.get.body)

  var lastError = ""
  var lastCode = 0

  for attempt in 1 .. config.retryPolicy.maxRetries + 1:
    try:
      let client = newHttpClient(timeout = config.timeout * 1000)
      var headers = newHttpHeaders()
      for (k, v) in extraHeaders:
        headers[k] = v

      let response = case methodName.toUpperAscii():
        of "GET":    client.get(url)
        of "POST":   client.post(url, body, headers)
        of "PUT":    client.put(url, body, headers)
        of "DELETE": client.delete(url)
        else:        client.get(url)

      lastCode = response.code.int
      let respBody = response.body
      client.close()

      if not shouldRetry(lastCode):
        if breaker != nil:
          breaker.recordSuccess()
        if cache != nil and methodName == "GET" and cacheKey != "":
          cache.setCached(cacheKey, respBody, lastCode)
        return (code: lastCode, body: respBody)

      # Retryable response ; log and loop
      lastError = "HTTP " & $lastCode
      if breaker != nil:
        breaker.recordFailure()

      if attempt <= config.retryPolicy.maxRetries:
        let delay = calculateDelay(config.retryPolicy, attempt)
        await sleepAsync(delay)

    except Exception as e:
      lastError = e.msg
      lastCode = 0
      if breaker != nil:
        breaker.recordFailure()
      if attempt <= config.retryPolicy.maxRetries:
        let delay = calculateDelay(config.retryPolicy, attempt)
        await sleepAsync(delay)

  return (code: lastCode, body: "{\"error\": \"All retries exhausted: " & lastError & "\"}")

# ---------------------------------------------------------------------------
# Convenience Wrappers
# ---------------------------------------------------------------------------

proc resilientGet*(url: string, headers: seq[(string, string)] = @[],
                   config: ResilientClientConfig = defaultResilientConfig(),
                   breaker: CircuitBreaker = nil, cache: DedupCache = nil): Future[tuple[code: int, body: string]] {.async.} =
  return await resilientRequest("GET", url, "", headers, config, breaker, cache)

proc resilientPost*(url, body: string, headers: seq[(string, string)] = @[],
                    config: ResilientClientConfig = defaultResilientConfig(),
                    breaker: CircuitBreaker = nil): Future[tuple[code: int, body: string]] {.async.} =
  return await resilientRequest("POST", url, body, headers, config, breaker, nil)
