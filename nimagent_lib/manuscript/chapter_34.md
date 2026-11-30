## Chapitre 34 — Tracing et gestion d'erreurs : radiographie de l'agent

> *Sans traçage, un agent est une boîte noire. Avec le traçage, c'est un patient sous IRM.*

Ce chapitre couvre deux modules critiques pour la production : `runtime/trace.nim` (journalisation complète) et `runtime/errors.nim` (typage structuré des erreurs). Ensemble, ils transforme votre agent d'une boîte noire en un système observable et robuste.

## 29.1 — runtime/trace.nim : Le système de traçage

### Architecture du traçage

```
┌──────────────────────────────────────────────────┐
│                  trace.nim                         │
│                                                    │
│   Programme ──▶ logMessage() ──▶ Console (couleur)│
│                                   │                │
│                                   ▼                │
│                              Fichier session       │
│                              (logs/session_*.log)   │
│                                                    │
│   Optionnel :                                     │
│   traceAgentToFile() ──▶ Fichier agent dédié       │
│                          (logs/Agent_trace.md)     │
└──────────────────────────────────────────────────┘
```

### LogLevel — Les 5 niveaux

```nim
type LogLevel* = enum
  lvlDebug    ## Information de débogage détaillée
  lvlInfo     ## Information générale
  lvlAction   ## Action entreprise (outil appelé, décision prise)
  lvlAgent    ## Communication LLM (prompt, réponse)
  lvlError    ## Erreur (LLM indisponible, outil échoué)
```

**Hiérarchie de sévérité** : `lvlDebug < lvlInfo < lvlAction < lvlAgent < lvlError`

Le niveau minimum contrôle ce qui est affiché. Par défaut : `lvlInfo` (les debug sont filtrés).

### Variables globales de configuration

```nim
var minLogLevel* = lvlInfo      ## Niveau minimum affiché
var logDirectory* = "logs"     ## Répertoire des fichiers de log
var enableFileLog* = true      ## Activer/désactiver l'écriture fichier
var sessionLogFile*: string    ## Chemin du fichier de la session courante
```

**Attention** : Ce sont des variables globales. Pour des agents isolés dans la même application, ils partagent le même fichier de log. Pour des logs séparés, utilisez `traceAgentToFile()`.

### initLogger

```nim
proc initLogger*(dir: string = "logs", fileLog: bool = true)
```

Initialise le système de logs. Crée le répertoire et un fichier unique par session :

```nim
initLogger()                     # logs/ par défaut
initLogger("trace_output")       # Répertoire personnalisé
initLogger(fileLog = false)       # Désactiver l'écriture fichier
```

Le fichier de session est nommé : `logs/session_2025-01-15_14-30-00.log`

**Important** : Si vous n'appelez pas `initLogger()`, le premier appel à une fonction de trace l'appellera automatiquement avec les valeurs par défaut.

### setLogLevel

```nim
proc setLogLevel*(level: LogLevel)
```

Change le niveau minimum. Utile en développement vs production :

```nim
setLogLevel(lvlDebug)  # Tout afficher (dev)
setLogLevel(lvlInfo)   # Normal (production)
setLogLevel(lvlError)  # Seulement les erreurs
```

### logMessage — La fonction centrale

```nim
proc logMessage*(level: LogLevel, agentName, message: string)
```

Toutes les autres fonctions de trace appellent `logMessage()`. Elle effectue deux actions :

1. **Console** : Affichage coloré avec horodatage
2. **Fichier** : Écriture plain-text avec horodatage

**Format console** : `14:30:00 [INFO] [MonAgent] Message ici`

**Couleurs par niveau** :
- lvlDebug → Bleu
- lvlInfo → Cyan
- lvlAction → Magenta
- lvlAgent → Jaune
- lvlError → Rouge

### Les 5 fonctions de convenance

```nim
proc traceDebug*(agentName, message: string)    # lvlDebug
proc traceInfo*(agentName, message: string)      # lvlInfo
proc traceAction*(agentName, message: string)   # lvlAction
proc traceAgent*(agentName, title, content: string)  # lvlAgent
proc traceError*(agentName, message: string)    # lvlError
```

