# Chapter 55 – Couche HTTP compatible : Chronos et asyncdispatch

## 🎓 Guide du débutant

**Chronos** et **asyncdispatch** sont deux bibliothèques async pour Nim. Elles sont **incompatibles** : vous ne pouvez pas mélanger du code Chronos avec du code asyncdispatch.

| Bibliothèque | Approche | Usage |
|---|---|---|
| **asyncdispatch** | Legacy, stdlib | Développement rapide, tests |
| **Chronos** | Production, zero-GC | Haute performance, temps réel |

Le fichier `utils/http_compat.nim` résout ce problème : tous les providers utilisent `HttpCompatClient` au lieu d'appeler directement `AsyncHttpClient` ou `HttpSessionRef`.

### 55.1. Pourquoi une couche d'abstraction ?

Sans `http_compat` :
```
Provider Ollama → importe asyncdispatch
Provider Anthropic → importe asyncdispatch
Réseau Swarm → importe asyncdispatch
Mais Harness → veut Chronos
→ ERREUR DE COMPILATION
```

Avec `http_compat` :
```
Tous les modules → importent http_compat
Compile avec -d:useChronos → utilise Chronos
Compile sans flag → utilise asyncdispatch
```

### 55.2. Utilisation basique

```nim
import nimagent/utils/http_compat

let client = newHttpCompatClient(@[("Authorization", "Bearer token")])
let response = await client.post("https://api.openai.com/v1/chat/completions", body)
if response.is2xx:
  echo response.body
else:
  echo "Erreur : ", response.code
client.close()
```

---

## 🔧 Guide du développeur

### Headers compatibles

La couche accepte des headers sous forme de `seq[(string, string)]` peu importe le backend :

```nim
let headers = @[
  ("Content-Type", "application/json"),
  ("Authorization", "Bearer " & apiKey)
]
```

### Réponse unifiée

```nim
type HttpCompatResponse = object
  code*: int      # 200, 404, 500, etc.
  body*: string   # Corps de la réponse
  is2xx*: bool    # true si 200 ≤ code < 300
```

### Compilation conditionnelle

```bash
# Mode Chronos (production)
nim c -d:useChronos -o:bin/agent src/main.nim

# Mode asyncdispatch (développement)
nim c -o:bin/agent src/main.nim
```

---

## 🔬 Expert Corner

### Implémentation interne (`src/utils/http_compat.nim`)

#### Architecture `when defined` (lignes 12–70)

```nim
when defined(useChronos):
  import chronos/apps/http/httpclient

  type
    HttpCompatClient* = ref object
      session: HttpSessionRef
      defaultHeaders: seq[(string, string)]

    HttpCompatResponse* = object
      code*: int
      body*: string
      is2xx*: bool

  proc newHttpCompatClient*(defaultHeaders: seq[(string, string)] = @[]): HttpCompatClient =
    HttpCompatClient(
      session: HttpSessionRef.new(),
      defaultHeaders: defaultHeaders
    )

else:
  import std/[httpclient, httpcore]

  type
    HttpCompatClient* = ref object
      client: AsyncHttpClient

  proc newHttpCompatClient*(defaultHeaders: seq[(string, string)] = @[]): HttpCompatClient =
    let headers = newHttpHeaders()
    for (k, v) in defaultHeaders:
      headers[k] = v
    HttpCompatClient(
      client: newAsyncHttpClient(headers = headers)
    )
```

**Double implémentation** : Le même fichier contient DEUX implémentations complètes. Le compilateur Nim compile uniquement celle correspondant au flag.

**API identique** : Les signatures `get()` et `post()` sont identiques dans les deux branches. Le reste du code ne sait pas quel backend est utilisé.

#### Mode Chronos (`post`, ligne 55)

```nim
proc post*(client: HttpCompatClient, url: string, body: string,
           headers: seq[(string, string)] = @[]): Future[HttpCompatResponse] {.async.} =
  var allHeaders = client.defaultHeaders
  for h in headers:
    allHeaders.add(h)

  let headerTuples = toChronosHeaders(allHeaders)
  let bodyBytes = cast[seq[byte]](body)

  let requestRes = HttpClientRequestRef.post(
    client.session, url, headers = headerTuples, body = bodyBytes)

  if requestRes.isErr:
    return HttpCompatResponse(code: 0, body: "", is2xx: false)

  let request = requestRes.get()
  let response = await request.send()
  let respBodyBytes = await response.getBodyBytes()
  let respBodyStr = cast[string](respBodyBytes)
  let code = response.status

  return HttpCompatResponse(code: code, body: respBodyStr, is2xx: code >= 200 and code < 300)
```

**Pourquoi `cast[seq[byte]](body)` ?** Chronos attend des bytes, pas des strings. Le cast est sûr car `string` et `seq[byte]` ont le même layout en mémoire en Nim.

**Pourquoi `requestRes.isErr` au lieu d'exception ?** Chronos utilise le type `Result[T, E]` (inspiré de Rust) pour la gestion d'erreurs explicite. Si la requête est invalide (URL malformée), `isErr` est vrai au lieu de lever une exception.

#### Mode asyncdispatch (`post`, ligne 140)

```nim
proc post*(client: HttpCompatClient, url: string, body: string,
           headers: seq[(string, string)] = @[]): Future[HttpCompatResponse] {.async.} =
  let headersTable = newHttpHeaders()
  for (k, v) in headers:
    headersTable[k] = v

  let response = await client.client.post(url, body, headersTable)
  let bodyStr = await response.body

  return HttpCompatResponse(
    code: response.code.int,
    body: bodyStr,
    is2xx: response.code.int >= 200 and response.code.int < 300
  )
```

**Différence architecturale** : asyncdispatch utilise des exceptions (`try/except`) pour les erreurs réseau, tandis que Chronos utilise `Result`. La couche `http_compat` normalise en retournant `code: 0` en cas d'échec silencieux (Chronos) ou en laissant l'exception remonter (asyncdispatch). Cette asymétrie est documentée mais pas entièrement résolue.

### Conversion de headers

```nim
proc toChronosHeaders(headers: seq[(string, string)]): seq[HttpHeaderTuple] =
  result = @[]
  for (name, value) in headers:
    result.add((name, value))
```

**Pourquoi convertir ?** `HttpHeaderTuple` est un type spécifique à Chronos. Même si c'est structurellement identique à `(string, string)`, Nim ne considère pas les tuples nommés comme compatibles implicitement.

### Idées d'amélioration (non implémentées)

1. **Timeout configurable** : Actuellement, ni Chronos ni asyncdispatch n'ont de timeout explicite dans cette couche. Ajouter `timeoutMs` à `get`/`post` et annuler la requête si le délai est dépassé.
2. **Retry intégré** : Intégrer la logique de retry exponentiel du module `resilience/http_client.nim` directement dans `http_compat` pour que tous les providers en bénéficient automatiquement.
3. **Streaming** : Ajouter `postStream()` qui retourne un `AsyncIterator[Chunk]` au lieu d'une réponse complète. Nécessaire pour les modèles qui génèrent des tokens petit à petit.
4. **Connection pooling** : En mode Chronos, `HttpSessionRef` gère déjà un pool de connexions. En mode asyncdispatch, chaque `AsyncHttpClient` crée une nouvelle connexion. Normaliser le pooling entre les deux backends.
5. **Middleware** : Ajouter une chaîne de middleware (logging, compression, cache) qui s'exécute autour de chaque requête sans modifier le code des providers.

---

*Voir aussi : Chapitre 5 (Async), Chapitre 13 (Providers), Chapitre 44 (Résilience), Chapitre 54 (Provider Implementations).*