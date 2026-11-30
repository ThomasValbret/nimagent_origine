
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

import std/[asynchttpserver, asyncdispatch, asyncnet, json, strutils, os, times, httpclient, tables, sequtils, algorithm, osproc, uri, streams, random]
import db_connector/db_sqlite
import ws
import ./spdb
import ./auth
import "../../../companion/skill_parser"
import "../../../companion/communication_analyzer"

const
  SITE_PORT = 9777
  GATEWAY_URL = "http://localhost:8765"
  WIKI_ROOT = ".codebase-wiki"
  ASSETS_DIR = "assets"

# ─────────────────────────────────────────────────────────────────────────────
# State
# ─────────────────────────────────────────────────────────────────────────────

type SiteState = ref object
  db*: DbConn
  skillLib*: SkillLibrary
  startTime*: float

proc newSiteState(): SiteState =
  let dbPath = getEnv("DB_PATH", "/tmp/semantic-pointer.db")
  let db = initDb(dbPath)
  initNotebooksTable(db)
  initJournalTable(db)
  initMindMapsTable(db)
  initWorkspacesTable(db)
  let lib = newSkillLibrary()
  let baseDir = getEnv("SKILLS_DIR", currentSourcePath().parentDir.parentDir.parentDir.parentDir / "companion" / "skills")
  if dirExists(baseDir):
    discard lib.loadDirectory(baseDir / "json")
  SiteState(db: db, skillLib: lib, startTime: epochTime())

# gState is passed as parameter to avoid global GC-safety issues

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
<main class="main">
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

proc proxyToIde(req: Request; path: string): Future[tuple[code: HttpCode; body: string; ct: string]] {.async.} =
  let client = newAsyncHttpClient()
  try:
    let target = "http://localhost:8080" & path
    var resp: AsyncResponse
    case req.reqMethod
    of HttpGet: resp = await client.get(target)
    of HttpPost: resp = await client.post(target, req.body)
    of HttpPut: resp = await client.put(target, req.body)
    of HttpDelete: resp = await client.delete(target)
    else: resp = await client.get(target)
    let b = await resp.body
    var ct = "application/octet-stream"
    if resp.headers.hasKey("Content-Type"):
      let vals = seq[string](resp.headers["Content-Type"])
      if vals.len > 0: ct = vals[0]
    result = (resp.code, b, ct)
  except:
    result = (Http502, "IDE unreachable", "text/plain")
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
# Execution handler
# ─────────────────────────────────────────────────────────────────────────────

proc handleExecutionRun(code, language: string): JsonNode =
  let tmpDir = getTempDir()
  let id = $rand(100000..999999)
  var filePath = ""
  var exe = ""
  var args: seq[string] = @[]
  if language == "python":
    filePath = tmpDir / "exec_" & id & ".py"
    writeFile(filePath, code)
    exe = "python3"
    args = @[filePath]
  elif language == "nim":
    filePath = tmpDir / "exec_" & id & ".nim"
    writeFile(filePath, code)
    exe = "nim"
    args = @["r", "--hints:off", filePath]
  else:
    return %*{"success": false, "error": "unsupported language: " & language}

  let p = startProcess(exe, args = args, options = {poUsePath, poStdErrToStdOut})
  let exitCode = p.waitForExit(15000) # 15s timeout
  var output = ""
  if p.outputStream != nil:
    output = p.outputStream.readAll()
  p.close()
  if exitCode == -1:
    return %*{"success": false, "error": "execution timeout (15s)"}
  return %*{"success": true, "data": {"stdout": output, "exitCode": exitCode}}

# ─────────────────────────────────────────────────────────────────────────────
# Notebook handlers
# ─────────────────────────────────────────────────────────────────────────────

proc handleNotebooksList(state: SiteState; authToken: string): string =
  let (ok, userId, _, _) = requireAuth(state.db, authToken)
  if not ok: return jsonError("unauthorized")
  let notebooks = listNotebooks(state.db, userId)
  var arr = newJArray()
  for nb in notebooks:
    arr.add(%*{"id": nb.id, "title": nb.title, "createdAt": nb.createdAt})
  return jsonSuccess(%*{"notebooks": arr})

proc handleNotebookCreate(state: SiteState; authToken, body: string): string =
  let (ok, userId, _, _) = requireAuth(state.db, authToken)
  if not ok: return jsonError("unauthorized")
  try:
    let j = parseJson(body)
    let title = j{"title"}.getStr("Sans titre")
    let cellsJson = j{"cells"}.getStr("[]")
    let id = createNotebook(state.db, title, cellsJson, userId)
    if id == 0: return jsonError("create failed")
    return jsonSuccess(%*{"id": id})
  except:
    return jsonError("invalid json")

proc handleNotebookUpdate(state: SiteState; authToken: string; notebookId: int; body: string): string =
  let (ok, userId, _, _) = requireAuth(state.db, authToken)
  if not ok: return jsonError("unauthorized")
  let nb = getNotebookById(state.db, notebookId)
  if nb.id == 0: return jsonError("not found")
  if nb.ownerId != userId: return jsonError("forbidden")
  try:
    let j = parseJson(body)
    let title = j{"title"}.getStr(nb.title)
    let cellsJson = j{"cells"}.getStr(nb.cellsJson)
    if updateNotebook(state.db, notebookId, title, cellsJson):
      return jsonSuccess(%*{"id": notebookId})
    else:
      return jsonError("update failed")
  except:
    return jsonError("invalid json")

proc handleNotebookDelete(state: SiteState; authToken: string; notebookId: int): string =
  let (ok, userId, _, _) = requireAuth(state.db, authToken)
  if not ok: return jsonError("unauthorized")
  let nb = getNotebookById(state.db, notebookId)
  if nb.id == 0: return jsonError("not found")
  if nb.ownerId != userId: return jsonError("forbidden")
  if deleteNotebook(state.db, notebookId):
    return jsonSuccess(%*{"id": notebookId})
  else:
    return jsonError("delete failed")

proc handleNotebookGet(state: SiteState; authToken: string; notebookId: int): string =
  let (ok, userId, _, _) = requireAuth(state.db, authToken)
  if not ok: return jsonError("unauthorized")
  let nb = getNotebookById(state.db, notebookId)
  if nb.id == 0: return jsonError("not found")
  if nb.ownerId != userId: return jsonError("forbidden")
  return jsonSuccess(%*{"id": nb.id, "title": nb.title, "cells": parseJson(nb.cellsJson), "createdAt": nb.createdAt, "updatedAt": nb.updatedAt})

# ─────────────────────────────────────────────────────────────────────────────
# Companion handlers
# ─────────────────────────────────────────────────────────────────────────────

proc handleCompanionContexts(lib: SkillLibrary): string {.gcsafe.} =
  var arr = newJArray()
  for name in lib.listAvailableSkills():
    arr.add(%name)
  return jsonSuccess(%*{"contexts": arr})

proc handleCompanionAnalyze(lib: SkillLibrary; body: string): string {.gcsafe.} =
  try:
    let j = parseJson(body)
    let text = j{"text"}.getStr("")
    let contextName = j{"context"}.getStr("")
    if text.len == 0: return jsonError("text required")
    var results = newJArray()
    let skillOpt = lib.getSkill(contextName)
    if skillOpt.isSome:
      let skill = skillOpt.get()
      let matchedPatterns = skill.matchPatterns(text)
      for pat in matchedPatterns:
        var patObj = newJObject()
        patObj["id"] = %pat.id
        patObj["name"] = %pat.name
        patObj["description"] = %pat.description
        patObj["said"] = %pat.said
        patObj["done"] = %pat.done
        patObj["risk"] = %($pat.riskLevel)
        patObj["rule"] = %($pat.structuralRule)
        results.add(patObj)
    return jsonSuccess(%*{"patterns": results})
  except:
    return jsonError("invalid json")

