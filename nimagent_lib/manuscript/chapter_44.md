# Chapter 44 – Résilience HTTP : Retry, Circuit Breaker et Deduplication

## 🎓 Guide du débutant

Appeler un LLM via le réseau est risqué : timeout, rate limit, panne temporaire. Le module `src/resilience/http_client.nim` encapsule ces risques.

### 39.1. Retry exponentiel avec jitter

```nim
import nimagent/resilience/http_client

let (code, body) = await resilientPost(
  "https://api.openai.com/v1/chat/completions",
  body = jsonPayload,
  headers = @[("Authorization", "Bearer " & apiKey)]
)
# Si le code est 429 (rate limit) ou 503 (indisponible),
# le client réessaie automatiquement jusqu'à 3 fois
# avec des délais de 500ms, 1000ms, 2000ms (+ jitter ±20%)
```

### 39.2. Circuit breaker

Si un provider échoue 5 fois de suite, le circuit s'**ouvre** : les appels suivants échouent immédiatement pendant 30 secondes, puis une requête de test est autorisée (half-open).

```nim
let cb = newCircuitBreaker(
  CircuitBreakerConfig(failureThreshold: 5, resetTimeoutMs: 30000)
)

let (code, body) = await resilientRequest("POST", url, payload, @[],
  breaker = cb)

if code == 503 and body.contains("Circuit breaker is OPEN"):
  echo "Provider temporairement indisponible, basculement vers backup..."
```

### 39.3. Deduplication (cache de requêtes)

Deux utilisateurs posant la même question en même temps : une seule requête est envoyée au LLM, la deuxième reçoit la réponse du cache.

```nim
let cache = newDedupCache(ttlSeconds = 60)

# Requête A
let r1 = await resilientGet(url, headers, cache = cache)
# Requête B (même URL + body dans les 60s) → cache hit
let r2 = await resilientGet(url, headers, cache = cache)
```

## 🔬 Expert Corner

### Backoff exponentiel + jitter (`src/resilience/http_client.nim`, lignes 92–98)

```nim
proc calculateDelay*(policy: RetryPolicy, attempt: int): int =
  let base = float(policy.baseDelayMs) * pow(policy.exponentialBase, float(attempt - 1))
  let capped = min(base, float(policy.maxDelayMs))
  let jitter = float(rand(100)) / 100.0 * capped * 0.2  # ±20%
  result = int(capped + jitter)
```

**Sans jitter**, un rate limit syncronise tous les clients : si 10 agents relancent exactement après 1s, ils se bloquent à nouveau. Le jitter les **déphase**.

### Comparaison avec le retry existant

Le provider Ollama (`src/providers/ollama.nim`) implémente son propre retry linéaire :
```nim
for attempt in 0..<provider.maxRetries:
  ...
  except:
    await sleepAsync(1000 * (attempt + 1))   # 1s, 2s, 3s — linéaire
```

Le module `resilience` offre :
- Backoff **exponentiel** (500ms → 1000ms → 2000ms)
- **Jitter**
- **Circuit breaker** partagé
- **Deduplication**
- **Timeout configurable**

Intégration recommandée : remplacer les boucles retry linéaires par `resilientPost` dans chaque provider.

### Idées futures (non implémentées)

- **Balking pattern** : Refuser une requête si le système est en surcharge, au lieu de l'accepter et de la faire attendre infiniment.
- **Adaptive timeout** : Réduire le timeout quand le circuit est déjà ouvert, pour libérer des ressources.
- **Load shedding** : Si la file d'attente dépasse 100 requêtes, rejeter immédiatement avec un code 503 propre.

---

*Voir aussi : Chapitre 34 (Tracing), Chapitre 39 (Active Inference), Chapitre 41 (Tests).*
