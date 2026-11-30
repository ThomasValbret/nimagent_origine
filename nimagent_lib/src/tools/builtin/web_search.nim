## Web Search & Fetch Tools
## Scraping-based web search without API keys.
## Targets: DuckDuckGo HTML (primary), SearX instances (fallback).
## Anti-bot basics: User-Agent rotation, realistic headers, random delays.
##
## Limitations:
## - Heavy JS sites (SPA, React apps) will return minimal or no content.
##   Use fetchWebPage on such URLs only if they serve server-side HTML.
## - Rate limits apply: respect maxResults and avoid rapid-fire loops.
## - No CAPTCHA solving. If a site blocks, the tool returns an error message.

import ../../utils/async_compat
import ../../utils/json_compat
import ../../utils/http_compat
import ../registry
{.push warning[Deprecated]: off.}
import std/htmlparser
{.pop.}
import std/[xmltree, strutils, strtabs, random, uri]

# ---------------------------------------------------------------------------
# Anti-bot helpers
# ---------------------------------------------------------------------------

const userAgents = @[
  "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Safari/537.36",
  "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Safari/537.36",
  "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Safari/537.36",
  "Mozilla/5.0 (Windows NT 10.0; Win64; x64; rv:125.0) Gecko/20100101 Firefox/125.0",
  "Mozilla/5.0 (Macintosh; Intel Mac OS X 10.15; rv:125.0) Gecko/20100101 Firefox/125.0",
  "Mozilla/5.0 (X11; Linux x86_64; rv:125.0) Gecko/20100101 Firefox/125.0",
  "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.4 Safari/605.1.15",
  "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Edg/124.0.0.0",
  "Mozilla/5.0 (X11; CrOS x86_64 14541.0.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Safari/537.36",
  "Mozilla/5.0 (Windows NT 10.0; Win64; x64; rv:109.0) Gecko/20100101 Firefox/115.0"
]

randomize()

proc pickUserAgent(): string =
  userAgents[rand(userAgents.high)]

proc createAntiBotClient(): HttpCompatClient =
  ## Returns an HTTP client with anti-bot headers.
  ## Keeps a small footprint to avoid raising bot-detection flags.
  newHttpCompatClient(@[
    ("User-Agent", pickUserAgent()),
    ("Accept", "text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8"),
    ("Accept-Language", "en-US,en;q=0.5"),
    ("Connection", "keep-alive")
  ])

proc sleepRandom(msMin, msMax: int) {.async.} =
  ## Non-blocking random delay to mimic human browsing.
  let delay = rand(msMin .. msMax)
  await sleepAsync(delay)

# ---------------------------------------------------------------------------
# HTML parsing helpers
# ---------------------------------------------------------------------------

type
  SearchResult = object
    title: string
    url: string
    snippet: string

proc findAllTags(node: XmlNode, tag: string): seq[XmlNode] =
  ## Recursively collect all elements with the given tag name.
  result = @[]
  if node.kind == xnElement:
    if node.tag == tag:
      result.add(node)
    for i in 0 ..< node.len:
      result.add(findAllTags(node[i], tag))

proc getAttr(node: XmlNode, attr: string): string =
  if node.kind == xnElement and node.attrs != nil:
    return getOrDefault(node.attrs, attr, "")
  return ""

proc innerText(node: XmlNode): string =
  ## Extract plain text from an XML/HTML node, skipping scripts & styles.
  if node.kind == xnText:
    return node.text
  result = ""
  for i in 0 ..< node.len:
    let child = node[i]
    if child.kind == xnText:
      result &= child.text
    elif child.kind == xnElement and child.tag notin ["script", "style", "noscript", "iframe"]:
      let txt = innerText(child)
      if txt.len > 0:
        if result.len > 0 and result[^1] notin Whitespace:
          result &= " "
        result &= txt
  # Collapse whitespace
  result = result.splitWhitespace().join(" ").strip()

