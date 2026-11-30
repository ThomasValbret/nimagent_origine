# Chapter 54 – Implémentations de providers : Anthropic, Gemini, Llama.cpp, LM Studio, OpenAI

## 🎓 Guide du débutant

Chaque provider a une API légèrement différente. Ce chapitre montre le code réel pour les implémenter.

| Provider | Usage | Local/Cloud |
|---|---|---|
| **OpenAI** | GPT-3.5, GPT-4 | Cloud |
| **Anthropic** | Claude 3 | Cloud |
| **Gemini** | Google Gemini | Cloud |
| **llama.cpp** | Modèles locaux (Llama, Mistral, etc.) | Local |
| **LM Studio** | Interface graphique locale | Local |

### Différences clés

| Aspect | OpenAI/Anthropic | Gemini | llama.cpp/LM Studio |
|---|---|---|---|
| **System prompt** | Message `system` dans le tableau | Champ `systemInstruction` séparé | Message `system` |
| **Headers** | `Authorization: Bearer` | `x-goog-api-key` | Aucun (local) |
| **Endpoint** | `/v1/chat/completions` | `/v1beta/models/...:generateContent` | `/v1/chat/completions` |
| **JSON mode** | `response_format: {type: "json_object"}` | Non natif | Dépend du modèle |
| **Embeddings** | Oui | Oui (via endpoint séparé) | Non |

---

## 🔧 Guide du développeur

### Anthropic — Claude 3

```nim
type
  AnthropicProvider* = ref object of LLMProvider
    apiKey*: string
    model*: string

method generate*(provider: AnthropicProvider, messages: seq[Message],
    toolsSchema: JsonNode = nil, forceJson: bool = false): Future[Message] {.async.} =
  let client = newHttpCompatClient(@[
    ("x-api-key", provider.apiKey),
    ("anthropic-version", "2023-06-01")
  ])
```

**Spécificité Anthropic** : Le `system` prompt est concaténé dans une variable `systemPrompt` et envoyé dans le champ `system` du JSON, pas comme un message dans le tableau `messages`.

### Gemini — Google

```nim
method generate*(provider: GeminiProvider, messages: seq[Message],
    toolsSchema: JsonNode = nil, forceJson: bool = false): Future[Message] {.async.} =
  var systemInstruction: JsonNode = nil
  var contents = newJArray()

  for msg in messages:
    if msg.role == System:
      systemInstruction = %*{"role": "user", "parts": [{"text": msg.content}]}
    elif msg.role == User:
      contents.add(%*{"role": "user", "parts": [{"text": msg.content}]})
```

**Spécificité Gemini** : Le format `parts` avec `role: user`/`model`. Le champ `systemInstruction` est séparé du tableau `contents`.

### Llama.cpp — 100% offline

```nim
proc newLlamaCppProvider*(baseUrl: string = "http://localhost:8080"): LlamaCppProvider =
  LlamaCppProvider(baseUrl: baseUrl, model: "local-model")
```

Par défaut, `llama-server` écoute sur le port 8080.

### LM Studio — OpenAI-compatible

```nim
proc newLMStudioProvider*(baseUrl: string = "http://localhost:1234/v1"): LMStudioProvider =
  LMStudioProvider(baseUrl: baseUrl, model: "local-model")
```

LM Studio expose une API **100% compatible OpenAI** sur le port 1234.

---

## 🔬 Expert Corner

### Implémentations internes (`src/providers/`)

#### Anthropic (`src/providers/anthropic.nim`, lignes 12–50)

```nim
type
  AnthropicProvider* = ref object of LLMProvider
    apiKey*: string
    model*: string

proc newAnthropicProvider*(apiKey: string,
  model: string = "claude-3-haiku-20240307"): AnthropicProvider =
  AnthropicProvider(apiKey: apiKey, model: model)

method generate*(provider: AnthropicProvider, messages: seq[Message],
    toolsSchema: JsonNode = nil, forceJson: bool = false): Future[Message] {.async.} =
  let client = newHttpCompatClient(@[
    ("x-api-key", provider.apiKey),
    ("anthropic-version", "2023-06-01"),
    ("content-type", "application/json")
  ])

  var apiMessages = newJArray()
  var systemPrompt = ""
  for msg in messages:
    if msg.role == System:
      systemPrompt &= msg.content & "\n"
    else:
      apiMessages.add(%*{"role": $msg.role, "content": msg.content})

  var body = %*{
    "model": provider.model,
    "max_tokens": 4096,
    "system": systemPrompt,
    "messages": apiMessages
  }
```

**Pourquoi `systemPrompt` est concaténé ?** Anthropic accepte un seul champ `system` (string). Si l'utilisateur envoie plusieurs messages `System`, ils sont fusionnés avec des sauts de ligne.

#### Gemini (`src/providers/gemini.nim`, lignes 12–55)

```nim
type
  GeminiProvider* = ref object of LLMProvider
    apiKey*: string
    model*: string

method generate*(provider: GeminiProvider, messages: seq[Message],
    toolsSchema: JsonNode = nil, forceJson: bool = false): Future[Message] {.async.} =
  let client = newHttpCompatClient(@[("Content-Type", "application/json")])

  var contents = newJArray()
  var systemInstruction: JsonNode = nil

  for msg in messages:
    if msg.role == System:
      systemInstruction = %*{"role": "user", "parts": [{"text": msg.content}]}
    elif msg.role == User:
      contents.add(%*{"role": "user", "parts": [{"text": msg.content}]})
    elif msg.role == Assistant:
      contents.add(%*{"role": "model", "parts": [{"text": msg.content}]})

  let url = fmt"https://generativelanguage.googleapis.com/v1beta/models/{provider.model}:generateContent?key={provider.apiKey}"
```

