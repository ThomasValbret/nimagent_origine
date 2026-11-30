# Chapter 56 – Harness Dashboard : Cockpit HTTP intégré

## 🎓 Guide du débutant

Le **Harness Dashboard** est un **cockpit web** embarqué dans l'agent. Il affiche en temps réel les variables cognitives V1–V5 dans un navigateur.

```
┌─────────────────────────────────────┐
│         🤿 Scaphandre Cockpit        │
├─────────────────────────────────────┤
│ V1 Précision   [███████░░░] 72.3%  │
│ V2 Éveil       [████████░░] 81.0%  │
│ V3 Fatigue     [███░░░░░░░] 31.2%  │
│ V4 Stress      [░░░░░░░░░░]  5.0%  │
├─────────────────────────────────────┤
│ Mode: EXPLORER   Cycles: 42/100   │
└─────────────────────────────────────┘
```

### 56.1. Pourquoi un dashboard intégré ?

- **Zero-config** : Pas besoin d'installer Grafana ou Prometheus
- **Lecture seule** : Aucun risque de modifier l'agent par erreur
- **Port auto-détecté** : Si le port 8080 est occupé, essaie 8081, 8082, etc.

### 56.2. Démarrage rapide

```nim
import nimagent/harness/orchestrator
import nimagent/harness/dashboard

let harness = initHarnessOrchestrator()
await startDashboardServer(harness, initialPort = 8080)
```

Ouvrez `http://localhost:8080` dans votre navigateur.

### 56.3. Mise à jour en temps réel

Le cockpit se rafraîchit automatiquement toutes les **2 secondes** (`setInterval(refresh, 2000)`). Les barres de progression sont animées avec une transition CSS de 0.5 seconde.

---

## 🔧 Guide du développeur

### Endpoints

| Endpoint | Format | Description |
|---|---|---|
| `/` | HTML | Interface graphique complète |
| `/api/status` | JSON | État brut du harness |

### Réponse JSON (`/api/status`)

```nim
%*{
  "variables": {
    "v1_precision": 0.723,
    "v2_arousal": 0.81,
    "v3_fatigue": 0.312,
    "v4_stress": 0.05,
    "v5_urgency": 0.0
  },
  "mode": "EXPLORER",
  "cycle_count": 42,
  "max_cycles": 100,
  "remaining_cycles": 58
}
```

### Ports successifs

```nim
for attempt in 0..9:
  try:
    server.listen(Port(port + attempt))
    asyncCheck server.serve(Port(port + attempt), handler)
    return
  except:
    echo "Port ", (port + attempt), " occupé, essai suivant..."
```

Si 8080 est occupé, le serveur essaie 8081, 8082, ... jusqu'à 8089. C'est utile quand plusieurs agents tournent sur la même machine.

---

## 🔬 Expert Corner

### Implémentation interne (`src/harness/dashboard.nim`)

#### HTML embarqué (lignes 12–75)

```nim
const DASHBOARD_HTML = """<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="utf-8">
  <title>Scaphandre Cockpit</title>
  <style>
    body {
      font-family: 'Segoe UI', sans-serif;
      background: linear-gradient(135deg, #0a0e17 0%, #1a1e2e 100%);
      color: #e0e0e0;
    }
    /* ... */
  </style>
</head>
<body>
  <div class="container">
    <h1>🤿 Scaphandre Cockpit</h1>
    <div class="card"><div id="vars"></div></div>
    <div class="card"><div class="meta" id="meta"></div></div>
  </div>
  <script>
    async function refresh() {
      const r = await fetch('/api/status');
      const d = await r.json();
      /* ... affichage des barres ... */
    }
    setInterval(refresh, 2000);
  </script>
</body>
</html>"""
```

**Pourquoi le HTML est dans une `const` ?** Cela évite de lire un fichier externe à l'exécution. Le dashboard est entièrement self-contained dans le binaire. Aucune dépendance sur un dossier `static`.

#### Détection de port (`startDashboardServer`, ligne 95)

```nim
proc startDashboardServer*(h: HarnessOrchestrator,
    initialPort: int = 8080) {.async.} =
  var port = initialPort
  for attempt in 0..9:
    try:
      server.listen(Port(port + attempt))
      echo "[COCKPIT] http://localhost:", $(port + attempt)
      asyncCheck server.serve(Port(port + attempt), handler)
      return
    except:
      echo "[COCKPIT] Port ", $(port + attempt), " occupé"
  echo "[COCKPIT] Impossible de démarrer (ports 8080-8089 occupés)"
```

**Zero-config** : L'opérateur n'a pas besoin de configurer un port. L'agent trouve automatiquement un port libre dans la plage 8080–8089.

#### Handler (lignes 77–93)

```nim
proc handler(req: Request) {.async.} =
  case req.url.path:
  of "/":
    await req.respond(Http200, DASHBOARD_HTML,
      newHttpHeaders([("Content-Type", "text/html; charset=utf-8")]))
  of "/api/status":
    let status = %*{
      "variables": {
        "v1_precision": h.current_vars.v1_precision,
        "v2_arousal": h.current_vars.v2_arousal,
        ...
      },
      "mode": h.m7_meta.current_mode,
      "cycle_count": h.cycle_count,
      "remaining_cycles": h.max_cycles - h.cycle_count
    }
    await req.respond(Http200, $status,
      newHttpHeaders([("Content-Type", "application/json")]))
  else:
    await req.respond(Http404, "Not found")
```

**Lecture seule** : Le handler n'a qu'une référence en lecture sur `h` (le `HarnessOrchestrator`). Aucun endpoint ne modifie l'état. C'est une garantie de sécurité : même si le port est exposé sur le réseau, un attaquant ne peut pas perturber l'agent.

### Idées d'amélioration (non implémentées)

1. **Graphiques temporels** : Ajouter un endpoint `/api/history` qui retourne les 100 dernières valeurs de V1–V5, et un graphique SVG généré côté client avec `<canvas>`.
2. **Alertes colorées** : Si V3 > 0.9, le fond de la barre fatigue devient rouge et clignote (`animation: pulse 1s infinite`).
3. **Contrôle à distance** : Ajouter un endpoint POST `/api/mode` qui autorise l'opérateur à changer le mode M7 (ex: passer de EXPLORER à CONSERVE) via le cockpit.
4. **Multi-agent** : Afficher les statuts de tous les agents swarm sur une même page, avec une topologie réseau en SVG.
5. **Export CSV** : Bouton "Télécharger" qui exporte l'historique des cycles au format CSV pour analyse dans Excel/R.

---

*Voir aussi : Chapitre 38 (Dashboard HTTP), Chapitre 36 (Harness), Chapitre 39 (Active Inference).*
---

*Voir aussi : Chapitre 36 (Harness), Chapitre 38 (Dashboard), Chapitre 57 (Sécurité).*