proc handleCompanionDraft(body: string): string {.gcsafe.} =
  try:
    let j = parseJson(body)
    let text = j{"text"}.getStr("")
    let intent = j{"intent"}.getStr("clarify")
    if text.len == 0: return jsonError("text required")
    var draft = ""
    case intent:
    of "accept": draft = "D'accord, je valide."
    of "clarify": draft = "Pourriez-vous préciser ce que vous entendez par '" & text & "' ?"
    of "defer": draft = "Merci pour votre message. Je reviens vers vous dès que possible."
    of "refuse": draft = "Je ne suis pas en mesure d'accéder à cette demande."
    else: draft = "Merci pour votre message. Je vais examiner cela."
    return jsonSuccess(%*{"draft": draft})
  except:
    return jsonError("invalid json")

proc handleCompanionJournalCreate(state: SiteState; authToken, body: string): string =
  let (ok, userId, _, _) = requireAuth(state.db, authToken)
  if not ok: return jsonError("unauthorized")
  try:
    let j = parseJson(body)
    let category = j{"category"}.getStr("observation")
    let title = j{"title"}.getStr("")
    let content = j{"content"}.getStr("")
    let mood = j{"mood"}.getInt(0)
    let energy = j{"energy"}.getInt(0)
    let id = createJournalEntry(state.db, userId, category, title, content, mood, energy)
    if id == 0: return jsonError("create failed")
    return jsonSuccess(%*{"id": id})
  except:
    return jsonError("invalid json")

proc handleCompanionJournalList(state: SiteState; authToken: string): string =
  let (ok, userId, _, _) = requireAuth(state.db, authToken)
  if not ok: return jsonError("unauthorized")
  let entries = listJournalEntries(state.db, userId)
  var arr = newJArray()
  for e in entries:
    arr.add(%*{"id": e.id, "category": e.category, "title": e.title, "content": e.content, "mood": e.mood, "energy": e.energy, "createdAt": e.createdAt})
  return jsonSuccess(%*{"entries": arr})

proc handleCompanionJournalDelete(state: SiteState; authToken: string; entryId: int): string =
  let (ok, userId, _, _) = requireAuth(state.db, authToken)
  if not ok: return jsonError("unauthorized")
  let entry = getJournalEntryById(state.db, entryId)
  if entry.id == 0: return jsonError("not found")
  if entry.userId != userId: return jsonError("forbidden")
  if deleteJournalEntry(state.db, entryId):
    return jsonSuccess(%*{"id": entryId})
  else:
    return jsonError("delete failed")

# ─────────────────────────────────────────────────────────────────────────────
# Mind Map handlers
# ─────────────────────────────────────────────────────────────────────────────

proc handleMindMapsList(state: SiteState; authToken: string): string =
  let (ok, userId, _, _) = requireAuth(state.db, authToken)
  if not ok: return jsonError("unauthorized")
  let maps = listMindMaps(state.db, userId)
  var arr = newJArray()
  for m in maps:
    arr.add(%*{"id": m.id, "title": m.title, "workspaceId": m.workspaceId, "createdAt": m.createdAt, "updatedAt": m.updatedAt})
  return jsonSuccess(%*{"mindmaps": arr})

proc handleMindMapCreate(state: SiteState; authToken, body: string): string =
  let (ok, userId, _, _) = requireAuth(state.db, authToken)
  if not ok: return jsonError("unauthorized")
  try:
    let j = parseJson(body)
    let title = j{"title"}.getStr("Sans titre")
    let nodesJson = if j.hasKey("nodes"): $j["nodes"] else: "[]"
    let edgesJson = if j.hasKey("edges"): $j["edges"] else: "[]"
    let workspaceId = j{"workspaceId"}.getInt(0)
    let id = createMindMap(state.db, title, nodesJson, edgesJson, userId, workspaceId)
    if id == 0: return jsonError("create failed")
    return jsonSuccess(%*{"id": id})
  except:
    return jsonError("invalid json")

proc handleMindMapGet(state: SiteState; authToken: string; mapId: int): string =
  let (ok, userId, _, _) = requireAuth(state.db, authToken)
  if not ok: return jsonError("unauthorized")
  let m = getMindMapById(state.db, mapId)
  if m.id == 0: return jsonError("not found")
  if m.ownerId != userId: return jsonError("forbidden")
  return jsonSuccess(%*{"id": m.id, "title": m.title, "nodes": parseJson(m.nodesJson), "edges": parseJson(m.edgesJson), "workspaceId": m.workspaceId, "createdAt": m.createdAt, "updatedAt": m.updatedAt})

proc handleMindMapUpdate(state: SiteState; authToken: string; mapId: int; body: string): string =
  let (ok, userId, _, _) = requireAuth(state.db, authToken)
  if not ok: return jsonError("unauthorized")
  let m = getMindMapById(state.db, mapId)
  if m.id == 0: return jsonError("not found")
  if m.ownerId != userId: return jsonError("forbidden")
  try:
    let j = parseJson(body)
    let title = j{"title"}.getStr(m.title)
    let nodesJson = if j.hasKey("nodes"): $j["nodes"] else: m.nodesJson
    let edgesJson = if j.hasKey("edges"): $j["edges"] else: m.edgesJson
    if updateMindMap(state.db, mapId, title, nodesJson, edgesJson):
      return jsonSuccess(%*{"id": mapId})
    else:
      return jsonError("update failed")
  except:
    return jsonError("invalid json")

proc handleMindMapDelete(state: SiteState; authToken: string; mapId: int): string =
  let (ok, userId, _, _) = requireAuth(state.db, authToken)
  if not ok: return jsonError("unauthorized")
  let m = getMindMapById(state.db, mapId)
  if m.id == 0: return jsonError("not found")
  if m.ownerId != userId: return jsonError("forbidden")
  if deleteMindMap(state.db, mapId):
    return jsonSuccess(%*{"id": mapId})
  else:
    return jsonError("delete failed")

# ─────────────────────────────────────────────────────────────────────────────
# Workspace handlers
# ─────────────────────────────────────────────────────────────────────────────

proc handleWorkspacesList(state: SiteState; authToken: string): string =
  let (ok, userId, _, _) = requireAuth(state.db, authToken)
  if not ok: return jsonError("unauthorized")
  let workspaces = listWorkspaces(state.db, userId)
  var arr = newJArray()
  for w in workspaces:
    arr.add(%*{"id": w.id, "name": w.name, "description": w.description, "ownerId": w.ownerId, "createdAt": w.createdAt})
  return jsonSuccess(%*{"workspaces": arr})

proc handleWorkspaceCreate(state: SiteState; authToken, body: string): string =
  let (ok, userId, _, _) = requireAuth(state.db, authToken)
  if not ok: return jsonError("unauthorized")
  try:
    let j = parseJson(body)
    let name = j{"name"}.getStr("")
    let description = j{"description"}.getStr("")
    if name.len == 0: return jsonError("name required")
    let id = createWorkspace(state.db, name, description, userId)
    if id == 0: return jsonError("create failed")
    discard addWorkspaceMember(state.db, id, userId, "owner")
    return jsonSuccess(%*{"id": id})
  except:
    return jsonError("invalid json")