**Pourquoi `Assistant → model` ?** L'API Gemini n'utilise pas `assistant` mais `model`. C'est une différence de terminologie qui doit être traduite.

#### Llama.cpp (`src/providers/llamacpp.nim`, lignes 12–40)

```nim
type
  LlamaCppProvider* = ref object of LLMProvider
    baseUrl*: string
    model*: string

proc newLlamaCppProvider*(baseUrl: string = "http://localhost:8080",
                          model: string = "local-model"): LlamaCppProvider =
  LlamaCppProvider(baseUrl: baseUrl, model: model)

method generate*(provider: LlamaCppProvider, messages: seq[Message],
    toolsSchema: JsonNode = nil, forceJson: bool = false): Future[Message] {.async.} =
  let client = newHttpCompatClient(newJsonHeaders())
  defer: client.close()

  var apiMessages = newJArray()
  for msg in messages:
    let roleStr = case msg.role:
      of System: "system"
      of User: "user"
      of Assistant: "assistant"
      of Tool: "tool"
    apiMessages.add(%*{"role": roleStr, "content": msg.content})

  let body = %*{
    "model": provider.model,
    "messages": apiMessages,
    "temperature": 0.7
  }

  let response = await client.post(provider.baseUrl & "/v1/chat/completions", $body)
```

**Pourquoi `defer: client.close()` ?** `defer` garantit que la socket est fermée même si une exception est levée pendant le `post`. Sans cela, chaque appel laisserait une socket ouverte, épuisant les descripteurs de fichiers.

#### OpenAI (`src/providers/openai_compatible.nim`, lignes 12–50)

```nim
type
  OpenAIProvider* = ref object of LLMProvider
    apiKey*: string
    model*: string
    baseUrl*: string

proc newOpenAIProvider*(apiKey: string, model = "gpt-3.5-turbo",
  baseUrl = "https://api.openai.com/v1"): OpenAIProvider =
  OpenAIProvider(apiKey: apiKey, model: model, baseUrl: baseUrl)

method generate*(provider: OpenAIProvider, messages: seq[Message],
    toolsSchema: JsonNode = nil, forceJson: bool = false): Future[Message] {.async.} =
  let client = newHttpCompatClient()
  defer: client.close()

  let headers = @[
    ("Content-Type", "application/json"),
    ("Authorization", "Bearer " & provider.apiKey)
  ]

  var apiMessages = newJArray()
  for msg in messages:
    apiMessages.add(%*{"role": $msg.role, "content": msg.content})

  var body = %*{
    "model": provider.model,
    "messages": apiMessages
  }

  if toolsSchema != nil and toolsSchema.len > 0:
    body["tools"] = toolsSchema
    body["tool_choice"] = "auto"

  if forceJson:
    body["response_format"] = %*{"type": "json_object"}

  let response = await client.post(provider.baseUrl & "/chat/completions", $body, headers)
```

**Pourquoi `tool_choice: auto` ?** Cela dit à OpenAI de décider automatiquement s'il faut appeler un outil ou répondre directement. `none` forcerait une réponse texte, `required` forcerait un appel d'outil.

#### LM Studio (`src/providers/lmstudio.nim`, lignes 12–40)

```nim
type
  LMStudioProvider* = ref object of LLMProvider
    baseUrl*: string
    model*: string

proc newLMStudioProvider*(baseUrl = "http://localhost:1234/v1",
                          model = "local-model"): LMStudioProvider =
  LMStudioProvider(baseUrl: baseUrl, model: model)

method generate*(provider: LMStudioProvider, messages: seq[Message],
    toolsSchema: JsonNode = nil, forceJson: bool = false): Future[Message] {.async.} =
  let client = newHttpCompatClient()
  let headers = @[("Content-Type", "application/json")]

  var apiMessages = newJArray()
  for msg in messages:
    let roleStr = case msg.role:
      of System: "system"
      of User: "user"
      of Assistant: "assistant"
      of Tool: "tool"
    apiMessages.add(%*{"role": roleStr, "content": msg.content})

  let body = %*{
    "model": provider.model,
    "messages": apiMessages,
    "temperature": 0.7,
    "stream": false
  }

  let response = await client.post(provider.baseUrl & "/chat/completions", $body, headers)
```

**Pourquoi `stream: false` ?** LM Studio supporte le streaming, mais l'implémentation actuelle utilise `await post()` qui lit la réponse complète. Le streaming nécessiterait une logique `chunk` par `chunk`.

### Idées d'amélioration (non implémentées)

1. **Provider fallback** : Si OpenAI échoue (rate limit), basculer automatiquement vers Anthropic puis Gemini, avec une configuration de chaîne de fallback.
2. **Streaming unifié** : Implémenter `generateStream()` pour tous les providers, retournant un `AsyncIterator[Chunk]`.
3. **Batching** : Envoyer plusieurs requêtes simultanées au même provider via `client.multiPost()`.
4. **Embeddings unifiés** : Créer `getEmbedding()` pour chaque provider supportant les embeddings, avec normalisation automatique (L2 norm).
5. **Cache de réponse** : Cacher les réponses des providers locaux (llama.cpp, LM Studio) pour éviter de relancer le modèle sur des prompts identiques.

---

*Voir aussi : Chapitre 13 (Providers), Chapitre 14 (Fournisseurs internes), Chapitre 44 (Résilience).*