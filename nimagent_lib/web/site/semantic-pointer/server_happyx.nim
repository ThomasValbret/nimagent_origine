## semantic-pointer — HappyX server
## Wiki renderer + Auth + Agent Builder + Control Center + Logs SSE + Gateway proxy

import happyx
import std/[json, strutils, os, times, httpclient, asyncdispatch, sequtils, algorithm, tables]
import ./db
import ./auth
import ./agent_builder/generator
import ./logs_sse

const
  GATEWAY_URL = "http://localhost:8765"
  WIKI_ROOT = ".codebase-wiki"
  ASSETS_DIR = "web/site/semantic-pointer/assets"
  AGENT_BUILDER_DIR = "web/site/semantic-pointer/agent_builder"

var siteDb = initDb()
siteDb.initAgentsTable()

# ── HTML escape ──
proc xmlEncode(s: string): string =
  result = ""
  for c in s:
    case c:
    of '<': result.add("&lt;")
    of '>': result.add("&gt;")
    of '&': result.add("&amp;")
    of '"': result.add("&quot;")
    else: result.add(c)

# ── Markdown renderer (basic) ──
proc renderMarkdown(src: string): string =
  var outLines: seq[string] = @[]
  var inCode = false
  var inYaml = false
  for rawLine in src.splitLines():
    let line = rawLine
    if line.startsWith("---") and not inCode:
      inYaml = not inYaml
      continue
    if inYaml: continue
    if line.startsWith("```"):
      if inCode: outLines.add("&lt;/code&gt;&lt;/pre&gt;"); inCode = false
      else: outLines.add("&lt;pre&gt;&lt;code&gt;"); inCode = true
      continue
    if inCode:
      outLines.add(xmlEncode(line))
      continue
    if line.startsWith("# "):
      outLines.add("&lt;h1&gt;" & xmlEncode(line[2..^1]) & "&lt;/h1&gt;")
    elif line.startsWith("## "):
      outLines.add("&lt;h2&gt;" & xmlEncode(line[3..^1]) & "&lt;/h2&gt;")
    elif line.startsWith("### "):
      outLines.add("&lt;h3&gt;" & xmlEncode(line[4..^1]) & "&lt;/h3&gt;")
    elif line.startsWith(" - "):
      outLines.add("&lt;li&gt;" & xmlEncode(line[3..^1]) & "&lt;/li&gt;")
    elif line.startsWith("&gt; "):
      outLines.add("&lt;blockquote&gt;" & xmlEncode(line[2..^1]) & "&lt;/blockquote&gt;")
    elif line.startsWith("[[") and line.endsWith("]]"):
      let linkName = line[2..^3]
      let href = "/wiki/entities/" & linkName
      outLines.add("&lt;a href=\"" & href & "\" class=\"wiki-link\"&gt;" & xmlEncode(linkName) & "&lt;/a&gt;")
    elif line.len > 0:
      outLines.add("&lt;p&gt;" & xmlEncode(line) & "&lt;/p&gt;")
  result = outLines.join("\n")

# ── HTML wrapper ──
proc htmlPage(title, body: string): string =
  result = """&lt;!DOCTYPE html&gt;
&lt;html&gt;&lt;head&gt;&lt;meta charset="utf-8"&gt;
&lt;title&gt;""" & title & """ — semantic-pointer&lt;/title&gt;
&lt;link rel="stylesheet" href="/assets/style.css"&gt;
&lt;/head&gt;&lt;body&gt;
&lt;div class="sidebar"&gt;
  &lt;h2&gt;📚 Wiki&lt;/h2&gt;
  &lt;a href="/wiki"&gt;Index&lt;/a&gt;
  &lt;h2&gt;🔧 Atelier&lt;/h2&gt;
  &lt;a href="/builder"&gt;Builder&lt;/a&gt;
  &lt;a href="/control"&gt;Contrôle&lt;/a&gt;
  &lt;h2&gt;📊 Logs&lt;/h2&gt;
  &lt;a href="/logs"&gt;Viewer&lt;/a&gt;
&lt;/div&gt;
&lt;div class="content"&gt;
""" & body & """
&lt;/div&gt;&lt;/body&gt;&lt;/html&gt;"""