proc handleWorkspaceGet(state: SiteState; authToken: string; wsId: int): string =
  let (ok, userId, _, _) = requireAuth(state.db, authToken)
  if not ok: return jsonError("unauthorized")
  let w = getWorkspaceById(state.db, wsId)
  if w.id == 0: return jsonError("not found")
  let members = listWorkspaceMembers(state.db, wsId)
  var isMember = w.ownerId == userId
  for m in members:
    if m.userId == userId: isMember = true
  if not isMember: return jsonError("forbidden")
  var memArr = newJArray()
  for m in members:
    let urow = state.db.getRow(sql"SELECT username FROM users WHERE id = ?", $m.userId)
    let username = if urow[0].len > 0: urow[0] else: ""
    memArr.add(%*{"id": m.id, "userId": m.userId, "role": m.role, "username": username, "joinedAt": m.joinedAt})
  return jsonSuccess(%*{"id": w.id, "name": w.name, "description": w.description, "ownerId": w.ownerId, "createdAt": w.createdAt, "members": memArr})

proc handleWorkspaceDelete(state: SiteState; authToken: string; wsId: int): string =
  let (ok, userId, _, _) = requireAuth(state.db, authToken)
  if not ok: return jsonError("unauthorized")
  let w = getWorkspaceById(state.db, wsId)
  if w.id == 0: return jsonError("not found")
  if w.ownerId != userId: return jsonError("forbidden")
  if deleteWorkspace(state.db, wsId):
    return jsonSuccess(%*{"id": wsId})
  else:
    return jsonError("delete failed")

proc handleWorkspaceAddMember(state: SiteState; authToken: string; wsId: int; body: string): string =
  let (ok, userId, _, _) = requireAuth(state.db, authToken)
  if not ok: return jsonError("unauthorized")
  let w = getWorkspaceById(state.db, wsId)
  if w.id == 0: return jsonError("not found")
  if w.ownerId != userId: return jsonError("forbidden")
  try:
    let j = parseJson(body)
    var memberUserId = j{"userId"}.getInt(0)
    let role = j{"role"}.getStr("member")
    let username = j{"username"}.getStr("")
    if username.len > 0:
      let u = getUserByName(state.db, username)
      memberUserId = u.id
    if memberUserId <= 0: return jsonError("userId or username required")
    if addWorkspaceMember(state.db, wsId, memberUserId, role):
      return jsonSuccess(%*{"workspaceId": wsId, "userId": memberUserId})
    else:
      return jsonError("add member failed")
  except:
    return jsonError("invalid json")

proc handlePagesList(state: SiteState; authToken: string; wsId: int): string =
  let (ok, userId, _, _) = requireAuth(state.db, authToken)
  if not ok: return jsonError("unauthorized")
  let w = getWorkspaceById(state.db, wsId)
  if w.id == 0: return jsonError("not found")
  let members = listWorkspaceMembers(state.db, wsId)
  var isMember = w.ownerId == userId
  for m in members:
    if m.userId == userId: isMember = true
  if not isMember: return jsonError("forbidden")
  let pages = listPages(state.db, wsId)
  var arr = newJArray()
  for p in pages:
    arr.add(%*{"id": p.id, "title": p.title, "pageType": p.pageType, "createdAt": p.createdAt, "updatedAt": p.updatedAt})
  return jsonSuccess(%*{"pages": arr})

proc handlePageCreate(state: SiteState; authToken: string; wsId: int; body: string): string =
  let (ok, userId, _, _) = requireAuth(state.db, authToken)
  if not ok: return jsonError("unauthorized")
  let w = getWorkspaceById(state.db, wsId)
  if w.id == 0: return jsonError("not found")
  let role = getUserWorkspaceRole(state.db, wsId, userId)
  if role.len == 0: return jsonError("forbidden")
  if role == "viewer": return jsonError("viewer cannot create pages")
  try:
    let j = parseJson(body)
    let title = j{"title"}.getStr("Sans titre")
    let pageType = j{"pageType"}.getStr("doc")
    let contentJson = j{"content"}.getStr("{}")
    let id = createPage(state.db, wsId, title, pageType, contentJson)
    if id == 0: return jsonError("create failed")
    return jsonSuccess(%*{"id": id})
  except:
    return jsonError("invalid json")

proc handlePageGet(state: SiteState; authToken: string; pageId: int): string =
  let (ok, userId, _, _) = requireAuth(state.db, authToken)
  if not ok: return jsonError("unauthorized")
  let p = getPageById(state.db, pageId)
  if p.id == 0: return jsonError("not found")
  let w = getWorkspaceById(state.db, p.workspaceId)
  let members = listWorkspaceMembers(state.db, p.workspaceId)
  var isMember = w.ownerId == userId
  for m in members:
    if m.userId == userId: isMember = true
  if not isMember: return jsonError("forbidden")
  return jsonSuccess(%*{"id": p.id, "workspaceId": p.workspaceId, "title": p.title, "pageType": p.pageType, "content": parseJson(p.contentJson), "createdAt": p.createdAt, "updatedAt": p.updatedAt})

proc handlePageUpdate(state: SiteState; authToken: string; pageId: int; body: string): string =
  let (ok, userId, _, _) = requireAuth(state.db, authToken)
  if not ok: return jsonError("unauthorized")
  let p = getPageById(state.db, pageId)
  if p.id == 0: return jsonError("not found")
  if not canReadPage(state.db, pageId, userId): return jsonError("forbidden")
  if not canWritePage(state.db, pageId, userId): return jsonError("viewer cannot edit")
  try:
    let j = parseJson(body)
    let title = j{"title"}.getStr(p.title)
    let contentJson = j{"content"}.getStr(p.contentJson)
    if updatePage(state.db, pageId, title, contentJson):
      return jsonSuccess(%*{"id": pageId, "updatedAt": epochTime()})
    else:
      return jsonError("update failed")
  except:
    return jsonError("invalid json")

proc handlePageDelete(state: SiteState; authToken: string; pageId: int): string =
  let (ok, userId, _, _) = requireAuth(state.db, authToken)
  if not ok: return jsonError("unauthorized")
  let p = getPageById(state.db, pageId)
  if p.id == 0: return jsonError("not found")
  if not canWritePage(state.db, pageId, userId): return jsonError("viewer cannot delete")
  if deletePage(state.db, pageId):
    return jsonSuccess(%*{"id": pageId})
  else:
    return jsonError("delete failed")

# ─────────────────────────────────────────────────────────────────────────────
# Auth handlers
# ─────────────────────────────────────────────────────────────────────────────

proc handleAuthRegister(state: SiteState; body: string): string =
  try:
    let j = parseJson(body)
    let username = j{"username"}.getStr("")
    let password = j{"password"}.getStr("")
    let role = j{"role"}.getStr("user")
    let inviteToken = j{"inviteToken"}.getStr("")
    if username.len == 0 or password.len == 0:
      return jsonError("username and password required")
    var targetRole = role
    var targetStatus = "pending"
    if inviteToken.len > 0:
      let inv = getInviteByToken(state.db, inviteToken)
      if inv.id == 0 or inv.used:
        return jsonError("invalid or used invite token")
      targetRole = inv.role
      targetStatus = "active"
    if registerUser(state.db, username, password, targetRole, targetStatus):
      if inviteToken.len > 0:
        discard markInviteUsed(state.db, inviteToken)
      return jsonSuccess(%*{"username": username, "role": targetRole, "status": targetStatus})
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
    let (ok, userId, role, status) = verifyUser(state.db, username, password)
    if not ok:
      return jsonError("invalid credentials")
    if status != "active":
      return jsonError("account pending admin approval")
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

