## Chapitre 13 — Fournisseurs : Connecter aux modèles

### 8.1. LLMProvider — La classe de base abstraite

Tous les fournisseurs héritent de `LLMProvider` :

```nim
type
  LLMProvider* = ref object of RootObj

method generate*(provider: LLMProvider, messages: seq[Message],
  toolsSchema: JsonNode = nil, forceJson: bool = false): Future[Message] {.base, async.}

method getEmbedding*(provider: LLMProvider, text: string): Future[seq[float]] {.base, async.}

proc safeGetEmbedding*(provider: LLMProvider, text: string): Future[seq[float]] {.async.}
```

- `generate()` : Envoie des messages au LLM et retourne la réponse. Peut recevoir un schéma d'outils (`toolsSchema`) pour le function calling.
- `getEmbedding()` : Transforme un texte en vecteur numérique (embedding). Utile pour la recherche sémantique.
- `safeGetEmbedding()` : Wrapper qui retourne `@[]` (vecteur vide) en cas d'erreur au lieu de planter.

### 8.2. OpenAI Compatible — Configuration, modèles, embeddings

```nim
type OpenAIProvider* = ref object of LLMProvider
  apiKey*: string
  model*: string
```

**Constructeur :
```nim
let provider = newOpenAIProvider(
  apiKey = getApiKey("openai"),     # OPENAI_API_KEY
  model = "gpt-4o"                  # défaut: "gpt-4o-mini"
)
```

**Modèles recommandés :
| Modèle | Coût | Qualité | Vitesse | Context window |
|--------|------|---------|---------|----------------|
| gpt-4o | $$$ | ⭐⭐⭐⭐⭐ | ⭐⭐⭐ | 128K |
| gpt-4o-mini | $ | ⭐⭐⭐⭐ | ⭐⭐⭐⭐ | 128K |
| gpt-3.5-turbo | $ | ⭐⭐⭐ | ⭐⭐⭐⭐⭐ | 16K |

**Embeddings :
```nim
let vec = await provider.getEmbedding("bonjour le monde")
# Utilise text-embedding-3-small par défaut
echo vec.len  # 1536 dimensions
```

### 8.3. Anthropic — Spécificités du format Claude, limites

```nim
let provider = newAnthropicProvider(
  apiKey = getApiKey("anthropic"),
  model = "claude-3-haiku-20240307"   # défaut
)
```

**Spécificités :
- Le format Anthropic diffère d'OpenAI (pas de `role: system` au niveau message, mais un paramètre `system` séparé)
- Les tool calls utilisent le format `tool_use` avec des `content` blocks
- **Pas d'embeddings** : `getEmbedding()` lève une erreur

**Modèles :
| Modèle | Coût | Qualité | Vitesse |
|--------|------|---------|---------|
| claude-3.5-sonnet | $$$ | ⭐⭐⭐⭐⭐ | ⭐⭐⭐ |
| claude-3-haiku | $ | ⭐⭐⭐⭐ | ⭐⭐⭐⭐⭐ |

### 8.4. Ollama — Local, retry, modèles cloud

```nim
let provider = newOllamaProvider(
  baseUrl = "http://localhost:11434",  # défaut
  model = "llama3.2",                  # défaut
  apiKey = "",                          # optionnel (Ollama Cloud)
  temperature = 0.7,                    # optionnel
  maxRetries = 3                        # défaut: 3
)
```

**Avantages :
- 100% local, pas de clé API, pas de coût
- Retry automatique (3 tentatives par défaut)
- Supporte les modèles Ollama Cloud (avec clé)

**Modèles recommandés :
| Modèle | Taille | Qualité | Vitesse | Tool calling |
|--------|--------|---------|---------|--------------|
| llama3.2 | 3B | ⭐⭐⭐ | ⭐⭐⭐⭐⭐ | Bon |
| llama3.2:1b | 1B | ⭐⭐ | ⭐⭐⭐⭐⭐ | Basique |
| mistral | 7B | ⭐⭐⭐⭐ | ⭐⭐⭐⭐ | Excellent |
| qwen2.5 | 7B | ⭐⭐⭐⭐ | ⭐⭐⭐⭐ | Bon |
| codellama | 7B | ⭐⭐⭐⭐ | ⭐⭐⭐⭐ | Spécialisé code |

### 8.5. Gemini — Format Google, embeddings

```nim
let provider = newGeminiProvider(
  apiKey = getApiKey("gemini"),
  model = "gemini-1.5-flash"  # défaut
)
```

**Spécificités :
- Format natif différent (functionCall/functionResponse)
- Conversion automatique OAI → Gemini dans le provider
- Embeddings via `text-embedding-004` (768 dimensions)

### 8.6. llama.cpp — Serveur local compatible OpenAI

