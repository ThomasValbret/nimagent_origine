## Chapitre 14 — Fonctionnement interne des fournisseurs

### 9.1. Le protocole de communication HTTP/JSON

Tous les fournisseurs communiquent via HTTP POST. Le format standard (OpenAI) :

```
POST /v1/chat/completions
Headers:
  Authorization: Bearer sk-...
  Content-Type: application/json

Body:
{
  "model": "gpt-4o",
  "messages": [
    {"role": "system", "content": "..."},
    {"role": "user", "content": "..."}
  ],
  "tools": [{"type": "function", "function": {"name": "...", ...}}]
}
```

La réponse :
```json
{
  "choices": [{
    "message": {
      "role": "assistant",
      "content": "...",
      "tool_calls": [{"id": "...", "function": {"name": "...", "arguments": "..."}}]
    }
  }],
  "usage": {"prompt_tokens": 150, "completion_tokens": 50, "total_tokens": 200}
}
```

### 9.2. Conversion de formats (OAI ↔ Anthropic ↔ Gemini)

nimagent utilise le format OpenAI en interne (Message/ToolCall). Chaque provider convertit :

**Anthropic** : Pas de `role: system` dans les messages. Le system prompt va dans un paramètre séparé :
```nim
# Conversion interne
var systemPrompt = ""
var apiMessages: seq[JsonNode]
for m in messages:
  if m.role == System:
    systemPrompt = m.content
  else:
    apiMessages.add(convertToAnthropicFormat(m))
```

**Gemini** : Utilise `functionCall` et `functionResponse` au lieu de `tool_calls` :
```nim
# Conversion OAI → Gemini
let geminiMsg = %*{
  "role": "user",  # Gemini n'a que user et model
  "parts": [{"text": m.content}]
}
```

### 9.3. Embeddings — Que sont les vecteurs sémantiques ?

Un **embedding** est une représentation numérique d'un texte — un vecteur de nombres flottants. Deux textes sémantiquement proches auront des vecteurs proches (similarité cosinus élevée).

```
"Le chat dort sur le canapé" → [0.12, -0.34, 0.56, ..., 0.78]  (1536 nombres)
"Le félin repose sur le sofa" → [0.11, -0.32, 0.55, ..., 0.77]  (très proche !)
"La voiture roule vite"       → [0.89, 0.12, -0.45, ..., 0.01]  (très différent)
```

Utilisé pour :
- **Recherche sémantique** (RAG) : Trouver les documents les plus pertinents pour une requête
- **Clustering** : Grouper des textes similaires
- **Memory retrieval** : Retrouver les souvenirs les plus pertinents

### 9.4. safeGetEmbedding — Le wrapper de sécurité

```nim
proc safeGetEmbedding*(provider: LLMProvider, text: string): Future[seq[float]] {.async.} =
  try:
    return await provider.getEmbedding(text)
  except Exception:
    return @[]  # Vecteur vide en cas d'erreur
```

Pourquoi ce wrapper ? Parce que :
- Certains providers (Anthropic) ne supportent pas les embeddings → exception
- Le réseau peut échouer → exception
- Un embedding vide est préférable à un crash de l'agent

### 9.5. Gestion des erreurs réseau et retry

Le provider Ollama implémente un retry automatique :

```nim
# Dans le code Ollama
for attempt in 1..maxRetries:
  try:
    return await callLLM()
  except:
    if attempt == maxRetries: raise
    await sleepAsync(1000 * attempt)  # Backoff linéaire
```

Pour les autres providers, vous pouvez ajouter un retry via un hook `onError` ou en enveloppant le provider.

### 9.6. Améliorations proposées

1. **Circuit breaker** : Un provider wrapper qui «ouvre le circuit» après N échecs consécutifs, empêchant les appels pendant un temps de refroidissement.
2. **Request signing** : Signer les requêtes avec HMAC pour les deployments sécurisés.
3. **Compression** : Compresser les payloads JSON (gzip) pour les grands contextes.
4. **Connection pooling** : Réutiliser les connexions HTTP entre les appels.
5. **Modèle local fallback** : Si le provider cloud échoue, basculer automatiquement sur Ollama.

---

# PARTIE IV — MÉMOIRE

---

---

# Partie IV — Mémoire

Neuf chapitres pour comprendre toutes les couches de mémoire : de la plus simple à la plus autonome.

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne du Chapitre 9

*Cette section est destinée aux contributeurs et utilisateurs avancés.*


---

*Voir aussi : Chapitre 15 (Mémoire vectorielle), Chapitre 16 (Mémoire épisodique), Chapitre 18 (Mémoire de travail).*
