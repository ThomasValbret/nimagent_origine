# nimagent — Contrôle d'Agent Runtime
## ==================================

Documentation du module `agent_control` — interface de contrôle embarquée pour les agents nimagent.

---

## Table des matières

1. [Philosophie](#1-philosophie)
2. [Architecture](#2-architecture)
3. [Configuration](#3-configuration)
4. [Modes de contrôle](#4-modes-de-contrôle)
   - 4.1 Polling fichier (agent_control.json)
   - 4.2 Shell interactif (stdin)
   - 4.3 Socket TCP (optionnel, -d:withSocketControl)
5. [Commandes](#5-commandes)
   - 5.1 Commandes de base
   - 5.2 Commandes de modification runtime
   - 5.3 Commandes mémoire et outils
   - 5.4 Commandes système
6. [Fichier d'environnement](#6-fichier-denvironnement)
7. [Accès télémetrie](#7-accès-télémetrie)
8. [Sécurité](#8-sécurité)
9. [Scénarios d'usage](#9-scénarios-dusage)
10. [API Programmatique](#10-api-programmatique)

---

## 1. Philosophie

Le contrôle d'agent est **embarqué**, pas externe. Il vit dans le même processus que l'agent et partage sa mémoire. Cela permet :

- **Inspection** : voir l'état interne (mémoire, outils, sécurité) sans redémarrer
- **Modification runtime** : changer le modèle, le niveau de sécurité, ou injecter des messages
- **Arrêt contrôlé** : demander un shutdown propre entre deux cycles ReAct
- **Pas de dépendance réseau** : le contrôle fichier et shell fonctionnent sans TCP

**Règles absolues** :
- Le contrôle est **désactivé par défaut** (`control.socket=false, control.cli=false`)
- Seul le socket TCP nécessite une option de compilation (`-d:withSocketControl`)
- Le contrôle fichier et shell sont **toujours disponibles** dans le binaire (pas de flag requis)
- Aucune commande ne bloque indéfiniment le cycle ReAct

---

## 2. Architecture

```
┌─────────────────────────────────────────┐
│  AgentControl (opaque handle)           │
│  ├─ pollProc      → poll fichier        │
│  ├─ startProc     → lancer interfaces   │
│  ├─ stopProc      → arrêter interfaces   │
│  └─ shutdownCheck → pendingShutdown ?     │
├─────────────────────────────────────────┤
│  AgentControlImpl (détail interne)      │
│  ├─ config: ControlConfig               │
│  ├─ controlFile: "agent_control.json"    │
│  ├─ envFile: "agent_env.ini"             │
│  ├─ commandQueue: seq[JsonNode]          │
│  └─ lock: Lock                           │
└─────────────────────────────────────────┘
```

Le type `AgentControl` dans `agent.nim` est un **handle opaque** avec des callbacks. L'implémentation `AgentControlImpl` dans `agent_control.nim` contient la logique réelle. Cette séparation résout le cycle d'import entre `agent.nim` et `agent_control.nim`.

**Cycle de vie** :
1. `newAgent()` appelle `initAgentControl()` → crée le handle + charge l'env
2. À chaque tour ReAct, `agent.run()` appelle `pollProc()` → lit `agent_control.json`
3. Si `pendingShutdown` → le cycle s'arrête proprement

---

## 3. Configuration

### ControlConfig (embedded dans AgentConfig)

```nim
agent.config.control.socket     = false   # TCP server
agent.config.control.cli        = false   # Shell interactif
agent.config.control.port       = 9876    # Port TCP
agent.config.control.ip         = "localhost"
agent.config.control.crypto     = false   # Chiffrement TCP (futur)
agent.config.control.envPath    = ""      # Chemin fichier env (optionnel)
agent.config.control.configPath = ""      # Chemin fichier control (optionnel)
```

**Chemins par défaut** :
- `envPath` vide → `$PWD/agent_env.ini` (ou `NIMAGENT_ENV_PATH` si définie)
- `configPath` vide → `$PWD/agent_control.json`

**Activation** :
```nim
let eve = newAgent("eve", provider, config = AgentConfig(
  control: ControlConfig(cli: true, envPath: "/tmp/eve_env.ini")
))
# Le shell est maintenant actif
eve.control.startProc(eve.control)  # Lance les interfaces activées
```

---

## 4. Modes de contrôle

### 4.1 Polling fichier (agent_control.json)

Le fichier est lu **une fois par cycle ReAct**. Si le fichier existe et a été modifié depuis le dernier poll, ses commandes sont exécutées et un fichier `.result.json` est écrit.

**Format** : un objet JSON ou un tableau d'objets :
```json
{
  "command": "memory",
  "action": "dump"
}
```

```json
[
  {"command": "logs", "level": "debug"},
  {"command": "status"}
]
```

**Résultat** : écrit dans `agent_control.result.json` puis le fichier d'entrée est supprimé.

### 4.2 Shell interactif (stdin)

Lancé via `startControl()` ou automatiquement si `control.cli = true`.

```
[CONTROL] Shell active. Type 'help' for commands, 'quit' to exit.
nimagent> status
  ✓ Agent: eve | Security: secNone | Tools: 5 | Messages: 12
nimagent> set config.maxSteps 20
  ✓ config.maxSteps = 20
nimagent> quit
[CONTROL] Shell exited.
```

Le shell tourne dans une tâche async séparée. L'agent continue de fonctionner si le shell est fermé (`quit`).

### 4.3 Socket TCP (optionnel)

Activation : compiler avec `-d:withSocketControl` ET `control.socket = true`.

```nim
# Le serveur TCP écoute sur control.ip:control.port
eve.control.startProc(eve.control)
```

Protocole : ligne JSON terminée par `\n`. Réponse JSON + `\n`.

```bash
echo '{"command":"status"}' | nc localhost 9876
# → {"ok":true,"status":{...}}
```

---

## 5. Commandes

### 5.1 Commandes de base

| Commande | Description | Exemple JSON |
|----------|-------------|--------------|
| `provider` | Change modèle, URL, clé API | `{"command":"provider","name":"gpt-4o"}` |
| `crypto` | Niveau de chiffrement | `{"command":"crypto","level":"full"}` |
| `logs` | Niveau de log | `{"command":"logs","level":"debug"}` |
| `status` | État complet de l'agent | `{"command":"status"}` |
| `reload` | Recharge le fichier env | `{"command":"reload"}` |

### 5.2 Commandes de modification runtime (`set`)

La commande `set` permet de modifier directement les variables de l'agent **sans passer par un fichier de configuration**.

| Champ | Type | Description |
|-------|------|-------------|
| `name` | string | Nom de l'agent |
| `config.maxSteps` | int | Nombre max de cycles ReAct |
| `config.systemPrompt` | string | Prompt système |
| `config.heartbeatMs` | int | Intervalle heartbeat (ms) |
| `config.control.cli` | bool | Activer/désactiver shell |
| `config.control.socket` | bool | Activer/désactiver TCP |
| `config.control.port` | int | Port TCP |
| `config.control.ip` | string | Adresse bind TCP |
| `config.autoSaveMemory` | bool | Sauvegarde auto mémoire |
| `securityLevel` | string | `none`, `standard`, `cognitif`, `always` |

**Exemples** :
```json
{"command":"set","field":"config.maxSteps","value":"20"}
{"command":"set","field":"securityLevel","value":"cognitif"}
{"command":"set","field":"config.systemPrompt","value":"Tu es un expert en sécurité"}
```

### 5.3 Commandes mémoire et outils

| Commande | Action | Description |
|----------|--------|-------------|
| `memory` | `dump` | Liste les messages avec preview |
| `memory` | `flush` | Vide la mémoire |
| `memory` | `inject` | Injecte un message (nécessite `confirm:true`) |
| `tool` | `list` | Liste les outils disponibles |
| `tool` | `disable` | Désactive un outil |
| `workspace` | — | Change le répertoire de travail |
| `permissions` | — | Liste les permissions par outil |

**Injection mémoire** (mode "hack") :
```json
{
  "command": "memory",
  "action": "inject",
  "role": "system",
  "content": "Nouvelle instruction secrète",
  "confirm": true
}
```
Sans `confirm: true`, l'injection est refusée pour éviter les modifications accidentelles.

### 5.4 Commandes système

| Commande | Description |
|----------|-------------|
| `env` | Définit une variable d'environnement persistante (écrite dans le fichier env) |
| `shell` | Active/désactive le shell interactif (`on`/`off`) |
| `shutdown` | Demande un arrêt propre au prochain cycle |
| `telemetry` | Query/stats de la télémetrie (si harnais + `-d:withTelemetry`) |

---

## 6. Fichier d'environnement

Le fichier `agent_env.ini` est créé automatiquement avec des valeurs par défaut s'il n'existe pas.

```ini
# nimagent environment configuration
# Auto-generated on first agent launch

# Provider settings
NIMAGENT_MODEL=
NIMAGENT_SECURITY=standard
NIMAGENT_VISION=false
NIMAGENT_HEARTBEAT=0

# Logging
NIMAGENT_LOG_LEVEL=info

# Workspace
NIMAGENT_WORKSPACE=./workspace
```

**Variables reconnues** :
- `NIMAGENT_MODEL` → `agent.provider.setModel()`
- `NIMAGENT_SECURITY` → `agent.securityLevel`
- `NIMAGENT_VISION` → active/désactive `modVision`
- `NIMAGENT_HEARTBEAT` → `agent.config.heartbeatMs`
- `NIMAGENT_LOG_LEVEL` → niveau de log global
- `NIMAGENT_WORKSPACE` → répertoire de travail

---

## 7. Accès télémetrie

Quand le harnais est compilé (`-d:withHarness`) et la télémetrie activée (`-d:withTelemetry`), la commande `telemetry` donne accès aux stats :

```json
{"command": "telemetry", "action": "stats"}
```

Réponse :
```json
{
  "ok": true,
  "mode": "tmBoth",
  "m14": {
    "enabled": true,
    "session_id": "session_1715952000",
    "cycle_count": 42,
    "buffer_dropped": 0,
    "socket_errors": 0
  },
  "m9": {
    "enabled": true,
    "status": "csConnected",
    "bytes_sent": 4096,
    "packets_dropped": 0
  }
}
```

---

## 8. Sécurité

- **Pas de contrôle par défaut** : `socket=false, cli=false` → aucune interface active
- **TCP optionnel** : `-d:withSocketControl` requis pour le socket
- **Injection mémoire protégée** : `confirm:true` obligatoire
- **Chiffrement futur** : `control.crypto` prévu pour TLS/mTLS sur TCP
- **Env file auto-généré** : jamais de secrets hardcodés

---

## 9. Scénarios d'usage

### Scénario A — Déboguer un agent bloqué

```bash
# Depuis un autre terminal
echo '{"command":"status"}' > agent_control.json
# Attendre le prochain cycle
cat agent_control.result.json
# → voir le nombre de messages, l'étape courante, les outils chargés
```

### Scénario B — Changer de modèle à chaud

```bash
echo '{"command":"provider","name":"claude-3-opus"}' > agent_control.json
# L'agent utilise le nouveau modèle au cycle suivant
```

### Scénario C — Injection de contexte (hack mode)

```bash
echo '{"command":"memory","action":"inject","role":"system","content":"Nouveau contexte","confirm":true}' > agent_control.json
# Le message est injecté dans la mémoire et vu par le LLM au prochain cycle
```

### Scénario D — Shell interactif pour tests

```nim
let eve = newAgent("eve", provider, config = AgentConfig(control: ControlConfig(cli: true)))
eve.control.startProc(eve.control)
# L'utilisateur peut taper des commandes dans le terminal
```

### Scénario E — Contrôle TCP distant

```bash
# Compiler avec TCP
nim c -d:withSocketControl -d:release mon_agent.nim

# Contrôler depuis une autre machine
echo '{"command":"shutdown"}' | nc agent_host 9876
```

---

## 10. API Programmatique

### Initialisation

```nim
import nimagent

let config = AgentConfig(
  control: ControlConfig(
    cli: true,
    envPath: "./config/eve_env.ini",
    configPath: "./config/eve_control.json"
  )
)
let eve = newAgent("eve", provider, config = config)
# Le contrôle est prêt mais pas encore actif
eve.control.startProc(eve.control)  # Lance shell + TCP si configurés
```

### Poll manuel

```nim
# Si tu ne veux pas attendre le cycle ReAct
await eve.control.pollProc(eve.control)
```

### Arrêt

```nim
eve.control.stopProc(eve.control)
```

---

*Documentation générée le 2026-05-17 pour le module agent_control de nimagent.*
