# Chapter 58 – Compatibilité cross-cutting : Async, JSON, erreurs et logs

## 🎓 Guide du débutant

**Cross-cutting** signifie "qui traverse toute l'application". Ces 4 modules sont utilisés **partout** dans nimagent, mais ils sont transparents.

| Module | Rôle | Migration |
|---|---|---|
| `async_compat` | Gère Chronos ou asyncdispatch | `nim c -d:useChronos` |
| `json_compat` | Gère std/json ou jsony | `nim c -d:useJsony` |
| `error_handling` | Erreurs uniformes | Re-exporte `runtime/errors` |
| `logger` | Logs et traces | Re-exporte `runtime/trace` |

### 58.1. Pourquoi ces couches d'abstraction ?

Imaginons que vous voulez migrer de `std/json` à `jsony` (6–7× plus rapide) :

```
Sans couche : 45 fichiers à modifier partout où std/json est importé
Avec json_compat : 0 fichier à modifier — un flag de compilation suffit
```

### 58.2. Async compat

```bash
# Mode standard (développement)
nim c -o:bin/agent src/main.nim

# Mode production (Chronos)
nim c -d:useChronos -o:bin/agent src/main.nim
```

Le code de l'agent ne change pas :

```nim
import nimagent/utils/async_compat
# Future, async, await fonctionnent dans les deux modes
```

### 58.3. JSON compat

```bash
# Mode standard
nim c -o:bin/agent src/main.nim

# Mode rapide
nim c -d:useJsony -o:bin/agent src/main.nim
```

```nim
import nimagent/utils/json_compat
let data = parseJson('{"key": "value"}')  # std/json ou jsony
```

### 58.4. Gestion d'erreurs

```nim
import nimagent/utils/error_handling

# Erreurs uniformes : toutes héritent de AppError
raiseAppError("Connexion perdue")
```

### 58.5. Logs

```nim
import nimagent/utils/logger

traceInfo("Cycle M1 démarré", severity = Info)
```

---

## 🔧 Guide du développeur

### Erreur réseau uniforme

```nim
from nimagent/utils/async_compat import NetworkError

try:
  let response = await client.get(url)
except NetworkError:
  echo "Erreur réseau générique"
```

`NetworkError` est défini dans `async_compat` comme une erreur unifiée indépendante du backend.

### Erreur JSON uniforme

```nim
from nimagent/utils/json_compat import JsonError

try:
  let data = parseJson(rawJson)
except JsonError:
  echo "JSON invalide"
```

### Ne pas modifier ces fichiers

Les fichiers `error_handling.nim` et `logger.nim` sont des **shims** (passerelles) :

```nim
# utils/error_handling.nim
import ../runtime/errors
export errors
```

> ⚠️ "DO NOT add new code here — use src/runtime/errors.nim instead"  
> Les commentaires dans les fichiers le disent explicitement.

---

## 🔬 Expert Corner

### Implémentation interne

#### Async compat (`src/utils/async_compat.nim`, lignes 12–35)

```nim
when defined(useChronos):
  import chronos
  export chronos
else:
  import std/[asyncdispatch, asyncnet, httpclient, net]
  export asyncdispatch, asyncnet, httpclient, net

export Future, async, await
```

**Pourquoi exporter `Future, async, await` ?** Pour que le reste du code puisse typer ses procédures avec `Future[T]` et utiliser `await` sans savoir quel backend est actif.

#### JSON compat (`src/utils/json_compat.nim`, lignes 12–35)

```nim
when defined(useJsony):
  import jsony
  export jsony

  type JsonNode* = string

  template parseJson*(s: string): JsonNode = s
  template toJson*(v: auto): string = jsony.toJson(v)
  template `%*`*(v: untyped): string = jsony.toJson(v)
  template pretty*(s: string): string = s
else:
  import std/json
  export json
```

**Pourquoi `JsonNode = string` ?** `jsony` ne construit pas d'AST intermédiaire (`JsonNode`). Il parse directement depuis la string. La couche de compatibilité simule `JsonNode` en le définissant comme `string` — le code qui lit `json["key"]` ne compilera plus en mode jsony (car `string` n'a pas d'opérateur `[]`). C'est une limitation documentée : la migration jsony nécessite de remplacer les accès par des templates `getStr` ou des types Nim natifs.

#### Error handling shim (`src/utils/error_handling.nim`)

```nim
import ../runtime/errors
export errors
```

C'est un **shim** de 3 lignes. Historiquement, les erreurs étaient dans `utils/error_handling.nim`. Elles ont été déplacées vers `runtime/errors.nim` pour une meilleure organisation (runtime = cycle de vie de l'agent). Le shim existe pour ne pas casser le code existant qui importe `utils/error_handling`.

#### Logger shim (`src/utils/logger.nim`)

```nim
import ../runtime/trace
export trace
```

Même logique : les logs ont été déplacés de `utils/logger` vers `runtime/trace` pour regrouper les outils d'observabilité du cycle de vie.

### Idées d'amélioration (non implémentées)

1. **Metrics compat** : Ajouter `metrics_compat` qui bascule entre `metrics` (prometheus) et un no-op pour les builds de développement.
2. **Serialization compat** : Abstraire `std/json`, `jsony`, `flatty` (binaire) derrière une interface `Serializer` unifiée.
3. **Crypto compat** : Basculer entre `libsodium`, `nimcrypto`, et `bearssl` selon les flags de compilation.
4. **File compat** : Abstraire `std/os` et `posix` pour supporter des backends virtuels (ex: filesystem en mémoire pour les tests).
5. **Event loop compat** : Support de `tokio` (via FFI Rust) comme backend expérimental pour l'async.

---

*Voir aussi : Chapitre 5 (Async), Chapitre 55 (HTTP compat), Chapitre 34 (Tracing/erreurs).*