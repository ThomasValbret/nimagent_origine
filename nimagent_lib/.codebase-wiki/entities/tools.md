---
id: tools
type: entity
last_updated: "2026-05-14"
---
# tools

> **Summary**: Registre d'outils, macro `llmTool` (compile-time JSON Schema), permissions granulaires, outils built-in — supporte `int`, `float`, `bool`, `string`, `seq`, `JsonNode`, `enum`, `Option[T]`.

## Location
- `src/tools/registry.nim` — `ToolRegistry`, `Tool`, macro `llmTool`
- `src/tools/permissions.nim` — `ToolPermission`, `ToolPermissions`
- `src/tools/builtin.nim` — Façade exportant calculator, time, workspace, computer_control
- `src/tools/builtin/calculator.nim` — Calculatrice
- `src/tools/builtin/time.nim` — Date/heure
- `src/tools/builtin/workspace.nim` — Lecture/écriture workspace
- `src/tools/builtin/computer_control.nim` — OS automation (Phase 1)

---

## Pourquoi une macro ? (Théorie)

La macro `llmTool` est l'innovation centrale du SDK. Elle résout un problème fondamental :

**Problème** : les LLM attendent des outils au format JSON Schema. Écrire ce schema à la main est fastidieux, sujet aux erreurs, et doit être maintenu en parallèle du code Nim.

**Solution** : `llmTool` analyse la signature de la procédure Nim **à la compilation** et génère automatiquement :
1. Le JSON Schema OpenAI-compatible (`type`, `properties`, `required`)
2. La fonction d'extraction des arguments depuis le JSON (`getInt`, `getStr`, etc.)
3. L'objet `Tool` complet prêt à enregistrer

**Avantage Nim** : cette génération est du **compile-time metaprogramming**. Le JSON Schema n'existe pas au runtime — il est inscrit dans le binaire comme une constante. Zéro overhead.

---

## Types supportés par `llmTool`

| Type Nim | JSON Schema | Extraction | Depuis |
|----------|-------------|------------|--------|
| `int` | `"integer"` | `getInt()` | base |
| `float` | `"number"` | `getFloat()` | base |
| `bool` | `"boolean"` | `getBool()` | base |
| `string` | `"string"` | `getStr()` | base |
| `seq[T]` | `"array"` | `items.toSeq.mapIt(...)` | base |
| `JsonNode` | `"object"` | pass-through | base |
| `enum` | `"string"` + `"enum": [...]` | `parseEnum[T]()` | **E2 (2026-05-14)** |
| `Option[T]` | type interne, **non requis** | `some()` / `none()` | **E2 (2026-05-14)** |

### Exemple : types de base
```nim
llmTool "Adds two integers and returns the sum.":
  proc addNumbers*(a: int, b: int): string =
    return $(a + b)

let tools = newToolRegistry()
tools.register(addNumbersTool())
```

Le schema généré :
```json
{
  "type": "object",
  "properties": {
    "a": {"type": "integer"},
    "b": {"type": "integer"}
  },
  "required": ["a", "b"]
}
```

### Exemple : enum
```nim
type LogLevel = enum
  debug, info, warn, error

llmTool "Set the logging level.":
  proc setLogLevel*(level: LogLevel): string =
    return "Log level set to: " & $level

let tool = setLogLevelTool()
# Schema:
# {"type": "string", "enum": ["debug", "info", "warn", "error"]}
```

### Exemple : Option[T]
```nim
llmTool "Greet someone with optional title.":
  proc greet*(name: string, title: Option[string] = some("Mr.")): string =
    return title.get("Mr.") & " " & name

let tool = greetTool()
# "title" NOT in required array
# If missing in JSON args → uses default some("Mr.")
```

### Exemple : paramètre optionnel sans Option (default value)
```nim
llmTool "Search the web.":
  proc webSearch*(query: string, maxResults: int = 5): string =
    return "Results for: " & query

let tool = webSearchTool()
# "maxResults" NOT in required (has default)
# If missing → uses 5
```

---

## ToolPermissions

```nim
type ToolPermission* = enum
  tpSafe                ## Aucun risque
  tpDangerous           ## Peut causer des dommages
  tpRequiresConfirmation ## Nécessite HITL
  tpWorkspaceOnly       ## Limité au workspace
  tpNoNetwork           ## Pas d'accès réseau
  tpReadOnly            ## Lecture seule
  tpWriteOnly           ## Écriture seule
```

### Exemple : marquer un outil comme dangereux
```nim
llmTool "Delete a file from the workspace.":
  proc deleteFile*(path: string): string =
    removeFile(path)
    return "Deleted: " & path

let tool = deleteFileTool()
tool.permissions = defaultWritePermissions()
tool.permissions.incl(tpDangerous)
tool.permissions.incl(tpRequiresConfirmation)
tools.register(tool)
```

---

## Enregistrement sans macro

Si la macro ne suffit pas (ex: schema dynamique, paramètres complexes), on peut construire `Tool` manuellement :

```nim
let customTool = Tool(
  name: "custom_query",
  description: "Execute a custom database query",
  schema: %*{
    "type": "object",
    "properties": {
      "table": {"type": "string", "enum": ["users", "orders", "logs"]},
      "limit": {"type": "integer", "minimum": 1, "maximum": 100}
    },
    "required": ["table"]
  },
  permissions: defaultSafePermissions(),
  action: proc(args: JsonNode): Future[string] {.async.} =
    let table = args["table"].getStr()
    let limit = args.getOrDefault("limit").getInt(10)
    return "Querying " & table & " LIMIT " & $limit
)
tools.register(customTool)
```

---

## callTool et gestion d'erreurs

```nim
let result = await tools.callTool("unknown", "{}")
# → "Error: Tool 'unknown' does not exist."

let result2 = await tools.callTool("deleteFile", "{\"path\": \"/etc/passwd\"}")
# → "Error executing tool 'deleteFile': Permission denied" (si l'action raise)
```

La `callTool` enveloppe toute exception en chaîne de retour. L'agent ReAct reçoit le message d'erreur comme résultat d'outil et peut le traiter.

---

## Phase 1 Fixes (computer_control.nim, 2026-05-14)

- **Chemins temporaires** : `getVisionTempDir()` utilise `NIMAGENT_TMPDIR` env var ou `getTempDir()`
- **Vérification binaires** : `requireBinary(name)` via `findExe`. Échec explicite si `xdotool`/`scrot`/`tesseract` manquants
- `quoteShell` utilisé partout

---

## Dépendances
- `utils/async_compat`, `utils/json_compat`
- `std/[tables, macros, strutils, sequtils, options]`

## Évolution
- ✅ Support `enum` + `Option[T]` (E2, 2026-05-14)
- 🟡 Support `tuple`, `object` Nim — pas encore implémenté
- 🟡 Support `seq[int]` / `seq[float]` — actuellement `seq` → `array` de strings uniquement

---
*Last updated: 2026-05-14*
