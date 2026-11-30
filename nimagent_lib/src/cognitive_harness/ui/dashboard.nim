## Unified Dashboard - Internal HTTP Cockpit + Swarm Status
## ============================================================================
## Base: cognitive_harness/dashboard.nim (HTML cockpit + /api/status)
## + Pro: /api/stats, /api/learning, /api/history
## + Network: swarm mode (statusProvider), port fallback, chronos compat
## 3 Modes: html (cockpit UI), api (JSON endpoints), swarm (generic statusFn)
## ============================================================================

import std/[json, strutils]
import ../../utils/async_compat
import ../../utils/json_compat

when not defined(useChronos):
  import std/[asynchttpserver, times]
  import ../cognitive_cycle
  import ../m5_continuous

  const DASHBOARD_HTML = """<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <title>Scaphandre Cockpit</title>
  <style>
    * { margin: 0; padding: 0; box-sizing: border-box; }
    body { font-family: 'Segoe UI', sans-serif; background: linear-gradient(135deg, #0a0e17 0%, #1a1e2e 100%); color: #e0e0e0; min-height: 100vh; padding: 20px; }
    .container { max-width: 800px; margin: 0 auto; }
    h1 { text-align: center; color: #64ffda; margin-bottom: 30px; text-shadow: 0 0 20px rgba(100, 255, 218, 0.3); }
    .card { background: rgba(255,255,255,0.05); backdrop-filter: blur(10px); border: 1px solid rgba(100, 255, 218, 0.2); border-radius: 16px; padding: 20px; margin-bottom: 16px; }
    .var-row { display: flex; align-items: center; margin: 8px 0; }
    .var-label { width: 140px; font-weight: 600; color: #82aaff; }
    .var-bar { flex: 1; height: 24px; background: rgba(255,255,255,0.1); border-radius: 12px; overflow: hidden; position: relative; }
    .var-fill { height: 100%; border-radius: 12px; transition: width 0.5s ease; }
    .var-value { width: 60px; text-align: right; font-family: monospace; }
    .v1 .var-fill { background: linear-gradient(90deg, #00c853, #64ffda); }
    .v2 .var-fill { background: linear-gradient(90deg, #ffd740, #ff9100); }
    .v3 .var-fill { background: linear-gradient(90deg, #ff5252, #d50000); }
    .v4 .var-fill { background: linear-gradient(90deg, #e040fb, #aa00ff); }
    .meta { display: flex; gap: 16px; flex-wrap: wrap; }
    .meta-item { background: rgba(100,255,218,0.1); padding: 12px 20px; border-radius: 8px; text-align: center; }
    .meta-value { font-size: 1.5em; font-weight: bold; color: #64ffda; }
    .meta-label { font-size: 0.8em; color: #82aaff; }
  </style>
</head>
<body>
  <div class="container">
    <h1>🤿 Scaphandre Cockpit</h1>
    <div class="card">
      <h2 style="color:#64ffda;margin-bottom:16px;">Cognitive Variables</h2>
      <div id="vars"></div>
    </div>
    <div class="card">
      <h2 style="color:#64ffda;margin-bottom:16px;">State</h2>
      <div class="meta" id="meta"></div>
    </div>
  </div>
  <script>
    async function refresh() {
      try {
        const r = await fetch('/api/status');
        const d = await r.json();
        const vars = d.variables || {};
        const varsDiv = document.getElementById('vars');
        varsDiv.innerHTML = '';
        const entries = [
          ['V1 Precision', vars.v1_precision || 0, 'v1'],
          ['V2 Arousal', vars.v2_arousal || 0, 'v2'],
          ['V3 Fatigue', vars.v3_fatigue || 0, 'v3'],
          ['V4 Stress', vars.v4_stress || 0, 'v4'],
        ];
        for (const [label, val, cls] of entries) {
          const pct = (val * 100).toFixed(1);
          varsDiv.innerHTML += `<div class="var-row ${cls}"><span class="var-label">${label}</span><div class="var-bar"><div class="var-fill" style="width:${pct}%"></div></div><span class="var-value">${pct}%</span></div>`;
        }
        const metaDiv = document.getElementById('meta');
        metaDiv.innerHTML = `
          <div class="meta-item"><div class="meta-value">${d.mode || '?'}</div><div class="meta-label">Mode</div></div>
          <div class="meta-item"><div class="meta-value">${d.cycle_count || 0}</div><div class="meta-label">Cycles</div></div>
          <div class="meta-item"><div class="meta-value">${d.remaining_cycles || 0}</div><div class="meta-label">Remaining</div></div>`;
      } catch(e) { console.error(e); }
    }
    setInterval(refresh, 2000);
    refresh();
  </script>
</body>
</html>"""

  type
    SwarmMessage* = object
      sender*: string
      payload*: JsonNode
      timestamp*: float

  # ============================================================================
  # Harness Mode (HTML cockpit + API endpoints)
  # ============================================================================

  proc startDashboardServer*(h: ptr HarnessOrchestrator,
                             initialPort: int = 8090) {.async.} =
    ## Dashboard with HTML cockpit and JSON API endpoints.
    ## Scans ports 8080–8089 for a free port.
    var server = newAsyncHttpServer()
    var port = initialPort

    proc handler(req: Request) {.async.} =
      case req.url.path:
      of "/":
        await req.respond(Http200, DASHBOARD_HTML,
          newHttpHeaders([("Content-Type", "text/html; charset=utf-8")]))
      of "/api/status":
        let status = %*{
          "variables": {
            "v1_precision": h[].current_vars.v1_precision,
            "v2_arousal": h[].current_vars.v2_arousal,
            "v3_fatigue": h[].current_vars.v3_fatigue_level,
            "v4_stress": h[].current_vars.v4_stress_level,
            "v5_urgency": h[].current_vars.v5_urgency
          },
          "mode": h[].m7_meta.current_mode,
          "cycle_count": h[].cycle_count,
          "max_cycles": h[].max_cycles,
          "remaining_cycles": h[].max_cycles - h[].cycle_count
        }
        await req.respond(Http200, $status,
          newHttpHeaders([("Content-Type", "application/json")]))
      of "/api/stats":
        await req.respond(Http200, $h[].getCycleStats(),
          newHttpHeaders([("Content-Type", "application/json")]))
      of "/api/learning":
        await req.respond(Http200, $h[].m5_learning.getLearningStats(),
          newHttpHeaders([("Content-Type", "application/json")]))
      of "/api/history":
        var hist = %*[]
        let st = max(0, h[].cycle_history.len - 100)
        for i in st..<h[].cycle_history.len:
          let c = h[].cycle_history[i]
          hist.add(%*{
            "cycle": c.cycle_num,
            "pe": c.prediction_error,
            "stability": c.latent_state.stability,
            "duration": c.duration
          })
        await req.respond(Http200, $hist,
          newHttpHeaders([("Content-Type", "application/json")]))
      else:
        await req.respond(Http404, "Not found")

    for attempt in 0..9:
      try:
        let testSock = newSocket()
        testSock.setSockOpt(OptReuseAddr, true)
        testSock.bindAddr(Port(port + attempt))
        testSock.close()
        
        echo "[DASHBOARD] Active on http://localhost:" & $(port + attempt)
        asyncCheck server.serve(Port(port + attempt), handler)
        return
      except:
        echo "[DASHBOARD] Port " & $(port + attempt) & " occupied..."

    echo "[DASHBOARD] Unable to start (ports " & $port & "-" & $(port+9) & " occupied)"

  # ============================================================================
  # Swarm Mode (generic JSON status, no HTML)
  # ============================================================================

  type
    DashboardHandler* = ref object
      statusFn*: proc(): JsonNode {.gcsafe.}
      requestCount*: int

  proc newDashboardHandler*(statusFn: proc(): JsonNode {.gcsafe.}): DashboardHandler =
    DashboardHandler(statusFn: statusFn, requestCount: 0)

  proc handleRequest*(ctx: DashboardHandler, req: Request) {.async.} =
    ctx.requestCount += 1
    case req.url.path:
    of "/", "/status":
      let s = ctx.statusFn()
      await req.respond(Http200, $s,
        newHttpHeaders([("Content-Type", "application/json")]))
    of "/health":
      await req.respond(Http200, """{"status":"ok"}""",
        newHttpHeaders([("Content-Type", "application/json")]))
    else:
      await req.respond(Http404, "Not found")

  proc startDashboardServer*(statusProvider: proc(): JsonNode {.gcsafe.},
                             initialPort: int = 8080) {.async.} =
    ## Swarm/generic dashboard with port scanning.
    let ctx = newDashboardHandler(statusProvider)
    var server = newAsyncHttpServer()

    proc handler(req: Request) {.async.} =
      await ctx.handleRequest(req)

    for attempt in 0..9:
      let p = initialPort + attempt
      try:
        let testSock = newSocket()
        testSock.setSockOpt(OptReuseAddr, true)
        testSock.bindAddr(Port(p))
        testSock.close()

        echo "[DASHBOARD] Active on http://localhost:" & $p
        asyncCheck server.serve(Port(p), handler)
        return
      except:
        echo "[DASHBOARD] Port " & $p & " occupied..."

else:
  import ../utils/json_compat

  type
    SwarmMessage* = object
      sender*: string
      payload*: JsonNode
      timestamp*: float

  proc startDashboardServer*(statusProvider: proc(): JsonNode {.gcsafe.},
                             initialPort: int = 8080) {.async.} =
    echo "[DASHBOARD] Chronos mode — HTTP server not implemented"
    echo "[DASHBOARD] Chronos streaming model requires specific adapter"
    await sleepAsync(1000.milliseconds)
