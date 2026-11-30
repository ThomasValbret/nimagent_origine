
## semantic-pointer — nimagent Wiki + Gateway + Auth Web Interface
## ================================================================
##
## Features:
##   • Markdown wiki renderer (dark theme)
##   • JWT authentication (register/login/me)
##   • Role-based access control (user/admin)
##   • SQLite persistence for users and sessions
##   • Proxy API calls to nimagent gateway (port 8765)
##   • Admin stats endpoint
##
## Launch:
##   nim c -r web/site/semantic-pointer/server.nim
##   # or daemonized:
##   ./web/site/semantic-pointer/server &
##
## Port: 9777 (non-conventional)
## Dependencies: std/db_sqlite, jwt (nimble)

import std/[asynchttpserver, asyncdispatch, json, strutils, os, times, httpclient, tables, sequtils, algorithm, db_sqlite]
import ./db
import ./auth

const
  SITE_PORT = 9777
  GATEWAY_URL = "http://localhost:8765"
  WIKI_ROOT = ".codebase-wiki"
  ASSETS_DIR = "web/site/semantic-pointer/assets"

# ─────────────────────────────────────────────────────────────────────────────
# State
# ─────────────────────────────────────────────────────────────────────────────

type SiteState = ref object
  db*: DbConn
  startTime*: float

proc newSiteState(): SiteState =
  let dbPath = getEnv("DB_PATH", "/tmp/semantic-pointer.db")
  SiteState(db: initDb(dbPath), startTime: epochTime())

var gState = newSiteState()

# ─────────────────────────────────────────────────────────────────────────────
# HTML escape helper
# ─────────────────────────────────────────────────────────────────────────────

proc xmlEncode*(s: string): string =
  result = ""
  for c in s:
    case c:
    of '<': result.add("&lt;")
    of '>': result.add("&gt;")
    of '&': result.add("&amp;")
    of '"': result.add("&quot;")
    else: result.add(c)

# ─────────────────────────────────────────────────────────────────────────────
# Markdown → HTML renderer (basic)
# ─────────────────────────────────────────────────────────────────────────────