# ── Auth helper ──
proc getBearerToken(headers: HttpHeaders): string =
  let auth = headers.getOrDefault("Authorization")
  if auth.startsWith("Bearer "):
    return auth[7..^1]
  return ""

proc requireAuth(headers: HttpHeaders): tuple[ok: bool, user: User, msg: string] =
  let token = getBearerToken(headers)
  if token.len == 0:
    return (false, User(), "Missing Authorization header")
  let (ok, user) = siteDb.verifyStoredToken(token)
  if not ok:
    return (false, User(), "Invalid or expired token")
  return (true, user, "")

# ── File helpers ──
proc readWikiFile(id: string): string =
  let paths = @[
    WIKI_ROOT & "/entities/" & id & ".md",
    WIKI_ROOT & "/concepts/" & id & ".md",
    WIKI_ROOT & "/decisions/" & id & ".md",
  ]
  for p in paths:
    if fileExists(p):
      return readFile(p)
  return "# Not found\n\nPage '" & id & "' does not exist."

proc listWikiFiles(dir: string): seq[string] =
  if dirExists(dir):
    for kind, path in walkDir(dir):
      if kind == pcFile and path.endsWith(".md"):
        result.add(splitFile(path).name)
    sort(result)

# ═══════════════════════════════════════════════════════════════════════════
# HAPPYX SERVER
# ═══════════════════════════════════════════════════════════════════════════
# ═══════════════════════════════════════════════════════════════════════════
# HTML PAGE GENERATORS (Rich UI)
# ═══════════════════════════════════════════════════════════════════════════

