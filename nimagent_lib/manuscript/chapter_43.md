# Chapter 43 – Validation JSON Schema des arguments d'outils

## 🎓 Guide du débutant

Quand un LLM demande d'appeler un outil, il envoie des arguments JSON. Mais comment s'assurer qu'ils sont corrects ? C'est le rôle du validateur JSON Schema de nimagent.

### 38.1. Le problème

```
LLM : {"name": "add", "arguments": {"a": "5", "b": "3"}}
                                    ↑
                                    "5" est une string, pas un int !
```

Si l'outil attend des `int`, le parseur fera `getInt()` sur une chaîne → crash (`JsonKindError`).

### 38.2. Le validateur

Le module `src/validation/json_schema.nim` valide les arguments **avant** l'appel à la procédure.

```nim
import nimagent/validation/json_schema
import std/json

let schema = %*{
  "type": "object",
  "properties": {
    "a": {"type": "integer", "minimum": 0},
    "b": {"type": "integer", "minimum": 0}
  },
  "required": ["a", "b"]
}

let args = %*{"a": "5", "b": 3}
let errors = validateToolArguments(args, schema)
# → ["[root.a] Expected type 'integer', got 'string'"]
```

### 38.3. Types supportés

| Type JSON | Nim | Exemple |
|---|---|---|
| `string` | `string` | `"hello"` |
| `integer` | `int` | `42` |
| `number` | `float` | `3.14` |
| `boolean` | `bool` | `true` |
| `array` | `seq[T]` | `[1, 2, 3]` |
| `object` | `object` | `{"x": 1}` |

### 38.4. Contraintes

```nim
let schema = %*{
  "type": "string",
  "minLength": 3,
  "maxLength": 50,
  "enum": ["small", "medium", "large"]
}
```

## 🔬 Expert Corner

### Implémentation recursive (`src/validation/json_schema.nim`)

Le cœur est la fonction `validateNode` qui inspecte le `JsonNode` et le compare au `schema` récursivement :

```nim
proc validateNode*(value: JsonNode, schema: JsonNode, path: string = ""): seq[string] =
  result = @[]
  if value.kind == JNull:
    if schema.hasKey("type") and schema["type"].getStr() == "null": return
    else:
      result.add("[" & path & "] Unexpected null value")
      return

  let expectedType = schema["type"].getStr()
  let typeErrors = validateType(value, expectedType, path)
  if typeErrors.len > 0:
    result.add(typeErrors)
    return

  case expectedType:
    of "string":  result.add(validateString(value, schema, path))
    of "integer", "number": result.add(validateNumber(value, schema, path))
    of "array":   result.add(validateArray(value, schema, path))
    of "object":  result.add(validateObject(value, schema, path))
```

**La validation s'arrête à la première erreur type**, pour ne pas inonder l'utilisateur avec des erreurs de contraintes quand le type de base est faux.

### Intégration dans `callTool`

Pour activer la validation automatique dans le registre d'outils :

```nim
proc callToolWithValidation*(registry: ToolRegistry, name, argsStr: string): Future[string] {.async.} =
  let tool = registry.tools[name]
  let args = parseJson(argsStr)
  let errors = validateToolArguments(args, tool.schema)
  if errors.len > 0:
    return "Validation error: " & errors.join(" ; ")
  return await tool.action(args)
```

### Idées futures (non implémentées)

- **Pattern matching** : Support de `"pattern": "^[0-9]{5}$"` pour les codes postaux.
- **Dépendances conditionnelles** : `if: {"properties": {"type": {"const": "email"}}, then: {"required": ["email"]}}`.
- **Génération automatique du schema** : Étendre `llmTool` pour injecter `minimum`, `maximum`, `enum` depuis des pragmas Nim.

---

*Voir aussi : Chapitre 24 (Registre), Chapitre 25 (Macro llmTool), Chapitre 34 (Tracing).*