proc extractRealUrl(ddgRedirect: string): string =
  ## DuckDuckGo wraps result URLs in /l/?uddg=ENCODED_URL.
  ## This tries to unwrap them; falls back to the raw href.
  result = ddgRedirect
  if ddgRedirect.startsWith("/l/") or ddgRedirect.startsWith("//"):
    let uddgIdx = ddgRedirect.find("uddg=")
    if uddgIdx >= 0:
      let encoded = ddgRedirect[uddgIdx + 5 .. ^1]
      try:
        result = decodeUrl(encoded)
      except:
        result = ddgRedirect

# ---------------------------------------------------------------------------
# Engine: DuckDuckGo HTML
# ---------------------------------------------------------------------------

proc searchDuckDuckGo(query: string, maxResults: int): Future[seq[SearchResult]] {.async.} =
  ## Scrape DuckDuckGo HTML with retries and longer delays to stay under the radar.
  const maxRetries = 3
  let url = "https://html.duckduckgo.com/html/?q=" & encodeUrl(query).replace("%20", "+")

  for attempt in 1 .. maxRetries:
    let client = createAntiBotClient()
    defer: client.close()

    # Increase delay on each retry (human-like backoff)
    await sleepRandom(1500 + (attempt * 500), 3000 + (attempt * 1000))

    let response = await client.get(url)
    if not response.is2xx:
      if attempt == maxRetries:
        raise newException(ValueError, "DuckDuckGo HTTP " & $response.code)
      continue

    let body = response.body
    if body.contains("detected unusual traffic") or body.contains("prove you are human"):
      if attempt == maxRetries:
        raise newException(ValueError, "DuckDuckGo anti-bot triggered")
      continue

    let html = parseHtml(body)
    result = @[]

    for divNode in findAllTags(html, "div"):
      let cls = divNode.getAttr("class")
      if "result" notin cls: continue
      if "result--no-result" in cls: continue
      if "result--ad" in cls: continue        # skip sponsored results

      var sr = SearchResult()

      # --- Title & link ---
      for h2 in findAllTags(divNode, "h2"):
        for a in findAllTags(h2, "a"):
          let aCls = a.getAttr("class")
          if "result__a" in aCls or aCls == "":
            sr.title = innerText(a)
            sr.url = extractRealUrl(a.getAttr("href"))
            break
        if sr.title.len > 0: break

      # --- Snippet ---
      for a in findAllTags(divNode, "a"):
        let sCls = a.getAttr("class")
        if "result__snippet" in sCls:
          sr.snippet = innerText(a)
          break

      # --- Display URL (fallback if href was empty) ---
      if sr.url.len == 0:
        for a in findAllTags(divNode, "a"):
          if "result__url" in a.getAttr("class"):
            sr.url = innerText(a)
            break

      if sr.title.len > 0:
        result.add(sr)
        if result.len >= maxResults: break

    if result.len > 0:
      return result
    elif attempt == maxRetries:
      return result   # empty — caller will fallback

  return @[]

# ---------------------------------------------------------------------------
# Engine: SearX (instances publiques, fallback)
# ---------------------------------------------------------------------------

const searxInstances = @[
  "https://search.sapti.me",
  "https://search.bus-hit.me",
  "https://searx.be",
  "https://search.demoniak.ch"
]

proc searchSearx(query: string, maxResults: int, instance: string): Future[seq[SearchResult]] {.async.} =
  let client = createAntiBotClient()
  defer: client.close()

  let url = instance & "/search?q=" & encodeUrl(query)
  await sleepRandom(500, 1500)

  let response = await client.get(url)
  if not response.is2xx:
    raise newException(ValueError, "SearX HTTP " & $response.code)

  let html = parseHtml(response.body)
  result = @[]

  # SearX uses <article class="result"> in most themes
  for article in findAllTags(html, "article"):
    let cls = article.getAttr("class")
    if "result" notin cls: continue
    if "result--ad" in cls: continue

    var sr = SearchResult()

    # Title: usually <h3><a href="...">Title</a></h3> or <h4>
    for heading in ["h3", "h4"]:
      for h in findAllTags(article, heading):
        for a in findAllTags(h, "a"):
          sr.title = innerText(a)
          sr.url = a.getAttr("href")
          break
        if sr.title.len > 0: break
      if sr.title.len > 0: break

    # Snippet: <p class="content"> or <div class="result-content">
    for p in findAllTags(article, "p"):
      let pCls = p.getAttr("class")
      if "content" in pCls or "result-content" in pCls:
        sr.snippet = innerText(p)
        break
    if sr.snippet.len == 0:
      for divNode in findAllTags(article, "div"):
        if "content" in divNode.getAttr("class"):
          sr.snippet = innerText(divNode)
          break

    if sr.title.len > 0 and sr.url.len > 0:
      result.add(sr)
      if result.len >= maxResults: break