**Usage typique dans un cycle d'agent** :

```nim
traceDebug("MonAgent", "Construction du contexte...")
traceInfo("MonAgent", "Appel LLM en cours...")
traceAction("MonAgent", "Appel outil: calculator")
traceAgent("MonAgent", "Réponse LLM étape 3", response.content)
traceError("MonAgent", "Timeout réseau: 30s dépassé")
```

### traceAgentToFile — Trace dédiée par agent

```nim
proc traceAgentToFile*(agentName: string, title: string, content: string)
```

Écrit dans un fichier séparé `{logDirectory}/{agentName}_trace.md`. Format Markdown :

```markdown
### 14:30:00 - Prompt complet
[contenu intégral du prompt envoyé au LLM]

---

### 14:30:05 - Réponse LLM
[contenu intégral de la réponse]

---
```

**Usage** : Pour déboguer finement un agent, inspectez son fichier trace dédié. Le log général conserve les événements, le trace fichier conserve le contenu complet.

### Exemple complet : Traçage d'un cycle

```nim
import nimagent/runtime/trace

initLogger("logs/my_app")
setLogLevel(lvlDebug)

traceInfo("System", "Démarrage de l'application")
traceDebug("System", "Chargement de la configuration...")
traceInfo("System", "Agent 'Coder' initialisé avec modèle qwen3:8b")

traceAgent("Coder", "Prompt initial", "Écris un tri rapide en Nim")
traceAction("Coder", "Appel LLM")

# ... après la réponse ...
traceAgent("Coder", "Réponse LLM", "Voici le code du tri rapide...")
traceAction("Coder", "Appel outil: workspaceWrite")
traceAgentToFile("Coder", "Cycle complet", "Prompt + réponse + outils")

traceInfo("System", "Cycle terminé avec succès")
```

**Résultat dans `logs/session_2025-01-15_14-30-00.log`** :
```
14:30:00 [INFO] [System] Démarrage de l'application
14:30:00 [DEBUG] [System] Chargement de la configuration...
14:30:00 [INFO] [System] Agent 'Coder' initialisé avec modèle qwen3:8b
14:30:01 [AGENT] [Coder] Prompt initial: Écris un tri rapide en Nim
14:30:01 [ACTION] [Coder] Appel LLM
14:30:05 [AGENT] [Coder] Réponse LLM: Voici le code du tri rapide...
14:30:05 [ACTION] [Coder] Appel outil: workspaceWrite
14:30:06 [INFO] [System] Cycle terminé avec succès
```

**Résultat dans `logs/Coder_trace.md`** :
```markdown
### 14:30:01 - Cycle complet
Prompt + réponse + outils

---
```

## 29.2 — runtime/errors.nim : Typage structuré des erreurs

### Pourquoi des erreurs typées ?