```nim
let provider = newLlamaCppProvider(
  baseUrl = "http://localhost:8080",
  model = "default"  # Le serveur llama.cpp gère le modèle lui-même
)
```

Llama.cpp expose une API compatible OpenAI. Le provider nimagent envoie des requêtes au format OAI.

### 8.7. LM Studio — Interface graphique locale

```nim
let provider = newLMStudioProvider(
  baseUrl = "http://localhost:1234/v1",
  model = "loaded-model"  # Le modèle est chargé dans LM Studio
)
```

100% compatible OpenAI. LM Studio fournit une GUI pour télécharger et gérer les modèles.

### 8.8. Comparatif des fournisseurs (tableau)

| Fournisseur | Local | clé API | Embeddings | Tool calling | Coût |
|-------------|-------|---------|------------|--------------|------|
| OpenAI | ❌ | ✅ | ✅ (1536d) | ✅ | $$$ |
| Anthropic | ❌ | ✅ | ❌ | ✅ | $$$ |
| Ollama | ✅ | ❌/✅ | ✅ | ✅ | Gratuit/Cloud |
| Gemini | ❌ | ✅ | ✅ (768d) | ✅ | $ |
| llama.cpp | ✅ | ❌ | ✅ | ✅ | Gratuit |
| LM Studio | ✅ | ❌ | ✅ | ✅ | Gratuit |

### 8.9. Créer votre propre fournisseur custom

Pour ajouter un fournisseur (par exemple Mistral AI) :

```nim
import nimagent/providers/base
import nimagent/utils/async_compat
import nimagent/utils/http_compat
import nimagent/utils/json_compat
import nimagent/messages

type
  CustomProvider* = ref object of LLMProvider
    apiKey*: string
    model*: string
    baseUrl*: string

proc newCustomProvider*(apiKey: string, model = "mistral-large-latest"): CustomProvider =
  CustomProvider(
    apiKey: apiKey,
    model: model,
    baseUrl: "https://api.mistral.ai/v1"
  )

method generate*(provider: CustomProvider, messages: seq[Message],
  toolsSchema: JsonNode = nil, forceJson: bool = false): Future[Message] {.async.} =

  # 1. Convertir les messages en format Mistral (compatible OAI)
  var oaiMessages = newJArray()
  for m in messages:
    var msg = %*{"role": ($m.role).toLowerAscii(), "content": m.content}
    if m.toolCalls.len > 0:
      var tcs = newJArray()
      for tc in m.toolCalls:
        tcs.add(%*{
          "id": tc.id,
          "type": "function",
          "function": {"name": tc.name, "arguments": tc.arguments}
        })
      msg["tool_calls"] = tcs
    if m.toolCallId.len > 0:
      msg["tool_call_id"] = %m.toolCallId
    oaiMessages.add(msg)

  # 2. Construire la requête
  var body = %*{
    "model": provider.model,
    "messages": oaiMessages
  }
  if toolsSchema != nil:
    body["tools"] = toolsSchema

  # 3. Appel HTTP
  let response = await asyncPost(
    provider.baseUrl & "/chat/completions",
    $body,
    headers = @[
      ("Authorization", "Bearer " & provider.apiKey),
      ("Content-Type", "application/json")
    ]
  )

  # 4. Parser la réponse
  let data = parseJson(response)
  var msg = data["choices"][0]["message"]
  result = Message(role: Assistant, content: msg["content"].getStr(""))

  # 5. Gérer les tool calls
  if msg.hasKey("tool_calls"):
    for tc in msg["tool_calls"]:
      result.toolCalls.add(ToolCall(
        id: tc["id"].getStr(),
        name: tc["function"]["name"].getStr(),
        arguments: tc["function"]["arguments"].getStr()
      ))

method getEmbedding*(provider: CustomProvider, text: string): Future[seq[float]] {.async.} =
  let body = %*{
    "model": "mistral-embed",
    "input": text
  }
  let response = await asyncPost(
    provider.baseUrl & "/embeddings",
    $body,
    headers = @[
      ("Authorization", "Bearer " & provider.apiKey),
      ("Content-Type", "application/json")
    ]
  )
  let data = parseJson(response)
  for v in data["data"][0]["embedding"]:
    result.add(v.getFloat())
```

### 8.10. Améliorations proposées

1. **Provider pool** : Un meta-provider qui dispatche les requêtes entre plusieurs fournisseurs (round-robin, least-latency, fallback).
2. **Cache de réponses** : Un provider wrapper qui met en cache les réponses identiques (même messages + même modèle) pour économiser les appels.
3. **Streaming natif** : Ajouter une méthode `generateStream()` qui retourne un canal de tokens au fur et à mesure.
4. **Rate limiting intégré** : Chaque provider gère son propre rate limit avec backoff exponentiel.
5. **Métriques par provider** : Temps de réponse moyen, taux d'erreur, tokens par seconde.

