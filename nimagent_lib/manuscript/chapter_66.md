# Chapter 66 – Déploiement et production

## 🎓 Guide du débutant

Votre agent fonctionne en local. Comment le mettre en production ?

---

## Compilation optimisée

### Flags de compilation recommandés

```bash
# Développement (compilation rapide)
nim c -o:bin/agent src/main.nim

# Production (optimisations activées)
nim c -d:release -d:danger -o:bin/agent src/main.nim
```

| Flag | Effet |
|---|---|
| `-d:release` | Optimisations du compilateur, pas de vérifications runtime |
| `-d:danger` | Supprime toutes les vérifications de sécurité (bounds checks, nil checks) — utilisez avec précaution |
| `-d:useChronos` | Utilise Chronos au lieu d'asyncdispatch |
| `-d:useJsony` | Utilise jsony au lieu de std/json |

> ⚠️ `-d:danger` accélère mais supprime les vérifications de sécurité. Testez d'abord avec `-d:release` seul.

---

## Docker

### Dockerfile minimal

```dockerfile
FROM nimlang/nim:2.0.0-alpine AS builder

WORKDIR /app
COPY . .
RUN nimble install -y
RUN nim c -d:release -o:bin/agent src/main.nim

FROM alpine:latest
RUN apk add --no-cache libssl3
COPY --from=builder /app/bin/agent /usr/local/bin/agent
EXPOSE 8080
CMD ["agent"]
```

Construire et exécuter :

```bash
docker build -t nimagent .
docker run -p 8080:8080 -e OPENAI_API_KEY=$OPENAI_API_KEY nimagent
```

---

## systemd

### Service systemd

```ini
# /etc/systemd/system/nimagent.service
[Unit]
Description=NimAgent LLM Agent
After=network.target

[Service]
Type=simple
User=nimagent
Group=nimagent
WorkingDirectory=/opt/nimagent
ExecStart=/opt/nimagent/bin/agent
Restart=always
RestartSec=5
Environment=OPENAI_API_KEY=sk-...
Environment=OLLAMA_HOST=http://localhost:11434

[Install]
WantedBy=multi-user.target
```

Activer :

```bash
sudo systemctl enable nimagent
sudo systemctl start nimagent
sudo journalctl -u nimagent -f
```

---

## Variables d'environnement

### Configuration recommandée

| Variable | Description | Exemple |
|---|---|---|
| `OPENAI_API_KEY` | Clé API OpenAI | `sk-...` |
| `ANTHROPIC_API_KEY` | Clé API Anthropic | `sk-ant-...` |
| `GEMINI_API_KEY` | Clé API Google | `...` |
| `OLLAMA_HOST` | URL du serveur Ollama | `http://localhost:11434` |
| `AGENT_MODEL` | Modèle par défaut | `llama3.2:3b` |
| `AGENT_SYSTEM_PROMPT` | Prompt système | `Tu es un assistant.` |
| `DASHBOARD_PORT` | Port du dashboard | `8080` |
| `LOG_LEVEL` | Niveau de log | `INFO` |

---

## Health checks

### Endpoint de santé

```nim
# Ajoutez à votre agent
proc healthCheck(req: Request) {.async.} =
  let status = %*{
    "status": "ok",
    "agent": "running",
    "provider": $agent.provider.model,
    "memory_size": agent.memory.messages.len,
    "uptime": epochTime() - startTime
  }
  await req.respond(Http200, $status)
```

### Docker HEALTHCHECK

```dockerfile
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD curl -f http://localhost:8080/health || exit 1
```

---

## Monitoring

### Logs structurés

```nim
import nimagent/runtime/trace

traceInfo("Cycle completed", severity = Info, metadata = %*{
  "cycle_id": cycleId,
  "latency_ms": latency,
  "tokens_used": tokens
})
```

### Métriques Prometheus

```nim
# Exportez les métriques sur /metrics
proc metricsHandler(req: Request) {.async.} =
  let output = """
# HELP agent_cycles_total Nombre total de cycles
# TYPE agent_cycles_total counter
agent_cycles_total {cycle_count}

# HELP agent_memory_size Nombre de messages en mémoire
# TYPE agent_memory_size gauge
agent_memory_size {agent.memory.messages.len}
"""
  await req.respond(Http200, output)
```

---

## Sécurité en production

### Checklist

- [ ] Clés API dans des variables d'environnement (pas dans le code)
- [ ] Dashboard protégé par authentification
- [ ] HTTPS activé (reverse proxy nginx/traefik)
- [ ] Rate limiting sur les endpoints
- [ ] Logs d'audit activés (M14)
- [ ] SafetyInvariant en mode `slStandard` minimum
- [ ] ActionValidator activé
- [ ] Fichiers sensibles interdits (M4)

### Reverse proxy nginx

```nginx
server {
    listen 443 ssl;
    server_name agent.example.com;

    ssl_certificate /etc/letsencrypt/live/agent.example.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/agent.example.com/privkey.pem;

    location / {
        proxy_pass http://localhost:8080;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
}
```

---

## Backup et persistance

### Sauvegarde automatique

```nim
# Sauvegarder la mémoire toutes les 5 minutes
proc autoSave(agent: Agent) {.async.} =
  while true:
    await sleepAsync(300_000)  # 5 minutes
    agent.memory.saveToDisk("backup.json")
    echo "[SAVE] Mémoire sauvegardée"
```

### Rotation des backups

```bash
#!/bin/bash
# backup.sh
BACKUP_DIR="/var/backups/nimagent"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
cp session.json "$BACKUP_DIR/session_$TIMESTAMP.json"
# Garder seulement les 10 derniers backups
ls -t "$BACKUP_DIR"/session_*.json | tail -n +11 | xargs rm -f
```

---

## Scaling

### Multi-instance

Pour scaler horizontalement, utilisez le swarm :

```nim
# Instance A
let agentA = newSwarmActor("agent_1", bus)

# Instance B (même bus)
let agentB = newSwarmActor("agent_2", bus)

# Les deux agents partagent le EventBus et coordonnent via messages
```

### Load balancing

```nginx
upstream nimagent_cluster {
    least_conn;
    server localhost:8080;
    server localhost:8081;
    server localhost:8082;
}

server {
    location / {
        proxy_pass http://nimagent_cluster;
    }
}
```

---

*Ce chapitre couvre le cycle de vie de l'agent après le développement : compilation, conteneurisation, service systemd, monitoring, sécurité, backup et scaling.*

---

*Voir aussi : Chapitre 38 (Dashboard), Chapitre 44 (Résilience), Chapitre 46 (Télémétrie), Chapitre 49 (M14).*