proc handleAdminUsers(state: SiteState; authHeader: string): string =
  if not requireAdmin(state.db, authHeader):
    return jsonError("admin required")
  let users = listAllUsers(state.db)
  var arr = newJArray()
  for u in users:
    arr.add(%*{ "id": u.id, "username": u.username, "role": u.role, "status": u.status, "created_at": u.createdAt })
  return jsonSuccess(arr)

proc handleAdminStats(state: SiteState; authHeader: string): string =
  if not requireAdmin(state.db, authHeader):
    return jsonError("admin required")
  return jsonSuccess(%*{
    "users": countUsers(state.db),
    "sessions": countSessions(state.db),
    "uptime": epochTime() - state.startTime
  })

proc handlePendingUsers(state: SiteState; authHeader: string): string =
  if not requireAdmin(state.db, authHeader):
    return jsonError("admin required")
  let users = listPendingUsers(state.db)
  var arr = newJArray()
  for u in users:
    arr.add(%*{ "id": u.id, "username": u.username, "role": u.role, "created_at": u.createdAt })
  return jsonSuccess(arr)

proc handleApproveUser(state: SiteState; authHeader, body: string): string =
  if not requireAdmin(state.db, authHeader):
    return jsonError("admin required")
  try:
    let j = parseJson(body)
    let username = j{"username"}.getStr("")
    if username.len == 0:
      return jsonError("username required")
    if setUserStatus(state.db, username, "active"):
      return jsonSuccess(%*{"username": username, "status": "active"})
    else:
      return jsonError("user not found")
  except:
    return jsonError("invalid JSON: " & getCurrentExceptionMsg())

proc handleInviteCreate(state: SiteState; authHeader, body: string): string =
  if not requireAdmin(state.db, authHeader):
    return jsonError("admin required")
  try:
    let j = parseJson(body)
    let email = j{"email"}.getStr("")
    let role = j{"role"}.getStr("user")
    let token = $epochTime().int & "-" & $rand(1000000)
    let (ok, userId, _, _) = requireAuth(state.db, authHeader)
    if createInvite(state.db, token, email, role, userId):
      return jsonSuccess(%*{"token": token, "link": "/?invite=" & token})
    else:
      return jsonError("create failed")
  except:
    return jsonError("invalid JSON")

proc handleInviteList(state: SiteState; authHeader: string): string =
  if not requireAdmin(state.db, authHeader):
    return jsonError("admin required")
  let invites = listInvites(state.db)
  var arr = newJArray()
  for inv in invites:
    arr.add(%*{"id": inv.id, "token": inv.token, "email": inv.email, "role": inv.role, "used": inv.used, "createdAt": inv.createdAt})
  return jsonSuccess(%*{"invites": arr})

proc handleAgentsList(state: SiteState; authHeader: string): string =
  let (ok, _, _, _) = requireAuth(state.db, authHeader)
  if not ok:
    return jsonError("unauthorized")
  let agents = listAgents(state.db)
  var arr = newJArray()
  for a in agents:
    arr.add(%*{
      "id": a.id, "name": a.name, "config_json": a.configJson,
      "binary_path": a.binaryPath, "status": a.status, "created_at": a.createdAt
    })
  return jsonSuccess(arr)

proc missionToJson(m: Mission): JsonNode =
  let stepsArr = try: parseJson(m.stepsJson) except: newJObject()
  let histArr = try: parseJson(m.historyJson) except: newJArray()
  return %*{
    "id": $m.id,
    "title": m.title,
    "objective": m.objective,
    "context": m.context,
    "status": m.status,
    "priority": m.priority,
    "recurrence": m.recurrence,
    "intervalMinutes": m.intervalMinutes,
    "tags": try: parseJson(m.tags) except: newJArray(),
    "templateId": m.templateId,
    "notes": m.notes,
    "paused": m.paused == 1,
    "history": histArr,
    "steps": stepsArr,
    "completionRatio": m.completionRatio,
    "agents_json": m.agentsJson,
    "created_at": m.createdAt
  }

proc handleMissionsList(state: SiteState; authHeader: string): string =
  let (ok, _, _, _) = requireAuth(state.db, authHeader)
  if not ok:
    return jsonError("unauthorized")
  let missions = listMissions(state.db)
  var arr = newJArray()
  for m in missions:
    arr.add(missionToJson(m))
  return jsonSuccess(arr)

proc handleMissionsCreate(state: SiteState; authHeader, body: string): string =
  let (ok, _, _, _) = requireAuth(state.db, authHeader)
  if not ok:
    return jsonError("unauthorized")
  try:
    let j = parseJson(body)
    let title = j{"objective"}.getStr(j{"title"}.getStr(""))
    let objective = j{"objective"}.getStr("")
    let context = j{"context"}.getStr("")
    let priority = j{"priority"}.getStr("mpNormal")
    let recurrence = j{"recurrence"}.getStr("mrOnce")
    let intervalMinutes = j{"intervalMinutes"}.getInt(0)
    let tags = if j.hasKey("tags"): $j["tags"] else: "[]"
    let agentsJson = if j.hasKey("agents"): $j["agents"] else: "[]"
    let id = createMission(state.db, title, objective, context, priority, recurrence, intervalMinutes, tags, agentsJson)
    if id > 0:
      return jsonSuccess(%*{"id": id, "title": title, "status": "Idle"})
    else:
      return jsonError("failed to create mission")
  except:
    return jsonError("invalid JSON: " & getCurrentExceptionMsg())

proc handleMissionsCreateFromTemplate(state: SiteState; authHeader, body: string): string =
  let (ok, _, _, _) = requireAuth(state.db, authHeader)
  if not ok:
    return jsonError("unauthorized")
  try:
    let j = parseJson(body)
    let templateId = j{"templateId"}.getStr("")
    let title = j{"objective"}.getStr("")
    let objective = j{"objective"}.getStr("")
    let context = j{"context"}.getStr("")
    let tags = if j.hasKey("tags"): $j["tags"] else: "[]"
    let agentsJson = if j.hasKey("agents"): $j["agents"] else: "[]"
    let id = createMissionFromTemplate(state.db, templateId, title, objective, context, tags, agentsJson)
    if id > 0:
      return jsonSuccess(%*{"id": id, "title": title, "status": "Idle"})
    else:
      return jsonError("failed to create mission")
  except:
    return jsonError("invalid JSON: " & getCurrentExceptionMsg())

proc handleMissionsPause(state: SiteState; authHeader: string; missionId: int): string =
  let (ok, _, _, _) = requireAuth(state.db, authHeader)
  if not ok:
    return jsonError("unauthorized")
  if updateMissionPaused(state.db, missionId, 1, "Paused", "Paused by user"):
    return jsonSuccess(%*{"id": missionId, "status": "Paused"})
  else:
    return jsonError("mission not found")

proc handleMissionsResume(state: SiteState; authHeader: string; missionId: int): string =
  let (ok, _, _, _) = requireAuth(state.db, authHeader)
  if not ok:
    return jsonError("unauthorized")
  if updateMissionPaused(state.db, missionId, 0, "Idle", "Resumed by user"):
    return jsonSuccess(%*{"id": missionId, "status": "Idle"})
  else:
    return jsonError("mission not found")

