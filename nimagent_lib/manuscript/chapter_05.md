# Chapter 5 – Async/await, Futures et JSON en Nim

Ce chapitre est probablement le plus important des prérequis. **Tous** les appels à un LLM dans nimagent sont asynchrones : une requête peut prendre plusieurs secondes, et l'agent ne doit pas bloquer en attendant.

## Le problème de la synchronisation

```nim
# ❌ Approche bloquante (imaginez)
proc fetchLLM(prompt: string): string =
  sleep(5000)   # Bloque le thread 5 secondes
  return "Réponse"

# Si plusieurs utilisateurs appellent en même temps,
# ils s'attendent les uns les autres.
```

Nim résout cela avec `Future[T]` et l'asynchrone léger.

## `Future[T]` : promesse de valeur future

```nim
import std/asyncdispatch

# Une `Future` est une promesse : "cette valeur existera plus tard"
var f: Future[string]

# Quand la `Future` est résolue (terminée) :
assert f.finished == true
assert f.failed == false
```

La différence avec un `thread` : un thread OS pèse ~2 Mo de stack. Une `Future` est juste un objet en heap (~64 octets). On peut en avoir des milliers sans ralentir le système.

## `async` / `await`

```nim
import std/[asyncdispatch, httpclient]

proc askOpenAI*(prompt: string): Future[string] {.async.} =
  ## `{.async.}` transforme la fonction :
  ## - Le type de retour devient Future[T]
  ## - Chaque `await` sauvegarde l'état local et reprend quand la Future est prête
  ## - Le thread CPU n'est jamais bloqué pendant l'attente

  let client = newAsyncHttpClient()
  let response = await client.getContent("https://api.openai.com/...")
  ## ↑ `await` pause ici, le CPU fait autre chose, et reprend
  ##   quand la réponse HTTP arrive.
  client.close()
  return response

# Appel
let answer = waitFor askOpenAI("Bonjour")
```

| Mot-clé | Signification |
|---|---|
| `async` | Transforme la proc en machine à état. Tout `await` est un point de suspension. |
| `await` | Attend passivement. Le thread CPU passe à une autre `Future` en attente. |
| `waitFor` | Bloque **l'appelant** jusqu'à ce que la `Future` se termine. À utiliser au point d'entrée (main). |

## `all` et gestion de multiples appels

```nim
proc askMany(prompts: seq[string]): Future[seq[string]] {.async.} =
  var futures: seq[Future[string]] = @[]
  for p in prompts:
    futures.add(askOpenAI(p))    # Chaque appel démarre immédiatement

  # Attend que TOUTES les requêtes soient terminées
  return await all(futures)
  # ↑ Si 5 requêtes : 5 appels lancés en parallèle, pas séquentiellement
```

## Sérialisation JSON (`std/json`)

```nim
import std/json

# Construction
let obj = %*{
  "model": "gpt-4o",
  "messages": [
    {"role": "user", "content": "Bonjour"}
  ],
  "temperature": 0.7
}
# Le symbole `%*` transforme une expression Nim en JsonNode

# Extraction
let model = obj["model"].getStr()
let temp  = obj["temperature"].getFloat()

# Vérification d'existence
if obj.hasKey("tools"):
  for tool in obj["tools"].getElems():
    echo tool["function"]["name"].getStr()

# Conversion inverse (string)
let jsonString = $obj
```

## JSON asynchrone et streaming

```nim
proc streamLLM*(url: string): Future[void] {.async.} =
  let client = newAsyncHttpClient()

  # Callback appelé à chaque chunk reçu
  proc onReceiveLine(line: string) {.async.} =
    if line.startsWith("data: "):
      let data = line[6..^1]
      if data != "[DONE]":
        let json = parseJson(data)
        let chunk = json["choices"][0]["delta"]["content"].getStr
        stdout.write(chunk)

  await client.get(url, onReceiveLine)
```

---

## 🔬 Expert Corner — Le runtime async de Nim

### Qu'est-ce qu'une `Future` sous le capot ?

```nim
type
  FutureBase* = ref object
    state: FutureState         ## Pending / Finished / Failed / Cancelled
    callbacks: seq[proc ()]    ## Fonctions à appeler quand terminé
    error: ref Exception         ## Si state == Failed

  Future*[T] = ref object of FutureBase
    value: T                   ## Résultat, rempli quand Finished
```

`await f` compile vers :
1. Enregistrer le reste de la fonction dans `f.callbacks`
2. Retourner immédiatement (débloquer le thread)
3. Quand `f` est terminée, le callback reprend l'exécution là où on s'était arrêté

### Deux backends async

| Backend | Fichier | Usage |
|---|---|---|
| `asyncdispatch` | `std/asyncdispatch` | Défaut, mature |
| `chronos` | `chronos` (nimble) | Plus rapide, sans locks globaux, privilégiable en production |

nimagent supporte les deux : `when defined(useChronos)` bascule sur `chronos`.

### Piège de `waitFor` dans du code `async`

```nim
proc outer() {.async.} =
  # waitFor inner()   # ❌ NE JAMAIS FAIRE !
  await inner()        # ✅ Toujours `await` dans du code `async`
```

`waitFor` crée une boucle d'événements temporaire. L'appeler dans du code `async` imbrique des boucles et crée des deadlocks difficiles à déboguer.

### Idées d'amélioration (non implémentées)

- **Timeout cancellation** : Annuler une `Future` en cours si elle dépasse un délai, pour libérer les ressources réseau.
- **Backpressure** : Quand le LLM rate-limite, mettre en file d'attente les requêtes au lieu de surcharger.
- **Batching automatique** : Regrouper plusieurs petites requêtes LLM en un seul appel pour réduire le overhead réseau.

---

*Voir aussi : Chapitre 10 (Agent), Chapitre 13 (Providers), Chapitre 27 (Outils).*