proc builderPageHtml(): string =
  result = """&lt;div class="builder-layout"&gt;
  &lt;div class="builder-sidebar"&gt;
    &lt;h3&gt;📁 Agents&lt;/h3&gt;
    &lt;ul id="agent-list" class="agent-list"&gt;&lt;li class="empty"&gt;Chargement...&lt;/li&gt;&lt;/ul&gt;
    &lt;a href="/builder/new" class="btn btn-secondary" style="margin-top:12px;display:block;text-align:center"&gt;+ Nouvel agent&lt;/a&gt;
  &lt;/div&gt;
  &lt;div class="builder-main"&gt;
    &lt;h2&gt;🔧 Configurer l'agent&lt;/h2&gt;
    &lt;form id="builder-form" onsubmit="return false"&gt;
      &lt;div class="form-group"&gt;
        &lt;label&gt;Nom&lt;/label&gt;
        &lt;input type="text" id="name" placeholder="mon_agent" required&gt;
      &lt;/div&gt;
      &lt;div class="form-group"&gt;
        &lt;label&gt;Provider&lt;/label&gt;
        &lt;select id="provider"&gt;
          &lt;option value="openai"&gt;OpenAI&lt;/option&gt;
          &lt;option value="anthropic"&gt;Anthropic&lt;/option&gt;
          &lt;option value="ollama"&gt;Ollama&lt;/option&gt;
          &lt;option value="lmstudio"&gt;LM Studio&lt;/option&gt;
          &lt;option value="llamacpp"&gt;llama.cpp&lt;/option&gt;
          &lt;option value="gemini"&gt;Gemini&lt;/option&gt;
        &lt;/select&gt;
      &lt;/div&gt;
      &lt;div class="form-group"&gt;
        &lt;label&gt;Modèle&lt;/label&gt;
        &lt;input type="text" id="model" value="gpt-4o-mini"&gt;
      &lt;/div&gt;
      &lt;div class="form-group"&gt;
        &lt;label&gt;Clé API (laisser vide pour local)&lt;/label&gt;
        &lt;input type="password" id="apiKey" placeholder="sk-..."&gt;
      &lt;/div&gt;
      &lt;div class="form-group"&gt;
        &lt;label&gt;Base URL&lt;/label&gt;
        &lt;input type="text" id="baseUrl" value="https://api.openai.com/v1"&gt;
      &lt;/div&gt;
      &lt;div class="form-group"&gt;
        &lt;label&gt;Outils&lt;/label&gt;
        &lt;div class="checkbox-grid"&gt;
          &lt;label&gt;&lt;input type="checkbox" name="tools" value="calculator"&gt;&lt;span&gt;Calculatrice&lt;/span&gt;&lt;/label&gt;
          &lt;label&gt;&lt;input type="checkbox" name="tools" value="time"&gt;&lt;span&gt;Heure&lt;/span&gt;&lt;/label&gt;
          &lt;label&gt;&lt;input type="checkbox" name="tools" value="workspace"&gt;&lt;span&gt;Workspace&lt;/span&gt;&lt;/label&gt;
          &lt;label&gt;&lt;input type="checkbox" name="tools" value="computer_control"&gt;&lt;span&gt;Contrôle OS&lt;/span&gt;&lt;/label&gt;
          &lt;label&gt;&lt;input type="checkbox" name="tools" value="web_search"&gt;&lt;span&gt;Web Search&lt;/span&gt;&lt;/label&gt;
        &lt;/div&gt;
      &lt;/div&gt;
      &lt;div class="form-group"&gt;
        &lt;label&gt;Niveau de sécurité&lt;/label&gt;
        &lt;div class="radio-grid"&gt;
          &lt;label&gt;&lt;input type="radio" name="securityLevel" value="secNone"&gt;&lt;span&gt;Aucun&lt;/span&gt;&lt;/label&gt;
          &lt;label&gt;&lt;input type="radio" name="securityLevel" value="secStandard" checked&gt;&lt;span&gt;Standard&lt;/span&gt;&lt;/label&gt;
          &lt;label&gt;&lt;input type="radio" name="securityLevel" value="secCognitif"&gt;&lt;span&gt;Cognitif&lt;/span&gt;&lt;/label&gt;
          &lt;label&gt;&lt;input type="radio" name="securityLevel" value="secAlways"&gt;&lt;span&gt;Toujours HITL&lt;/span&gt;&lt;/label&gt;
        &lt;/div&gt;
      &lt;/div&gt;
      &lt;div class="form-group"&gt;
        &lt;label&gt;Config runtime autorisée&lt;/label&gt;
        &lt;div class="checkbox-grid"&gt;
          &lt;label&gt;&lt;input type="checkbox" name="runtime" value="security"&gt;&lt;span&gt;Sécurité&lt;/span&gt;&lt;/label&gt;
          &lt;label&gt;&lt;input type="checkbox" name="runtime" value="model"&gt;&lt;span&gt;Modèle&lt;/span&gt;&lt;/label&gt;
          &lt;label&gt;&lt;input type="checkbox" name="runtime" value="provider"&gt;&lt;span&gt;Provider&lt;/span&gt;&lt;/label&gt;
          &lt;label&gt;&lt;input type="checkbox" name="runtime" value="vision"&gt;&lt;span&gt;Vision&lt;/span&gt;&lt;/label&gt;
          &lt;label&gt;&lt;input type="checkbox" name="runtime" value="heartbeat"&gt;&lt;span&gt;Heartbeat&lt;/span&gt;&lt;/label&gt;
        &lt;/div&gt;
      &lt;/div&gt;
      &lt;div class="form-group"&gt;
        &lt;label&gt;Max Steps &lt;span id="maxStepsVal" class="range-value"&gt;10&lt;/span&gt;&lt;/label&gt;
        &lt;input type="range" id="maxSteps" min="1" max="50" value="10" oninput="document.getElementById('maxStepsVal').textContent=this.value"&gt;
      &lt;/div&gt;
      &lt;div class="form-group"&gt;
        &lt;label&gt;System Prompt&lt;/label&gt;
        &lt;textarea id="systemPrompt" placeholder="You are a helpful AI assistant."&gt;&lt;/textarea&gt;
      &lt;/div&gt;
      &lt;div class="form-group"&gt;
        &lt;label&gt;Options&lt;/label&gt;
        &lt;div class="checkbox-grid"&gt;
          &lt;label&gt;&lt;input type="checkbox" id="autoSave"&gt;&lt;span&gt;Auto-save mémoire&lt;/span&gt;&lt;/label&gt;
          &lt;label&gt;&lt;input type="checkbox" id="forceJson"&gt;&lt;span&gt;Force JSON&lt;/span&gt;&lt;/label&gt;
          &lt;label&gt;&lt;input type="checkbox" id="vision"&gt;&lt;span&gt;Vision&lt;/span&gt;&lt;/label&gt;
        &lt;/div&gt;
      &lt;/div&gt;
      &lt;div class="btn-row"&gt;
        &lt;button type="button" id="btn-create" class="btn btn-primary"&gt;🔨 Créer & Compiler&lt;/button&gt;
        &lt;button type="button" id="btn-delete" class="btn btn-danger"&gt;🗑 Supprimer&lt;/button&gt;
        &lt;button type="button" id="btn-clear" class="btn btn-secondary"&gt;Effacer&lt;/button&gt;
      &lt;/div&gt;
      &lt;div id="compile-status" class="status" style="margin-top:12px"&gt;ready&lt;/div&gt;
      &lt;pre id="compile-output" class="compile-output"&gt;&lt;/pre&gt;
    &lt;/form&gt;
  &lt;/div&gt;
  &lt;div class="preview-panel"&gt;
    &lt;h3&gt;👁️ Aperçu du code&lt;/h3&gt;
    &lt;pre id="preview-code" class="lang-nim"&gt;&lt;code&gt;import nimagent...&lt;/code&gt;&lt;/pre&gt;
  &lt;/div&gt;
&lt;/div&gt;
&lt;script src="/assets/builder.js"&gt;&lt;/script&gt;"""

