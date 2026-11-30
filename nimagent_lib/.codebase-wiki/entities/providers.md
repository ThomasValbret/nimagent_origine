---
id: providers
type: entity
last_updated: "2026-05-14"
---
# providers

> **Summary**: Connecteurs LLM multi-modèles avec abstraction polymorphe LLMProvider, introspection capabilities, embeddings, streaming stub, et configuration runtime (setBaseUrl/setApiKey/setModel).

## Location
- `src/providers/base.nim` — classe abstraite `LLMProvider`
- `src/providers/openai_compatible.nim` — OpenAI / compatibles
- `src/providers/anthropic.nim` — Anthropic Claude
- `src/providers/ollama.nim` — Ollama local
- `src/providers/lmstudio.nim` — LM Studio
- `src/providers/llamacpp.nim` — llama.cpp server
- `src/providers/gemini.nim` — Google Gemini

---

## Théorie : Design polymorphe

**Pourquoi une classe de base ?** Chaque provider (OpenAI, Ollama, etc.) implémente le même contrat mais avec des détails HTTP différents :
- Format JSON de la requête (OpenAI `messages[]` vs Ollama `prompt`)
- Headers d'authentification (Bearer vs clé API)
- Endpoint (v1/chat/completions vs /api/generate)
- Capacités (vision, tools, streaming)

**Avantage Nim** : les `method` Nim sont des fonctions virtuelles résolues à la compilation via RTTI. Pas d'overhead de vtable comme en C++ — le compilateur Nim génère un saut direct vers l'implémentation.

```
              LLMProvider (base)
         /        |        \        \
    OpenAI    Anthropic   Ollama   Gemini
    generate   generate   generate  generate
```

---

## Tableau comparatif des providers

| Provider | Local/Cloud | Tools | Vision | Streaming | Retry | Modèle par défaut |
|----------|-------------|-------|--------|-----------|-------|-------------------|
| OpenAI | Cloud | ✅ | ✅ gpt-4o | 🟡 stub | ❌ | gpt-3.5-turbo |
| Anthropic | Cloud | ✅ | ✅ Claude 3 | 🟡 stub | ❌ | (configurable) |
| Ollama | **Local** | ✅ | 🟡 | 🟡 stub | ✅ 3 retries | llama3 |
| LMStudio | **Local** | ✅ | ❌ | 🟡 stub | ❌ | (configurable) |
| llama.cpp | **Local** | ✅ | ❌ | 🟡 stub | ❌ | local-model |
| Gemini | Cloud | ✅ | ✅ | 🟡 stub | ❌ | (configurable) |

**Local vs Cloud** : Ollama/LMStudio/llama.cpp tournent sur la machine. Zéro coût API, zéro latence réseau externe, confidentialité totale. OpenAI/Anthropic/Gemini nécessitent une connexion internet et une clé API.

---

## Configuration runtime (setBaseUrl / setApiKey / setModel)

**Nouveauté 2026-05-14** : trois méthodes virtuelles pour reconfiguration post-compilation.

### Exemple : bascule Ollama ↔ OpenAI
```nim
let agent = newAgent("Flex", provider)
agent.allowedRuntimeConfigs = {cfgProvider}

# Bascule vers Ollama local
agent.applyRuntimeConfig(%*{
  "provider": {
    "baseUrl": "http://localhost:11434/v1",
    "model": "llama3.2"
  }
})

# Bascule vers OpenAI cloud
agent.applyRuntimeConfig(%*{
  "provider": {
    "baseUrl": "https://api.openai.com/v1",
    "apiKey": "sk-...",
    "model": "gpt-4o"
  }
})
```

### Implémentation par provider
```nim
# OpenAI
method setBaseUrl*(p: OpenAIProvider, url: string) = p.baseUrl = url
method setApiKey*(p: OpenAIProvider, key: string) = p.apiKey = key
method setModel*(p: OpenAIProvider, model: string) = p.model = model

# Ollama
method setBaseUrl*(p: OllamaProvider, url: string) = p.baseUrl = url.strip(chars={'/'})
method setModel*(p: OllamaProvider, model: string) = p.model = model
```

---

## isAlive — Health check

```nim
let provider = newOpenAIProvider("sk-test")
let alive = await provider.isAlive()
# → true si HTTP 200 sur /models
```

Utilisation : vérifier la connectivité avant de lancer un agent critique.

## getAvailableModels

```nim
let models = await provider.getAvailableModels()
# OpenAI → ["gpt-4o", "gpt-4o-mini", "gpt-3.5-turbo", ...]
# Ollama → ["llama3.2", "mistral", ...]
```

## safeGetEmbedding — Fallback sûr

```nim
let emb = await safeGetEmbedding(provider, "hello world")
# → seq[float] si succès
# → @[] si échec (pas de crash)
```

Usage typique : RAG. Si l'embedding échoue, la recherche sémantique retourne vide au lieu de crasher.

---

## Streaming (stub)

```nim
method generateStream*(provider, messages, onChunk, toolsSchema): Future[Message] {.base.} =
  raise newException(CatchableError, "Streaming not implemented")
```

Tous les providers héritent ce stub. L'implémentation réelle nécessite un parser SSE (Server-Sent Events). C'est une amélioration prioritaire (voir improvements.md).

---

## countTokens — Heuristique et overrides

```nim
# Base (tous les providers)
method countTokens*(provider, text): int = text.len div 4

# OpenAI pourrait override avec tiktoken
# Ollama pourrait override avec le tokenizer natif du modèle
```

Le `TokenCounter` pluggable (E6) permet de brancher un compteur précis sans modifier chaque provider.

---

## Évolution
- ✅ `setBaseUrl`/`setApiKey`/`setModel` ajoutés (2026-05-14)
- 🟡 Streaming non implémenté
- 🟡 Retry : seul Ollama a `maxRetries`

---
*Last updated: 2026-05-14*
