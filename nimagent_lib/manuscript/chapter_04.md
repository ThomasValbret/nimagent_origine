# Chapter 4 – Templates, macros et métaprogrammation

Ce chapitre explique comment Nim génère du code à la compilation, ce qui permet la macro `llmTool` qui transforme une simple procédure en outil LLM complet.

## Templates : fonctions qui s'inscrivent en ligne

Un `template` est une fonction qui s'**inscrit** (s'**expande**) à la compilation. Pas d'appel de fonction au runtime — le compilateur copie le corps comme du texte.

```nim
template withTimer*(action: untyped) =
  let t0 = cpuTime()
  action
  echo "Temps : " & $(cpuTime() - t0) & " s"

# Usage
withTimer:
  for i in 0 .. 1_000_000:
    discard i * 2
# Le compilateur génère :
#   let t0 = cpuTime()
#   for i in 0 .. 1_000_000:
#     discard i * 2
#   echo "Temps : " & ...
```

**Différence clé avec `proc`** :
- `proc` : appel au runtime, pile d'appel, passage par valeur
- `template` : expansion au compile-time, pas de frame stack, mais la taille du binaire augmente si sur-utilisé

## Macros : manipulation d'AST

Les macros sont des fonctions Nim qui s'exécutent **pendant la compilation** et manipulent l'**Arbre Syntaxique Abstrait** (AST).

Lire l'AST :
```nim
macro debugAST*(body: untyped): untyped =
  echo body.treeRepr   # Affiche la structure de l'AST
  result = body

debugAST:
  let x = 5 + 3
# Affiche :
# StmtList
#   LetSection
#     IdentDef
#       Ident "x"
#       Empty
#       Infix
#         Ident "+"
#         IntLit 5
#         IntLit 3
```

Créer du code dynamiquement avec `quote` :
```nim
import macros

macro makeGetter*(fieldName: static[string]): untyped =
  let fn = ident("get" & capitalizeAscii(fieldName))
  let fld = ident(fieldName)
  result = quote do:
    proc `fn`*(obj: Message): string =
      return obj.`fld`

makeGetter("content")
# Génère :
# proc getContent*(obj: Message): string = return obj.content
```

## Macro `llmTool` de nimagent

La macro la plus importante de la bibliothèque se trouve dans `src/tools/registry.nim`. Elle lit la signature d'une procédure, extrait les noms et types des paramètres, et génère :
1. Le JSON Schema des paramètres
2. Un wrapper qui parse les arguments JSON et appelle la procédure

```nim
macro llmTool*(description: static[string], procDefNode: untyped): untyped =
  let procDef = procDefNode[0]   # Extrait la définition de proc
  let procName = procDef.name.strVal
  let formalParams = procDef.params
  var props = newJObject()
  var required: seq[string] = @[]

  for i in 1 ..< formalParams.len:   # Saute le type de retour (index 0)
    let identDefs = formalParams[i]   # IdentDefs = [name1, name2, ..., type, default]
    let paramType = identDefs[^2].strVal   # Type du paramètre
    let jsonType = case paramType
      of "int": "integer"
      of "float", "float64": "number"
      of "bool": "boolean"
      of "string": "string"
      else: "string"

    for j in 0 .. identDefs.len - 3:   # Pour chaque nom avant le type
      let paramName = identDefs[j].strVal
      props[paramName] = %*{"type": jsonType}
      if identDefs[^1].kind == nnkEmpty:  # Pas de valeur par défaut
        required.add(paramName)

  result = quote do:
    proc `procName`Tool*(): Tool =
      Tool(
        name: `procName`,
        description: `description`,
        schema: %*{"type": "object", "properties": `props`, "required": `required`},
        action: proc(args: JsonNode): Future[string] {.async.} =
          # Le wrapper parse les arguments et appelle la proc d'origine
          ...
      )
```

**Pourquoi une macro et pas juste une procédure ?**

Parce qu'à l'appel `llmTool("description"): proc add(x, y: int): int = ...`, le **code source de la proc** est visible par la macro. Une procédure normale ne peut pas inspecter les noms de paramètres ou leurs types — elle reçoit juste un pointeur de fonction.

## Astuces de métaprogrammation

| Besoin | Outil | Usage dans nimagent |
|---|---|---|
| Générer du code répétitif | `template` | Tracing, wrappers |
| Inspecter les signatures | `macro` | `llmTool` (noms, types) |
| Condition de compilation | `when defined(x)` | `useChronos`, `release` |
| Constantes calculées | `const` | Tableaux de lookup |

---

## 🔬 Expert Corner — Les nœuds AST de Nim

### Principaux nœuds (`nnkIdent`, `nnkProcDef`, `nnkCall`, ...)

```nim
import macros

proc inspect(node: NimNode): string =
  case node.kind:
    of nnkIdent:       return "Ident: " & node.strVal
    of nnkIntLit:      return "Int: " & $node.intVal
    of nnkStrLit:      return "Str: " & node.strVal
    of nnkCall:        return "Call(" & inspect(node[0]) & ")"
    of nnkProcDef:     return "Proc(" & inspect(node.name) & ")"
    of nnkFormalParams: return "Params"
    of nnkIdentDefs:    return "IdentDefs"
    of nnkReturnStmt:   return "Return"
    else:               return "Other(" & $node.kind & ")"
```

### Échappement avec backtick

Dans `quote do`, les identifiants Nim sont automatiquement résolus. Pour construire un identifiant dynamiquement (ex: concaténation de chaînes), utilisez des backticks :

```nim
let newIdent = ident("prefix_" & name.strVal)   # Crée un identifiant "foo"
```

### Idées d'amélioration (non implémentées)

- **Macro `llmAgent`** : Générer un `Agent` complet avec ses outils, sa config et sa mémoire à partir d'une simple struct de description.
- **Dérivation automatique de `toJson`/`fromJson`** : Comme `derive` en Rust, une macro qui implémente la sérialisation JSON pour n'importe quel `object`.

---

*Voir aussi : Chapitre 5 (JSON), Chapitre 25 (Macro llmTool), Chapitre 10 (Agent).*