proc controlPageHtml(): string =
  result = """&lt;div id="top-bar" class="top-bar"&gt;
  &lt;div class="metric"&gt;&lt;span class="label"&gt;Agents&lt;/span&gt;&lt;span class="value"&gt;0&lt;/span&gt;&lt;/div&gt;
  &lt;div class="metric"&gt;&lt;span class="label"&gt;Actifs&lt;/span&gt;&lt;span class="value active"&gt;0&lt;/span&gt;&lt;/div&gt;
  &lt;div class="metric"&gt;&lt;span class="label"&gt;Gateway&lt;/span&gt;&lt;span class="value success"&gt;ok&lt;/span&gt;&lt;/div&gt;
  &lt;div class="metric"&gt;&lt;span class="label"&gt;Utilisateurs&lt;/span&gt;&lt;span class="value"&gt;0&lt;/span&gt;&lt;/div&gt;
&lt;/div&gt;
&lt;div style="display:flex;gap:12px;margin-bottom:16px"&gt;
  &lt;button id="btn-refresh" class="btn btn-secondary"&gt;🔄 Refresh&lt;/button&gt;
  &lt;button id="btn-pause-refresh" class="btn btn-secondary"&gt;⏸ Pause&lt;/button&gt;
&lt;/div&gt;
&lt;div id="agent-grid" class="agent-grid"&gt;
  &lt;div class="empty-state"&gt;Aucun agent. &lt;a href="/builder"&gt;Aller à l'atelier&lt;/a&gt;&lt;/div&gt;
&lt;/div&gt;
&lt;script src="/assets/control.js"&gt;&lt;/script&gt;"""

proc logsPageHtml(): string =
  result = """&lt;h2&gt;📊 Logs temps réel&lt;/h2&gt;
&lt;div class="log-controls"&gt;
  &lt;label&gt;Agent: &lt;select id="agent-select"&gt;&lt;option value="all"&gt;Tous&lt;/option&gt;&lt;/select&gt;&lt;/label&gt;
  &lt;label&gt;Niveau: &lt;select id="level-select"&gt;
    &lt;option value="all"&gt;Tous&lt;/option&gt;
    &lt;option value="debug"&gt;Debug&lt;/option&gt;
    &lt;option value="info"&gt;Info&lt;/option&gt;
    &lt;option value="action"&gt;Action&lt;/option&gt;
    &lt;option value="agent"&gt;Agent&lt;/option&gt;
    &lt;option value="error"&gt;Error&lt;/option&gt;
  &lt;/select&gt;&lt;/label&gt;
  &lt;button id="btn-pause" class="btn btn-secondary"&gt;⏸ Pause&lt;/button&gt;
  &lt;button id="btn-clear" class="btn btn-secondary"&gt;🗑 Clear&lt;/button&gt;
  &lt;button id="btn-download" class="btn btn-secondary"&gt;📥 Download&lt;/button&gt;
&lt;/div&gt;
&lt;div id="log-feed" class="log-feed"&gt;
  &lt;div class="log-line raw"&gt;En attente de logs...&lt;/div&gt;
&lt;/div&gt;
&lt;script src="/assets/logs.js"&gt;&lt;/script&gt;"""