Sans typage, toutes les erreurs sont des `Exception` sans distinction. Avec `AppError`, chaque erreur a :
- Un **genre** (réseau, parsing, LLM, outil, etc.)
- Un **contexte** (où l'erreur s'est produite)
- Une **erreur source** (le message original de l'exception)

### ErrorKind — Les 11 genres d'erreurs

```nim
type ErrorKind* = enum
  ekNone         ## Pas d'erreur
  ekIO           ## Entrée/sortie (fichier, disque)
  ekNetwork      ## Réseau (HTTP, connexion)
  ekParse        ## Parsing (JSON invalide, format inattendu)
  ekValidation   ## Validation (paramètres invalides)
  ekLLM          ## Fournisseur LLM (API erreur, rate limit)
  ekTool         ## Exécution d'outil (outil non trouvé, erreur interne)
  ekConfig       ## Configuration (clé API manquante)
  ekEmbedding    ## Embedding (modèle non disponible, vecteur vide)
  ekSearch       ## Recherche vectorielle (aucun résultat, index corrompu)
  ekMemory       ## Mémoire (sauvegarde échouée, corrumption)
  ekUnknown      ## Erreur non classifiée
```

### AppError — Le type d'erreur structuré

```nim
type AppError* = object
  kind*: ErrorKind         ## Genre de l'erreur
  message*: string        ## Message principal
  context*: string        ## Contexte (module, fonction)
  sourceError*: string    ## Message de l'exception originale
```

### newAppError

```nim
proc newAppError*(kind: ErrorKind, message: string, context: string = ""): AppError
```

```nim
let err = newAppError(ekConfig, "Clé API manquante", "providers/openai")
echo err.kind      # ekConfig
echo err.message   # "Clé API manquante"
echo err.context   # "providers/openai"
```

### wrapException — Conversion automatique

```nim
proc wrapException*(e: ref Exception, context: string,
                    defaultKind: ErrorKind = ekUnknown): AppError
```

Prend une exception Nim et la convertit en AppError. **Détection automatique** du genre par analyse du message :

| Mot-clé dans le message | Genre détecté |
|------------------------|--------------|
| "json", "parse" | ekParse |
| "http", "connection" | ekNetwork |
| "io", "file" | ekIO |
| "embed" | ekEmbedding |
| "llm", "api" | ekLLM |

```nim
try:
  let data = parseJson("invalid json")
except Exception as e:
  let err = wrapException(e, "loadConfig")
  echo err.kind  # ekParse (auto-détecté)
```

### formatError — Représentation lisible

```nim
proc formatError*(err: AppError): string
```

Format : `"{message} [{context}] : {sourceError}"`

```nim
echo formatError(err)
# "Clé API manquante [providers/openai]"
```

### toJsonError — Sérialisation JSON

```nim
proc toJsonError*(err: AppError): JsonNode
```

```nim
echo toJsonError(err)
# {
#   "error": true,
#   "kind": "ekConfig",
#   "message": "Clé API manquante",
#   "context": "providers/openai",
#   "source": ""
# }
```

**Usage** : Quand un outil retourne une erreur, formatez-la en JSON pour que le LLM puisse la comprendre :

```nim
registry.register(Tool(
  name: "risky_operation",
  action: proc(args: JsonNode): Future[string] {.async.} =
    try:
      result = doSomethingRisky(args)
    except Exception as e:
      let err = wrapException(e, "risky_operation")
      return $toJsonError(err)  # LLM reçoit un JSON structuré
))
```

### raiseConfigError

```nim
proc raiseConfigError*(message: string)
```

Raccourci pour lever une erreur de configuration :

```nim
if apiKey.len == 0:
  raiseConfigError("OPENAI_API_KEY non définie")
# Lève: ValueError "Configuration: OPENAI_API_KEY non définie"
```

### catchAsync — Enveloppe de sécurité pour les closures async

```nim
proc catchAsync*(context: string,
    body: proc(): Future[string] {.async.}): Future[string] {.async.}
```

Capture **toutes** les exceptions dans une closure async et retourne un message d'erreur formaté au lieu de crasher. Essentiel pour Chronos (qui exige `raises: []`).

```nim
let result = await catchAsync("core_memory_append", proc(): Future[string] {.async.} =
  let data = args["fait"].getStr()
  # Si ce code lève une exception, catchAsync la capture
  # et retourne "Error: {message formaté}"
  memory.addMessage(Message(role: User, content: data))
  return "OK"
)
```

**Pourquoi c'est nécessaire** : Chronos (la librairie async utilisée par Nim) impose que les closures passées aux outils n'élèvent **aucune** exception (`raises: []`). `catchAsync` garantit cette propriété en capturant tout.

### wrapToolAction — Enveloppe spécifique aux outils

```nim
proc wrapToolAction*(context: string,
    impl: proc(): Future[string] {.async.}): Future[string] {.async.}
```

Similaire à `catchAsync` mais avec un format d'erreur plus simple :

```nim
let result = await wrapToolAction("calculator", proc(): Future[string] {.async.} =
  let x = args["x"].getFloat()
  let y = args["y"].getFloat()
  return $ (x / y)
)
# Si y == 0: "Error executing 'calculator': division by zero"
```

## 29.3 — Intégration Tracing + Errors : Pattern complet

```nim
import nimagent
import nimagent/runtime/[trace, errors]

# ── Configuration du traçage ──
initLogger("logs/production")
setLogLevel(lvlInfo)

# ── Hook de traçage automatique ──
let traceHooks = RuntimeHooks(
  beforeInference: proc(agent: Agent, messages: seq[Message]): Future[bool] {.async.} =
    traceDebug(agent.name, "Inference avec " & $messages.len & " messages")
    return true,

  afterInference: proc(agent: Agent, response: Message): Future[void] {.async.} =
    traceAgent(agent.name, "Réponse", response.content[0..min(200, response.content.len-1)]),

  beforeToolCall: proc(agent: Agent, toolName: string, args: JsonNode): Future[bool] {.async.} =
    traceAction(agent.name, "Appel: " & toolName)
    return true,

  afterToolCall: proc(agent: Agent, toolName: string, result: string): Future[void] {.async.} =
    if result.startsWith("Error"):
      traceError(agent.name, "Outil " & toolName & " échoué: " & result)
    else:
      traceAction(agent.name, "Outil " & toolName & " réussi"),

  onError: proc(agent: Agent, error: ref Exception): Future[void] {.async.} =
    let appErr = wrapException(error, agent.name)
    traceError(agent.name, formatError(appErr))
    traceAgentToFile(agent.name, "Erreur détaillée", $toJsonError(appErr))
)

# ── Agent avec traçage complet ──
let agent = newAgent(
  "Observé",
  newOllamaProvider(),
  hooks = traceHooks
)

let response = await agent.run("Explique la récursivité")
```

## 29.4 — Différences catchAsync vs wrapToolAction

| Aspect | catchAsync | wrapToolAction |
|--------|-----------|---------------|
| Format d'erreur | Complet (AppError formaté) | Simple ("Error executing 'X': msg") |
| Contexte | Paramètre libre | Nom de l'outil |
| Usage | Closures dans registerLettaTools, etc. | Actions d'outils génériques |
| Retour | "Error: ..." | "Error executing 'X': ..." |

**Préférez `catchAsync`** pour les contextes complexes (letta, swarm). **Préférez `wrapToolAction`** pour les outils simples.

## Améliorations proposées

1. **Rotation des logs** : Actuellement, chaque session crée un nouveau fichier. Ajouter une rotation automatique quand le fichier dépasse une taille limite :

```nim
proc initLogger*(dir: string = "logs", fileLog: bool = true,
                 maxFileSizeKB: int = 1024,  # 1MB max par fichier
                 maxFiles: int = 10) =         # Garder les 10 derniers
  ...
```

2. **Log structuré (JSON Lines)** : En production, les logs en texte sont difficiles à parser. Ajouter un mode JSON Lines :

```nim
var logFormat* = lfText  # ou lfJsonLines

# En mode JSON Lines, chaque ligne est :
# {"ts":"14:30:00","level":"INFO","agent":"Coder","msg":"Appel LLM"}
```

3. **Erreurs avec code HTTP** : Ajouter un champ `httpCode` à `AppError` pour les erreurs réseau :

```nim
type AppError* = object
  kind*: ErrorKind
  message*: string
  context*: string
  sourceError*: string
  httpCode*: int  ## 429, 500, 503, etc.
```

4. **Circuit Breaker** : Implémenter un pattern circuit breaker pour les erreurs LLM répétées. Après N erreurs consécutives, le circuit "s'ouvre" et les appels suivants échouent immédiatement sans appeler le LLM. Après un délai, le circuit se "ferme" à moitié pour tester la récupération.

```nim
type CircuitBreaker = ref object
  failures: int
  threshold: int
  lastFailure: float
  cooldownMs: int
  state: CircuitState  # csClosed, csOpen, csHalfOpen
```

5. **Métriques de traçage** : Collecter des métriques automatiques depuis le traçage : nombre d'appels LLM, temps moyen de réponse, taux d'erreur par outil, etc. Exposer via une API ou un endpoint Prometheus.

6. **Trace hierarchique** : Permettre des traces imbriquées (indentation) pour les appels récursifs ou les sous-systèmes :

```nim
traceEnter("Coder", "Recherche document")
  traceAction("Coder", "Recherche web: 'nim async'")
  traceAction("Coder", "3 résultats trouvés")
traceExit("Coder", "Recherche document")
```

---

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne — `src/runtime/errors.nim`

#### Types d'erreur (`ErrorKind`)

```nim
type
  ErrorKind* = enum
    ekNone
    ekIO              ## Input/output error
    ekNetwork         ## Network error
    ekParse           ## Parsing error
    ekValidation      ## Validation error
    ekLLM             ## LLM provider error
    ekTool            ## Tool execution error
    ekConfig          ## Configuration error
    ekEmbedding       ## Embedding error
    ekSearch          ## Vector search error
    ekMemory          ## Memory management error
    ekUnknown

  AppError* = object
    kind*: ErrorKind
    message*: string
    context*: string
    sourceError*: string
```

Le type `AppError` encapsule **toutes** les erreurs du framework avec un contexte. `sourceError` conserve le message d'origine (ex: `"Connection refused"`), tandis que `context` indique où l'erreur s'est produite (ex: `"provider.generate"`).

#### Wrapping automatique des exceptions

```nim
proc wrapException*(e: ref Exception, context: string, defaultKind: ErrorKind = ekUnknown): AppError =
  let msg = e.msg
  var kind = defaultKind

  if "json" in msg.toLowerAscii() or "parse" in msg.toLowerAscii():
    kind = ekParse
  elif "http" in msg.toLowerAscii() or "connection" in msg.toLowerAscii():
    kind = ekNetwork
  elif "io" in msg.toLowerAscii() or "file" in msg.toLowerAscii():
    kind = ekIO
  elif "embed" in msg.toLowerAscii():
    kind = ekEmbedding
  elif "llm" in msg.toLowerAscii() or "api" in msg.toLowerAscii():
    kind = ekLLM

  AppError(kind: kind, message: "Error in " & context, context: context, sourceError: msg)
```

**Détection heuristique** : le wrapping inspecte le message d'exception pour deviner la catégorie. C'est une approche pragmatique mais fragile (une exception contenant "file" sera classée `ekIO`, même si c'est un faux positif).

#### `catchAsync` — le garde-fou des outils LLM

```nim
proc catchAsync*(context: string,
                body: proc(): Future[string] {.async.}): Future[string] {.async.} =
  try:
    return await body()
  except Exception as e:
    let err = wrapException(e, context)
    return "Error: " & formatError(err)
```

Dans `letta.nim`, chaque outil d'auto-édition est wrappé avec `catchAsync` pour garantir qu'une exception ne fasse jamais crasher l'agent ReAct :

```nim
action: proc(args: JsonNode): Future[string] {.async, closure.} =
  return await catchAsync("core_memory_append", proc(): Future[string] {.async.} =
    let fait = args["fait"].getStr()
    letta.core.systemPrompt &= "\nFait connu : " & fait
    return "Mémoire centrale mise à jour."
  )
```

### Idées d'amélioration (non implémentées)

- **Stack trace dans `AppError`** : Ajouter un champ `stackTrace: seq[string]` pour pouvoir reconstruire la chaîne d'appel complète en cas de crash.
- **Chaînage d'erreurs** : Permettre qu'une `AppError` contienne une `cause: AppError` pour représenter les erreurs en cascade (ex: `ekTool` causé par `ekNetwork`).
- **Rate-limit d'erreurs** : Si plus de 10 erreurs `ekLLM` par minute, ralentir automatiquement les appels LLM pour éviter de surcharger un provider en panne.



---

*Voir aussi : Chapitre 35 (Sécurité), Chapitre 41 (Tests), Chapitre 44 (Résilience).*