proc renderMarkdown(src: string): string =
  var outLines: seq[string] = @[]
  var inCode = false
  var codeLang = ""
  var codeLines: seq[string] = @[]
  var inYaml = false
  var inList = false
  var inTable = false
  var tableLines: seq[string] = @[]
  var inBlockquote = false
  var bqLines: seq[string] = @[]

  for rawLine in src.splitLines():
    let line = rawLine

    # YAML frontmatter
    if line.startsWith("---") and not inCode:
      inYaml = not inYaml
      continue
    if inYaml:
      continue

    # Code blocks
    if line.startsWith("```"):
      if inCode:
        var cls = ""
        if codeLang.len > 0: cls = " class=\"lang-" & codeLang & "\""
        outLines.add("<pre" & cls & "><code>" & codeLines.join("\n").xmlEncode() & "</code></pre>")
        codeLines = @[]
        codeLang = ""
        inCode = false
      else:
        inCode = true
        codeLang = line[3..^1].strip()
      continue
    if inCode:
      codeLines.add(line)
      continue

    # Blockquotes
    if line.startsWith("> "):
      bqLines.add(line[2..^1])
      inBlockquote = true
      continue
    elif inBlockquote and line.strip().len > 0:
      bqLines.add(line)
      continue
    elif inBlockquote:
      outLines.add("<blockquote>" & bqLines.join("\n").xmlEncode() & "</blockquote>")
      bqLines = @[]
      inBlockquote = false
      continue

    # Tables
    if '|' in line and not line.startsWith("#"):
      if not inTable:
        inTable = true
        tableLines = @[]
      tableLines.add(line)
      continue
    elif inTable:
      outLines.add("<table>")
      var isHeader = true
      for tline in tableLines:
        if tline.contains("---|") or tline.contains("---"):
          isHeader = false
          continue
        let cells = tline.split('|').filterIt(it.strip().len > 0)
        let tag = if isHeader: "th" else: "td"
        var row = "<tr>"
        for c in cells:
          row.add("<" & tag & ">" & c.strip().xmlEncode() & "</" & tag & ">")
        row.add("</tr>")
        outLines.add(row)
        isHeader = false
      outLines.add("</table>")
      tableLines = @[]
      inTable = false

    # Empty line
    if line.strip().len == 0:
      if inList:
        outLines.add("</ul>")
        inList = false
      continue

    # Headers
    if line.startsWith("### "):
      outLines.add("<h3>" & line[4..^1].xmlEncode() & "</h3>")
      continue
    if line.startsWith("## "):
      outLines.add("<h2>" & line[3..^1].xmlEncode() & "</h2>")
      continue
    if line.startsWith("# "):
      outLines.add("<h1>" & line[2..^1].xmlEncode() & "</h1>")
      continue

    # Lists
    if line.startsWith("- ") or line.startsWith("* "):
      if not inList:
        outLines.add("<ul>")
        inList = true
      outLines.add("<li>" & line[2..^1].xmlEncode() & "</li>")
      continue

    # Paragraph
    outLines.add("<p>" & line.xmlEncode() & "</p>")

  # Close dangling states
  if inCode and codeLines.len > 0:
    var cls = ""
    if codeLang.len > 0: cls = " class=\"lang-" & codeLang & "\""
    outLines.add("<pre" & cls & "><code>" & codeLines.join("\n").xmlEncode() & "</code></pre>")
  if inList:
    outLines.add("</ul>")
  if inTable and tableLines.len > 0:
    outLines.add("<table>")
    var isHeader = true
    for tline in tableLines:
      if tline.contains("---|") or tline.contains("---"):
        isHeader = false
        continue
      let cells = tline.split('|').filterIt(it.strip().len > 0)
      let tag = if isHeader: "th" else: "td"
      var row = "<tr>"
      for c in cells:
        row.add("<" & tag & ">" & c.strip().xmlEncode() & "</" & tag & ">")
      row.add("</tr>")
      outLines.add(row)
      isHeader = false
    outLines.add("</table>")
  if inBlockquote and bqLines.len > 0:
    outLines.add("<blockquote>" & bqLines.join("\n").xmlEncode() & "</blockquote>")

  result = outLines.join("\n")

  # Post-process wiki links [[name]]
  var idx = 0
  while true:
    let start = result.find("[[", idx)
    if start < 0: break
    let finish = result.find("]]", start)
    if finish < 0: break
    let name = result[start+2..<finish]
    var path = "/wiki/" & name
    if fileExists(WIKI_ROOT / "entities" / (name & ".md")):
      path = "/wiki/entities/" & name
    elif fileExists(WIKI_ROOT / "concepts" / (name & ".md")):
      path = "/wiki/concepts/" & name
    elif fileExists(WIKI_ROOT / "decisions" / (name & ".md")):
      path = "/wiki/decisions/" & name
    let link = "<a href=\"" & path & "\" class=\"wiki-link\">" & name.xmlEncode() & "</a>"
    result = result[0..<start] & link & result[finish+2..^1]
    idx = start + link.len

# ─────────────────────────────────────────────────────────────────────────────
# HTML wrapper
# ─────────────────────────────────────────────────────────────────────────────

proc collectMdFiles(dir: string): seq[string] =
  for f in walkFiles(dir / "*.md"):
    result.add(f)
  sort(result)

proc buildSidebar(): string =
  var html = "<nav class=\"sidebar\">\n<h2>semantic-pointer</h2>\n"
  html.add("<ul>\n<li><a href=\"/\">Dashboard</a></li>\n")
  html.add("<li><a href=\"/wiki\">Wiki Index</a></li>\n")
  html.add("<li><a href=\"/api/health\">Health</a></li>\n")
  html.add("</ul>\n")

  html.add("<h3>Auth</h3>\n<ul>\n")
  html.add("<li><a href=\"/auth/register\">Register</a></li>\n")
  html.add("<li><a href=\"/auth/login\">Login</a></li>\n")
  html.add("<li><a href=\"/auth/me\">My Profile</a></li>\n")
  html.add("</ul>\n")

  html.add("<h3>Entités</h3>\n<ul>\n")
  for f in collectMdFiles(WIKI_ROOT / "entities"):
    let name = extractFilename(f).replace(".md", "")
    html.add("<li><a href=\"/wiki/entities/" & name & "\">" & name & "</a></li>\n")
  html.add("</ul>\n")

  html.add("<h3>Concepts</h3>\n<ul>\n")
  for f in collectMdFiles(WIKI_ROOT / "concepts"):
    let name = extractFilename(f).replace(".md", "")
    html.add("<li><a href=\"/wiki/concepts/" & name & "\">" & name & "</a></li>\n")
  html.add("</ul>\n")

  html.add("<h3>Décisions</h3>\n<ul>\n")
  for f in collectMdFiles(WIKI_ROOT / "decisions"):
    let name = extractFilename(f).replace(".md", "")
    html.add("<li><a href=\"/wiki/decisions/" & name & "\">" & name & "</a></li>\n")
  html.add("</ul>\n")
  html.add("</nav>\n")
  result = html

