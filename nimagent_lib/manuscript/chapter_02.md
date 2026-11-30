# Chapter 2 – Syntaxe de base : variables, types et contrôle de flux

Ce chapitre couvre les fondements syntaxiques de Nim. Si vous connaissez Python ou JavaScript, la transition sera rapide.

## Variables

```nim
var x = 42          # Variable mutable
let y = "hello"     # Variable immutable (comme const en JavaScript)
const Z = 100       # Constante connue à la compilation

x = 43              # ✅ OK
# y = "world"      # ❌ Erreur : `let` interdit la réassignation
```

**Règle d'or** : utilisez `let` par défaut, `var` uniquement si vous devez modifier la valeur, et `const` pour les valeurs calculables à la compilation (ex: tailles de tableaux).

## Types primitifs

```nim
let age: int = 30               # Entier 64 bits (par défaut)
let pi: float = 3.14            # Flottant
let active: bool = true         # Booléen
let name: string = "Nim"        # Chaîne UTF-8
let letter: char = 'a'          # Caractère unique (UTF-8)

# Type inference : le compilateur devine le type
let inferred = 42   # int, déduit automatiquement
```

## Types énumérés

```nim
type
  Role* = enum        # `*` = exporté (visible depuis les autres modules)
    System,            # Valeur 0
    User,              # Valeur 1
    Assistant,         # Valeur 2
    Tool               # Valeur 3

let r = User
echo $r               # "User" – `$` convertit en string
```

Les énumérés sont utilisés partout dans nimagent (`Role`, `LogLevel`, etc.).

## Les séquences (seq)

```nim
var messages: seq[string] = @[]
messages.add("Bonjour")
messages.add("Comment allez-vous ?")

# Itération
for msg in messages:
  echo msg

# Accès par index
let first = messages[0]
# messages[10]  # ❌ Runtime error (bounds check)
```

## Contrôle de flux

```nim
# If / elif / else
if age < 13:
  echo "Enfant"
elif age < 20:
  echo "Adolescent"
else:
  echo "Adulte"

# Case (switch amélioré)
case role:
  of System:    echo "Instructions"
  of User:      echo "Question"
  of Assistant: echo "Réponse"
  of Tool:      echo "Résultat outil"

# While
var i = 0
while i < 10:
  echo i
  inc i   # inc = increment, équivalent de i += 1

# For avec range
for j in 0 ..< 10:   # 0 à 9 (exclu)
  echo j

for k in 0 .. 10:    # 0 à 10 (inclus)
  echo k
```

## Tableaux et dictionnaires

```nim
import std/tables

# Tableau à taille fixe
let arr: array[3, int] = [1, 2, 3]

# Table de hachage (dict)
var registry = initTable[string, string]()
registry["tool1"] = "description du tool1"
let desc = registry["tool1"]    # Accès O(1)
```

---

## 🔬 Expert Corner – Sous le capot

### `seq` vs `array`

| Aspect | `seq[T]` | `array[N, T]` |
|---|---|---|
| Taille | Dynamique | Fixe à la compilation |
| Allocation | Heap | Stack (si petit) |
| Bounds check | Runtime | Runtime (en mode debug) |
| Idiome | Liste générique | Buffer fixe, matrices |

Dans nimagent, les messages sont stockés dans `seq[Message]` car le nombre de messages varie dynamiquement (`memory/basic_memory.nim`).

### `case` exhaustif

Nim exige que `case` sur un énuméré couvre **toutes** les valeurs. Si vous ajoutez une valeur à `Role` mais oubliez de mettre à jour un `case`, le compilateur refuse de compiler. C'est une garantie de sécurité.

```nim
case role:
  of System, User:     echo "Non-assistant"
  of Assistant, Tool:  echo "Assistant"
# Si on ajoute `Moderator` à Role sans mettre à jour ce case → ERREUR DE COMPILATION
```

### Idées d'amélioration (non implémentées)

- **Pattern matching avancé** : Syntaxe `case` qui déstructure les objets (`case msg of Message(role: User, content: c): ...`), comme en Rust.
- **Types algébriques génériques** : Support natif de `Option[T]` et `Result[T, E]` dans la stdlib (existe en externe via `result` package).

---

*Voir aussi : Chapitre 3 (Procédures), Chapitre 4 (Macros), Chapitre 5 (Async).*