serve("0.0.0.0", 9777):

  # ── Public Wiki ──
  get "/wiki":
    let md = readFile(WIKI_ROOT & "/INDEX.md")
    htmlPage("Wiki Index", "&lt;h1&gt;Wiki nimagent&lt;/h1&gt;" & renderMarkdown(md))

  get "/wiki/entities/$id":
    let md = readWikiFile(id)
    htmlPage(id, renderMarkdown(md))

  get "/wiki/concepts/$id":
    let md = readWikiFile(id)
    htmlPage(id, renderMarkdown(md))

  get "/wiki/decisions/$id":
    let md = readWikiFile(id)
    htmlPage(id, renderMarkdown(md))

  get "/wiki/improvements":
    let md = readFile(WIKI_ROOT & "/concepts/improvements.md")
    htmlPage("Améliorations", renderMarkdown(md))

  # ── Static Assets ──
  get "/assets/style.css":
    if fileExists(ASSETS_DIR & "/style.css"):
      readFile(ASSETS_DIR & "/style.css")
    else:
      "/* style.css not found */"

  # ── Auth ──
  post "/auth/register":
    let reqBody = try: parseJson(core.body(req).get("")) except: newJObject()
    let username = reqBody.getOrDefault("username").getStr("")
    let password = reqBody.getOrDefault("password").getStr("")
    if username.len == 0 or password.len == 0:
      return $(%*{"status": "error", "message": "username and password required"})
    if siteDb.registerUser(username, password, "user"):
      return $(%*{"status": "ok", "username": username})
    else:
      return $(%*{"status": "error", "message": "username exists"})

  post "/auth/login":
    let reqBody = try: parseJson(core.body(req).get("")) except: newJObject()
    let username = reqBody.getOrDefault("username").getStr("")
    let password = reqBody.getOrDefault("password").getStr("")
    let (ok, user) = siteDb.verifyUser(username, password)
    if not ok:
      return $(%*{"status": "error", "message": "invalid credentials"})
    let token = siteDb.makeAndStoreToken(user)
    return $(%*{"status": "ok", "token": token, "role": user.role})

  get "/auth/me":
    let (ok, user, msg) = requireAuth(headers)
    if not ok:
      return $(%*{"status": "error", "message": msg})
    return $(%*{"status": "ok", "username": user.username, "role": user.role})

  # ── Agent Builder (Rich UI) ──
  get "/builder":
    return htmlPage("Atelier Agent", builderPageHtml())

  get "/builder/new":
    return htmlPage("Atelier Agent", builderPageHtml())
  get "/builder/new":
    var html = "&lt;h1&gt;🔧 Atelier Agent&lt;/h1&gt;"
    html.add("&lt;p&gt;Créez et configurez vos agents compilés.&lt;/p&gt;")
    html.add("&lt;h2&gt;Agents configurés&lt;/h2&gt;")
    let agents = siteDb.listAgentsDb()
    if agents.len == 0:
      html.add("&lt;p&gt;Aucun agent. &lt;a href='/builder/new'&gt;Créer un agent&lt;/a&gt;&lt;/p&gt;")
    else:
      html.add("&lt;ul&gt;")
      for a in agents:
        html.add("&lt;li&gt;" & a["name"].getStr() & " (" & a["provider"].getStr() & ") — " & a["status"].getStr() & "&lt;/li&gt;")
      html.add("&lt;/ul&gt;")
    htmlPage("Atelier", html)

  get "/builder/new":
    var html = """&lt;h1&gt;Nouvel Agent&lt;/h1&gt;
    &lt;form method="post" action="/builder/create"&gt;
      &lt;label&gt;Nom: &lt;input name="name" required&gt;&lt;/label&gt;&lt;br&gt;
      &lt;label&gt;Provider:
        &lt;select name="provider"&gt;
          &lt;option value="openai"&gt;OpenAI&lt;/option&gt;
          &lt;option value="ollama"&gt;Ollama&lt;/option&gt;
          &lt;option value="lmstudio"&gt;LM Studio&lt;/option&gt;
          &lt;option value="anthropic"&gt;Anthropic&lt;/option&gt;
        &lt;/select&gt;
      &lt;/label&gt;&lt;br&gt;
      &lt;label&gt;Modèle: &lt;input name="model" value="gpt-4o-mini"&gt;&lt;/label&gt;&lt;br&gt;
      &lt;label&gt;Security:
        &lt;select name="securityLevel"&gt;
          &lt;option value="secStandard"&gt;Standard&lt;/option&gt;
          &lt;option value="secNone"&gt;None&lt;/option&gt;
          &lt;option value="secCognitif"&gt;Cognitif&lt;/option&gt;
          &lt;option value="secAlways"&gt;Always&lt;/option&gt;
        &lt;/select&gt;
      &lt;/label&gt;&lt;br&gt;
      &lt;label&gt;System Prompt: &lt;textarea name="systemPrompt"&gt;&lt;/textarea&gt;&lt;/label&gt;&lt;br&gt;
      &lt;label&gt;Max Steps: &lt;input name="maxSteps" type="number" value="10"&gt;&lt;/label&gt;&lt;br&gt;
      &lt;button type="submit"&gt;Créer & Compiler&lt;/button&gt;
    &lt;/form&gt;"""
    htmlPage("Nouvel Agent", html)

  get "/builder/agents":
    let reqBody = try: parseJson(core.body(req).get("")) except: newJObject()
    let name = reqBody.getOrDefault("name").getStr("")
    if name.len == 0:
      return $(%*{"status": "error", "message": "name required"})
    let bp = %*{
      "name": name,
      "provider": reqBody.getOrDefault("provider").getStr("openai"),
      "model": reqBody.getOrDefault("model").getStr("gpt-4o-mini"),
      "securityLevel": reqBody.getOrDefault("securityLevel").getStr("secStandard"),
      "systemPrompt": reqBody.getOrDefault("systemPrompt").getStr(""),
      "maxSteps": reqBody.getOrDefault("maxSteps").getInt(10)
    }
    let src = generateFromJson(bp)
    let srcPath = AGENT_BUILDER_DIR & "/agents/" & name & ".nim"
    let binPath = AGENT_BUILDER_DIR & "/agents/" & name
    if not dirExists(AGENT_BUILDER_DIR & "/agents"):
      createDir(AGENT_BUILDER_DIR & "/agents")
    writeFile(srcPath, src)
    # Compile the agent
    let compileCmd = "nim c -o:" & binPath & " " & srcPath
    let (compileOut, compileCode) = gorgeEx(compileCmd)
    let status = if compileCode == 0: "compiled" else: "compile_error"
    discard siteDb.createAgentDb(name, bp["provider"].getStr(), bp["model"].getStr(),
      bp["securityLevel"].getStr(), $bp, binPath)
    discard siteDb.updateAgentDb(name, bp["provider"].getStr(), bp["model"].getStr(),
      bp["securityLevel"].getStr(), $bp, binPath, status)
    return $(%*{"status": status, "name": name, "source": srcPath, "binary": binPath,
      "compileOutput": compileOut})

  get "/builder/agents":
    let agents = siteDb.listAgentsDb()
    return $(agents)

  post "/builder/create":
    let reqBody = try: parseJson(core.body(req).get("")) except: newJObject()
    let name = reqBody.getOrDefault("name").getStr("")
    if name.len == 0:
      return $(%*{"status": "error", "message": "name required"})
    let agent = siteDb.getAgentDb(name)
    if agent.kind == JNull:
      return $(%*{"status": "error", "message": "agent not found"})
    let binPath = agent["binaryPath"].getStr("")
    let srcPath = binPath & ".nim"
    if fileExists(binPath): removeFile(binPath)
    if fileExists(srcPath): removeFile(srcPath)
    discard siteDb.deleteAgentDb(name)
  get "/control":
    return htmlPage("Centre de Contrôle", controlPageHtml())

  post "/control/start/$agent":
    let a = siteDb.getAgentDb(agent)
    if a.kind == JNull:
      return $(%*{"status": "error", "message": "agent not found"})
    let binPath = a["binaryPath"].getStr("")
    if not fileExists(binPath):
      return $(%*{"status": "error", "message": "binary not found"})
    discard siteDb.updateAgentDb(agent, a["provider"].getStr(), a["model"].getStr(),
      a["securityLevel"].getStr(), a["configJson"].getStr(), binPath, "running")
    # Note: actual process spawn would use osproc
    return $(%*{"status": "ok", "agent": agent, "action": "started"})

  post "/control/stop/$agent":
    let a = siteDb.getAgentDb(agent)
    if a.kind == JNull:
      return $(%*{"status": "error", "message": "agent not found"})
    let binPath = a["binaryPath"].getStr("")
    discard siteDb.updateAgentDb(agent, a["provider"].getStr(), a["model"].getStr(),
      a["securityLevel"].getStr(), a["configJson"].getStr(), binPath, "stopped")
    return $(%*{"status": "ok", "agent": agent, "action": "stopped"})

  get "/control/agents":
    return $(siteDb.listAgentsDb())

  get "/control/health":
    let gwStatus = try:
      let client = newAsyncHttpClient()
      let resp = waitFor client.get(GATEWAY_URL & "/api/health")
      client.close()
      if resp.code == Http200: "ok" else: "degraded"
    except: "unreachable"
    return $(%*{"site": "ok", "gateway": gwStatus, "agents": siteDb.listAgentsDb().len})

  get "/control/metrics":
    return $(%*{"agents_total": siteDb.listAgentsDb().len, "users": siteDb.countUsers()})

  # ── Logs Viewer ──
  get "/logs":
    return htmlPage("Logs temps réel", logsPageHtml())
  get "/logs/stream":
    let watcher = newLogWatcher("logs")
    var entries = watcher.scanAllLogs()
    if entries.len == 0:
      return "data: {{\"ping\":true}}\n\n"
    var sse = ""
    for e in entries:
      sse.add("data: " & $e & "\n\n")
    return sse

  get "/logs/agents":
    var files: seq[string] = @[]
    if dirExists("logs"):
      for kind, path in walkDir("logs"):
        if kind == pcFile and path.endsWith(".log"):
          files.add(splitFile(path).name)
    return $(%*{"logs": files})

  get "/logs/$agent":
    let logPath = "logs/" & agent & ".log"
    if fileExists(logPath):
      return readFile(logPath)
    else:
      return "# No logs for " & agent

  # ── API Proxy (protected by Bearer) ──
  post "/api/agent/chat":
    let (ok, user, msg) = requireAuth(headers)
    if not ok:
      return $(%*{"status": "error", "message": msg})
    let reqBody = core.body(req)
    try:
      let client = newAsyncHttpClient()
      let resp = waitFor client.post(GATEWAY_URL & "/agent/chat", $reqBody)
      let respBody = waitFor httpclient.body(resp)
      client.close()
      return respBody
    except:
      return $(%*{"status": "error", "message": "gateway unreachable"})

  post "/api/agent/run":
    let (ok, user, msg) = requireAuth(headers)
    if not ok:
      return $(%*{"status": "error", "message": msg})
    let reqBody = core.body(req)
    try:
      let client = newAsyncHttpClient()
      let resp = waitFor client.post(GATEWAY_URL & "/agent/run", $reqBody)
      let respBody = waitFor httpclient.body(resp)
      client.close()
      return respBody
    except:
      return $(%*{"status": "error", "message": "gateway unreachable"})

  get "/api/admin/stats":
    let (ok, user, msg) = requireAuth(headers)
    if not ok or user.role != "admin":
      return $(%*{"status": "error", "message": "admin only"})
    return $(%*{
      "users": siteDb.countUsers(),
      "agents": siteDb.listAgentsDb().len,
      "uptime": epochTime()
    })

  get "/api/health":
    return $(%*{"status": "ok", "service": "semantic-pointer", "version": "0.2.0"})

  # ── Home redirect ──
  get "/":
    "&lt;script&gt;window.location='/wiki';&lt;/script&gt;"