proc wrapHtml(title, body, sidebar: string): string =
  result = """<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>""" & title.xmlEncode() & """ — semantic-pointer</title>
<link rel="stylesheet" href="/assets/style.css">
</head>
<body>
<div class="container">
""" & sidebar & """
<main class="content">
""" & body & """
</main>
</div>
</body>
</html>"""

# ─────────────────────────────────────────────────────────────────────────────
# Helpers
# ─────────────────────────────────────────────────────────────────────────────

proc serveWikiPage(path, wikiFile: string): Future[string] {.async.} =
  if not fileExists(wikiFile):
    return wrapHtml("Not Found", "<h1>404</h1><p>Page not found: " & path.xmlEncode() & "</p>", buildSidebar())
  let md = readFile(wikiFile)
  let body = renderMarkdown(md)
  let title = extractFilename(wikiFile).replace(".md", "")
  result = wrapHtml(title, body, buildSidebar())

proc proxyToGateway(path: string; body: string): Future[string] {.async.} =
  let client = newAsyncHttpClient()
  try:
    let resp = await client.post(GATEWAY_URL & path, body)
    result = await resp.body
  except:
    result = """{"error": "Gateway unreachable", "gateway_url": """ & ($ %*GATEWAY_URL) & """}"""
  finally:
    client.close()

proc serveAsset(path: string): Future[string] {.async.} =
  let file = ASSETS_DIR / extractFilename(path)
  if fileExists(file):
    result = readFile(file)
  else:
    result = "/* asset not found */"

proc jsonError(msg: string): string =
  $ %*{"error": msg}

proc jsonSuccess(data: JsonNode): string =
  $ %*{"success": true, "data": data}

# ─────────────────────────────────────────────────────────────────────────────
# Auth handlers
# ─────────────────────────────────────────────────────────────────────────────

proc handleAuthRegister(state: SiteState; body: string): string =
  try:
    let j = parseJson(body)
    let username = j{"username"}.getStr("")
    let password = j{"password"}.getStr("")
    let role = j{"role"}.getStr("user")
    if username.len == 0 or password.len == 0:
      return jsonError("username and password required")
    if registerUser(state.db, username, password, role):
      return jsonSuccess(%*{"username": username, "role": role})
    else:
      return jsonError("username already taken")
  except:
    return jsonError("invalid JSON: " & getCurrentExceptionMsg())

proc handleAuthLogin(state: SiteState; body: string): string =
  try:
    let j = parseJson(body)
    let username = j{"username"}.getStr("")
    let password = j{"password"}.getStr("")
    if username.len == 0 or password.len == 0:
      return jsonError("username and password required")
    let (ok, userId, role) = verifyUser(state.db, username, password)
    if not ok:
      return jsonError("invalid credentials")
    let token = makeToken(userId, username, role)
    discard createSession(state.db, userId, token)
    return jsonSuccess(%*{"token": token, "username": username, "role": role})
  except:
    return jsonError("login error: " & getCurrentExceptionMsg())

proc handleAuthMe(state: SiteState; authHeader: string): string =
  let (ok, userId, username, role) = requireAuth(state.db, authHeader)
  if not ok:
    return jsonError("unauthorized")
  return jsonSuccess(%*{"user_id": userId, "username": username, "role": role})

proc handleAdminStats(state: SiteState; authHeader: string): string =
  if not requireAdmin(state.db, authHeader):
    return jsonError("admin required")
  return jsonSuccess(%*{
    "users": countUsers(state.db),
    "sessions": countSessions(state.db),
    "uptime": epochTime() - state.startTime
  })

# ─────────────────────────────────────────────────────────────────────────────
# Main server
# ─────────────────────────────────────────────────────────────────────────────