proc handleMissionsRetry(state: SiteState; authHeader: string; missionId: int): string =
  let (ok, _, _, _) = requireAuth(state.db, authHeader)
  if not ok:
    return jsonError("unauthorized")
  let m = getMissionById(state.db, missionId)
  if m.id == 0:
    return jsonError("mission not found")
  if updateMissionHistory(state.db, missionId, m.historyJson, m.stepsJson, 0.0, "Idle", "Retrying"):
    return jsonSuccess(%*{"id": missionId, "status": "Idle"})
  else:
    return jsonError("failed to retry")

proc handleMissionsRemove(state: SiteState; authHeader: string; missionId: int): string =
  let (ok, _, _, _) = requireAuth(state.db, authHeader)
  if not ok:
    return jsonError("unauthorized")
  if deleteMission(state.db, missionId):
    return jsonSuccess(%*{"id": missionId, "removed": true})
  else:
    return jsonError("mission not found")

proc handleBuilderList(state: SiteState; authHeader: string): string =
  let (ok, _, _, _) = requireAuth(state.db, authHeader)
  if not ok:
    return jsonError("unauthorized")
  let configs = listBuilderConfigs(state.db)
  var arr = newJArray()
  for c in configs:
    arr.add(%*{
      "id": c.id, "name": c.name, "binary_path": c.binaryPath,
      "compile_logs": c.compileLogs, "created_at": c.createdAt
    })
  return jsonSuccess(arr)

proc handleBuilderCreate(state: SiteState; authHeader, body: string): string =
  let (ok, _, _, _) = requireAuth(state.db, authHeader)
  if not ok:
    return jsonError("unauthorized")
  try:
    let j = parseJson(body)
    let name = j{"name"}.getStr("")
    let sourceCode = j{"source_code"}.getStr("")
    let id = createBuilderConfig(state.db, name, sourceCode)
    if id > 0:
      return jsonSuccess(%*{"id": id, "name": name})
    else:
      return jsonError("failed to create builder config")
  except:
    return jsonError("invalid JSON: " & getCurrentExceptionMsg())

proc handleBuilderCompile(state: SiteState; authHeader, body: string): string =
  let (ok, _, _, _) = requireAuth(state.db, authHeader)
  if not ok:
    return jsonError("unauthorized")
  try:
    let j = parseJson(body)
    var id = j{"id"}.getInt(0)
    if id == 0:
      id = j{"config_id"}.getInt(0)
    var name = j{"name"}.getStr("")
    var sourceCode = j{"source_code"}.getStr("")
    # If only id provided, fetch from DB
    if id > 0 and (name.len == 0 or sourceCode.len == 0):
      let cfg = getBuilderConfig(state.db, id)
      if cfg.name.len > 0:
        name = cfg.name
        sourceCode = cfg.sourceCode
    if name.len == 0 or sourceCode.len == 0:
      return jsonError("name and source_code required, or valid config_id")
    # Write source to temporary file
    let tmpDir = getTempDir() / "semantic-pointer-build"
    if not dirExists(tmpDir):
      createDir(tmpDir)
    let srcFile = tmpDir / (name & ".nim")
    writeFile(srcFile, sourceCode)
    let binFile = tmpDir / name
    # Compile with nim (ensure PATH)
    let cmd = "export PATH=\"" & getEnv("PATH", "/usr/bin:/bin") & "\"; nim c -o:" & binFile & " " & srcFile
    let (output, exitCode) = execCmdEx(cmd)
    let success = exitCode == 0
    # Update DB
    if id > 0:
      discard updateBuilderConfig(state.db, id, sourceCode,
        (if success: binFile else: ""),
        output)
    return jsonSuccess(%*{
      "success": success,
      "output": output,
      "binary_path": (if success: binFile else: "")
    })
  except:
    return jsonError("compile error: " & getCurrentExceptionMsg())

proc handlePageShareCreate(state: SiteState; authToken: string; pageId: int; body: string): string =
  let (ok, userId, _, _) = requireAuth(state.db, authToken)
  if not ok: return jsonError("unauthorized")
  if not canWritePage(state.db, pageId, userId): return jsonError("forbidden")
  try:
    let j = parseJson(body)
    let permission = j{"permission"}.getStr("read")
    let token = $epochTime().int & "-" & $rand(1000000)
    if createPageShare(state.db, pageId, token, permission):
      return jsonSuccess(%*{"token": token, "link": "/shared/" & token})
    else:
      return jsonError("create failed")
  except:
    return jsonError("invalid json")

proc handlePageShareList(state: SiteState; authToken: string; pageId: int): string =
  let (ok, userId, _, _) = requireAuth(state.db, authToken)
  if not ok: return jsonError("unauthorized")
  if not canReadPage(state.db, pageId, userId): return jsonError("forbidden")
  let shares = listPageShares(state.db, pageId)
  var arr = newJArray()
  for s in shares:
    arr.add(%*{"id": s.id, "token": s.token, "permission": s.permission, "createdAt": s.createdAt})
  return jsonSuccess(%*{"shares": arr})

proc handlePageShareDelete(state: SiteState; authToken: string; shareId: int): string =
  let (ok, userId, _, _) = requireAuth(state.db, authToken)
  if not ok: return jsonError("unauthorized")
  let share = state.db.getRow(sql"SELECT page_id FROM page_shares WHERE id = ?", $shareId)
  if share[0].len == 0: return jsonError("not found")
  let pageId = share[0].parseInt()
  if not canWritePage(state.db, pageId, userId): return jsonError("forbidden")
  if deletePageShare(state.db, shareId):
    return jsonSuccess(%*{"id": shareId})
  else:
    return jsonError("delete failed")

proc handleWorkspaceRemoveMember(state: SiteState; authToken: string; wsId: int; body: string): string =
  let (ok, userId, _, _) = requireAuth(state.db, authToken)
  if not ok: return jsonError("unauthorized")
  let w = getWorkspaceById(state.db, wsId)
  if w.id == 0: return jsonError("not found")
  if w.ownerId != userId: return jsonError("owner only")
  try:
    let j = parseJson(body)
    let memberUserId = j{"userId"}.getInt(0)
    if memberUserId <= 0: return jsonError("userId required")
    if removeWorkspaceMember(state.db, wsId, memberUserId):
      return jsonSuccess(%*{"workspaceId": wsId, "userId": memberUserId})
    else:
      return jsonError("remove failed")
  except:
    return jsonError("invalid json")

proc handleWorkspaceUpdateMemberRole(state: SiteState; authToken: string; wsId: int; body: string): string =
  let (ok, userId, _, _) = requireAuth(state.db, authToken)
  if not ok: return jsonError("unauthorized")
  let w = getWorkspaceById(state.db, wsId)
  if w.id == 0: return jsonError("not found")
  if w.ownerId != userId: return jsonError("owner only")
  try:
    let j = parseJson(body)
    let memberUserId = j{"userId"}.getInt(0)
    let newRole = j{"role"}.getStr("member")
    if memberUserId <= 0 or newRole.len == 0: return jsonError("userId and role required")
    state.db.exec(sql"UPDATE workspace_members SET role = ? WHERE workspace_id = ? AND user_id = ?", newRole, wsId, memberUserId)
    return jsonSuccess(%*{"workspaceId": wsId, "userId": memberUserId, "role": newRole})
  except:
    return jsonError("invalid json")

# ─────────────────────────────────────────────────────────────────────────────
# Main server
# ─────────────────────────────────────────────────────────────────────────────