---

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne — Providers (`src/providers/base.nim` et `src/providers/ollama.nim`)

#### Architecture polymorphe (`src/providers/base.nim`, lignes 7–75)

```nim
type
  LLMProvider* = ref object of RootObj

method generate*(provider: LLMProvider, messages: seq[Message],
    toolsSchema: JsonNode = nil, forceJson: bool = false): Future[Message] {.base, async.} =
  quit "To be implemented"

method getEmbedding*(provider: LLMProvider, text: string): Future[seq[float]] {.base, async.} =
  quit "To be implemented"

method countTokens*(provider: LLMProvider, text: string): int {.base.} =
  return text.len div 4

method getMaxContextTokens*(provider: LLMProvider): Future[int] {.base, async.} =
  return 8192

method supportsTools*(provider: LLMProvider): bool {.base.} =
  return true

method supportsVision*(provider: LLMProvider): bool {.base.} =
  return false

method isAlive*(provider: LLMProvider): Future[bool] {.base, async.} =
  return true

method generateStream*(provider: LLMProvider, messages: seq[Message],
    onChunk: StreamCallback, toolsSchema: JsonNode = nil): Future[Message] {.base, async.} =
  quit "Streaming not implemented for this provider."
```

**Design pattern utilisé : polymorphisme par vtable .**  
En Nim, `method` + `of RootObj` = dispatch dynamique au runtime (table des méthodes). Chaque sous-type (`OpenAIProvider`, `OllamaProvider`, etc.) surcharge les méthodes. `generate()` peut recevoir n'importe quel `LLMProvider` sans `if/elif` sur le type.

**La valeur par défaut de `countTokens`** est une heuristique naïve (`text.len div 4`). Les sous-types peuvent surcharger avec un tokenizer réel (Tiktoken pour OpenAI). Si non surchargée, l'estimation peut être inexacte de ±20%.

#### Ollama Provider (`src/providers/ollama.nim`, lignes 33–96)

```nim
method generate*(provider: OllamaProvider, messages: seq[Message],
    toolsSchema: JsonNode = nil, forceJson: bool = false): Future[Message] {.async.} =
  var lastError = ""
  for attempt in 0..<provider.maxRetries:           # Retry linéaire intégré
    try:
      let url = provider.baseUrl & "/v1/chat/completions"
      let response = await client.post(url, $body, headers)
      let respJson = parseJson(response.body)

      if respJson.hasKey("error"):
        lastError = respJson["error"]["message"].getStr("Unknown error")
        continue                              # Retry sur erreur API

      let msgJson = respJson["choices"][0]["message"]
      var resultMsg = Message(role: Assistant, content: msgJson{"content"}.getStr(""))

      # Extraction des tool_calls
      if msgJson.hasKey("tool_calls") and msgJson["tool_calls"].kind == JArray:
        for tc in msgJson["tool_calls"]:
          resultMsg.toolCalls.add(ToolCall(
            id: tc["id"].getStr(""),
            name: tc["function"]["name"].getStr(""),
            arguments: $tc["function"]["arguments"]   # ← cast en string
          ))
      return resultMsg

    except CatchableError as e:
      lastError = e.msg
      if attempt < provider.maxRetries - 1:
        await sleepAsync(1000 * (attempt + 1))   # Backoff linéaire : 1s, 2s, 3s
    finally:
      client.close()
```

**Observation critique : le retry est dupliqué dans chaque provider.**  
Ollama, OpenAI, Anthropic... Reprennent tous la même logique : boucle for + catch + sleep. C'est une **duplication de code** que le module `src/resilience/http_client.nim` (ajouté dans ce manuel) factorise via `resilientPost()`.

### Idées d'amélioration (partiellement implémentées via resilience/http_client.nim)

- **Factoriser le retry** : Utiliser `resilientPost()` pour tous les providers au lieu de copier la logique retry dans chaque fichier.
- **Circuit breaker par provider** : Si un provider échoue 5 fois de suite (ex: Ollama down), ouvrir le circuit et rediriger automatiquement vers un provider de secours.
- **Cache d'embeddings** : `getEmbedding` est coûteux. Mettre en cache les embeddings déjà calculés (hash du texte → vecteur) pour réduire les appels réseau.
- **Cost tracking** : Ajouter un champ `totalCost` dans `LLMProvider` qui accumule le prix des tokens utilisés pour avoir un budget en temps réel.



---

*Voir aussi : Chapitre 9 (Configuration), Chapitre 14 (Fournisseurs), Chapitre 34 (Tracing).*
