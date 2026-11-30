##
## Dashboard Pro - Extended Monitoring
##
## 1/CONTRÔLE: Étend le dashboard basique avec graphiques temps réel
## 2/FONCTION: Visualisation avancée, export métriques, historique graphique
## 3/IMPACT: Monitoring production-grade du Scaphandre
## 4/INTERDÉPENDANCE: orchestrator, m5_learning (pour stats)
## 5/AUDITABLE: Toutes les données sont en lecture seule
##
## NOTE: Ce module est optionnel — le dashboard basique suffit pour le dev.
## Activez-le uniquement si vous avez besoin de graphiques avancés.
##

import std/[asynchttpserver, json, strutils, times]
import ../../utils/async_compat
import ../orchestrator
import ../m5_continuous

proc startDashboardProServer*(h: HarnessOrchestrator,
    port: int = 8085) {.async.} =
  ## Dashboard avancé avec historique des cycles et graphiques
  var server = newAsyncHttpServer()

  proc handler(req: Request) {.async.} =
    case req.url.path:
    of "/api/stats":
      await req.respond(Http200, $h.getCycleStats(),
        newHttpHeaders([("Content-Type", "application/json")]))
    of "/api/learning":
      await req.respond(Http200, $h.m5_learning.getLearningStats(),
        newHttpHeaders([("Content-Type", "application/json")]))
    of "/api/history":
      var history = newJArray()
      let start = max(0, h.cycle_history.len - 100)
      for i in start..<h.cycle_history.len:
        let c = h.cycle_history[i]
        history.add(%*{
          "cycle": c.cycle_num,
          "pe": c.prediction_error,
          "stability": c.latent_state.stability,
          "duration": c.duration
        })
      await req.respond(Http200, $history,
        newHttpHeaders([("Content-Type", "application/json")]))
    else:
      await req.respond(Http404, "Not found")

  try:
    server.listen(Port(port))
    echo "[COCKPIT-PRO] Dashboard Pro sur http://localhost:" & $port
    asyncCheck server.serve(Port(port), handler)
  except:
    echo "[COCKPIT-PRO] Port " & $port & " indisponible"