proc startSite*(state: SiteState; port: int = SITE_PORT) {.async.} =
  var server = newAsyncHttpServer()

  proc handler(req: Request) {.async.} =
    let path = req.url.path
    let methodStr = req.reqMethod

    # Extract auth token from Authorization header or Cookie
    let authHeader = req.headers.getOrDefault("Authorization")
    let cookieHeader = req.headers.getOrDefault("Cookie")
    let authToken = if authHeader.startsWith("Bearer "): authHeader else: cookieHeader

    # ── Shared pages (public access via token) ──
    if path.startsWith("/shared/"):
      let parts = path.split("/")
      if parts.len >= 3:
        let token = parts[2]
        let share = getPageShareByToken(state.db, token)
        if share.id == 0:
          await req.respond(Http404, jsonError("invalid share token"), newHttpHeaders([("Content-Type", "application/json")]))
          return
        let p = getPageById(state.db, share.pageId)
        if p.id == 0:
          await req.respond(Http404, jsonError("page not found"), newHttpHeaders([("Content-Type", "application/json")]))
          return
        await req.respond(Http200, jsonSuccess(%*{
          "id": p.id, "title": p.title, "pageType": p.pageType,
          "content": parseJson(p.contentJson), "permission": share.permission,
          "updatedAt": p.updatedAt
        }), newHttpHeaders([("Content-Type", "application/json")]))
        return

    # ── Assets ──
    if path.startsWith("/assets/"):
      let data = await serveAsset(path)
      let ct = if path.endsWith(".css"): "text/css" else: "text/plain"
      await req.respond(Http200, data, newHttpHeaders([("Content-Type", ct)]))
      return

    # ── Auth (JSON) ──
    if path == "/auth/register" and methodStr == HttpPost:
      let resp = handleAuthRegister(state, req.body)
      await req.respond(Http200, resp, newHttpHeaders([("Content-Type", "application/json")]))
      return
    if path == "/auth/login" and methodStr == HttpPost:
      let resp = handleAuthLogin(state, req.body)
      var headers = newHttpHeaders([("Content-Type", "application/json")])
      try:
        let j = parseJson(resp)
        if j.hasKey("success") and j["success"].getBool(false) and j.hasKey("data") and j["data"].hasKey("token"):
          let token = j["data"]["token"].getStr("")
          headers.add("Set-Cookie", "sp_token=" & token & "; Path=/; SameSite=Lax; Max-Age=604800")
          headers.add("Set-Cookie", "sp_user=" & encodeUrl($j["data"]) & "; Path=/; SameSite=Lax; Max-Age=604800")
      except: discard
      await req.respond(Http200, resp, headers)
      return
    if path == "/auth/me":
      let resp = handleAuthMe(state, authToken)
      await req.respond(Http200, resp, newHttpHeaders([("Content-Type", "application/json")]))
      return
    if path == "/auth/logout":
      var headers = newHttpHeaders([("Content-Type", "application/json"), ("Set-Cookie", "sp_token=; Path=/; Expires=Thu, 01 Jan 1970 00:00:01 GMT;"), ("Set-Cookie", "sp_user=; Path=/; Expires=Thu, 01 Jan 1970 00:00:01 GMT;")])
      await req.respond(Http200, jsonSuccess(%*{"logout": true}), headers)
      return

    # ── Admin ──
    if path == "/api/admin/stats":
      let resp = handleAdminStats(state, authToken)
      await req.respond(Http200, resp, newHttpHeaders([("Content-Type", "application/json")]))
      return
    if path == "/api/admin/users":
      let resp = handleAdminUsers(state, authToken)
      await req.respond(Http200, resp, newHttpHeaders([("Content-Type", "application/json")]))
      return
    if path == "/api/admin/pending-users":
      let resp = handlePendingUsers(state, authToken)
      await req.respond(Http200, resp, newHttpHeaders([("Content-Type", "application/json")]))
      return
    if path == "/api/admin/approve" and methodStr == HttpPost:
      let resp = handleApproveUser(state, authToken, req.body)
      await req.respond(Http200, resp, newHttpHeaders([("Content-Type", "application/json")]))
      return
    if path == "/api/invites" and methodStr == HttpPost:
      let resp = handleInviteCreate(state, authToken, req.body)
      await req.respond(Http200, resp, newHttpHeaders([("Content-Type", "application/json")]))
      return
    if path == "/api/invites":
      let resp = handleInviteList(state, authToken)
      await req.respond(Http200, resp, newHttpHeaders([("Content-Type", "application/json")]))
      return

    # ── Wiki API ──
    if path == "/api/wiki/read":
      var file = ""
      for part in req.url.query.split('&'):
        let kv = part.split('=', 2)
        if kv.len == 2 and kv[0] == "file":
          file = decodeUrl(kv[1])
          break
      if file.len == 0:
        await req.respond(Http200, jsonError("file parameter required"), newHttpHeaders([("Content-Type", "application/json")]))
        return
      let fpath = WIKI_ROOT / file
      if fileExists(fpath):
        let content = readFile(fpath)
        await req.respond(Http200, jsonSuccess(%*{"content": content}), newHttpHeaders([("Content-Type", "application/json")]))
      else:
        await req.respond(Http200, jsonError("file not found"), newHttpHeaders([("Content-Type", "application/json")]))
      return
    if path == "/api/wiki/write" and methodStr == HttpPost:
      if not requireAdmin(state.db, authToken):
        await req.respond(Http403, jsonError("admin required"), newHttpHeaders([("Content-Type", "application/json")]))
        return
      try:
        let j = parseJson(req.body)
        let file = j{"file"}.getStr("")
        let content = j{"content"}.getStr("")
        if file.len == 0:
          await req.respond(Http200, jsonError("file required"), newHttpHeaders([("Content-Type", "application/json")]))
          return
        let fpath = WIKI_ROOT / file
        writeFile(fpath, content)
        await req.respond(Http200, jsonSuccess(%*{"file": file}), newHttpHeaders([("Content-Type", "application/json")]))
      except:
        await req.respond(Http200, jsonError("write error: " & getCurrentExceptionMsg()), newHttpHeaders([("Content-Type", "application/json")]))
      return

    # ── IDE config ──
    if path == "/api/ide/config":
      let pwFile = getEnv("CS_PASSWORD_FILE", "/home/workspace/.code-server-password")
      var pw = ""
      if fileExists(pwFile):
        pw = readFile(pwFile).strip()
      if pw.len == 0:
        await req.respond(Http200, jsonError("IDE not configured"), newHttpHeaders([("Content-Type", "application/json")]))
      else:
        await req.respond(Http200, jsonSuccess(%*{"authType": "password", "password": pw, "proxyPath": "/ide-proxy/"}), newHttpHeaders([("Content-Type", "application/json")]))
      return

    # ── Agents ──
    if path == "/api/agents/list":
      let resp = handleAgentsList(state, authToken)
      await req.respond(Http200, resp, newHttpHeaders([("Content-Type", "application/json")]))
      return

    # ── Missions ──
    if path == "/api/missions/list":
      let resp = handleMissionsList(state, authToken)
      await req.respond(Http200, resp, newHttpHeaders([("Content-Type", "application/json")]))
      return
    if path == "/api/missions/create" and methodStr == HttpPost:
      let resp = handleMissionsCreate(state, authToken, req.body)
      await req.respond(Http200, resp, newHttpHeaders([("Content-Type", "application/json")]))
      return
    if path == "/api/missions/create-from-template" and methodStr == HttpPost:
      let resp = handleMissionsCreateFromTemplate(state, authToken, req.body)
      await req.respond(Http200, resp, newHttpHeaders([("Content-Type", "application/json")]))
      return
    if path.startsWith("/api/missions/"):
      let parts = path.split("/")
      if parts.len >= 5:
        let missionId = try: parseInt(parts[3]) except: 0
        let action = parts[4]
        if missionId > 0 and methodStr == HttpPost:
          var resp = ""
          case action:
          of "pause": resp = handleMissionsPause(state, authToken, missionId)
          of "resume": resp = handleMissionsResume(state, authToken, missionId)
          of "retry": resp = handleMissionsRetry(state, authToken, missionId)
          of "remove": resp = handleMissionsRemove(state, authToken, missionId)
          else: resp = jsonError("unknown action")
          await req.respond(Http200, resp, newHttpHeaders([("Content-Type", "application/json")]))
          return

    # ── Builder ──
    if path == "/api/builder/list":
      let resp = handleBuilderList(state, authToken)
      await req.respond(Http200, resp, newHttpHeaders([("Content-Type", "application/json")]))
      return
    if path == "/api/builder/create" and methodStr == HttpPost:
      let resp = handleBuilderCreate(state, authToken, req.body)
      await req.respond(Http200, resp, newHttpHeaders([("Content-Type", "application/json")]))
      return
    if path == "/api/builder/compile" and methodStr == HttpPost:
      let resp = handleBuilderCompile(state, authToken, req.body)
      await req.respond(Http200, resp, newHttpHeaders([("Content-Type", "application/json")]))
      return

    # ── Notebook ──
    if path == "/api/executions/run" and methodStr == HttpPost:
      try:
        let j = parseJson(req.body)
        let code = j{"code"}.getStr("")
        let language = j{"language"}.getStr("python")
        if code.len == 0:
          await req.respond(Http200, jsonError("code required"), newHttpHeaders([("Content-Type", "application/json")]))
        else:
          let result = handleExecutionRun(code, language)
          await req.respond(Http200, $result, newHttpHeaders([("Content-Type", "application/json")]))
      except:
        await req.respond(Http200, jsonError("invalid json"), newHttpHeaders([("Content-Type", "application/json")]))
      return
    if path == "/api/notebooks/list":
      let resp = handleNotebooksList(state, authToken)
      await req.respond(Http200, resp, newHttpHeaders([("Content-Type", "application/json")]))
      return
    if path == "/api/notebooks/create" and methodStr == HttpPost:
      let resp = handleNotebookCreate(state, authToken, req.body)
      await req.respond(Http200, resp, newHttpHeaders([("Content-Type", "application/json")]))
      return
    if path.startsWith("/api/notebooks/"):
      let parts = path.split("/")
      if parts.len >= 4:
        let nbId = try: parseInt(parts[3]) except: 0
        if nbId > 0:
          if methodStr == HttpGet:
            let resp = handleNotebookGet(state, authToken, nbId)
            await req.respond(Http200, resp, newHttpHeaders([("Content-Type", "application/json")]))
            return
          if methodStr == HttpPost and parts.len >= 5 and parts[4] == "update":
            let resp = handleNotebookUpdate(state, authToken, nbId, req.body)
            await req.respond(Http200, resp, newHttpHeaders([("Content-Type", "application/json")]))
            return
          if methodStr == HttpPost and parts.len >= 5 and parts[4] == "delete":
            let resp = handleNotebookDelete(state, authToken, nbId)
            await req.respond(Http200, resp, newHttpHeaders([("Content-Type", "application/json")]))
            return

    # ── Companion ──
    if path == "/api/companion/contexts":
      let resp = handleCompanionContexts(state.skillLib)
      await req.respond(Http200, resp, newHttpHeaders([("Content-Type", "application/json")]))
      return
    if path == "/api/companion/analyze" and methodStr == HttpPost:
      let resp = handleCompanionAnalyze(state.skillLib, req.body)
      await req.respond(Http200, resp, newHttpHeaders([("Content-Type", "application/json")]))
      return
    if path == "/api/companion/draft" and methodStr == HttpPost:
      let resp = handleCompanionDraft(req.body)
      await req.respond(Http200, resp, newHttpHeaders([("Content-Type", "application/json")]))
      return
    if path == "/api/companion/journal" and methodStr == HttpPost:
      let resp = handleCompanionJournalCreate(state, authToken, req.body)
      await req.respond(Http200, resp, newHttpHeaders([("Content-Type", "application/json")]))
      return
    if path == "/api/companion/journal":
      let resp = handleCompanionJournalList(state, authToken)
      await req.respond(Http200, resp, newHttpHeaders([("Content-Type", "application/json")]))
      return
    if path.startsWith("/api/companion/journal/"):
      let parts = path.split("/")
      if parts.len >= 5 and methodStr == HttpPost and parts[4] == "delete":
        let entryId = try: parseInt(parts[3]) except: 0
        if entryId > 0:
          let resp = handleCompanionJournalDelete(state, authToken, entryId)
          await req.respond(Http200, resp, newHttpHeaders([("Content-Type", "application/json")]))
          return

    # ── Mind Maps ──
    if path == "/api/mindmaps/list":
      let resp = handleMindMapsList(state, authToken)
      await req.respond(Http200, resp, newHttpHeaders([("Content-Type", "application/json")]))
      return
    if path == "/api/mindmaps/create" and methodStr == HttpPost:
      let resp = handleMindMapCreate(state, authToken, req.body)
      await req.respond(Http200, resp, newHttpHeaders([("Content-Type", "application/json")]))
      return
    if path.startsWith("/api/mindmaps/"):
      let parts = path.split("/")
      if parts.len >= 4:
        let mapId = try: parseInt(parts[3]) except: 0
        if mapId > 0:
          if methodStr == HttpGet:
            let resp = handleMindMapGet(state, authToken, mapId)
            await req.respond(Http200, resp, newHttpHeaders([("Content-Type", "application/json")]))
            return
          if methodStr == HttpPost and parts.len >= 5 and parts[4] == "update":
            let resp = handleMindMapUpdate(state, authToken, mapId, req.body)
            await req.respond(Http200, resp, newHttpHeaders([("Content-Type", "application/json")]))
            return
          if methodStr == HttpPost and parts.len >= 5 and parts[4] == "delete":
            let resp = handleMindMapDelete(state, authToken, mapId)
            await req.respond(Http200, resp, newHttpHeaders([("Content-Type", "application/json")]))
            return

    # ── Page shares ──
    if path.startsWith("/api/page-shares/"):
      let parts = path.split("/")
      if parts.len >= 5 and methodStr == HttpPost and parts[4] == "delete":
        let shareId = try: parseInt(parts[3]) except: 0
        if shareId > 0:
          let resp = handlePageShareDelete(state, authToken, shareId)
          await req.respond(Http200, resp, newHttpHeaders([("Content-Type", "application/json")]))
          return

    # ── Workspaces ──
    if path == "/api/workspaces" and methodStr == HttpPost:
      let resp = handleWorkspaceCreate(state, authToken, req.body)
      await req.respond(Http200, resp, newHttpHeaders([("Content-Type", "application/json")]))
      return
    if path == "/api/workspaces":
      let resp = handleWorkspacesList(state, authToken)
      await req.respond(Http200, resp, newHttpHeaders([("Content-Type", "application/json")]))
      return
    if path.startsWith("/api/workspaces/"):
      let parts = path.split("/")
      if parts.len >= 4:
        let wsId = try: parseInt(parts[3]) except: 0
        if wsId > 0:
          # Sub-resource routes first
          if parts.len >= 5 and parts[4] == "pages":
            if methodStr == HttpGet:
              let resp = handlePagesList(state, authToken, wsId)
              await req.respond(Http200, resp, newHttpHeaders([("Content-Type", "application/json")]))
              return
            if methodStr == HttpPost:
              let resp = handlePageCreate(state, authToken, wsId, req.body)
              await req.respond(Http200, resp, newHttpHeaders([("Content-Type", "application/json")]))
              return
          # Workspace actions
          if methodStr == HttpPost and parts.len >= 5:
            case parts[4]:
            of "delete":
              let resp = handleWorkspaceDelete(state, authToken, wsId)
              await req.respond(Http200, resp, newHttpHeaders([("Content-Type", "application/json")]))
              return
            of "members":
              let resp = handleWorkspaceAddMember(state, authToken, wsId, req.body)
              await req.respond(Http200, resp, newHttpHeaders([("Content-Type", "application/json")]))
              return
            of "remove-member":
              let resp = handleWorkspaceRemoveMember(state, authToken, wsId, req.body)
              await req.respond(Http200, resp, newHttpHeaders([("Content-Type", "application/json")]))
              return
            of "update-role":
              let resp = handleWorkspaceUpdateMemberRole(state, authToken, wsId, req.body)
              await req.respond(Http200, resp, newHttpHeaders([("Content-Type", "application/json")]))
              return
          # Generic GET workspace (must be after sub-resources)
          if methodStr == HttpGet:
            let resp = handleWorkspaceGet(state, authToken, wsId)
            await req.respond(Http200, resp, newHttpHeaders([("Content-Type", "application/json")]))
            return
      # Catch-all: unmatched workspace path should not reach gateway
      await req.respond(Http400, jsonError("unknown workspace action"), newHttpHeaders([("Content-Type", "application/json")]))
      return

    if path.startsWith("/api/pages/"):
      let parts = path.split("/")
      if parts.len >= 4:
        let pageId = try: parseInt(parts[3]) except: 0
        if pageId > 0:
          if methodStr == HttpGet:
            let resp = handlePageGet(state, authToken, pageId)
            await req.respond(Http200, resp, newHttpHeaders([("Content-Type", "application/json")]))
            return
          if methodStr == HttpPost and parts.len >= 5 and parts[4] == "update":
            let resp = handlePageUpdate(state, authToken, pageId, req.body)
            await req.respond(Http200, resp, newHttpHeaders([("Content-Type", "application/json")]))
            return
          if methodStr == HttpPost and parts.len >= 5 and parts[4] == "delete":
            let resp = handlePageDelete(state, authToken, pageId)
            await req.respond(Http200, resp, newHttpHeaders([("Content-Type", "application/json")]))
            return
          if methodStr == HttpPost and parts.len >= 5 and parts[4] == "share":
            let resp = handlePageShareCreate(state, authToken, pageId, req.body)
            await req.respond(Http200, resp, newHttpHeaders([("Content-Type", "application/json")]))
            return
          if methodStr == HttpGet and parts.len >= 5 and parts[4] == "shares":
            let resp = handlePageShareList(state, authToken, pageId)
            await req.respond(Http200, resp, newHttpHeaders([("Content-Type", "application/json")]))
            return
      # Catch-all: unmatched page path should not reach gateway
      await req.respond(Http400, jsonError("unknown page action"), newHttpHeaders([("Content-Type", "application/json")]))
      return

    # ── IDE proxy → code-server ──
    if path.startsWith("/ide-proxy/"):
      let (ok, _, _, _) = requireAuth(state.db, authToken)
      if not ok:
        await req.respond(Http401, jsonError("unauthorized"), newHttpHeaders([("Content-Type", "application/json")]))
        return
      let proxyPath = path.substr("/ide-proxy".len)
      let (code, body, ct) = await proxyToIde(req, proxyPath)
      await req.respond(code, body, newHttpHeaders([("Content-Type", ct)]))
      return

    # ── API proxy → gateway ──
    if path.startsWith("/api/"):
      if path == "/api/health":
        let health = %*{
          "site": "ok",
          "gateway_url": GATEWAY_URL,
          "uptime": epochTime() - state.startTime,
          "users": countUsers(state.db),
          "port": port
        }
        await req.respond(Http200, $health, newHttpHeaders([("Content-Type", "application/json")]))
        return
      # Protected API routes (require JWT)
      if path.startsWith("/api/agent/"):
        let (ok, _, _, _) = requireAuth(state.db, authToken)
        if not ok:
          await req.respond(Http401, jsonError("unauthorized — token required"),
            newHttpHeaders([("Content-Type", "application/json")]))
          return
      let gatewayPath = path.replace("/api", "")
      let body = if methodStr == HttpPost: req.body else: ""
      let respBody = await proxyToGateway(gatewayPath, body)
      await req.respond(Http200, respBody, newHttpHeaders([("Content-Type", "application/json")]))
      return

    # ── WebSocket console ──
    if path == "/ws/console":
      try:
        let ws = await newWebSocket(req)
        await ws.send($ %*{"type": "system", "text": "Connected to console"})
        while ws.readyState == Open:
          let packet = await ws.receiveStrPacket()
          let msg = parseJson(packet)
          let reply = %*{"type": "message", "from": "agent", "text": "Echo: " & msg{"text"}.getStr("")}
          await ws.send($reply)
      except WebSocketError:
        discard
      return

    # ── Application pages ──
    proc serveAppPage(pageName: string): Future[string] {.async.} =
      let file = ASSETS_DIR / (pageName & ".html")
      if fileExists(file):
        result = readFile(file)
      else:
        result = wrapHtml("Not Found", "<h1>404</h1><p>Page not found: " & pageName.xmlEncode() & "</p>", buildSidebar())

    var html = ""
    # Public pages
    if path == "/":
      html = await serveAppPage("landing")
    elif path == "/wiki":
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
    # Protected pages require active session
    elif path in ["/workspace", "/builder", "/missions", "/console", "/persona-lab", "/ide", "/notebook", "/mindmap", "/account", "/admin"]:
      let (authOk, _, _, authRole) = requireAuth(state.db, authToken)
      if not authOk:
        html = """<!DOCTYPE html><html><head><meta charset="utf-8"><title>Connexion requise</title></head>
          <body><script>window.location.href='/'</script><p>Redirection vers la page de connexion...</p></body></html>"""
      elif path == "/admin" and authRole != "admin":
        html = """<!DOCTYPE html><html><head><meta charset="utf-8"><title>Accès refusé</title></head>
          <body><script>window.location.href='/workspace'</script><p>Redirection...</p></body></html>"""
      else:
        let pageName = if path == "/admin": "admin"
          elif path == "/account": "account"
          elif path == "/workspace": "workspace"
          elif path == "/builder": "builder"
          elif path == "/missions": "missions"
          elif path == "/console": "console"
          elif path == "/persona-lab": "persona-lab"
          elif path == "/ide": "ide"
          elif path == "/notebook": "notebook"
          elif path == "/mindmap": "mindmap"
          else: "workspace"
        html = await serveAppPage(pageName)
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
  let mainState = newSiteState()
  setControlCHook(proc() {.noconv.} =
    echo "[SITE] SIGINT received, shutting down..."
    quit(0)
  )
  # Cleanup expired sessions periodically
  proc gcLoop(state: SiteState) {.async.} =
    while true:
      await sleepAsync(60000)
      cleanupExpiredSessions(state.db)
  asyncCheck gcLoop(mainState)
  echo "[SITE] semantic-pointer starting on http://localhost:" & $SITE_PORT
  echo "[SITE] Press Ctrl+C to stop"
  waitFor startSite(mainState)