# ---------------------------------------------------------------------------
# Public tools
# ---------------------------------------------------------------------------

llmTool "Search the web without an API key. Uses DuckDuckGo HTML by default with automatic SearX fallback if blocked. Returns a JSON array of search results with title, url, and snippet. Supports basic anti-bot measures (random delays, realistic headers, UA rotation). engine: 'auto' | 'duckduckgo' | 'searx'. maxResults: 1-10 (default 5).":
  proc searchWeb(
    query: string,
    engine: string = "auto",
    maxResults: int = 5
  ): Future[string] {.async.} =
    ## Search the web. No API key required.
    ## 
    ## Args:
    ##   query: Search query (max ~200 chars).
    ##   engine: 'auto' tries DuckDuckGo then SearX; 'duckduckgo' or 'searx' force one.
    ##   maxResults: Number of results to return (clamped 1-10).
    try:
      let cap = clamp(maxResults, 1, 10)
      var results: seq[SearchResult] = @[]

      # --- Try DuckDuckGo first (if auto or explicit) ---
      if engine == "auto" or engine == "duckduckgo":
        try:
          results = await searchDuckDuckGo(query, cap)
        except CatchableError:
          results = @[]

      # --- Fallback / explicit SearX ---
      if results.len == 0 and (engine == "auto" or engine == "searx"):
        for instance in searxInstances:
          try:
            results = await searchSearx(query, cap, instance)
            if results.len > 0: break
          except CatchableError:
            continue

      if results.len == 0:
        return $ %*{"error": "No results found. The search engines may be blocking requests. Try again later or refine your query."}

      var arr = newJArray()
      for r in results:
        arr.add(%*{
          "title": r.title,
          "url": r.url,
          "snippet": r.snippet
        })
      return $arr
    except CatchableError as e:
      return $ %*{"error": e.msg}

llmTool "Fetch the readable text content of a web page. Strips HTML tags, scripts, styles, and collapses whitespace. Useful for reading articles or documentation. Returns plain text truncated to maxChars (default 8000).":
  proc fetchWebPage(
    url: string,
    maxChars: int = 8000
  ): Future[string] {.async.} =
    ## Fetch a web page and extract human-readable text.
    ##
    ## Args:
    ##   url: Fully qualified URL to fetch.
    ##   maxChars: Maximum characters to return (default 8000).
    try:
      let client = createAntiBotClient()
      defer: client.close()

      await sleepRandom(200, 800)

      let response = await client.get(url)
      if not response.is2xx:
        return $ %*{"error": "HTTP " & $response.code & " for " & url}

      let html = parseHtml(response.body)
      let text = innerText(html)

      if text.len > maxChars:
        return text[0 ..< maxChars] & "\n\n[… truncated after " & $maxChars & " chars]"
      return text
    except CatchableError as e:
      return $ %*{"error": e.msg}

# =============================================================================
# Smoke tests: compile and run with `nim c -r src/tools/builtin/web_search.nim`
# =============================================================================

# =============================================================================
# Smoke tests: compile and run with `nim c -r src/tools/builtin/web_search.nim`
# =============================================================================

when isMainModule:
  import std/asyncdispatch

  proc testWebTools() {.async.} =
    echo "=== Test: searchWeb ==="
    let searchRaw = await searchWeb("nim programming language", "auto", 2)
    echo searchRaw[0 ..< min(2000, searchRaw.len)]

    echo "\n=== Test: fetchWebPage ==="
    let pageRaw = await fetchWebPage("https://nim-lang.org", 1000)
    echo pageRaw[0 ..< min(2000, pageRaw.len)]

  waitFor(testWebTools())
