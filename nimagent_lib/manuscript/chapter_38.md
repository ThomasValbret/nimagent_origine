# Chapter 38 – Dashboard and Real-Time Telemetry

## 🎓 Guide du débutant

Lorsque vous déployez un agent en production, vous ne pouvez pas simplement le lancer et espérer qu'il fonctionne. Vous devez **voir** ce qu'il fait en temps réel. Le dashboard nimagent répond à ce besoin.

### 33.1. Qu'est-ce qu'un dashboard d'agent ?

Imaginez le cockpit d'un avion : vitesses, altitudes, état des moteurs. Le dashboard d'agent est identique : il affiche les métriques vitales de votre agent en direct.

| Métrique | Description | Utilité |
|---|---|---|
| **Tokens/s** | Vitesse de génération du LLM | Diagnostique de latence |
| **Step count** | Nombre d'étapes ReAct | Détection de boucles infinies |
| **Tool calls** | Quels outils sont utilisés | Audit de sécurité |
| **Memory usage** | Taille du contexte | Prévention de dépassement |
| **Error rate** | Fréquence des erreurs | Qualité de service |

### 33.2. Architecture du dashboard

```
┌─────────────────────────────────────────────┐
│           Agent nimagent (Nim)              │
│  ┌─────────┐    ┌─────────┐   ┌────────┐ │
│  │  run()  │───▶│  trace  │──▶│ HTTP   │ │
│  │  chat() │    │  hooks  │   │ stream │ │
│  └─────────┘    └─────────┘   └────────┘ │
└─────────────────────────────────────────────┘
              │ WebSocket/SSE │
              ▼               ▼
┌─────────────────────────────────────────────┐
│           Dashboard (HTML/JS)                 │
│  ┌─────────┐ ┌─────────┐ ┌─────────────┐ │
│  │ Grafana │ │ Custom  │ │ Terminal    │ │
│  │ graphs  │ │ React   │ │ TUI         │ │
│  └─────────┘ └─────────┘ └─────────────┘ │
└─────────────────────────────────────────────┘
```

### 33.3. Implémentation minimale

```nim
import nimagent
import nimagent/network/dashboard

proc main() {.async.} =
  let provider = newOllamaProvider()
  let agent = newAgent("MonAgent", provider)
  
  # Activer le streaming de métriques
  agent.config.enableTracing = true
  
  # Lancer le dashboard web intégré
  let dashboard = newDashboard(port = 8080)
  await dashboard.start(agent)
  
  # L'agent est visible sur http://localhost:8080
  let reponse = await agent.run("Tâche complexe...")
  echo reponse

waitFor main()
```

### 33.4. Grafana Integration

Pour une visualisation professionnelle, exporter les métriques au format **Prometheus** :

```nim
proc exportPrometheus(agent: Agent): string =
  result = ""
  result.add "# HELP nethunter_tokens_total Total tokens generated\n"
  result.add "# TYPE nethunter_tokens_total counter\n"
  result.add "nethunter_tokens_total " & $agent.metrics.totalTokens & "\n"
  result.add "# HELP nethunter_steps_total Total ReAct steps\n"
  result.add "nethunter_steps_total " & $agent.metrics.totalSteps & "\n"
```

Puis configurez Grafana avec **Prometheus** comme source de données et créez un dashboard avec ces métriques.

---

## 💻 Référence API

### Types

| Type | Champs | Description |
|---|---|---|
| `Dashboard` | `port: int`, `agents: seq[Agent]` | Serveur web de monitoring |
| `Metrics` | `totalTokens`, `totalSteps`, `errors` | Métriques cumulatives |

### Procédures

```nim
proc newDashboard*(port: int = 8080): Dashboard
  ## Crée un nouveau dashboard web.

proc start*(dashboard: Dashboard; agent: Agent): Future[void] {.async.}
  ## Démarre le serveur web et connecte un agent.

proc exportPrometheus*(agent: Agent): string
  ## Exporte les métriques au format Prometheus.
```

---

## 🔬 Expert Corner — Deep Dive

### Implémentation interne — Dashboard HTTP (`src/network/dashboard.nim`)

#### Serveur léger pour monitoring (`src/network/dashboard.nim`, lignes 18–60)

```nim
when not defined(useChronos):
  import std/asynchttpserver

  type
    DashboardHandler = ref object
      statusFn: proc(): JsonNode {.gcsafe.}
      requestCount: int

  proc newDashboardHandler(statusFn: proc(): JsonNode {.gcsafe.}): DashboardHandler =
    DashboardHandler(statusFn: statusFn, requestCount: 0)

  proc handleRequest(ctx: DashboardHandler, req: Request) {.async.} =
    ctx.requestCount += 1
    case req.url.path:
    of "/", "/status":
      let status = ctx.statusFn()
      await req.respond(Http200, $status,
        newHttpHeaders([("Content-Type", "application/json")]))
    of "/health":
      await req.respond(Http200, """{"status":"ok"}""")  & "",
        newHttpHeaders([("Content-Type", "application/json")]))
    else:
      await req.respond(Http404, "Not found")
```

**Design : handler stateful avec contexte**  
Le `DashboardHandler` est un objet mutable (`ref object`) qui maintient le compteur `requestCount`. Le `statusFn` est un callback qui retourne dynamiquement le statut JSON de l'agent — chaque requête `/status` appelle la fonction pour avoir les données en temps réel.

#### Binding de port dynamique (lignes 62–76)

```nim
proc startDashboardServer*(statusProvider: proc(): JsonNode {.gcsafe.},
                             initialPort: int = 8080) {.async.} =
    let ctx = newDashboardHandler(statusProvider)
    var server = newAsyncHttpServer()

    proc handler(req: Request) {.async, gcsafe.} =
      await ctx.handleRequest(req)

    for attempt in 0..9:            # Essaie 10 ports consécutifs
      let port = initialPort + attempt
      try:
        server.listen(Port(port))
        echo "[DASHBOARD] Actif sur http://localhost:" & $port
        asyncCheck server.serve(Port(port), handler)
        return
      except:
        echo "[DASHBOARD] Port " & $port & " occupé..."
```

**Pourquoi un fallback de ports ?**  
En développement local, plusieurs agents peuvent être lancés simultanément. Si le port 8080 est occupé par le premier agent, le deuxième essaie 8081, etc. Cela évite les erreurs de binding qui arrêteraient l'agent.

#### Mode Chronos

```nim
else:  # defined(useChronos)
  proc startDashboardServer*(...) {.async.} =
    ## Placeholder pour Chronos
```

L'implémentation Chronos est un **placeholder** — le serveur ne démarre pas. C'est un gap à combler si vous utilisez Chronos (moteur async plus rapide). La raison technique : `asynchttpserver` est le serveur HTTP de `asyncdispatch`, incompatible avec `chronos`.

### Idées d'amélioration (non implémentées)

- **Endpoint Prometheus** : Ajouter `/metrics` qui exporte dans le format Prometheus (`nagent_steps_total`, `nagent_tokens_total`, etc.), directement scrapable par Grafana.
- **SSE temps réel** : Transformer `/status` en Server-Sent Events pour pousser les updates automatiquement au lieu d'attendre les requêtes GET.
- **Auth token** : Ajouter une vérification `Authorization: Bearer ...` sur tous les endpoints pour sécuriser le dashboard.
- **TLS auto-signé** : Générer un certificat auto-signé au démarrage pour du HTTPS local.


---

*Voir aussi : Chapitre 33 (Skills), Chapitre 34 (Tracing), Chapitre 36 (Harness).*
