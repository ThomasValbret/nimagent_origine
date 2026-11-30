## Chapitre 9 — Configuration : Clés et connexions

### 4.1. getApiKey() et getApiKeyOrDefault()

Le module `config.nim` gère l'accès aux clés API via des **variables d'environnement**. C'est la pratique de sécurité standard — ne **jamais** coder une clé en dur dans le source.

```nim
import nimagent/config

# Récupérer une clé (lève une exception si absente)
let key = getApiKey("openai")       # cherche OPENAI_API_KEY
let key2 = getApiKey("anthropic")   # cherche ANTHROPIC_API_KEY
let key3 = getApiKey("gemini")      # cherche GEMINI_API_KEY

# Récupérer avec valeur par défaut (pas d'exception)
let key4 = getApiKeyOrDefault("openai", "sk-fallback...")
```

**Correspondance provider → variable d'environnement :

| Provider | Variable d'environnement |
|----------|-------------------------|
| `"openai"` | `OPENAI_API_KEY` |
| `"anthropic"` | `ANTHROPIC_API_KEY` |
| `"gemini"` | `GEMINI_API_KEY` |
| Autre | `{PROVIDER}_API_KEY` (majuscules) |

### 4.2. Configuration Ollama, llama.cpp, LM Studio

Pour les providers locaux, pas de clé API nécessaire — mais il faut configurer l'hôte :

```nim
import nimagent/config

# Ollama (défaut: http://localhost:11434)
let ollamaHost = getOllamaHost()
echo ollamaHost  # "http://localhost:11434" ou $OLLAMA_HOST

# llama.cpp (défaut: http://localhost:8080)
let llamaHost = getLlamaCppHost()
echo llamaHost   # "http://localhost:8080" ou $LLAMACPP_HOST

# LM Studio (défaut: http://localhost:1234/v1)
let lmHost = getLMStudioHost()
echo lmHost      # "http://localhost:1234/v1" ou $LMSTUDIO_HOST
```

Exemple de configuration complète pour un provider local :
```bash
# Dans votre shell ou .bashrc
export OLLAMA_HOST="http://192.168.1.100:11434"  # Ollama sur un autre PC
export LLAMACPP_HOST="http://localhost:8080"
```

### 4.3. Bonnes pratiques de sécurité

**Règle n°1 : Jamais de clé en dur dans le code

```nim
# ❌ MAUVAIS — Ne faites jamais ça
let apiKey = "sk-proj-abc123..."

# ✅ BON — Utilisez les variables d'environnement
let apiKey = getApiKey("openai")
```

**Règle n°2 : Utilisez un `.env` pour le développement

```bash
# Fichier .env (ajoutez à .gitignore !)
OPENAI_API_KEY=sk-proj-abc123...
ANTHROPIC_API_KEY=sk-ant-xyz789...
```

Chargez-le au démarrage de votre application :
```nim
import std/os
# Simple: lisez le fichier .env manuellement
for line in readFile(".env").splitLines():
  if line.len > 0 and not line.startsWith("#"):
    let parts = line.split("=", 1)
    if parts.len == 2:
      putEnv(parts[0], parts[1])
```

**Règle n°3 : Providers locaux pour le développement

En développement, utilisez toujours Ollama ou LM Studio (gratuit, local, pas de clé). Réservez les providers cloud pour la production.

```nim
# Développement
let provider = newOllamaProvider()

# Production
let provider = newOpenAIProvider(apiKey = getApiKey("openai"))
```

**Règle n°4 : Rotation des clés

Si une clé est compromise, changez-la immédiatement. nimagent lit les clés à la construction du provider, pas à chaque appel. Pour la rotation :
```nim
# Créez un nouveau provider avec la nouvelle clé
let newProvider = newOpenAIProvider(apiKey = getApiKey("openai"))
agent.provider = newProvider  # Remplacez le provider à chaud
```

### 4.4. Améliorations proposées

1. **Fichier de configuration TOML/JSON** : Au lieu de seulement des variables d'environnement, supportez un fichier `nimagent.toml` :
```toml
[providers.openai]
api_key = "sk-..."
model = "gpt-4o"

[providers.ollama]
host = "http://localhost:11434"
model = "llama3.2"
temperature = 0.7

[agent]
max_steps = 100
enable_tracing = true
```

2. **Intégration keyring** : Utiliser le trousseau système (libsecret, Keychain) pour stocker les clés de manière sécurisée plutôt qu'en variables d'environnement.

3. **Presets de provider** : Des configurations prédéfinies pour les cas courants :
```nim
let provider = loadPreset("ollama-fast")  # modèle small, temperature élevée
let provider = loadPreset("openai-precise")  # gpt-4o, temperature 0
```

4. **Validation de clé au démarrage** : Un test automatique `validateApiKey(provider)` qui envoie une requête minimale pour vérifier que la clé fonctionne avant de lancer l'agent.

5. **Proxy et custom headers** : Support pour les proxies d'entreprise et les headers personnalisés :
```nim
let provider = newOpenAIProvider(
  apiKey = key,
  proxy = "http://corporate-proxy:3128",
  customHeaders = {"X-Request-Source": "nimagent-prod"}
)
```

---


# PARTIE II — L'AGENT

---

---

# Partie II — L'Agent

Le cœur du système : l'agent, ses hooks, et son cycle de vie complet.

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne — Configuration et gestion des clés API