proc startSite*(port: int = SITE_PORT) {.async.} =
  var server = newAsyncHttpServer()

  proc handler(req: Request) {.async.} =
    let path = req.url.path
    let methodStr = req.reqMethod

    # ── Assets ──
    if path.startsWith("/assets/"):
      let data = await serveAsset(path)
      let ct = if path.endsWith(".css"): "text/css" else: "text/plain"
      await req.respond(Http200, data, newHttpHeaders([("Content-Type", ct)]))
      return

    # ── Auth (JSON) ──
    if path == "/auth/register" and methodStr == HttpPost:
      let resp = handleAuthRegister(gState, req.body)
      await req.respond(Http200, resp, newHttpHeaders([("Content-Type", "application/json")]))
      return
    if path == "/auth/login" and methodStr == HttpPost:
      let resp = handleAuthLogin(gState, req.body)
      await req.respond(Http200, resp, newHttpHeaders([("Content-Type", "application/json")]))
      return
    if path == "/auth/me":
      let auth = req.headers.getOrDefault("Authorization")
      let resp = handleAuthMe(gState, auth)
      await req.respond(Http200, resp, newHttpHeaders([("Content-Type", "application/json")]))
      return

    # ── Admin ──
    if path == "/api/admin/stats":
      let auth = req.headers.getOrDefault("Authorization")
      let resp = handleAdminStats(gState, auth)
      await req.respond(Http200, resp, newHttpHeaders([("Content-Type", "application/json")]))
      return

    # ── API proxy → gateway ──
    if path.startsWith("/api/"):
      if path == "/api/health":
        let health = %*{
          "site": "ok",
          "gateway_url": GATEWAY_URL,
          "uptime": epochTime() - gState.startTime,
          "users": countUsers(gState.db),
          "port": port
        }
        await req.respond(Http200, $health, newHttpHeaders([("Content-Type", "application/json")]))
        return
      # Protected API routes (require JWT)
      if path.startsWith("/api/agent/"):
        let auth = req.headers.getOrDefault("Authorization")
        let (ok, _, _, _) = requireAuth(gState.db, auth)
        if not ok:
          await req.respond(Http401, jsonError("unauthorized — Bearer token required"),
            newHttpHeaders([("Content-Type", "application/json")]))
          return
      let gatewayPath = path.replace("/api", "")
      let body = if methodStr == HttpPost: req.body else: ""
      let respBody = await proxyToGateway(gatewayPath, body)
      await req.respond(Http200, respBody, newHttpHeaders([("Content-Type", "application/json")]))
      return

    # ── Wiki routes ──
    var html = ""
    if path == "/" or path == "/wiki":
      html = await serveWikiPage("index", WIKI_ROOT / "INDEX.md")
    elif path.startsWith("/wiki/entities/"):
      let id = path[15..^1]
      html = await serveWikiPage(id, WIKI_ROOT / "entities" / (id & ".md"))
    elif path.startsWith("/wiki/concepts/"):
      let id = path[15..^1]
      html = await serveWikiPage(id, WIKI_ROOT / "concepts" / (id & ".md"))
    elif path.startsWith("/wiki/decisions/"):
      let id = path[16..^1]
      html = await serveWikiPage(id, WIKI_ROOT / "decisions" / (id & ".md"))
    elif path == "/wiki/improvements":
      html = await serveWikiPage("improvements", WIKI_ROOT / "concepts" / "improvements.md")
    else:
      html = wrapHtml("404", "<h1>404</h1><p>Unknown path: " & path.xmlEncode() & "</p>", buildSidebar())

    await req.respond(Http200, html, newHttpHeaders([("Content-Type", "text/html; charset=utf-8")]))

  echo "[SITE] semantic-pointer listening on http://localhost:" & $port
  echo "[SITE] Wiki root: " & WIKI_ROOT
  echo "[SITE] Gateway proxy: " & GATEWAY_URL
  echo "[SITE] Database: " & getEnv("DB_PATH", "/tmp/semantic-pointer.db")
  echo "[SITE] JWT auth enabled"
  await server.serve(Port(port), handler)

when isMainModule:
  setControlCHook(proc() {.noconv.} =
    echo "[SITE] SIGINT received, shutting down..."
    quit(0)
  )
  # Cleanup expired sessions periodically
  proc gcLoop() {.async.} =
    while true:
      await sleepAsync(60000)
      cleanupExpiredSessions(gState.db)
  asyncCheck gcLoop()
  echo "[SITE] semantic-pointer starting on http://localhost:" & $SITE_PORT
  echo "[SITE] Press Ctrl+C to stop"
  waitFor startSite()