#### `src/config.nim` — Récupération des clés (lignes 7–46)

```nim
proc getApiKey*(provider: string = "openai"): string =
  let envVar = case provider.toLowerAscii()
    of "openai":     "OPENAI_API_KEY"
    of "anthropic":  "ANTHROPIC_API_KEY"
    of "gemini":     "GEMINI_API_KEY"
    else:            provider.toUpperAscii() & "_API_KEY"
  result = getEnv(envVar)
  if result.len == 0:
    raise newException(ValueError,
      "API key not found. Set the environment variable " & envVar)
```

**Pourquoi `toUpperAscii()` pour le fallback ?**  
Si vous créez un `newMyProvider("groq")`, `getApiKeyOrDefault` construit automatiquement `GROQ_API_KEY`. Cela évite de modifier `config.nim` pour chaque nouveau provider — convention over configuration.

#### `src/agent.nim` — `AgentConfig` et `RuntimeHooks` (lignes 17–56)

```nim
type
  AgentConfig* = object
    maxSteps*: int
    maxContextTokens*: int       ## If 0, auto-queries provider
    enableTracing*: bool
    compactEvery*: int           ## Compacter tous les N pas
    systemPrompt*: string
    autoSaveMemory*: bool
    autoSavePath*: string

  RuntimeHooks* = ref object
    beforeInference*: proc(agent: Agent, messages: seq[Message]): Future[bool] {.async.}
    afterInference*: proc(agent: Agent, response: Message): Future[void] {.async.}
    beforeToolCall*: proc(agent: Agent, toolName: string, args: JsonNode): Future[bool] {.async.}
    afterToolCall*: proc(agent: Agent, toolName: string, result: string): Future[void] {.async.}
    onError*: proc(agent: Agent, error: ref Exception): Future[void] {.async.}
    onCycleEnd*: proc(agent: Agent, step: int, response: string): Future[void] {.async.}
```

**Détail technique sur `RuntimeHooks` :**  
Tous les hooks sont des `proc` asynchrones (`.async.`) pour permettre des opérations I/O (DB, réseau) dans les callbacks. Le `ref object` (pas `object` simple) permet le partage mutable entre plusieurs références au même objet hooks — si vous modifiez `agent.hooks.beforeToolCall`, la modification est visible partout.

**Pourquoi `ref object` et pas `object` ?**  
En Nim, `object` est un type valeur (copié à chaque affectation). Si `hooks` était un `object`, l'assignation `agent.hooks = myHooks` créerait une copie. Avec `ref object`, c'est une référence partagée — plusieurs agents peuvent pointer vers le même objet hooks (pattern observer partagé).

#### `maxContextTokens: 0` — Auto-découverte dynamique

```nim
# Dans compactContext() (agent.nim l. 95–98)
var limit = agent.config.maxContextTokens
if limit <= 0:
  limit = await agent.provider.getMaxContextTokens()
  agent.config.maxContextTokens = limit  ## CACHE le résultat !
```

**Le premier appel déclenche une requête** au provider pour demander sa fenêtre de contexte (ex: 4096 pour un modèle 4k, 131072 pour un modèle 128k). **Le résultat est caché** dans `agent.config` pour éviter de répéter la requête.  
⚠️ Si vous changez de provider après la première exécution, `maxContextTokens` contient encore l'ancienne valeur. Réinitialisez manuellement : `agent.config.maxContextTokens = 0`.

#### `autoSave` dans `newAgent` — Pattern "load or create"

```nim
let mem = if memory != nil:
            memory  # Injectée explicitement
          elif finalConfig.autoSaveMemory:
            let loaded = loadHistoryFromDisk(finalConfig.autoSavePath)
            loaded.systemPrompt = finalConfig.systemPrompt  ## Synchronise
            loaded
          else:
            newMemoryHistory(finalConfig.systemPrompt)  ## Vierge
```

**Ordre de priorité :**  
1. Mémoire passée explicitement (`memory != nil`) — priorité absolue  
2. Fichier de sauvegarde existant (`autoSaveMemory`) — restauration  
3. Nouvelle mémoire vierge — par défaut

Le `systemPrompt` est **réinjecté** après chargement pour s'assurer que la mémoire reste synchronisée avec la configuration actuelle, même si le fichier a été sauvegardé avec un ancien prompt.

### Idées d'amélioration

1. **Schema validation pour config** : Valider `AgentConfig` à la création (ex: `maxSteps > 0`, `compactEvery < maxSteps`) via un `validate()` pour éviter les configurations incohérentes.
2. **Hot-reloading hooks** : Permettre de modifier `RuntimeHooks` en cours d'exécution sans recréer l'agent (via `agent.hooks = newHooks` fonctionne déjà, mais documenter ce pattern).
3. **Config cascade** : Implémenter une hiérarchie de config (fichier global → fichier projet → variables d'env → arguments CLI) comme Docker Compose.
4. **Secrets manager integration** : `getApiKey` pourrait s'intégrer à HashiCorp Vault ou AWS Secrets Manager au lieu de variables d'env.
5. **Hook chain** : Permettre d'enregistrer **plusieurs** hooks par type (liste de callbacks) au lieu d'un seul `proc` singleton.

---

*Voir aussi : Chapitre 8 (Messages), Chapitre 10 (Agent), Chapitre 13 (Providers).*
