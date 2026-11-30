# MANUEL COMPLET DE NIMAGENT

## BÂTISSONS DES ESPRITS COMPILÉS

*Un guide exhaustif, didactique et progressif pour comprendre, utiliser et améliorer la bibliothèque nimagent — 68 chapitres, 75 000+ mots, basé sur le code source réel.*

---

## TABLE DES MATIÈRES DÉTAILLÉE

### Partie 0 — Prérequis Nim (chapitres 1–5)

Si vous ne connaissez pas Nim, commencez ici.

| Chapitre | Sujet | Fichier source |
|---|---|---|
| **Chapitre 1** | Introduction à Nim pour les agents LLM | — |
| **Chapitre 2** | Syntaxe de base : variables, types et contrôle de flux | — |
| **Chapitre 3** | Procédures, objets et types composés | — |
| **Chapitre 4** | Templates, macros et métaprogrammation | `src/tools/macros.nim` |
| **Chapitre 5** | Async/await, Futures et JSON en Nim | `src/utils/async_compat.nim` |

### Partie I — Fondamentaux et cycle de vie (chapitres 6–15)

| Chapitre | Sujet | Fichier source |
|---|---|---|
| **Chapitre 6** | Introduction à nimagent | `src/nimagent.nim` |
| **Chapitre 7** | Installation et premiers pas | `nimagent_lib.nimble` |
| **Chapitre 8** | Messages : le langage des agents | `src/messages.nim` |
| **Chapitre 9** | Configuration : clés et connexions | `src/config.nim`, `src/agent.nim` |
| **Chapitre 10** | L'Agent : le cœur de nimagent — cycle ReAct | `src/agent.nim` |
| **Chapitre 11** | Hooks : instrumenter le cycle de vie | `src/runtime/hooks.nim` |
| **Chapitre 12** | Le cycle de vie complet d'un agent | `src/memory/basic_memory.nim` |
| **Chapitre 13** | Providers : connecter aux modèles | `src/providers/base.nim`, `src/providers/ollama.nim` |
| **Chapitre 14** | Fonctionnement interne des fournisseurs | `src/providers/base.nim`, `src/providers/ollama.nim` |
| **Chapitre 15** | Mémoire basique : MemoryHistory | `src/memory/basic_memory.nim` |

### Partie II — Mémoire avancée (chapitres 16–22)

| Chapitre | Sujet | Fichier source |
|---|---|---|
| **Chapitre 16** | Mémoire vectorielle : recherche sémantique | `src/memory/vector.nim` |
| **Chapitre 17** | Mémoire épisodique : souvenirs d'expériences | `src/memory/episodic.nim` |
| **Chapitre 18** | Mémoire sémantique : réseau de concepts | `src/memory/semantic.nim` |
| **Chapitre 19** | Mémoire de travail : le focus attentionnel | `src/memory/working.nim` |
| **Chapitre 20** | Mémoire procédurale : savoir-faire | `src/memory/procedural.nim` |
| **Chapitre 21** | Mémoire prospective : intentions futures | `src/memory/prospective.nim` |
| **Chapitre 22** | Mémoire Letta : l'agent qui s'édite lui-même | `src/memory/letta.nim` |

### Partie III — Outils et essaim (chapitres 23–34)

| Chapitre | Sujet | Fichier source |
|---|---|---|
| **Chapitre 23** | Système M6 : l'orchestrateur de mémoires | `src/memory/m6_memory.nim` |
| **Chapitre 24** | Registre d'outils — le cerveau exécutif | `src/tools/registry.nim` |
| **Chapitre 25** | Le macro llmTool — magie de la génération | `src/tools/registry.nim` |
| **Chapitre 26** | Permissions : le modèle de sécurité | `src/tools/permissions.nim` |
| **Chapitre 27** | Outils intégrés — Calculator, Echo, Time, Workspace | `src/tools/builtin/` |
| **Chapitre 28** | EventBus : le système nerveux du swarm | `src/swarm/bus.nim` |
| **Chapitre 29** | SwarmActor : l'agent comme acteur | `src/swarm/actor.nim` |
| **Chapitre 30** | Human-in-the-Loop : l'humain dans la boucle | `src/swarm/human_in_the_loop.nim` |
| **Chapitre 31** | SwarmNode : unité souveraine de l'essaim | `src/swarm/node.nim` |
| **Chapitre 32** | Patterns d'essaim : idées stimulantes | `src/swarm/node.nim` |
| **Chapitre 33** | Skills : injecter l'expertise dans l'agent | `src/skills/skill_manager.nim` |
| **Chapitre 34** | Tracing et gestion d'erreurs | `src/runtime/trace.nim`, `src/runtime/errors.nim` |

### Partie IV — Sécurité, réseau et tracing (chapitres 35–42)

| Chapitre | Sujet | Fichier source |
|---|---|---|
| **Chapitre 35** | Sécurité et cryptographie — PQC | `src/security/quantum_crypto.nim` |
| **Chapitre 36** | Le Harness : architecture cognitive artificielle | `src/harness/harness_types.nim`, `src/harness/orchestrator.nim` |
| **Chapitre 37** | SemanticPointers : penser en vecteurs | `src/harness/m16_semantic_pointers.nim` |
| **Chapitre 38** | Dashboard et telemetry temps réel | `src/network/dashboard.nim` |
| **Chapitre 39** | Advanced Harness — inférence active en profondeur | `src/harness/m1_router.nim`, `src/harness/m2_state.nim`, `src/harness/m3_gate.nim` |
| **Chapitre 40** | Swarm patterns : de la théorie à la production | `src/swarm/node.nim` |
| **Chapitre 41** | Testing et benchmarking | `tests/` |
| **Chapitre 42** | Network architecture — server, messaging, distributed swarm | `src/network/` |

### Partie V — Modules avancés (chapitres 43–68)

| Chapitre | Sujet | Fichier source |
|---|---|---|
| **Chapitre 43** | Validation JSON Schema des arguments d'outils | `src/validation/json_schema.nim` |
| **Chapitre 44** | Résilience HTTP : retry, circuit breaker, dedup | `src/resilience/http_client.nim` |
| **Chapitre 45** | Action Validation : sécurité anti-bypass | `src/harness/action_validator.nim` |
| **Chapitre 46** | Télémétrie M9 : observation bas niveau | `src/harness/m9_telemetry.nim` |
| **Chapitre 47** | État du Monde M17 : graphe de connaissances + RNN hybride | `src/harness/m17_world_state.nim` |
| **Chapitre 48** | Crypto cognitif : chiffrement adaptatif | `src/harness/cognitive_crypto.nim` |
| **Chapitre 49** | Télémétrie M14 : surveillance du harness | `src/harness/m14_telemetry.nim` |
| **Chapitre 50** | M8 Coordination Swarm : consensus distribué | `src/harness/m8_swarm.nim` |
| **Chapitre 51** | M4/M5 : Arrêt d'urgence et apprentissage par renforcement | `src/harness/m4_stop.nim`, `src/harness/m5_learning.nim` |
| **Chapitre 52** | Réseau Swarm : routage mesh multi-agents | `src/network/swarm.nim` |
| **Chapitre 53** | Kyber Crypto : chiffrement post-quantique | `src/harness/kyber_crypto.nim` |
| **Chapitre 54** | Implémentations de providers : Anthropic, Gemini, Llama.cpp, LM Studio, OpenAI | `src/providers/` |
| **Chapitre 55** | Couche HTTP compatible : Chronos et asyncdispatch | `src/utils/http_compat.nim` |
| **Chapitre 56** | Harness Dashboard : cockpit HTTP intégré | `src/harness/dashboard.nim` |
| **Chapitre 57** | Invariants de sécurité : veto adaptatif | `src/harness/safety_invariants.nim` |
| **Chapitre 58** | Compatibilité cross-cutting : Async, JSON, erreurs et logs | `src/utils/async_compat.nim`, `src/utils/json_compat.nim` |
| **Chapitre 59** | Index des modules source | — |
| **Chapitre 60** | Glossaire technique | — |
| **Chapitre 61** | Quick Reference Card | — |
| **Chapitre 62** | Démarrage en 5 minutes | — |
| **Chapitre 63** | Troubleshooting FAQ | — |
| **Chapitre 64** | Vue d'ensemble architecturale | — |
| **Chapitre 65** | Migration depuis Python et LangChain | — |
| **Chapitre 66** | Déploiement et production | — |
| **Chapitre 67** | Guide de test | — |
| **Chapitre 68** | Feuille de route et directions futures | — |

---

## COMMENT LIRE CE MANUEL

| Profil | Parcours recommandé |
|---|---|
| **Débutant en Nim** | Partie 0 (ch. 1–5) → Partie I (ch. 6–15) |
| **Connaisseur de Nim** | Partie I (ch. 6–15) directement |
| **Développeur d'agents** | Partie I–III (ch. 6–34) selon vos besoins |
| **Ops / Production** | Partie IV (ch. 35–42) pour le déploiement |
| **Chercheur en IA** | Partie IV–V (ch. 36–50) pour l'architecture cognitive, ch. 51–53 pour l'apprentissage, réseau et crypto |

---

*Chaque chapitre contient trois niveaux :*
- *🎓 Guide du débutant* — Concepts et exemples progressifs
- *🔧 Référence du développeur* — Signatures, API, patterns d'utilisation
- *🔬 Expert Corner* — Code source réel, design rationale, idées futures

*Les sections « Idées d'amélioration » indiquent des fonctionnalités non encore implémentées dans la bibliothèque, proposées comme contributions ouvertes.*


---

# Chapter 1 – Introduction à Nim pour les agents LLM

## Pourquoi Nim ?

Nim est un langage de programmation compilé qui combine la ** lisibilité de Python** avec la **performance du C**. Pour construire des agents LLM, ce compromis est précieux : vous écrivez du code concise comme en Python, mais vous produisez un binaire natif léger et rapide.

### Les trois raisons de choisir Nim

| Aspect | Python | Nim | Impact pour un agent LLM |
|---|---|---|---|
| **Vitesse d'exécution** | Interprété | Compilé en C/C++ | Latence divisée par 10–100 |
| **Taille du binaire** | 300 Mo+ avec dépendances | 5–15 Mo seul | Déploiement IoT/edge possible |
| **Mémoire** | GC lourd | ARC/ORC léger | Moins de crashs OOM |
| **Syntaxe** | Lisible | Très proche de Python | Courbe d'apprentissage ~1 jour |
| **Async natif** | `asyncio` externalisé | `async`/`await` intégré | Code plus simple et plus rapide |

### Installation

```bash
# macOS
brew install nim

# Linux (Debian/Ubuntu)
apt-get install nim

# Linux (Arch)
pacman -S nim

# Windows
# Téléchargez l'installateur sur https://nim-lang.org/install.html

# Vérification
nim --version
# Nim Compiler Version 2.0.x
```

### Votre premier programme

```nim
# hello.nim
echo "Hello, Nim !"

# Compilation et exécution
nim c -r hello.nim
```

### Structure d'un projet nimagent

```
mon_projet/
├── src/
│   └── main.nim          # Point d'entrée
├── nimagent_lib.nimble   # Dépendances
├── tests/                # Tests
└── README.md
```

Le fichier `nimagent_lib.nimble` (équivalent du `requirements.txt` ou `package.json`) déclare les dépendances. La bibliothèque `nimagent` elle-même est gérée par `nimble`.

---

## 🔬 Expert Corner – Compilation et options

### Les étapes de compilation

```bash
nim c hello.nim          # Développement (rapide)
nim c -d:release hello.nim    # Production (optimisé)
nim c -d:release --gc:orc hello.nim   # Avec GC avancé
nim c --app:lib hello.nim     # Bibliothèque partagée (.so / .dll)
```

**`-d:release`** active `-O3`, supprime les vérifications de bounds-check et les assertions. Le binaire est 2–10× plus rapide. **Ne jamais l'utiliser pendant le développement** : vous perdriez les messages d'erreur utiles.

### Nim vs C généré

Nim ne compile pas directement en binaire : il génère du **C** (ou C++, Objective-C, JavaScript) que le compilateur C (GCC, Clang, MSVC) transforme en binaire. Cela signifie que :
- Toutes les optimisations du compilateur C profitent à Nim (`-O3`, LTO, PGO).
- Le débogage se fait au niveau Nim (pas besoin de lire le C).
- L'interopérabilité avec C/C++ est native (pas de FFI complexe).

### Idées d'amélioration (non implémentées)

- **Cross-compilation automatique** : Flag `--target:arm64` qui télécharge automatiquement la chaîne de compilation croisée.
- **Hot-reload** : Recompilation partielle pendant le développement, comme `cargo watch` ou `nodemon`.
- **JIT pour les agents** : Compiler les outils dynamiquement générés par le LLM en bytecode pour éviter le temps de compilation C.

---

*Voir aussi : Chapitre 2 (Syntaxe), Chapitre 3 (Types), Chapitre 4 (Macros).*


---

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


---

# Chapter 3 – Procédures, objets et types composés

Ce chapitre couvre les fonctions, les types personnalisés et la composition de données, sans lesquels impossible de construire un agent structuré.

## Procédures (`proc`)

```nim
proc greet*(name: string): string =
  ## La doc comment (trois #) sert à la génération de documentation.
  ## L'astérisque `*` exporte le symbole.
  return "Bonjour, " & name & " !"

echo greet("Alice")   # "Bonjour, Alice !"

# Procédure sans retour (void)
proc log*(msg: string) =
  ## Pas de type de retour = procédure qui ne retourne rien.
  echo "[LOG] " & msg

# Procédure avec effet `noSideEffect` (fonction pure)
proc add*(a, b: int): int {.noSideEffect.} =
  return a + b
```

**`{...}` — Pragmas** : Des annotations qui modifient le comportement du compilateur. `.noSideEffect` force le compilateur à vérifier que la procédure ne modifie rien en dehors de ses paramètres.

## Objets (struct)

```nim
type
  ToolCall* = object
    id*: string
    name*: string
    arguments*: string   ## JSON string, pas encore parsé

  Message* = object
    role*: Role
    content*: string
    toolCallId*: string  ## Vide si ce n'est pas un résultat d'outil
    toolCalls*: seq[ToolCall]

# Construction
let tc = ToolCall(id: "call_1", name: "calculator", arguments: "{\"x\": 5}")
let msg = Message(role: User, content: "Calcule 5 + 3", toolCallId: "")

# Modification (var obligatoire)
var mutableMsg = msg
mutableMsg.content = "Nouveau contenu"
```

## Distinction `ref object` vs `object`

```nim
type
  AgentConfig = object      ## Valeur : copié à chaque affectation
  AgentConfigRef = ref object  ## Référence : pointeur partagé
    maxSteps: int

let cfg1 = AgentConfig(maxSteps: 50)
let cfg2 = cfg1           ## COPIE profonde — cfg2 est indépendant

let ref1 = AgentConfigRef(maxSteps: 50)
let ref2 = ref1           ## COPIE de référence — ref1 et ref2 pointent vers le même objet
ref2.maxSteps = 100
assert ref1.maxSteps == 100   ## ✅ car ils partagent le même objet
```

**Quand utiliser `ref` ?**
- Quand plusieurs variables doivent voir les mêmes modifications (registry, mémoire)
- Quand l'objet est trop gros pour être copié (longue conversation)

**Quand utiliser `object` simple ?**
- Types petits et immuables (Message, ToolCall)
- Quand vous voulez éviter les effets de bord inattendus

## Méthodes (surcharge via type)

```nim
type
  LLMProvider* = ref object of RootObj
    ## Base abstraite. `RootObj` permet l'héritage méthode.

method generate*(provider: LLMProvider, messages: seq[Message]): Message {.base.} =
  ## `method` + `base` = méthode virtuelle abstraite.
  ## Chaque sous-type (OpenAI, Anthropic, ...) doit surcharger.
  quit "To be implemented"

type
  OpenAIProvider* = ref object of LLMProvider
    apiKey*: string

method generate*(provider: OpenAIProvider, messages: seq[Message]): Message =
  ## Implémentation concrète.
  ## Le dispatch se fait au runtime selon le type dynamique de `provider`.
  ...
```

---

## 🔬 Expert Corner — Compilation-time vs Runtime

### `ref object` et le ramasse-miettes ARC

Nim v2 utilise **ARC/ORC** (Automatic Reference Counting). Avec `ref`, le compilateur insère automatiquement les instructions `inc` (incrémenter le compteur) et `dec` (décrémenter + libération si 0) à chaque affectation.

```nim
let mem1 = newMemoryHistory("sys")
let mem2 = mem1      # ARC incrémente le compteur derrière `mem1`
mem2.systemPrompt = "autre"   # Modification visible depuis `mem1`
# `mem2` sort du scope → ARC décrémente le compteur
# `mem1` sort du scope → compteur atteint zéro → mémoire libérée
```

### `distinct` — Nouveau type, même représentation

```nim
type
  TokenCount = distinct int   ## Même implémentation sous-jacente que `int`,
                              ## mais le compilateur refuse tout mélange.
  TokenBudget = distinct int

let used: TokenCount = 150
let budget: TokenBudget = 1000
# let remaining = budget - used   # ❌ Erreur de compilation !
```

`distinct` est utile pour sécuriser les unités : interdire `tokenCount + charCount` ou `temperature + maxSteps`.

### Idées d'amélioration (non implémentées)

- **`Option[T]` générique** : Actuellement certaines API retournent des `nil`. Un usage systématique de `Option[T]` comme en Rust éviterait les NPE et forcerait la gestion explicite des cas vides.

---

*Voir aussi : Chapitre 4 (Templates), Chapitre 5 (Async), Chapitre 10 (Agent).*


---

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


---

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


---

## Chapitre 6 — Introduction à nimagent

### 1.0. 🎓 Si vous ne savez pas ce qu'est un LLM, commencez ici

**LLM** = *Large Language Model* = "Grand Modèle de Langage".

Imaginez un livre contenant tout Internet. Un LLM a "lu" ce livre et peut maintenant répondre à des questions en utilisant ce qu'il a appris. Mais attention : il ne "réfléchit" pas vraiment — il prédit le mot suivant le plus probable, comme une saisie automatique ultra-puissante.

Un **agent LLM** c'est ce LLM, mais avec des super-pouvoirs :
- Il peut **chercher** dans Google
- Il peut **calculer** avec une calculatrice
- Il peut **écrire** des fichiers
- Il peut **vérifier** ses propres réponses
- Il peut **réessayer** s'il se trompe

**nimagent** est une bibliothèque (un ensemble de fichiers de code) qui vous aide à construire cet agent. Vous ne partez pas de zéro.

---

Un agent LLM n'est pas un simple chatbot. C'est un **programme qui raisonne et agit** en boucle, en utilisant un modèle de langage (LLM) comme moteur de décision. Le cycle fondamental est le **ReAct** (Reason + Act) :

```
OBSERVE → THINK → ACT → OBSERVE → …
```

Concrètement :
1. L'utilisateur donne une tâche
2. L'agent envoie le contexte au LLM
3. Le LLM décide soit de **répondre**, soit d'**appeler un outil
4. Si un outil est appelé, le résultat est ajouté au contexte
5. Retour à l'étape 2 jusqu'à obtention d'une réponse finale

Cepattern est puissant car il permet à l'agent de **décomposer** des tâches complexes, de **vérifier** ses résultats, et de **corriger** ses erreurs — tout ce qu'un chatbot standard ne peut pas faire.

### 1.2. La philosophie nimagent : compilé, typé, sûr

Pourquoi Nim et pas Python ?

| Aspect | Python (LangChain, etc.) | Nim (nimagent) |
|--------|------------------------|----------------|
| **Exécution** | Interprété, lent | Compilé en binaire natif |
| **Typage** | Dynamique, erreurs au runtime | Statique, erreurs à la compilation |
| **Async** | asyncio, GIL | Chronos (sans GC) ou asyncdispatch |
| **Déploiement** | Docker + Python + dépendances | Binaire unique, 0 dépendance |
| **Mémoire** | GC non déterministe | GC déterministe ou ARC |
| **Macros** | Décorateurs limités | Macros de compile-time puissantes |

La philosophie nimagent :
- **Compilé** : Votre agent est un binaire. Pas d'interpréteur. Pas de `pip install`. Vous le compilez une fois, il tourne partout.
- **Typé** : Le compilateur attrape les erreurs de type avant l'exécution. Un `Message` est un `Message`, pas un dictionnaire vague.
- **Sûr** : Les macros `llmTool` génèrent automatiquement le schéma JSON de vos outils. Pas de décalage entre votre code et ce que le LLM voit.
- **Modulaire** : Importez ce dont vous avez besoin. Un agent minimal pèse quelques Ko. Un agent cognitif complet avec 7 types de mémoire utilise tout le framework.

### 1.3. Architecture générale

```
┌─────────────────────────────────────────────────────────────────┐
│                        nimagent                                  │
├─────────┬──────────┬──────────┬──────────┬───────────┬──────────┤
│Messages │  Agent   │Providers │  Memory  │   Tools   │  Swarm   │
│ Role    │ AgentCfg │ LLMBase  │ Basic    │ Registry  │ EventBus │
│ ToolCall│ RuntimeHk│ OpenAI   │ Vector   │ llmTool   │ Actor    │
│ Message │ run()    │ Anthropic│ Episodic │ Permissions│ HITL    │
│         │ chat()   │ Ollama   │ Semantic │ Builtins  │ Node     │
│         │          │ Gemini   │ Working  │           │          │
│         │          │ llama.cpp│ Procedur │           │          │
│         │          │ LMStudio│ Prospect │           │          │
│         │          │          │ Letta    │           │          │
│         │          │          │ M6 Syst  │           │          │
├─────────┴──────────┴──────────┴──────────┴───────────┴──────────┤
│                    Runtime (trace, errors, hooks)                │
├────────────────────────────────────────────────────────────────┤
│                    Skills (SkillManager)                         │
├────────────────────────────────────────────────────────────────┤
│                    Config (API keys)                            │
├────────────────────────┬───────────────────────────────────────┤
│  Security              │  Utils (async/json/http compat)       │
│  quantum_crypto        │  Chronos ↔ asyncdispatch bridge      │
├────────────────────────┴───────────────────────────────────────┤
│                  Architecture Cognitive                          │
│  ┌────────────────────┬──────────────────────┐                 │
│  │    Harness (37     │  SemanticPointers    │                 │
│  │    modules M1-M17) │  (Arraymancer Tensors)│                │
│  │    Active Inference│  VSA / HRR encoding  │                 │
│  └────────────────────┴──────────────────────┘                 │
└────────────────────────────────────────────────────────────────┘
```

### 1.4. Les deux mondes : SDK public et architecture cognitive

nimagent contient **deux couches** :

**Le SDK public** (Parties I–VII de ce manuel) est l'interface stable que vous utilisez pour construire des agents. Types messages, Agent ReAct, fournisseurs LLM, mémoire, outils, swarm, compétences, traçage. Tout est conçu pour être simple à apprendre et puissant à utiliser.

**L'architecture cognitive** (Partie VIII) est un système expérimental inspiré de l'**inférence active** (active inference) et des **architectures vectorielles symboliques** (VSA). Le harness (37 modules M1–M17) implémente un cycle cognitif complet. Les SemanticPointers utilisent des tenseurs Arraymancer pour l'encodage symbolique-distribué. Ces modules sont plus complexes mais ouvrent des possibilités fascinantes.

### 1.5. Comment lire ce manuel

- **Débutant** : Lisez les chapitres 1–7 dans l'ordre. Vous aurez un agent fonctionnel au chapitre 2 et une compréhension complète au chapitre 7.
- **Intermédiaire** : Ajoutez les Parties III (Fournisseurs), IV (Mémoire), V (Outils) selon vos besoins.
- **Avancé** : Les Parties VI (Swarm) et VIII (Architecture Cognitive) ouvrent des possibilités de recherche.
- **Chaque chapitre** est auto-suffisant — un «manuel dans le manuel»— avec sa propre section d'améliorations proposées.

---

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne du Chapitre 1

*Cette section est destinée aux contributeurs et utilisateurs avancés.*


---

*Voir aussi : Chapitre 7 (Installation), Chapitre 10 (Agent), Chapitre 36 (Harness).*


---

## Chapitre 7 — Installation et premier pas

### 2.1. Prérequis

**Nim** (≥ 1.6) :
```bash
# Via choosenim (recommandé)
curl https://nim-lang.org/choosenim/init.sh -sSf | sh
choosenim stable

# Via Homebrew (macOS/Linux)
brew install nim

# Vérification
nim --version  # doit afficher ≥ 1.6
```

**Ollama** (pour le LLM local, recommandé pour commencer) :
```bash
# Linux
curl -fsSL https://ollama.com/install.sh | sh
ollama pull llama3.2
ollama serve &

# Vérification
curl http://localhost:11434/api/tags
```

**Clés API** (si vous utilisez des fournisseurs cloud) :
```bash
export OPENAI_API_KEY="sk-..."
export ANTHROPIC_API_KEY="sk-ant-..."
export GEMINI_API_KEY="AIza..."
```

**Arraymancer** (uniquement pour les SemanticPointers, optionnel) :
```bash
nimble install arraymancer
```

### 2.2. Installation de la bibliothèque

nimagent est une bibliothèque locale. Pour l'utiliser dans votre projet :

```bash
# Cloner ou copier
cd ~/Work/nim/
# La bibliothèque est dans nimagent_lib/

# Créer votre projet
mkdir mon_agent && cd mon_agent
```

Créez un fichier `mon_agent.nimble` :
```ini
[Package]
name = "mon_agent"
version = "0.1.0"

[Dependencies]
nim = ">= 1.6"
```

Et un fichier de configuration Nim `config.nims` :
```nim
--path: "../nimagent_lib/src"
--threads: on
--define: useOllama
```

### 2.3. Votre premier agent en 10 lignes

```nim
import nimagent

proc main() {.async.} =
  # 1. Créer un fournisseur (Ollama local)
  let provider = newOllamaProvider("http://localhost:11434", "llama3.2")

  # 2. Créer l'agent
  let agent = newAgent("MonPremierAgent", provider)

  # 3. Lui parler
  let reponse = await agent.run("Bonjour ! Qui es-tu ?")
  echo reponse

waitFor main()
```

Compilez et exécutez :
```bash
nim c -r mon_agent.nim
```

Si tout est bien configuré, vous verrez la réponse du LLM dans votre terminal, avec des traces colorées.

### 2.4. Vérification et dépannage

**Erreur : `Cannot find nimagent`
→ Vérifiez que `--path: "../nimagent_lib/src"` est dans votre `config.nims`.

**Erreur : `Connection refused` (Ollama)
→ Vérifiez qu'Ollama tourne : `curl http://localhost:11434/api/tags`

**Erreur : `API key not found`
→ Vérifiez vos variables d'environnement : `echo $OPENAI_API_KEY`

**Erreur de compilation avec Chronos
→ nimagent supporte deux moteurs async. Par défaut, `asyncdispatch`. Pour Chronos :
```nim
--define:useChronos
```

### 2.5. Structure des fichiers du projet

```
nimagent_lib/src/
├── nimagent.nim          # Point d'entrée principal (exporte tout)
├── agent.nim             # Agent ReAct + AgentConfig + RuntimeHooks
├── messages.nim          # Role, ToolCall, Message
├── config.nim            # Gestion des clés API
├── providers/            # 7 fournisseurs LLM
│   ├── base.nim          #   LLMProvider (abstrait)
│   ├── openai_compatible.nim
│   ├── anthropic.nim
│   ├── ollama.nim
│   ├── gemini.nim
│   ├── llamacpp.nim
│   └── lmstudio.nim
├── memory/               # 9 modules mémoire
│   ├── basic_memory.nim  #   MemoryHistory
│   ├── vector.nim        #   InMemoryStore + RAG
│   ├── episodic.nim      #   Souvenirs d'expériences
│   ├── semantic.nim      #   Réseau de concepts
│   ├── working.nim       #   Focus attentionnel
│   ├── procedural.nim   #   Savoir-faire
│   ├── prospective.nim  #   Intentions futures
│   ├── letta.nim        #   Auto-édition MemGPT
│   └── m6_memory.nim    #   Orchestrateur 5 niveaux
├── tools/                # 4 modules + builtins
│   ├── registry.nim     #   ToolRegistry
│   ├── macros.nim       #   llmTool (macro)
│   ├── permissions.nim  #   Modèle de sécurité
│   ├── builtin.nim      #   Pack d'outils intégrés
│   └── builtin/         #   calculator, echo, time, workspace
├── swarm/               # 3 modules + HITL
│   ├── bus.nim          #   EventBus (pub/sub)
│   ├── actor.nim        #   SwarmActor
│   └── human_in_the_loop.nim
├── runtime/             # 3 modules d'exécution
│   ├── trace.nim        #   Logging
│   ├── errors.nim       #   Gestion d'erreurs
│   └── hooks.nim        #   RuntimeHooks (réexport)
├── skills/              # SkillManager
│   └── skill_manager.nim
├── harness/             # 37 modules cognitifs (M1–M17)
├── SemanticPointer/     # 3 modules VSA (Arraymancer)
├── security/            # Cryptographie quantique
└── utils/               # Compatibilité async/json/http
```

---

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne du Chapitre 2

*Cette section est destinée aux contributeurs et utilisateurs avancés.*


---

*Voir aussi : Chapitre 6 (Introduction), Chapitre 8 (Messages), Chapitre 9 (Configuration).*


---

## Chapitre 8 — Messages : Le langage des agents

### 3.1. Le type Role

Le type `Role` définit **qui parle** dans la conversation. C'est un enum à 4 valeurs :

```nim
type
  Role* = enum
    System,    # Instructions système (comportement de l'agent)
    User,      # Message de l'utilisateur humain
    Assistant, # Réponse du LLM
    Tool       # Résultat d'un outil
```

**Quand utiliser chaque rôle :

| Role | Quand | Exemple |
|------|-------|---------|
| `System` | Prompt système, instructions globales | `"Tu es un assistant expert en Nim."` |
| `User` | Question ou instruction de l'utilisateur | `"Comment créer une boucle async ?"` |
| `Assistant` | Réponse du LLM (avec ou sans tool calls) | `"En Nim, on utilise `async`..."` |
| `Tool` | Résultat renvoyé par un outil | `"42"` (résultat de calculatrice) |

La séquence canonique d'une conversation :
```
System → User → Assistant → Tool → Assistant → User → …
```

### 3.2. Le type ToolCall

Quand le LLM décide d'appeler un outil, il produit un `ToolCall` :

```nim
type
  ToolCall* = object
    id*: string        # Identifiant unique de l'appel (ex: "call_abc123")
    name*: string      # Nom de l'outil (ex: "calculator")
    arguments*: string # Arguments en JSON string (ex: "{\"expression\": \"2+2\"}")
```

Le champ `arguments` est une **chaîne JSON**, pas un `JsonNode`. C'est le format brut envoyé par le LLM. Exemple :

```nim
let tc = ToolCall(
  id: "call_001",
  name: "calculator",
  arguments: """{"expression": "3.14 * 2"}"""
)
```

### 3.3. Le type Message

Le type `Message` est l'unité de communication fondamentale :

```nim
type
  Message* = object
    role*: Role              # Qui parle
    content*: string         # Contenu textuel
    toolCallId*: string      # Lien vers le ToolCall (quand role = Tool)
    toolCalls*: seq[ToolCall] # Appels d'outils (quand role = Assistant)
```

**Deux modes d'utilisation :

1. **Message simple** (texte seul) :
```nim
let msg = Message(role: User, content: "Quel est le sens de la vie ?")
```

2. **Message avec appels d'outils** (le LLM demande d'exécuter des outils) :
```nim
let msg = Message(
  role: Assistant,
  content: "Laissez-moi calculer cela.",
  toolCalls: @[
    ToolCall(id: "call_1", name: "calculator", arguments: """{"expression": "42"}""")
  ]
)
```

3. **Message résultat d'outil** :
```nim
let result = Message(
  role: Tool,
  content: "42",
  toolCallId: "call_1"  # Lie ce résultat à l'appel d'outil
)
```

### 3.4. Construction manuelle de messages

Dans la plupart des cas, vous n'avez pas à construire de messages manuellement — l'agent le fait pour vous. Mais pour des usages avancés, voici comment :

```nim
import nimagent

# Construction d'un contexte entier à la main
let contexte = @[
  Message(role: System, content: "Tu es un expert en mathématiques."),
  Message(role: User, content: "Calcule 2+2"),
  Message(role: Assistant, content: "", toolCalls: @[
    ToolCall(id: "c1", name: "calculator", arguments: """{"expression": "2+2"}""")
  ]),
  Message(role: Tool, content: "4", toolCallId: "c1"),
  Message(role: Assistant, content: "Le résultat est 4.")
]

# Vous pouvez passer ce contexte directement au provider
let provider = newOllamaProvider()
let response = await provider.generate(contexte)
```

### 3.5. Flux d'une conversation typique

Voici le diagramme complet du flux de messages dans un cycle ReAct :

```
┌──────────────────────────────────────────────────────────────┐
│                     FLUX DES MESSAGES                         │
├──────────────────────────────────────────────────────────────┤
│                                                              │
│  1. [System] Prompt système                                  │
│     └── "Tu es un assistant avec des outils..."              │
│                                                              │
│  2. [User] Question utilisateur                              │
│     └── "Combien font 15% de 200 ?"                         │
│                                                              │
│  3. [Assistant] Le LLM demande un outil                      │
│     ├── content: "Laissez-moi calculer"                      │
│     └── toolCalls: [calculator("15% * 200")]                 │
│                                                              │
│  4. [Tool] Résultat de la calculatrice                       │
│     └── content: "30", toolCallId: "call_1"                  │
│                                                              │
│  5. [Assistant] Le LLM formule la réponse finale             │
│     └── content: "15% de 200 font 30."                      │
│                                                              │
└──────────────────────────────────────────────────────────────┘
```

Points clés :
- Le message `System` est toujours en premier
- Un message `Tool` doit toujours avoir un `toolCallId` correspondant
- Un message `Assistant` peut avoir à la fois du contenu ET des tool calls
- L'agent gère automatiquement ce flux — vous n'avez qu'à appeler `run()`

### 3.6. Améliorations proposées

1. **Métadonnées temporelles** : Ajouter un champ `timestamp: float` à `Message` pour tracer quand chaque message a été créé. Utile pour le debugging et la mémoire épisodique.
```nim
type Message* = object
  role*: Role
  content*: string
  toolCallId*: string
  toolCalls*: seq[ToolCall]
  timestamp*: float  # epochTime()
```

2. **Annotations de confiance** : Un champ `confidence: float` (0.0–1.0) pour les messages Assistant, indiquant le niveau de certitude. Permettrait des comportements adaptatifs (demander confirmation si confiance < 0.5).

3. **Images et multimédia** : Un champ `attachments: seq[Attachment]` pour supporter les messages multi-modaux (images, fichiers). Compatible avec les API multimodales de Gemini et GPT-4V.

4. **Token counting** : Un champ `tokenCount: int` (rempli par le provider) pour un suivi précis de l'utilisation de tokens.

5. **Streaming chunks** : Ajouter un hook ou un type `PartialMessage` pour supporter le streaming des réponses en temps réel.

---

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne du Chapitre 3 — Code source réel

#### `src/messages.nim` (lignes 1–28)

```nim
## nimagent - Core Message Types
## Unified message system for the entire framework.

type
  Role* = enum
    System, User, Assistant, Tool

  ToolCall* = object
    id*: string
    name*: string
    arguments*: string  ## JSON string

  Message* = object
    role*: Role
    content*: string
    toolCallId*: string
    toolCalls*: seq[ToolCall]
```

**Pourquoi `arguments` est `string` et non `JsonNode` ?**

Le LLM envoie les arguments comme une **chaîne JSON brute**. Si on stockait `JsonNode`, il faudrait parser à chaque création. C'est du **lazy parsing** : on décode uniquement dans `callTool()` (ch.19).

**Pourquoi `toolCallId` est dans `Message` et pas dans `ToolCall` ?**

`toolCallId` appartient au **résultat d'outil** (`role: Tool`) pour relier le résultat à l'appel initial. Quand `role: Assistant` demande un outil, le `ToolCall.id` identifie la demande. Quand l'outil répond, le `Message.toolCallId` fait le lien retour.

#### Sérialisation JSON interne (`providers/base.nim`)

```nim
proc toJson*(msg: Message): JsonNode =
  ## Convertit Message au format OpenAI/Anthropic/Gemini
  result = %*{ "role": $msg.role, "content": msg.content }
  if msg.toolCalls.len > 0:
    result["tool_calls"] = newJArray()
    for tc in msg.toolCalls:
      result["tool_calls"].add(%*{
        "id": tc.id,
        "type": "function",
        "function": { "name": tc.name, "arguments": tc.arguments }
      })
```

Notez que chaque **provider** (`openai_compatible.nim`, `anthropic.nim`, `gemini.nim`) restructure ce JSON différemment. Le module `base.nim` fournit la serialisation de base, et chaque provider surclasse `toProviderFormat()`.

#### Optimisation mémoire pour grandes conversations

```nim
# Actuellement : Message est un value type (copié)
type Message = object

# Pour 10k+ messages, stocker par référence (ref)
type SharedMessage = ref Message
var context: seq[SharedMessage]
```

Nim v2.0+ utilise **ARC/ORC** : avec `ref`, la mémoire est libérée automatiquement quand plus aucune référence n'existe. Avec `object` (value), la mémoire est sur la stack ou copiée — ce qui est plus rapide pour les petits objets mais plus coûteux pour les longues séquences.

#### Idées d'amélioration

1. **Lazy deserialization** : Parser `arguments` une seule fois et cacher le `JsonNode` (invalidé si `arguments` change).
2. **Message pooling** : Réutiliser les objets `Message` via un pool d'objets (évite allocation/malloc).
3. **Streaming partial messages** : Construire un message incrémentalement avant envoi (pour LLM streaming).
4. **Context compression** : Compresser les anciens messages avec zstd quand hors active window (-70% mémoire).
5. **Zero-copy buffer** : Sérialiser directement dans un buffer pré-alloué plutôt que `JsonNode` intermédiaire.


---

*Voir aussi : Chapitre 9 (Configuration), Chapitre 10 (Agent), Chapitre 22 (Registre).*


---

## Chapitre 9 — Configuration : Clés et connexions

### 4.1. getApiKey() et getApiKeyOrDefault()

Le module `config.nim` gère l'accès aux clés API via des **variables d'environnement**. C'est la pratique de sécurité standard — ne **jamais** coder une clé en dur dans le source.

```nim
import nimagent/config

# Récupérer une clé (lève une exception si absente)
let key = getApiKey("openai")       # cherche OPENAI_API_KEY
let key2 = getApiKey("anthropic")   # cherche ANTHROPIC_API_KEY
let key3 = getApiKey("gemini")      # cherche GEMINI_API_KEY

# Récupérer avec valeur par défaut (pas d'exception)
let key4 = getApiKeyOrDefault("openai", "sk-fallback...")
```

**Correspondance provider → variable d'environnement :

| Provider | Variable d'environnement |
|----------|-------------------------|
| `"openai"` | `OPENAI_API_KEY` |
| `"anthropic"` | `ANTHROPIC_API_KEY` |
| `"gemini"` | `GEMINI_API_KEY` |
| Autre | `{PROVIDER}_API_KEY` (majuscules) |

### 4.2. Configuration Ollama, llama.cpp, LM Studio

Pour les providers locaux, pas de clé API nécessaire — mais il faut configurer l'hôte :

```nim
import nimagent/config

# Ollama (défaut: http://localhost:11434)
let ollamaHost = getOllamaHost()
echo ollamaHost  # "http://localhost:11434" ou $OLLAMA_HOST

# llama.cpp (défaut: http://localhost:8080)
let llamaHost = getLlamaCppHost()
echo llamaHost   # "http://localhost:8080" ou $LLAMACPP_HOST

# LM Studio (défaut: http://localhost:1234/v1)
let lmHost = getLMStudioHost()
echo lmHost      # "http://localhost:1234/v1" ou $LMSTUDIO_HOST
```

Exemple de configuration complète pour un provider local :
```bash
# Dans votre shell ou .bashrc
export OLLAMA_HOST="http://192.168.1.100:11434"  # Ollama sur un autre PC
export LLAMACPP_HOST="http://localhost:8080"
```

### 4.3. Bonnes pratiques de sécurité

**Règle n°1 : Jamais de clé en dur dans le code

```nim
# ❌ MAUVAIS — Ne faites jamais ça
let apiKey = "sk-proj-abc123..."

# ✅ BON — Utilisez les variables d'environnement
let apiKey = getApiKey("openai")
```

**Règle n°2 : Utilisez un `.env` pour le développement

```bash
# Fichier .env (ajoutez à .gitignore !)
OPENAI_API_KEY=sk-proj-abc123...
ANTHROPIC_API_KEY=sk-ant-xyz789...
```

Chargez-le au démarrage de votre application :
```nim
import std/os
# Simple: lisez le fichier .env manuellement
for line in readFile(".env").splitLines():
  if line.len > 0 and not line.startsWith("#"):
    let parts = line.split("=", 1)
    if parts.len == 2:
      putEnv(parts[0], parts[1])
```

**Règle n°3 : Providers locaux pour le développement

En développement, utilisez toujours Ollama ou LM Studio (gratuit, local, pas de clé). Réservez les providers cloud pour la production.

```nim
# Développement
let provider = newOllamaProvider()

# Production
let provider = newOpenAIProvider(apiKey = getApiKey("openai"))
```

**Règle n°4 : Rotation des clés

Si une clé est compromise, changez-la immédiatement. nimagent lit les clés à la construction du provider, pas à chaque appel. Pour la rotation :
```nim
# Créez un nouveau provider avec la nouvelle clé
let newProvider = newOpenAIProvider(apiKey = getApiKey("openai"))
agent.provider = newProvider  # Remplacez le provider à chaud
```

### 4.4. Améliorations proposées

1. **Fichier de configuration TOML/JSON** : Au lieu de seulement des variables d'environnement, supportez un fichier `nimagent.toml` :
```toml
[providers.openai]
api_key = "sk-..."
model = "gpt-4o"

[providers.ollama]
host = "http://localhost:11434"
model = "llama3.2"
temperature = 0.7

[agent]
max_steps = 100
enable_tracing = true
```

2. **Intégration keyring** : Utiliser le trousseau système (libsecret, Keychain) pour stocker les clés de manière sécurisée plutôt qu'en variables d'environnement.

3. **Presets de provider** : Des configurations prédéfinies pour les cas courants :
```nim
let provider = loadPreset("ollama-fast")  # modèle small, temperature élevée
let provider = loadPreset("openai-precise")  # gpt-4o, temperature 0
```

4. **Validation de clé au démarrage** : Un test automatique `validateApiKey(provider)` qui envoie une requête minimale pour vérifier que la clé fonctionne avant de lancer l'agent.

5. **Proxy et custom headers** : Support pour les proxies d'entreprise et les headers personnalisés :
```nim
let provider = newOpenAIProvider(
  apiKey = key,
  proxy = "http://corporate-proxy:3128",
  customHeaders = {"X-Request-Source": "nimagent-prod"}
)
```

---


# PARTIE II — L'AGENT

---

---

# Partie II — L'Agent

Le cœur du système : l'agent, ses hooks, et son cycle de vie complet.

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne — Configuration et gestion des clés API

#### `src/config.nim` — Récupération des clés (lignes 7–46)

```nim
proc getApiKey*(provider: string = "openai"): string =
  let envVar = case provider.toLowerAscii()
    of "openai":     "OPENAI_API_KEY"
    of "anthropic":  "ANTHROPIC_API_KEY"
    of "gemini":     "GEMINI_API_KEY"
    else:            provider.toUpperAscii() & "_API_KEY"
  result = getEnv(envVar)
  if result.len == 0:
    raise newException(ValueError,
      "API key not found. Set the environment variable " & envVar)
```

**Pourquoi `toUpperAscii()` pour le fallback ?**  
Si vous créez un `newMyProvider("groq")`, `getApiKeyOrDefault` construit automatiquement `GROQ_API_KEY`. Cela évite de modifier `config.nim` pour chaque nouveau provider — convention over configuration.

#### `src/agent.nim` — `AgentConfig` et `RuntimeHooks` (lignes 17–56)

```nim
type
  AgentConfig* = object
    maxSteps*: int
    maxContextTokens*: int       ## If 0, auto-queries provider
    enableTracing*: bool
    compactEvery*: int           ## Compacter tous les N pas
    systemPrompt*: string
    autoSaveMemory*: bool
    autoSavePath*: string

  RuntimeHooks* = ref object
    beforeInference*: proc(agent: Agent, messages: seq[Message]): Future[bool] {.async.}
    afterInference*: proc(agent: Agent, response: Message): Future[void] {.async.}
    beforeToolCall*: proc(agent: Agent, toolName: string, args: JsonNode): Future[bool] {.async.}
    afterToolCall*: proc(agent: Agent, toolName: string, result: string): Future[void] {.async.}
    onError*: proc(agent: Agent, error: ref Exception): Future[void] {.async.}
    onCycleEnd*: proc(agent: Agent, step: int, response: string): Future[void] {.async.}
```

**Détail technique sur `RuntimeHooks` :**  
Tous les hooks sont des `proc` asynchrones (`.async.`) pour permettre des opérations I/O (DB, réseau) dans les callbacks. Le `ref object` (pas `object` simple) permet le partage mutable entre plusieurs références au même objet hooks — si vous modifiez `agent.hooks.beforeToolCall`, la modification est visible partout.

**Pourquoi `ref object` et pas `object` ?**  
En Nim, `object` est un type valeur (copié à chaque affectation). Si `hooks` était un `object`, l'assignation `agent.hooks = myHooks` créerait une copie. Avec `ref object`, c'est une référence partagée — plusieurs agents peuvent pointer vers le même objet hooks (pattern observer partagé).

#### `maxContextTokens: 0` — Auto-découverte dynamique

```nim
# Dans compactContext() (agent.nim l. 95–98)
var limit = agent.config.maxContextTokens
if limit <= 0:
  limit = await agent.provider.getMaxContextTokens()
  agent.config.maxContextTokens = limit  ## CACHE le résultat !
```

**Le premier appel déclenche une requête** au provider pour demander sa fenêtre de contexte (ex: 4096 pour un modèle 4k, 131072 pour un modèle 128k). **Le résultat est caché** dans `agent.config` pour éviter de répéter la requête.  
⚠️ Si vous changez de provider après la première exécution, `maxContextTokens` contient encore l'ancienne valeur. Réinitialisez manuellement : `agent.config.maxContextTokens = 0`.

#### `autoSave` dans `newAgent` — Pattern "load or create"

```nim
let mem = if memory != nil:
            memory  # Injectée explicitement
          elif finalConfig.autoSaveMemory:
            let loaded = loadHistoryFromDisk(finalConfig.autoSavePath)
            loaded.systemPrompt = finalConfig.systemPrompt  ## Synchronise
            loaded
          else:
            newMemoryHistory(finalConfig.systemPrompt)  ## Vierge
```

**Ordre de priorité :**  
1. Mémoire passée explicitement (`memory != nil`) — priorité absolue  
2. Fichier de sauvegarde existant (`autoSaveMemory`) — restauration  
3. Nouvelle mémoire vierge — par défaut

Le `systemPrompt` est **réinjecté** après chargement pour s'assurer que la mémoire reste synchronisée avec la configuration actuelle, même si le fichier a été sauvegardé avec un ancien prompt.

### Idées d'amélioration

1. **Schema validation pour config** : Valider `AgentConfig` à la création (ex: `maxSteps > 0`, `compactEvery < maxSteps`) via un `validate()` pour éviter les configurations incohérentes.
2. **Hot-reloading hooks** : Permettre de modifier `RuntimeHooks` en cours d'exécution sans recréer l'agent (via `agent.hooks = newHooks` fonctionne déjà, mais documenter ce pattern).
3. **Config cascade** : Implémenter une hiérarchie de config (fichier global → fichier projet → variables d'env → arguments CLI) comme Docker Compose.
4. **Secrets manager integration** : `getApiKey` pourrait s'intégrer à HashiCorp Vault ou AWS Secrets Manager au lieu de variables d'env.
5. **Hook chain** : Permettre d'enregistrer **plusieurs** hooks par type (liste de callbacks) au lieu d'un seul `proc` singleton.

---

*Voir aussi : Chapitre 8 (Messages), Chapitre 10 (Agent), Chapitre 13 (Providers).*


---

## Chapitre 10 — L'Agent : Le cœur de nimagent

### 5.1. AgentConfig — Configuration complète

`AgentConfig` contrôle le comportement du cycle ReAct. Chaque paramètre a un impact direct sur les performances et la qualité des réponses :

```nim
type
  AgentConfig* = object
    maxSteps*: int           # Maximum d'itérations ReAct (défaut: 50)
    maxContextTokens*: int   # Seuil de compaction du contexte en tokens (0 = auto-découverte)
    enableTracing*: bool     # Activer le traçage colored console+fichier (défaut: true)
    compactEvery*: int       # Compacter le contexte tous les N pas (défaut: 10, 0=désactivé)
    systemPrompt*: string    # Prompt système par défaut (défaut: "You are a helpful AI assistant.")
```

**Stratégies de configuration :

| Cas d'usage | maxSteps | maxContextTokens | compactEvery | enableTracing |
|-------------|----------|-----------------|--------------|---------------|
| Chat simple | 10 | 30000 | 5 | true |
| Agent avec outils | 50 | 60000 | 10 | true |
| Agent codeur | 100 | 100000 | 20 | true |
| Production (silencieux) | 50 | 60000 | 10 | false |

Exemple de configuration personnalisée :
```nim
let config = AgentConfig(
  maxSteps: 100,
  maxContextTokens: 0, # Auto-détection de la fenêtre du modèle
  enableTracing: true,
  compactEvery: 15,
  systemPrompt: "Tu es un expert en programmation Nim. Tu écris du code compilable."
)
```

### 5.2. Le type Agent — Tous les champs expliqués

```nim
type
  Agent* = ref object
    name*: string          # Nom unique (pour traces et debugging)
    provider*: LLMProvider # Fournisseur LLM (Ollama, OpenAI, etc.)
    memory*: MemoryHistory # Historique de conversation
    tools*: ToolRegistry   # Registre d'outils disponibles
    config*: AgentConfig   # Configuration du cycle
    hooks*: RuntimeHooks   # Points d'extension
    skills*: SkillManager  # Gestionnaire de compétences
    forceJson*: bool       # Forcer la réponse en JSON
```

Chaque champ a un rôle précis :
- **name** : Utilisé dans les traces. Permet d'identifier l'agent dans un swarm.
- **provider** : Le moteur LLM. Détermine quel modèle est utilisé et comment les requêtes sont formatées.
- **memory** : L'historique des messages. C'est la «mémoire à court terme» de l'agent.
- **tools** : L'ensemble d'outils que l'agent peut appeler. Le LLM reçoit automatiquement le schéma JSON de ces outils.
- **config** : Les limites du cycle (pas max, compaction, etc.).
- **hooks** : Les fonctions appelées à chaque étape du cycle (sécurité, logging, transformation).
- **skills** : Les fichiers .md chargés dynamiquement et injectés dans le contexte comme connaissances additionnelles.
- **forceJson** : Demande au LLM de répondre en JSON (utile pour le parsing structuré).

### 5.3. newAgent() — Constructeur et ses paramètres

```nim
proc newAgent*(
  name: string,
  provider: LLMProvider,
  memory: MemoryHistory = nil,      # nil → crée un nouveau MemoryHistory
  tools: ToolRegistry = nil,        # nil → crée un nouveau ToolRegistry
  config: AgentConfig = defaultConfig(),
  hooks: RuntimeHooks = nil,        # nil → hooks vides
  skills: SkillManager = nil,       # nil → SkillManager vide
  forceJson: bool = false
): Agent
```

Le constructeur est permissif : tous les paramètres sauf `name` et `provider` ont des valeurs par défaut. Cela permet de démarrer simplement :

```nim
# Version minimale
let agent = newAgent("ChatBot", newOllamaProvider())

# Version complète
let agent = newAgent(
  name = "ExpertNim",
  provider = newOpenAIProvider(getApiKey("openai"), "gpt-4o"),
  memory = loadFromDisk("conversation_precedente.json"),
  tools = monRegistre,
  config = AgentConfig(maxSteps: 100, systemPrompt: "Expert Nim..."),
  hooks = mesHooksSecurite,
  skills = newSkillManager("skills/nim_expert"),
  forceJson = false
)
```

### 5.4. Le cycle ReAct — Diagramme et explication détaillée

Le cœur de l'agent est la boucle **ReAct** (Reason + Act). Voici le diagramme complet :

```
                    ┌──────────────────────┐
                    │   Agent.run(prompt)   │
                    └──────────┬───────────┘
                               │
                    ┌──────────▼───────────┐
                    │  Ajouter Message     │
                    │  (User, prompt)      │
                    └──────────┬───────────┘
                               │
              ┌────────────────▼────────────────┐
              │     BOUCLE ReAct (étapes 1..N)  │◄──────────┐
              │                                 │           │
              │  1. Compacter le contexte ?     │           │
              │     (si steps % compactEvery=0) │           │
              │                                 │           │
              │  2. Construire le contexte       │           │
              │     (memory.buildContext +      │           │
              │      skills.getSkillPrompt +    │           │
              │      tools.getToolsSchema)      │           │
              │                                 │           │
              │  3. Hook beforeInference        │           │
              │     (peut bloquer)              │           │
              │                                 │           │
              │  4. Appel LLM                   │           │
              │     provider.generate(context,  │           │
              │       toolsSchema, forceJson)   │           │
              │                                 │           │
              │  5. Hook afterInference          │           │
              │                                 │           │
              │  6. La réponse a des toolCalls? │           │
              │     ┌─ OUI ──────────────────┐   │           │
              │     │ 7. Hook beforeToolCall │   │           │
              │     │ 8. Exécuter l'outil    │   │           │
              │     │ 9. Hook afterToolCall  │   │           │
              │     │ 10. Ajouter résultat   │───┼───────────┘
              │     └───────────────────────┘   │
              │                                 │
              │     ┌─ NON ─────────────────┐   │
              │     │ Réponse finale !      │   │
              │     │ Ajouter au contexte   │   │
              │     │ isDone = true         │   │
              │     └───────────────────────┘   │
              │                                 │
              │  11. Hook onCycleEnd            │
              └─────────────────────────────────┘
                               │
                    ┌──────────▼───────────┐
                    │  Retourner réponse   │
                    └──────────────────────┘
```

**Cycle de vie d'un pas ReAct :

1. **Compaction** (si nécessaire) : Si `steps mod compactEvery == 0`, les anciens messages sont résumés pour rester sous `maxContextTokens` (ou la limite du modèle si 0).
2. **Construction du contexte** : L'historique est assemblé + les compétences actives + le schéma des outils.
3. **Hook beforeInference** : Point d'extension. Retourne `false` pour bloquer l'appel LLM.
4. **Appel LLM** : Le contexte complet est envoyé au fournisseur.
5. **Hook afterInference** : Point d'extension après réception de la réponse.
6. **Traitement** : Si la réponse contient des toolCalls → exécuter les outils. Sinon → réponse finale.
7-9. **Exécution d'outils** : Avec hooks de sécurité.
10. **Boucle** : Le résultat de l'outil est ajouté au contexte, et on recommence.
11. **Hook onCycleEnd** : Appelé à chaque fin de cycle, même si la réponse n'est pas finale.

### 5.5. run() et chat() — Exécution d'une tâche

```nim
proc run*(agent: Agent, prompt: string): Future[string] {.async.}
proc chat*(agent: Agent, prompt: string): Future[string] {.async.}
```

`chat()` est un alias pour `run()`. Les deux font exactement la même chose.

Exemple d'utilisation simple :
```nim
let reponse = await agent.run("Explique-moi les closures en Nim")
echo reponse
```

Exemple dans une boucle REPL :
```nim
proc repl(agent: Agent) {.async.} =
  while true:
    stdout.write("Vous> ")
    stdout.flushFile()
    let input = readLine(stdin)
    if input == "/quit": break
    if input == "/save":
      agent.memory.saveToDisk("conversation.json")
      echo "Conversation sauvegardée."
      continue
    let reponse = await agent.run(input)
    echo "Agent> ", reponse
```

### 5.6. compactContext() — Gestion de la fenêtre de contexte

La compaction est le mécanisme qui empêche le contexte de croître indéfiniment :

```nim
proc compactContext*(agent: Agent): Future[void] {.async.}
```

**Comment ça fonctionne :
1. Calcule le nombre total de caractères dans l'historique
2. Si `totalTokens < seuil_limite` → rien à faire
3. Sinon, garde les 12 derniers messages intacts
4. Résume les messages plus anciens en un seul message `[SUMMARY] ...`
5. Le résumé est généré par le LLM lui-même

**Quand elle se déclenche :
- Automatiquement : tous les `compactEvery` pas (défaut: 10)
- Manuellement : `await agent.compactContext()`

Exemple de personnalisation :
```nim
let config = AgentConfig(
  maxContextTokens: 4000,   # Compaction plus agressive (forcée)
  compactEvery: 5           # Plus fréquent
)
```

### 5.7. setSystemPrompt() — Prompt système dynamique

```nim
proc setSystemPrompt*(agent: Agent, prompt: string)
```

Modifie le prompt système **à chaud**. Le prompt système est le premier message de l'historique, envoyé à chaque appel LLM.

```nim
# Changer de personnalité
agent.setSystemPrompt("Tu es un poète qui répond en alexandrins.")

# Réinitialiser
agent.setSystemPrompt("Tu es un assistant utile et concis.")
```

Cas d'usage avancé — changement de contexte dynamique :
```nim
# L'agent change de rôle selon la tâche
proc switchToCodeMode(agent: Agent) =
  agent.setSystemPrompt """Tu es un compilateur Nim vivant.
L'utilisateur t'envoie du code. Tu le compiles mentalement et réponds :
- Si le code compile : "✅ Compilation réussie"
- Si erreur : l'erreur exacte avec ligne et colonne
"""

proc switchToChatMode(agent: Agent) =
  agent.setSystemPrompt "Tu es un assistant conversationnel amical."
```

### 5.8. Exemple complet : agent conversationnel interactif

Voici un agent complet avec mémoire persistante, outil personnalisé, et boucle interactive :

```nim
import nimagent

# Outil personnalisé : génère un nombre aléatoire
proc randomTool(): Future[string] {.async.} =
  import std/random
  randomize()
  let n = rand(1..100)
  return $n

let registry = newToolRegistry()
registry.register(Tool(
  name: "random_number",
  description: "Génère un nombre aléatoire entre 1 et 100",
  schema: %*{"type": "object", "properties": {}, "required": []},
  action: proc(args: JsonNode): Future[string] {.async, closure.} =
    return await randomTool()
))

let agent = newAgent(
  name = "AssistantInteractif",
  provider = newOllamaProvider(model = "llama3.2"),
  tools = registry,
  config = AgentConfig(
    maxSteps: 30,
    enableTracing: true,
    systemPrompt: "Tu es un assistant utile. Tu peux générer des nombres aléatoires."
  )
)

# Charger une conversation précédente si elle existe
if fileExists("conversation.json"):
  agent.memory = loadFromDisk("conversation.json")
  echo "Conversation précédente chargée."

proc repl() {.async.} =
  echo "=== Agent Interactif (tapez /quit pour quitter) ==="
  while true:
    stdout.write("\nVous> ")
    stdout.flushFile()
    let input = readLine(stdin)
    case input:
    of "/quit":
      agent.memory.saveToDisk("conversation.json")
      echo "Conversation sauvegardée. Au revoir !"
      break
    of "/clear":
      agent.memory = newMemoryHistory()
      echo "Mémoire effacée."
    of "/history":
      for m in agent.memory.messages:
        echo m.role, ": ", m.content[0..<min(80, m.content.len)]
    else:
      let reponse = await agent.run(input)
      echo "\nAgent> ", reponse

waitFor repl()
```

### 5.9. Améliorations proposées

1. **Streaming** : Ajouter un callback `onToken(proc(token: string))` pour recevoir les tokens au fur et à mesure, permettant un affichage en temps réel.
2. **Parallélisme d'outils** : Quand le LLM retourne plusieurs toolCalls, les exécuter en parallèle avec `allFutures` plutôt que séquentiellement.
3. **Timeout par step** : Un timeout configurable par itération ReAct pour éviter qu'un appel LLM bloquant ne fige l'agent.
4. **Métriques intégrées** : Un objet `AgentMetrics` collectant automatiquement : nombre d'appels LLM, tokens utilisés, temps par étape, taux de succès des outils.
5. **Recovery avancé** : Quand la compaction échoue, tenter un résumé progressif (par blocs de 5 messages) plutôt que d'abandonner.
6. **Prompt chaining** : Permettre à `run()` de chaîner automatiquement les prompts — quand l'agent identifie une sous-tâche, il peut la déléguer à un sous-agent.

---

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne du cycle ReAct (`src/agent.nim`)

#### Cycle complet (lignes 188–260)

```nim
proc run*(agent: Agent, prompt: string): Future[string] {.async.} =
  ## Execute a full agent cycle (ReAct loop).
  ## 1. Add user message to memory
  ## 2. Loop: build context → LLM inference → tool calls or final response
  ## 3. Compact context periodically
  ## 4. Return final text response
  
  # Inject active skills into context if available
  agent.skills.loadSkills()
  let skillPrompt = agent.skills.getSkillPrompt()
  agent.memory.addMessage(Message(role: User, content: prompt))

  var isDone = false
  var steps = 0
  var finalResponse = ""

  while not isDone and steps < agent.config.maxSteps:
    steps += 1

    # Periodic compaction
    if agent.config.compactEvery > 0 and steps mod agent.config.compactEvery == 0:
      await agent.compactContext()

    let context = agent.memory.buildContext(ragContext = skillPrompt)
    let toolsSchema = if agent.tools != nil and agent.tools.tools.len > 0:
                        agent.tools.getToolsSchema()
                      else:
                        nil

    # Hook: beforeInference
    if agent.hooks.beforeInference != nil:
      let shouldContinue = await agent.hooks.beforeInference(agent, context)
      if not shouldContinue:
        traceInfo(agent.name, "Inference blocked by hook")
        break

    # LLM Call
    var response: Message
    try:
      response = await agent.provider.generate(
        context,
        toolsSchema = toolsSchema,
        forceJson = agent.forceJson
      )
    except CatchableError as e:
      traceError(agent.name, "LLM Error: " & e.msg)
      if agent.hooks.onError != nil:
        await agent.hooks.onError(agent, e)
      return "Error: " & e.msg

    # Hook: afterInference
    if agent.hooks.afterInference != nil:
      await agent.hooks.afterInference(agent, response)

    if response.toolCalls.len > 0:
      # Tool calling phase
      agent.memory.addMessage(response)
      for tc in response.toolCalls:
        # Hook: beforeToolCall
        if agent.hooks.beforeToolCall != nil:
          var argsNode = newJObject()
          try:
            if tc.arguments.len > 0:
              argsNode = parseJson(tc.arguments)
          except Exception as e:
            traceError(agent.name, "Invalid tool JSON from LLM: " & e.msg)
          let shouldCall = await agent.hooks.beforeToolCall(agent, tc.name, argsNode)
          if not shouldCall:
            traceInfo(agent.name, "Tool call blocked by hook: " & tc.name)
            continue

        traceAction(agent.name, "Tool call: " & tc.name)
        let result = await agent.tools.callTool(tc.name, tc.arguments)

        # Hook: afterToolCall
        if agent.hooks.afterToolCall != nil:
          await agent.hooks.afterToolCall(agent, tc.name, result)

        agent.memory.addMessage(Message(
          role: Tool,
          content: result,
          toolCallId: tc.id
        ))
    else:
      # Final response
      agent.memory.addMessage(response)
      finalResponse = response.content
      isDone = true

    # Hook: onCycleEnd
    if agent.hooks.onCycleEnd != nil:
      await agent.hooks.onCycleEnd(agent, steps, finalResponse)
```

**Que se passe-t-il ici, ligne par ligne :**

| Lignes | Action | Pourquoi c'est important |
|---|---|---|
| 189 | `skills.loadSkills()` | Charge les compétences actives **avant** chaque run — les skills peuvent changer dynamiquement |
| 190 | `skillPrompt` | Le prompt des skills est injecté comme **RAG context** dans `buildContext()` |
| 196–197 | `isDone` / `steps` | La boucle s'arrête soit par réponse finale (`isDone = true`), soit par `maxSteps` atteint |
| 200–201 | `compactContext()` | Déclenché périodiquement (tous les `compactEvery` pas) pour éviter le dépassement de contexte |
| 203 | `buildContext(ragContext = skillPrompt)` | La mémoire est construite **avec** le contexte RAG des skills — c'est l'injection de connaissances |
| 204–207 | `toolsSchema` | Les outils ne sont envoyés au LLM que s'ils existent et ne sont pas vides — économie de tokens |
| 210–214 | `beforeInference` | Le hook peut **bloquer** l'inférence entière (retourne `false` → `break`) |
| 218–221 | `generate(..., forceJson)` | `forceJson` force le provider à retourner du JSON structuré, pas du texte libre |
| 223–226 | `onError` | Le hook d'erreur est appelé **avant** le retour — permet de logger, notifier, ou retry |
| 233–235 | `afterInference` | Le hook voit la réponse complète du LLM, y compris les `toolCalls` |
| 237–262 | Tool loop | Pour chaque `ToolCall`, on appelle `beforeToolCall` → si bloqué, on `continue` (pas d'erreur) |
| 252–257 | `Message(role: Tool, toolCallId: tc.id)` | Le résultat de l'outil est lié à l'appel via `toolCallId` — le LLM sait quel résultat correspond à quelle demande |
| 263–266 | `onCycleEnd` | Appelé à chaque fin de cycle, même si pas terminé — utile pour les métriques temps réel |

#### Compaction de contexte (`compactContext`, lignes 81–129)

Le problème : un LLM a une fenêtre de contexte limitée (4096, 16k, 128k tokens). Quand l'historique dépasse 80% de cette capacité, il faut résumer.

```nim
proc compactContext*(agent: Agent): Future[void] {.async.} =
  var totalTokens = 0
  for m in agent.memory.messages:
    totalTokens += agent.provider.countTokens(m.content)
    for tc in m.toolCalls:
      totalTokens += agent.provider.countTokens(tc.arguments)

  var limit = agent.config.maxContextTokens
  if limit <= 0:
    limit = await agent.provider.getMaxContextTokens()
    agent.config.maxContextTokens = limit

  let threshold = int(float(limit) * 0.8)

  if totalTokens < threshold:
    return  # Pas besoin de compacter

  var actualKeepCount = 12
  # Adjust to avoid breaking Assistant → Tool call chains
  while actualKeepCount < agent.memory.messages.len:
    let oldestKept = agent.memory.messages[^actualKeepCount]
    if oldestKept.role == Tool:
      actualKeepCount += 1  # Garder le Tool + son Assistant précédent
    elif oldestKept.role == Assistant and oldestKept.toolCalls.len > 0:
      break  # Ne pas couper un appel d'outil en plein milieu
    else:
      break

  let toSummarize = agent.memory.messages[0 .. ^(actualKeepCount + 1)]
  let summaryContext = @[Message(role: System,
    content: "Summarize very briefly the key points...")] & toSummarize

  let summary = await agent.provider.generate(summaryContext)
  var newMessages: seq[Message] = @[]
  newMessages.add(Message(role: System, content: "[SUMMARY] " & summary.content))
  newMessages &= agent.memory.messages[^actualKeepCount .. ^1]
  agent.memory.messages = newMessages
```

**Logique de protection des chaînes Tool :**

| Scénario | Action | Raison |
|---|---|---|
| `oldestKept.role == Tool` | `actualKeepCount += 1` | Un message `Tool` doit être précédé de son appel `Assistant` — ne pas couper la paire |
| `Assistant` avec `toolCalls.len > 0` | `break` | On est sur un appel d'outil — on garde tout depuis cet Assistant |
| Sinon | `break` | On peut résumer jusqu'à ce point |

#### Auto-save et restauration (`newAgent`, lignes 71–79)

```nim
if autoSave:
  finalConfig.autoSaveMemory = true
  if finalConfig.autoSavePath == "agent_memory.json":
    finalConfig.autoSavePath = name & "_memory.json"

let mem = if memory != nil:
            memory
          elif finalConfig.autoSaveMemory:
            let loaded = loadHistoryFromDisk(finalConfig.autoSavePath)
            loaded.systemPrompt = finalConfig.systemPrompt
            loaded
          else:
            newMemoryHistory(finalConfig.systemPrompt)
```

**Flux :** `autoSave: true` → `loadFromDisk` → si fichier existe, restauration complète de l'historique → si absent, nouvelle mémoire vierge. Le `systemPrompt` est réinjecté après chargement pour s'assurer qu'il est à jour avec la config.

### Idées d'amélioration

1. **Streaming compaction** : Compacter par morceaux (chunked summary) pour les conversations très longues (100k+ tokens) au lieu d'un seul appel LLM.
2. **Hierarchical summaries** : Maintenir plusieurs niveaux de résumés (5min, 1h, 1j) pour des récupérations granulaires.
3. **Parallel tool execution** : Quand un Assistant demande 3 outils indépendants, les exécuter en parallèle via `async` plutôt que séquentiellement.
4. **Checkpoint rollback** : Sauvegarder l'état mémoire avant chaque appel d'outil — si l'outil échoue ou est bloqué, rollback au checkpoint.
5. **Dynamic maxSteps** : Adapter `maxSteps` selon la complexité estimée du prompt (longueur, nombre d'outils nécessaires) via une heuristique ou un micro-LLM.

---

*Voir aussi : Chapitre 11 (Hooks), Chapitre 12 (Cycle de vie), Chapitre 33 (Tracing).*


---

## Chapitre 11 — Hooks : Instrumenter le cycle de vie

### 6.1. Les 6 hooks du cycle ReAct

Les `RuntimeHooks` sont des fonctions asynchrones optionnelles qui s'exécutent à des points précis du cycle ReAct. Elles permettent d'**observer, modifier, ou bloquer** le comportement de l'agent sans changer son code.

```nim
type
  RuntimeHooks* = ref object
    beforeInference*: proc(agent: Agent, messages: seq[Message]): Future[bool] {.async.}
    afterInference*:  proc(agent: Agent, response: Message): Future[void] {.async.}
    beforeToolCall*:  proc(agent: Agent, toolName: string, args: JsonNode): Future[bool] {.async.}
    afterToolCall*:   proc(agent: Agent, toolName: string, result: string): Future[void] {.async.}
    onError*:         proc(agent: Agent, error: ref Exception): Future[void] {.async.}
    onCycleEnd*:      proc(agent: Agent, step: int, response: string): Future[void] {.async.}
```

**Tableau récapitulatif :

| Hook | Quand | Peut bloquer ? | Usage typique |
|------|-------|-----------------|---------------|
| `beforeInference` | Avant l'appel LLM | ✅ (retourne false) | Rate limiting, filtre de contenu |
| `afterInference` | Après la réponse LLM | ❌ | Logging, post-traitement |
| `beforeToolCall` | Avant exécution d'outil | ✅ (retourne false) | Sécurité, validation des args |
| `afterToolCall` | Après résultat d'outil | ❌ | Logging, audit |
| `onError` | Sur exception LLM | ❌ | Récupération, retry |
| `onCycleEnd` | Fin de chaque cycle | ❌ | Métriques, heartbeat |

### 6.2. Hook de sécurité : bloquer des outils dangereux

```nim
var blockedTools = ["rm_rf", "format_disk", "deploy_prod"]

let secureHooks = RuntimeHooks(
  beforeToolCall: proc(agent: Agent, toolName: string, args: JsonNode): Future[bool] {.async.} =
    if toolName in blockedTools:
      traceInfo(agent.name, "⚠️ Outil bloqué: " & toolName)
      return false  # Bloque l'exécution
    return true
)
```

### 6.3. Hook de traçage : logging personnalisé

```nim
let traceHooks = RuntimeHooks(
  afterInference: proc(agent: Agent, response: Message): Future[void] {.async.} =
    let preview = if response.content.len > 100: response.content[0..<100] & "..."
                  else: response.content
    echo &"[{agent.name}] LLM→{preview}"
    if response.toolCalls.len > 0:
      for tc in response.toolCalls:
        echo &"[{agent.name}] 📎 Outil: {tc.name}({tc.arguments})"
    ,

  afterToolCall: proc(agent: Agent, toolName: string, result: string): Future[void] {.async.} =
    echo &"[{agent.name}] ✅ {toolName}→{result[0..<min(50, result.len)]}"
)
```

### 6.4. Hook de métrique : compter les appels LLM

```nim
var
  llmCallCount = 0
  toolCallCount = 0
  totalResponseChars = 0

let metricsHooks = RuntimeHooks(
  afterInference: proc(agent: Agent, response: Message): Future[void] {.async.} =
    inc llmCallCount
    totalResponseChars += response.content.len
  ,

  afterToolCall: proc(agent: Agent, toolName: string, result: string): Future[void] {.async.} =
    inc toolCallCount
  ,

  onCycleEnd: proc(agent: Agent, step: int, response: string): Future[void] {.async.} =
    if response.len > 0:  # Réponse finale
      echo &"\n📊 Métriques: {llmCallCount} appels LLM, {toolCallCount} appels d'outils"
      echo &"📊 Total chars réponse: {totalResponseChars}"
)
```

### 6.5. Hook de transformation : modifier les réponses en vol

```nim
let frenchHooks = RuntimeHooks(
  afterInference: proc(agent: Agent, response: Message): Future[void] {.async.} =
    # Forcer les réponses en français
    # Note: on ne peut pas modifier response directement (c'est un let)
    # Mais on peut ajouter un message système incitatif
    if response.content.len > 0 and not response.content.contains({"é", "è", "à", "ou "}):
      agent.memory.addMessage(Message(role: System,
        content: "IMPORTANT: Réponds TOUJOURS en français."))
)
```

### 6.6. Hook onError : récupération gracieuse

```nim
let resilientHooks = RuntimeHooks(
  onError: proc(agent: Agent, error: ref Exception): Future[void] {.async.} =
    traceError(agent.name, "Erreur attrapée: " & error.msg)

    # Si erreur réseau, attendre et réessayer
    if "connection" in error.msg.toLowerAscii():
      traceInfo(agent.name, "Problème réseau — pause 5s...")
      await sleepAsync(5000)

    # Si erreur de clé, alerter l'utilisateur
    if "api key" in error.msg.toLowerAscii():
      traceError(agent.name, "⚠️ Clé API invalide ! Vérifiez votre configuration.")
)
```

### 6.7. Combiner les hooks — Orchestration avancée

Les hooks peuvent être combinés en créant un objet `RuntimeHooks` avec plusieurs fonctions. Mais que faire quand vous voulez **combiner** deux sets de hooks existants ?

```nim
proc composeHooks*(a, b: RuntimeHooks): RuntimeHooks =
  ## Combine deux sets de hooks. Les deux sont exécutés.
  ## Pour beforeInference/beforeToolCall: a ET b doivent retourner true.

  result = RuntimeHooks()

  if a.beforeInference != nil or b.beforeInference != nil:
    result.beforeInference = proc(agent: Agent, msgs: seq[Message]): Future[bool] {.async.} =
      if a.beforeInference != nil:
        if not await a.beforeInference(agent, msgs): return false
      if b.beforeInference != nil:
        if not await b.beforeInference(agent, msgs): return false
      return true

  if a.afterInference != nil or b.afterInference != nil:
    result.afterInference = proc(agent: Agent, response: Message): Future[void] {.async.} =
      if a.afterInference != nil: await a.afterInference(agent, response)
      if b.afterInference != nil: await b.afterInference(agent, response)

  # ... (même pattern pour les 4 autres hooks)

# Usage
let combined = composeHooks(secureHooks, metricsHooks)
let agent = newAgent("ProtectedAgent", provider, hooks = combined)
```

### 6.8. Améliorations proposées

1. **Priorité des hooks** : Un système de priorité numérique (0–100) pour contrôler l'ordre d'exécution quand plusieurs hooks sont composés.
2. **Hooks conditionnels** : Des hooks qui ne se déclenchent que si une condition est remplie :
```nim
hooks.beforeToolCall = whenTool("rm_*") do (agent, name, args) -> bool:
  echo "Tentative de suppression détectée !"
  return confirmFromUser()
```
3. **Hook middleware** : Un pattern middleware où chaque hook peut court-circuiter ou modifier la requête avant de la passer au suivant — similaire aux middlewares HTTP.
4. **Hook asynchrone avec timeout** : Chaque hook a un timeout configurable. Si un hook met trop longtemps, il est ignoré.
5. **Hook de replay** : Enregistrer tous les hooks appelés et leurs résultats pour pouvoir «rejouer» une session en mode debug.

---

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne — Hooks de runtime (`src/agent.nim`)

#### Déclaration du type `RuntimeHooks` (lignes 28–43)

```nim
type
  RuntimeHooks* = ref object
    beforeInference*: proc(agent: Agent, messages: seq[Message]): Future[bool] {.async.}
    afterInference*: proc(agent: Agent, response: Message): Future[void] {.async.}
    beforeToolCall*: proc(agent: Agent, toolName: string, args: JsonNode): Future[bool] {.async.}
    afterToolCall*: proc(agent: Agent, toolName: string, result: string): Future[void] {.async.}
    onError*: proc(agent: Agent, error: ref Exception): Future[void] {.async.}
    onCycleEnd*: proc(agent: Agent, step: int, response: string): Future[void] {.async.}
```

**Notes de design :**
- `ref object` permet de partager le même objet hooks entre plusieurs agents. Modifier `agent.hooks.beforeInference` modifie la référence globale.
- Les hooks retournent `Future[bool]` pour `beforeInference` et `beforeToolCall` afin de **bloquer** l'action si nécessaire (retourne `false`).
- Tous les autres hooks retournent `Future[void]` car ils ne peuvent qu'observer, pas bloquer.

#### Points d'injection dans le cycle ReAct (agent.nim, lignes 210–266)

```nim
# 1. Avant l'appel LLM
if agent.hooks.beforeInference != nil:
  let shouldContinue = await agent.hooks.beforeInference(agent, context)
  if not shouldContinue:
    traceInfo(agent.name, "Inference blocked by hook")
    break                          # Arrête le cycle ReAct

# 2. Après réception de la réponse LLM
if agent.hooks.afterInference != nil:
  await agent.hooks.afterInference(agent, response)

# 3. Avant chaque appel d'outil
if agent.hooks.beforeToolCall != nil:
  let shouldCall = await agent.hooks.beforeToolCall(agent, tc.name, argsNode)
  if not shouldCall:
    traceInfo(agent.name, "Tool call blocked by hook: " & tc.name)
    continue                       # Passe à l'outil suivant

# 4. Après chaque appel d'outil
if agent.hooks.afterToolCall != nil:
  await agent.hooks.afterToolCall(agent, tc.name, result)

# 5. À chaque fin de cycle (même si maxSteps)
if agent.hooks.onCycleEnd != nil:
  await agent.hooks.onCycleEnd(agent, steps, finalResponse)
```

**Ordre d'exécution complète d'une étape ReAct :**
```
beforeInference → [SI false] → break
                → [SI true]  → provider.generate() → afterInference
                                                  → [SI toolCalls.len > 0]
                                                    → for chaque ToolCall:
                                                      beforeToolCall → [SI false] → continue
                                                                   → [SI true]  → callTool()
                                                                                → afterToolCall
                                                  → [SI réponse finale]
                                                    → memory.addMessage(response)
                                                    → isDone = true
→ onCycleEnd
```

#### Module `src/runtime/hooks.nim`

```nim
import ../agent
export Agent, RuntimeHooks
```

Ce module ne fait **rien** de son côté : il est uniquement un point d'import pratique. Tout le code de hooks vit dans `agent.nim` pour éviter les imports circulaires (`agent.nim` importe `runtime/hooks.nim`, et `runtime/hooks.nim` importerait `agent.nim` → cycle interdit par le compilateur).

### Idées d'amélioration (non implémentées)

- **Hook chain** : Actuellement un seul hook par type. Permettre une `seq[proc]` pour chaîner plusieurs observateurs sans les écraser.
- **Async hook timeout** : Si un hook bloque indéfiniment (par ex. appel réseau dans `beforeToolCall`), l'agent reste suspendu. Un timeout par hook empêcherait cela.
- **Hook metrics** : Mesurer le temps passé dans chaque hook pour détecter les ralentisseurs.



---

*Voir aussi : Chapitre 10 (Agent), Chapitre 12 (Cycle de vie), Chapitre 34 (Tracing).*


---

## Chapitre 12 — Le cycle de vie complet d'un agent

### 7.1. Création → Configuration → Exécution → Persistance

Le cycle de vie complet d'un agent suit 4 phases :

```
CRÉATION ──► CONFIGURATION ──► EXÉCUTION ──► PERSISTANCE
   │              │                │               │
   │              │                │               ├── saveToDisk()
   │              │                │               ├── loadFromDisk()
   │              │                │               └── Réutilisation
   │              │                │
   │              │                ├── run() / chat()
   │              │                ├── Appels outils
   │              │                └── Hooks
   │              │
   │              ├── setSystemPrompt()
   │              ├── AgentConfig
   │              ├── register(tools)
   │              └── hooks
   │
   ├── newAgent()
   ├── newXxxProvider()
   └── newMemoryHistory()
```

### 7.2. Sauvegarde et rechargement d'un agent

L'état d'un agent est contenu dans sa `MemoryHistory`. La sauvegarde et le rechargement se font via `saveToDisk()` et `loadFromDisk()` :

```nim
# Sauvegarder
agent.memory.saveToDisk("session_2024_05_03.json")

# Recharger (dans un nouveau run)
let loadedMemory = loadFromDisk("session_2024_05_03.json")
let agent2 = newAgent("Suite", provider, memory = loadedMemory)

# L'agent continue la conversation
let reponse = await agent2.run("Qu'avions-nous dit la dernière fois ?")
```

**Format du fichier de sauvegarde :
```json
{
  "systemPrompt": "Tu es un assistant utile.",
  "messages": [
    {"role": 1, "content": "Bonjour !"},
    {"role": 2, "content": "Bonjour ! Comment puis-je vous aider ?"}
  ]
}
```

### 7.3. Agent multi-sessions

Pour gérer plusieurs sessions de conversation avec le même agent :

```nim
import nimagent
import std/times

type Session = object
  id: string
  timestamp: string
  memory: MemoryHistory

proc saveSession(agent: Agent, sessionId: string) =
  let filename = "sessions/" & sessionId & ".json"
  agent.memory.saveToDisk(filename)

proc loadSession(provider: LLMProvider, sessionId: string): Agent =
  let filename = "sessions/" & sessionId & ".json"
  let mem = if fileExists(filename): loadFromDisk(filename)
            else: newMemoryHistory()
  return newAgent(sessionId, provider, memory = mem)

# Usage
let provider = newOllamaProvider()
let agent = loadSession(provider, "user_42")
await agent.run("Bonjour !")
saveSession(agent, "user_42")
```

### 7.4. Exemple : Agent avec mémoire persistante et compétences

Cet exemple combine tous les concepts : agent complet, mémoire persistante, outils personnalisés, compétences, hooks de sécurité.

```nim
import nimagent

proc main() {.async.} =
  # ── 1. Configuration ──
  let provider = newOllamaProvider(model = "llama3.2")

  # ── 2. Outils personnalisés ──
  let tools = newToolRegistry()

  tools.register(Tool(
    name: "read_file",
    description: "Lit le contenu d'un fichier texte",
    schema: %*{
      "type": "object",
      "properties": {
        "path": {"type": "string", "description": "Chemin du fichier"}
      },
      "required": ["path"]
    },
    action: proc(args: JsonNode): Future[string] {.async, closure.} =
      try:
        return readFile(args["path"].getStr())
      except:
        return "Erreur: fichier introuvable"
  ))

  tools.register(Tool(
    name: "list_files",
    description: "Liste les fichiers d'un répertoire",
    schema: %*{
      "type": "object",
      "properties": {
        "dir": {"type": "string", "description": "Répertoire à lister"}
      },
      "required": ["dir"]
    },
    action: proc(args: JsonNode): Future[string] {.async, closure.} =
      try:
        var files = ""
        for kind, path in walkDir(args["dir"].getStr()):
          files &= path & "\n"
        return if files.len > 0: files else: "Répertoire vide"
      except:
        return "Erreur: répertoire introuvable"
  ))

  # ── 3. Compétences ──
  let skills = newSkillManager("skills")
  # Les fichiers .md dans skills/ seront injectés dans le contexte

  # ── 4. Hooks de sécurité ──
  let hooks = RuntimeHooks(
    beforeToolCall: proc(agent: Agent, toolName: string, args: JsonNode): Future[bool] {.async.} =
      # Bloquer la lecture de fichiers sensibles
      if toolName == "read_file":
        let path = args["path"].getStr()
        if path.contains("/etc/passwd") or path.contains(".env"):
          traceError(agent.name, "Accès refusé: " & path)
          return false
      return true
    ,

    onCycleEnd: proc(agent: Agent, step: int, response: string): Future[void] {.async.} =
      # Auto-sauvegarde tous les 5 cycles
      if step mod 5 == 0 and response.len > 0:
        agent.memory.saveToDisk("auto_save.json")
        traceInfo(agent.name, "Auto-sauvegarde effectuée")
  )

  # ── 5. Création de l'agent ──
  let mem = if fileExists("conversation.json"):
             loadFromDisk("conversation.json")
           else:
             newMemoryHistory()

  let agent = newAgent(
    name = "AgentFichier",
    provider = provider,
    memory = mem,
    tools = tools,
    config = AgentConfig(
      maxSteps: 50,
      maxContextTokens: 0,
      enableTracing: true,
      compactEvery: 10,
      systemPrompt: "Tu es un assistant qui aide à explorer des fichiers. " &
                    "Tu peux lire des fichiers et lister des répertoires."
    ),
    hooks = hooks,
    skills = skills
  )

  # ── 6. Boucle interactive ──
  echo "=== Agent Fichier (tapez /quit pour sauvegarder et quitter) ==="
  while true:
    stdout.write("\nVous> ")
    stdout.flushFile()
    let input = readLine(stdin)
    if input == "/quit":
      agent.memory.saveToDisk("conversation.json")
      echo "💾 Sauvegardé. Au revoir !"
      break
    let reponse = await agent.run(input)
    echo "\n📁 Agent> ", reponse

waitFor main()
```

### 7.5. Améliorations proposées

1. **Sérialisation complète** : Pouvoir sauvegarder non seulement la mémoire mais tout l'état de l'agent (config, noms d'outils enregistrés, paramètres hooks) pour reconstituer un agent identique.
2. **Hot-reload des outils** : Ajouter/retirer des outils à chaud pendant l'exécution de l'agent sans le recréer.
3. **Checkpoint/restore** : Sauvegarder un « checkpoint» complet (mémoire + état interne) à chaque pas pour permettre le «time travel debugging» — rejouer l'exécution à partir d'un pas arbitraire.
4. **Agent comme service** : Encapsuler l'agent dans un serveur HTTP pour le consommer comme API REST, avec endpoints `/run`, `/history`, `/tools`.
5. **Migration de provider** : Changer de provider sans perdre l'historique : `migrateProvider(agent, newProvider)`.

---


# PARTIE III — FOURNISSEURS LLM

---

---

# Partie III — Fournisseurs

Comment connecter votre agent aux modèles LLM : OpenAI, Anthropic, Ollama, Gemini, et au-delà.

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne — Sauvegarde et restauration (`src/memory/basic_memory.nim`)

#### Sérialisation JSON (lignes 87–112)

```nim
proc saveToDisk*(mem: MemoryHistory, filepath: string) =
  var jMessages = newJArray()
  for m in mem.messages:
    var jMsg = %*{
      "role": $m.role,
      "content": m.content,
      "toolCallId": m.toolCallId
    }
    var jTc = newJArray()
    for tc in m.toolCalls:
      jTc.add(%*{
        "id": tc.id,
        "name": tc.name,
        "arguments": tc.arguments
      })
    jMsg["toolCalls"] = jTc
    jMessages.add(jMsg)

  let data = %*{
    "systemPrompt": mem.systemPrompt,
    "maxTokensOrMessages": mem.maxTokensOrMessages,
    "messages": jMessages
  }
  writeFile(filepath, data.pretty())
```

**Pourquoi `arguments` est une `string` dans le JSON ?**  
Parce que `tc.arguments` contient déjà une chaîne JSON valide (ex: `"{\"x\":5}"`). La sérialiser comme `string` préserve exactement la représentation d'origine. Si on la convertissait en `JsonNode` puis en `string`, l'ordre des clés ou l'espacement pourrait changer — ce qui modifierait le hash ou la signature d'un appel d'outil.

#### Restauration (lignes 117–145)

```nim
proc loadHistoryFromDisk*(filepath: string): MemoryHistory =
  if not fileExists(filepath):
    return newMemoryHistory()          # Pas de fichier → mémoire vierge

  let data = parseFile(filepath)
  var mem = newMemoryHistory(
    data["systemPrompt"].getStr(),
    data["maxTokensOrMessages"].getInt()
  )

  for jMsg in data["messages"]:
    let roleStr = jMsg["role"].getStr()
    let role = case roleStr:
      of "System":    System
      of "User":      User
      of "Assistant": Assistant
      of "Tool":      Tool
      else:          User

    var msg = Message(
      role: role,
      content: jMsg["content"].getStr(),
      toolCallId: jMsg["toolCallId"].getStr()
    )

    for tc in jMsg["toolCalls"]:
      msg.toolCalls.add(ToolCall(
        id: tc["id"].getStr(),
        name: tc["name"].getStr(),
        arguments: tc["arguments"].getStr()
      ))
    mem.messages.add(msg)
```

**Point de vigilance :** `roleStr` est converti via un `case`. Si le JSON contient `"Moderator"` (valeur inconnue), le `else` retombe sur `User`. Cela signifie qu'une corruption JSON ou un fichier généré par une version future avec un nouveau rôle sera silencieusement converti en `User` — ce qui peut masquer des bugs.

### Idées d'amélioration (non implémentées)

- **Checksum de fichier** : Calculer un SHA-256 du contenu et le stocker dans le JSON pour détecter la corruption (accidentelle ou malveillante).
- **Versioning de schema** : Stocker un `"schemaVersion": 1` dans le JSON pour permettre des migrations futures (ex: si on ajoute un champ `createdAt` aux messages).
- **Compression transparente** : Sauvegarder les fichiers avec zstd si leur taille dépasse 100 KO, réduisant le stockage de 5–10×.
- **Sauvegarde incrémentale** : Au lieu de réécrire tout le fichier à chaque message, ajouter les nouveaux messages à la fin (format journal/append-only) pour des temps de sauvegarde en O(1) au lieu de O(n).


---

*Voir aussi : Chapitre 10 (Agent), Chapitre 11 (Hooks), Chapitre 15 (Mémoire).*


---

## Chapitre 13 — Fournisseurs : Connecter aux modèles

### 8.1. LLMProvider — La classe de base abstraite

Tous les fournisseurs héritent de `LLMProvider` :

```nim
type
  LLMProvider* = ref object of RootObj

method generate*(provider: LLMProvider, messages: seq[Message],
  toolsSchema: JsonNode = nil, forceJson: bool = false): Future[Message] {.base, async.}

method getEmbedding*(provider: LLMProvider, text: string): Future[seq[float]] {.base, async.}

proc safeGetEmbedding*(provider: LLMProvider, text: string): Future[seq[float]] {.async.}
```

- `generate()` : Envoie des messages au LLM et retourne la réponse. Peut recevoir un schéma d'outils (`toolsSchema`) pour le function calling.
- `getEmbedding()` : Transforme un texte en vecteur numérique (embedding). Utile pour la recherche sémantique.
- `safeGetEmbedding()` : Wrapper qui retourne `@[]` (vecteur vide) en cas d'erreur au lieu de planter.

### 8.2. OpenAI Compatible — Configuration, modèles, embeddings

```nim
type OpenAIProvider* = ref object of LLMProvider
  apiKey*: string
  model*: string
```

**Constructeur :
```nim
let provider = newOpenAIProvider(
  apiKey = getApiKey("openai"),     # OPENAI_API_KEY
  model = "gpt-4o"                  # défaut: "gpt-4o-mini"
)
```

**Modèles recommandés :
| Modèle | Coût | Qualité | Vitesse | Context window |
|--------|------|---------|---------|----------------|
| gpt-4o | $$$ | ⭐⭐⭐⭐⭐ | ⭐⭐⭐ | 128K |
| gpt-4o-mini | $ | ⭐⭐⭐⭐ | ⭐⭐⭐⭐ | 128K |
| gpt-3.5-turbo | $ | ⭐⭐⭐ | ⭐⭐⭐⭐⭐ | 16K |

**Embeddings :
```nim
let vec = await provider.getEmbedding("bonjour le monde")
# Utilise text-embedding-3-small par défaut
echo vec.len  # 1536 dimensions
```

### 8.3. Anthropic — Spécificités du format Claude, limites

```nim
let provider = newAnthropicProvider(
  apiKey = getApiKey("anthropic"),
  model = "claude-3-haiku-20240307"   # défaut
)
```

**Spécificités :
- Le format Anthropic diffère d'OpenAI (pas de `role: system` au niveau message, mais un paramètre `system` séparé)
- Les tool calls utilisent le format `tool_use` avec des `content` blocks
- **Pas d'embeddings** : `getEmbedding()` lève une erreur

**Modèles :
| Modèle | Coût | Qualité | Vitesse |
|--------|------|---------|---------|
| claude-3.5-sonnet | $$$ | ⭐⭐⭐⭐⭐ | ⭐⭐⭐ |
| claude-3-haiku | $ | ⭐⭐⭐⭐ | ⭐⭐⭐⭐⭐ |

### 8.4. Ollama — Local, retry, modèles cloud

```nim
let provider = newOllamaProvider(
  baseUrl = "http://localhost:11434",  # défaut
  model = "llama3.2",                  # défaut
  apiKey = "",                          # optionnel (Ollama Cloud)
  temperature = 0.7,                    # optionnel
  maxRetries = 3                        # défaut: 3
)
```

**Avantages :
- 100% local, pas de clé API, pas de coût
- Retry automatique (3 tentatives par défaut)
- Supporte les modèles Ollama Cloud (avec clé)

**Modèles recommandés :
| Modèle | Taille | Qualité | Vitesse | Tool calling |
|--------|--------|---------|---------|--------------|
| llama3.2 | 3B | ⭐⭐⭐ | ⭐⭐⭐⭐⭐ | Bon |
| llama3.2:1b | 1B | ⭐⭐ | ⭐⭐⭐⭐⭐ | Basique |
| mistral | 7B | ⭐⭐⭐⭐ | ⭐⭐⭐⭐ | Excellent |
| qwen2.5 | 7B | ⭐⭐⭐⭐ | ⭐⭐⭐⭐ | Bon |
| codellama | 7B | ⭐⭐⭐⭐ | ⭐⭐⭐⭐ | Spécialisé code |

### 8.5. Gemini — Format Google, embeddings

```nim
let provider = newGeminiProvider(
  apiKey = getApiKey("gemini"),
  model = "gemini-1.5-flash"  # défaut
)
```

**Spécificités :
- Format natif différent (functionCall/functionResponse)
- Conversion automatique OAI → Gemini dans le provider
- Embeddings via `text-embedding-004` (768 dimensions)

### 8.6. llama.cpp — Serveur local compatible OpenAI

```nim
let provider = newLlamaCppProvider(
  baseUrl = "http://localhost:8080",
  model = "default"  # Le serveur llama.cpp gère le modèle lui-même
)
```

Llama.cpp expose une API compatible OpenAI. Le provider nimagent envoie des requêtes au format OAI.

### 8.7. LM Studio — Interface graphique locale

```nim
let provider = newLMStudioProvider(
  baseUrl = "http://localhost:1234/v1",
  model = "loaded-model"  # Le modèle est chargé dans LM Studio
)
```

100% compatible OpenAI. LM Studio fournit une GUI pour télécharger et gérer les modèles.

### 8.8. Comparatif des fournisseurs (tableau)

| Fournisseur | Local | clé API | Embeddings | Tool calling | Coût |
|-------------|-------|---------|------------|--------------|------|
| OpenAI | ❌ | ✅ | ✅ (1536d) | ✅ | $$$ |
| Anthropic | ❌ | ✅ | ❌ | ✅ | $$$ |
| Ollama | ✅ | ❌/✅ | ✅ | ✅ | Gratuit/Cloud |
| Gemini | ❌ | ✅ | ✅ (768d) | ✅ | $ |
| llama.cpp | ✅ | ❌ | ✅ | ✅ | Gratuit |
| LM Studio | ✅ | ❌ | ✅ | ✅ | Gratuit |

### 8.9. Créer votre propre fournisseur custom

Pour ajouter un fournisseur (par exemple Mistral AI) :

```nim
import nimagent/providers/base
import nimagent/utils/async_compat
import nimagent/utils/http_compat
import nimagent/utils/json_compat
import nimagent/messages

type
  CustomProvider* = ref object of LLMProvider
    apiKey*: string
    model*: string
    baseUrl*: string

proc newCustomProvider*(apiKey: string, model = "mistral-large-latest"): CustomProvider =
  CustomProvider(
    apiKey: apiKey,
    model: model,
    baseUrl: "https://api.mistral.ai/v1"
  )

method generate*(provider: CustomProvider, messages: seq[Message],
  toolsSchema: JsonNode = nil, forceJson: bool = false): Future[Message] {.async.} =

  # 1. Convertir les messages en format Mistral (compatible OAI)
  var oaiMessages = newJArray()
  for m in messages:
    var msg = %*{"role": ($m.role).toLowerAscii(), "content": m.content}
    if m.toolCalls.len > 0:
      var tcs = newJArray()
      for tc in m.toolCalls:
        tcs.add(%*{
          "id": tc.id,
          "type": "function",
          "function": {"name": tc.name, "arguments": tc.arguments}
        })
      msg["tool_calls"] = tcs
    if m.toolCallId.len > 0:
      msg["tool_call_id"] = %m.toolCallId
    oaiMessages.add(msg)

  # 2. Construire la requête
  var body = %*{
    "model": provider.model,
    "messages": oaiMessages
  }
  if toolsSchema != nil:
    body["tools"] = toolsSchema

  # 3. Appel HTTP
  let response = await asyncPost(
    provider.baseUrl & "/chat/completions",
    $body,
    headers = @[
      ("Authorization", "Bearer " & provider.apiKey),
      ("Content-Type", "application/json")
    ]
  )

  # 4. Parser la réponse
  let data = parseJson(response)
  var msg = data["choices"][0]["message"]
  result = Message(role: Assistant, content: msg["content"].getStr(""))

  # 5. Gérer les tool calls
  if msg.hasKey("tool_calls"):
    for tc in msg["tool_calls"]:
      result.toolCalls.add(ToolCall(
        id: tc["id"].getStr(),
        name: tc["function"]["name"].getStr(),
        arguments: tc["function"]["arguments"].getStr()
      ))

method getEmbedding*(provider: CustomProvider, text: string): Future[seq[float]] {.async.} =
  let body = %*{
    "model": "mistral-embed",
    "input": text
  }
  let response = await asyncPost(
    provider.baseUrl & "/embeddings",
    $body,
    headers = @[
      ("Authorization", "Bearer " & provider.apiKey),
      ("Content-Type", "application/json")
    ]
  )
  let data = parseJson(response)
  for v in data["data"][0]["embedding"]:
    result.add(v.getFloat())
```

### 8.10. Améliorations proposées

1. **Provider pool** : Un meta-provider qui dispatche les requêtes entre plusieurs fournisseurs (round-robin, least-latency, fallback).
2. **Cache de réponses** : Un provider wrapper qui met en cache les réponses identiques (même messages + même modèle) pour économiser les appels.
3. **Streaming natif** : Ajouter une méthode `generateStream()` qui retourne un canal de tokens au fur et à mesure.
4. **Rate limiting intégré** : Chaque provider gère son propre rate limit avec backoff exponentiel.
5. **Métriques par provider** : Temps de réponse moyen, taux d'erreur, tokens par seconde.

---

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne — Providers (`src/providers/base.nim` et `src/providers/ollama.nim`)

#### Architecture polymorphe (`src/providers/base.nim`, lignes 7–75)

```nim
type
  LLMProvider* = ref object of RootObj

method generate*(provider: LLMProvider, messages: seq[Message],
    toolsSchema: JsonNode = nil, forceJson: bool = false): Future[Message] {.base, async.} =
  quit "To be implemented"

method getEmbedding*(provider: LLMProvider, text: string): Future[seq[float]] {.base, async.} =
  quit "To be implemented"

method countTokens*(provider: LLMProvider, text: string): int {.base.} =
  return text.len div 4

method getMaxContextTokens*(provider: LLMProvider): Future[int] {.base, async.} =
  return 8192

method supportsTools*(provider: LLMProvider): bool {.base.} =
  return true

method supportsVision*(provider: LLMProvider): bool {.base.} =
  return false

method isAlive*(provider: LLMProvider): Future[bool] {.base, async.} =
  return true

method generateStream*(provider: LLMProvider, messages: seq[Message],
    onChunk: StreamCallback, toolsSchema: JsonNode = nil): Future[Message] {.base, async.} =
  quit "Streaming not implemented for this provider."
```

**Design pattern utilisé : polymorphisme par vtable .**  
En Nim, `method` + `of RootObj` = dispatch dynamique au runtime (table des méthodes). Chaque sous-type (`OpenAIProvider`, `OllamaProvider`, etc.) surcharge les méthodes. `generate()` peut recevoir n'importe quel `LLMProvider` sans `if/elif` sur le type.

**La valeur par défaut de `countTokens`** est une heuristique naïve (`text.len div 4`). Les sous-types peuvent surcharger avec un tokenizer réel (Tiktoken pour OpenAI). Si non surchargée, l'estimation peut être inexacte de ±20%.

#### Ollama Provider (`src/providers/ollama.nim`, lignes 33–96)

```nim
method generate*(provider: OllamaProvider, messages: seq[Message],
    toolsSchema: JsonNode = nil, forceJson: bool = false): Future[Message] {.async.} =
  var lastError = ""
  for attempt in 0..<provider.maxRetries:           # Retry linéaire intégré
    try:
      let url = provider.baseUrl & "/v1/chat/completions"
      let response = await client.post(url, $body, headers)
      let respJson = parseJson(response.body)

      if respJson.hasKey("error"):
        lastError = respJson["error"]["message"].getStr("Unknown error")
        continue                              # Retry sur erreur API

      let msgJson = respJson["choices"][0]["message"]
      var resultMsg = Message(role: Assistant, content: msgJson{"content"}.getStr(""))

      # Extraction des tool_calls
      if msgJson.hasKey("tool_calls") and msgJson["tool_calls"].kind == JArray:
        for tc in msgJson["tool_calls"]:
          resultMsg.toolCalls.add(ToolCall(
            id: tc["id"].getStr(""),
            name: tc["function"]["name"].getStr(""),
            arguments: $tc["function"]["arguments"]   # ← cast en string
          ))
      return resultMsg

    except CatchableError as e:
      lastError = e.msg
      if attempt < provider.maxRetries - 1:
        await sleepAsync(1000 * (attempt + 1))   # Backoff linéaire : 1s, 2s, 3s
    finally:
      client.close()
```

**Observation critique : le retry est dupliqué dans chaque provider.**  
Ollama, OpenAI, Anthropic... Reprennent tous la même logique : boucle for + catch + sleep. C'est une **duplication de code** que le module `src/resilience/http_client.nim` (ajouté dans ce manuel) factorise via `resilientPost()`.

### Idées d'amélioration (partiellement implémentées via resilience/http_client.nim)

- **Factoriser le retry** : Utiliser `resilientPost()` pour tous les providers au lieu de copier la logique retry dans chaque fichier.
- **Circuit breaker par provider** : Si un provider échoue 5 fois de suite (ex: Ollama down), ouvrir le circuit et rediriger automatiquement vers un provider de secours.
- **Cache d'embeddings** : `getEmbedding` est coûteux. Mettre en cache les embeddings déjà calculés (hash du texte → vecteur) pour réduire les appels réseau.
- **Cost tracking** : Ajouter un champ `totalCost` dans `LLMProvider` qui accumule le prix des tokens utilisés pour avoir un budget en temps réel.



---

*Voir aussi : Chapitre 9 (Configuration), Chapitre 14 (Fournisseurs), Chapitre 34 (Tracing).*


---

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


---

## Chapitre 15 — Mémoire basique : MemoryHistory

### 10.1. newMemoryHistory(), addMessage(), buildContext()

`MemoryHistory` est la mémoire à court terme de l'agent — l'historique de la conversation :

```nim
type
  MemoryHistory* = ref object
    systemPrompt*: string
    messages*: seq[Message]
```

**Fonctions principales :

```nim
# Créer une mémoire vide
let mem = newMemoryHistory("Tu es un assistant utile.")
# systemPrompt est le prompt système (défaut: "You are a helpful AI assistant.")

# Ajouter un message
mem.addMessage(Message(role: User, content: "Bonjour !"))

# Construire le contexte complet (pour envoi au LLM)
let contexte = mem.buildContext()
# Retourne: @[Message(System, "Tu es..."), Message(User, "Bonjour !"), ...]

# Construire avec contexte RAG additionnel
let contexte = mem.buildContext(ragContext = "Info: Paris est la capitale de la France.")
# Injecte le contexte RAG comme un message System additionnel
```

### 10.2. Injecter du contexte RAG avec ragContext

Le paramètre `ragContext` de `buildContext()` permet d'injecter des informations contextuelles en dehors de l'historique de conversation :

```nim
let mem = newMemoryHistory("Tu es un expert en Nim.")
mem.addMessage(Message(role: User, content: "Comment fonctionne async ?"))

# Injecter de la documentation pertinente
let doc = readFile("docs/async_nim.md")
let contexte = mem.buildContext(ragContext = doc)
# Le contexte inclura maintenant la documentation sur async en plus de la conversation
```

C'est le mécanisme de base pour le RAG (Retrieval-Augmented Generation) :

```
┌─────────────────────────────────────────────┐
│                Contexte au LLM               │
├─────────────────────────────────────────────┤
│ [System]  Prompt système                     │
│ [System]  Contexte RAG injecté              │  ← ragContext
│ [User]    Question utilisateur                │
│ [Assistant] Réponses précédentes             │
│ [Tool]    Résultats d'outils                 │
└─────────────────────────────────────────────┘
```

### 10.3. Persistance : saveToDisk(), loadFromDisk()

```nim
# Sauvegarder
mem.saveToDisk("conversation.json")
# Écrit un fichier JSON avec systemPrompt + messages

# Recharger
let mem2 = loadFromDisk("conversation.json")
# Reconstruit la mémoire à partir du fichier
```

### 10.4. Exemple : conversation persistante entre sessions

```nim
import nimagent

proc main() {.async.} =
  let provider = newOllamaProvider()
  let memFile = "ma_conversation.json"

  # Charger la mémoire existante ou créer une nouvelle
  let mem = if fileExists(memFile): loadFromDisk(memFile)
            else: newMemoryHistory("Tu es un assistant amical.")

  let agent = newAgent("Ami", provider, memory = mem)

  # Premier message
  let r1 = await agent.run("Je m'appelle Alice.")
  echo r1

  # Sauvegarder
  agent.memory.saveToDisk(memFile)

  # — Plus tard, dans un autre run —
  let mem2 = loadFromDisk(memFile)
  let agent2 = newAgent("Ami", provider, memory = mem2)
  let r2 = await agent2.run("Comment je m'appelle ?")
  echo r2  # Devrait se souvenir : "Alice"

waitFor main()
```

### 10.5. Améliorations proposées

1. **Windowing intelligent** : Plutôt que de tronquer les vieux messages, les résumer progressivement par niveau de détail (résumé → résumé de résumé).
2. **RAG multi-source** : `ragContext` accepte un `seq[string]` au lieu d'un seul `string`, permettant d'injecter plusieurs sources.
3. **Index temporel** : Indexer les messages par timestamp pour les requêtes temporelles («qu'avons-nous dit hier ?»).
4. **Chiffrement** : Chiffrer le fichier de sauvegarde avec AES-GCM pour protéger les conversations sensibles.
5. **SQLite backend** : Remplacer le JSON par SQLite pour des conversations très longues (mieux en lecture/écriture incrémentale).

---

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne — Mémoire court terme (`src/memory/basic_memory.nim`)

#### Sliding window avec protection des chaînes Tool (lignes 13–40)

```nim
proc addMessage*(mem: MemoryHistory, msg: Message) =
  mem.messages.add(msg)
  while mem.messages.len > mem.maxTokensOrMessages:
    if mem.messages[0].role == System:
      if mem.messages.len > 1:
        mem.messages.delete(1)
        while mem.messages.len > 1 and mem.messages[1].role == Tool:
          mem.messages.delete(1)
      else:
        break
    else:
      mem.messages.delete(0)
      while mem.messages.len > 0 and mem.messages[0].role == Tool:
        mem.messages.delete(0)
```

**Analyse de l'algorithme — pourquoi c'est plus complexe qu'il n'y paraît :**

| Cas | Action | Raison |
|---|---|---|
| Premier = `System` | `delete(1)` | Le `System` est la **racine** — on ne peut jamais le supprimer. On supprime le **deuxième** |
| Après delete, nouveau[1] = `Tool` | `delete(1)` en boucle | On supprime tous les `Tool` orphelins qui suivent — un `Tool` sans son `Assistant` est inutilisable pour le LLM |
| Premier ≠ `System` | `delete(0)` | Suppression normale depuis le début |
| Après delete, [0] = `Tool` | `delete(0)` en boucle | Même protection — pas d'orphelin `Tool` en première position |

**Exemple concret :**  
Avec `maxMessages = 3`, on ajoute un message `User` :
```
[User-1, Assistant-2(toolCalls), Tool-3, Tool-4, User-5]  -- add User-5
→ Sliding window déclenché (5 > 3)
  delete(0) → [Assistant-2, Tool-3, Tool-4, User-5]
  mem[0] = Assistant (pas Tool) → break
→ [Assistant-2, Tool-3, Tool-4, User-5] -- toujours 4 !
  delete(0) → [Tool-3, Tool-4, User-5]
  mem[0] = Tool → delete(0) → [Tool-4, User-5]
  mem[0] = Tool → delete(0) → [User-5]
  mem[0] = User (pas Tool) → break
```

À la fin, `mem = [User-5]` — **les messages 1–4 ont été sacrifiés** pour respecter la limite. C'est pourquoi on n'utilise pas `maxMessages` seul en production — la compaction (ch.5) est plus intelligente qu'un simple sliding window.

#### Construction du contexte avec injection RAG (lignes 52–78)

```nim
proc buildContext*(mem: MemoryHistory, ragContext: string = ""): seq[Message] =
  var ctx: seq[Message] = @[]
  var finalSysPrompt = mem.systemPrompt

  if ragContext.strip() != "":
    finalSysPrompt &= "\n\n--- CONTEXT INFORMATION (RAG) ---\n"
    finalSysPrompt &= ragContext
    finalSysPrompt &= "\n----------------------------------------\n"
    finalSysPrompt &= "Use this information to answer the user's question."

  if finalSysPrompt != "":
    ctx.add(Message(role: System, content: finalSysPrompt))

  ctx.add(mem.messages)
  return ctx
```

**Pourquoi le RAG est injecté dans le `systemPrompt` et pas en `User` ?**  
Parce que le LLM pondère le `System` comme des **instructions** (haute importance) et le `User` comme de la **donnée** (moyenne importance). Si on mettait le RAG en `User`, le LLM pourrait l'ignorer ou le traiter comme une question à répondre plutôt que comme du contexte à utiliser.

#### Sérialisation JSON — Pourquoi `toolCalls` reste string (lignes 82–96)

```nim
var jMsg = %*{
  "role": $m.role,
  "content": m.content,
  "toolCallId": m.toolCallId
}
var jTc = newJArray()
for tc in m.toolCalls:
  jTc.add(%*{
    "id": tc.id,
    "name": tc.name,
    "arguments": tc.arguments   ## Reste une string JSON !
  })
jMsg["toolCalls"] = jTc
```

`tc.arguments` reste une **string** dans le JSON — pas un objet. C'est volontaire : quand on recharge la mémoire (`loadHistoryFromDisk`), on veut reconstruire exactement le même `Message` que la version originale. Si on transformait `arguments` en objet JSON puis en string, on risquerait de modifier l'ordre des clés ou l'espacement.

### Idées d'amélioration

1. **Ring buffer** : Utiliser une structure `Deque[T]` au lieu de `seq` pour le sliding window — suppression en O(1) au lieu de O(n). Les `delete(0)` sur `seq` sont coûteux pour les longues conversations.
2. **Checksum de mémoire** : Calculer un hash SHA-256 de `messages` — permet de détecter la corruption silencieuse d'un fichier de sauvegarde avant de le charger.
3. **Compression sélective** : Comprimer les contenus des vieux messages avec zstd en mémoire vive, les décompresser uniquement à la construction du contexte — économie 10–50% mémoire.
4. **Lazy deserialization** : `loadHistoryFromDisk` charge tout en mémoire. Pour les conversations de 100k+ messages, utiliser une base SQLite avec pagination.
5. **Context diff** : Au lieu d'envoyer tout le contexte au LLM à chaque étape, ne passer que les **différences** avec l'appel précédent — certains providers supportent les conversations stateful (ex: Anthropic).


---

*Voir aussi : Chapitre 14 (Fournisseurs), Chapitre 16 (Vectorielle), Chapitre 34 (Tracing).*


---

## Chapitre 16 — Mémoire vectorielle : Recherche sémantique

### 11.1. Document — Structure et champs

```nim
type
  Document* = object
    id*: string        # Identifiant unique (ex: "doc_42")
    content*: string   # Contenu textuel
    metadata*: string  # Métadonnées (tags, source, date…)
    embedding*: seq[float]  # Vecteur sémantique (vide si pas encore embeddé)
```

Un `Document` est l'unité de stockage de la base de connaissances vectorielle. Le champ `embedding` optionnel permet la recherche par similarité cosinus.

### 11.2. VectorStore et InMemoryStore

```nim
type
  VectorStore* = ref object of RootObj   # Classe abstraite

  InMemoryStore* = ref object of VectorStore
    docs*: seq[Document]                  # Stockage en mémoire
```

`VectorStore` est la classe abstraite que les backends spécifiques (ChromaDB, Qdrant…) implémenteront. `InMemoryStore` est l'implémentation intégrée — simple et rapide, mais limitée à la RAM.

### 11.3. cosineSimilarity() — Mathématiques du RAG

```nim
proc cosineSimilarity*(a, b: seq[float]): float
```

La similarité cosinus mesure la proximité angulaire entre deux vecteurs :

```
           a · b            Σ(aᵢ × bᵢ)
cos(θ) = ─────── = ─────────────────────
          |a|×|b|    √(Σaᵢ²) × √(Σbᵢ²)
```

Résultat entre -1.0 (opposé) et 1.0 (identique). Pour les embeddings, on attend typiquement des valeurs entre 0.5 et 1.0 pour des textes similaires.

```nim
let sim = cosineSimilarity(vecA, vecB)
if sim > 0.8:
  echo "Très similaires !"
```

### 11.4. addDocument(), search() — Indexation et requête

```nim
# Ajouter un document
store.addDocument(Document(
  id: "doc_1",
  content: "Nim est un langage compilé statiquement typé.",
  metadata: "source:wikipedia",
  embedding: await provider.getEmbedding("Nim est un langage compilé...")
))

# Rechercher les K documents les plus similaires
let query = "langage de programmation typé"
let queryVec = await provider.getEmbedding(query)
let results = await store.search(queryVec, topK = 3)
for r in results:
  echo r.id, ": ", r.content[0..<60]
```

### 11.5. Persistance : saveToDisk(), loadStoreFromDisk()

```nim
# Sauvegarder toute la base vectorielle
store.saveToDisk("knowledge_base.json")
# Format: JSON array avec id, content, metadata, embedding (floats)

# Recharger
let store = loadStoreFromDisk("knowledge_base.json")
```

### 11.6. Wrappers sûrs : safeAddDocument(), safeSearch(), safeSaveToDisk()

Ces wrappers ne lèvent jamais d'exception — ils retournent une valeur par défaut en cas d'erreur :

```nim
# Ajout sûr (retourne true/false)
let ok = await safeAddDocument(store, doc)

# Recherche sûre (retourne seq[] vide en cas d'erreur)
let results = await safeSearch(store, queryVec, topK = 3)

# Sauvegarde sûre (retourne true/false)
let saved = await safeSaveToDisk(store, "backup.json")
```

Utilisés par la mémoire Letta pour garantir que les opérations d'archivage ne crashent jamais l'agent.

### 11.7. Exemple complet : Base de connaissances vectorielle

```nim
import nimagent

proc main() {.async.} =
  let provider = newOllamaProvider()
  let store = newInMemoryStore()

  # Indexer des documents
  let docs = @[
    "Nim est un langage compilé avec une syntaxe inspirée de Pascal et Python.",
    "Le système de macros de Nim permet la métaprogrammation à la compilation.",
    "Nim supporte l'async natif via le module asyncdispatch ou Chronos.",
    "Python est un langage interprété typé dynamiquement.",
    "Rust est un langage compilé avec un système de borrow checker.",
  ]

  for i, text in docs:
    let vec = await safeGetEmbedding(provider, text)
    store.addDocument(Document(
      id: "doc_" & $i,
      content: text,
      metadata: "source:manual",
      embedding: vec
    ))

  # Sauvegarder
  store.saveToDisk("nim_knowledge.json")

  # Requête sémantique
  let query = "Comment fonctionne l'async en Nim ?"
  let queryVec = await safeGetEmbedding(provider, query)
  let results = await store.search(queryVec, topK = 2)

  echo "Résultats les plus pertinents :"
  for r in results:
    echo "  [", r.id, "] ", r.content

  # Utiliser dans un agent
  let agent = newAgent("ExpertNim", provider)
  let rag = "Documentation pertinente:\n" & results[0].content
  agent.memory.addMessage(Message(role: User, content: query))
  let contexte = agent.memory.buildContext(ragContext = rag)
  let reponse = await agent.provider.generate(contexte)
  echo "\nRéponse RAG: ", reponse.content

waitFor main()
```

### 11.8. Améliorations proposées

1. **ChromaDB / Qdrant backend** : Implémenter `VectorStore` pour des bases vectorielles externes. Des centaines de milliers de documents sans problème de RAM.
2. **HNSW indexing** : Remplacer la recherche linéaire (O(n)) par un index HNSW (O(log n)) pour les grandes bases.
3. **Embeddings locaux** : Intégrer un modèle d'embedding local (via Ollama ou ONNX) pour éviter les appels réseau.
4. **Metadata filtering** : Ajouter `search(queryVec, topK, filter = {"source": "wikipedia"})` pour filtrer par métadonnées.
5. **Batch embedding** : `getEmbedding(seq[string])` pour embedder plusieurs documents en un appel.
6. **Versioning** : Gérer les versions des embeddings (quand le modèle change, les vecteurs anciens deviennent incompatibles).

---

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne du Chapitre 11

*Cette section est destinée aux contributeurs et utilisateurs avancés.*


---

*Voir aussi : Chapitre 15 (Mémoire basique), Chapitre 17 (Épisodique), Chapitre 18 (Sémantique).*


---

## Chapitre 17 — Mémoire épisodique : Souvenirs d'expériences

### 12.1. EpisodicEntry et EpisodicMemory

La mémoire épisodique stocke les **expériences vécues** par l'agent — pas juste les messages, mais le contexte complet (observation, action, résultat, émotion) :

```nim
type
  EpisodicEntry* = object  # (défini dans harness_types)
    observation*: string    # Ce que l'agent a observé
    action*: string         # Ce que l'agent a fait
    outcome*: string        # Ce qui s'est passé
    valence*: float         # Émotion associée (-1.0 à 1.0)

  EpisodicMemory* = ref object
    maxEpisodes*: int
    episodes*: seq[EpisodicEntry]
    llm*: LLMProvider
    vector_store*: InMemoryStore
```

### 12.2. store() — Enregistrer un épisode

```nim
proc store*(mem: EpisodicMemory, entry: EpisodicEntry): Future[void] {.async.}
```

Enregistre un épisode et l'indexe dans le vector store pour la recherche sémantique :

```nim
let episodic = newEpisodicMemory(maxEpisodes = 500, llm = provider)

await episodic.store(EpisodicEntry(
  observation: "L'utilisateur demande de compiler un fichier Nim",
  action: "J'ai exécuté nim check sur le fichier",
  outcome: "Erreur: identifiant non déclaré à la ligne 42",
  valence: -0.5  # Expérience négative — l'agent s'est trompé
))
```

### 12.3. retrieveSimilar() — Retrouver par similarité sémantique

```nim
proc retrieveSimilar*(mem: EpisodicMemory, query: string, topK = 3): Future[seq[EpisodicEntry]] {.async.}
```

Recherche les épisodes passés les plus similaires à une requête :

```nim
let similaires = await episodic.retrieveSimilar("comment compiler un fichier", topK = 3)
for ep in similaires:
  echo "Observation: ", ep.observation
  echo "Action: ", ep.action
  echo "Résultat: ", ep.outcome
  echo "Valence: ", ep.valence
```

### 12.4. Cycle de vie d'un souvenir épisodique

```
┌──────────────┐     ┌──────────────┐     ┌──────────────────┐
│  EXPÉRIENCE  │────►│   STORAGE    │────►│   INDEXATION     │
│  (live)      │     │  (episodes)  │     │  (vector_store)  │
└──────────────┘     └──────────────┘     └──────────────────┘
                                                  │
                                                  ▼
                     ┌──────────────┐     ┌──────────────────┐
                     │  RAPPEL      │◄────│   RECHERCHE     │
                     │  (contexte)  │     │  (similarité)    │
                     └──────────────┘     └──────────────────┘
```

### 12.5. Exemple : Agent qui apprend de ses erreurs

```nim
import nimagent

proc main() {.async.} =
  let provider = newOllamaProvider()
  let episodic = newEpisodicMemory(maxEpisodes = 1000, llm = provider)

  # Enregistrer des expériences passées
  await episodic.store(EpisodicEntry(
    observation: "Tentative de nim check sur fichier avec import manquant",
    action: "Ajouté l'import manquant",
    outcome: "Compilation réussie",
    valence: 0.8  # Expérience positive
  ))

  await episodic.store(EpisodicEntry(
    observation: "Oublié de fermer un bloc with",
    action: "Ajouté le end manquant",
    outcome: "Erreur de syntaxe corrigée",
    valence: 0.5
  ))

  # Plus tard : retrouver l'expérience pertinente
  let souvenirs = await episodic.retrieveSimilar("erreur de compilation Nim", topK = 2)
  var contextEpisodes = "Expériences passées:\n"
  for s in souvenirs:
    contextEpisodes &= "- " & s.observation & " → " & s.action & " → " & s.outcome & "\n"

  # Injecter dans l'agent
  let agent = newAgent("ApprentiNim", provider,
    config = AgentConfig(
      systemPrompt: "Tu es un expert Nim. Tiens compte de tes expériences passées."
    )
  )
  let reponse = await agent.run("J'ai une erreur de compilation, que faire ?")
  echo reponse

waitFor main()
```

### 12.6. Améliorations proposées

1. **Décroissance temporelle** : Les vieux épisodes perdent en activation — valence *= decay^(age). Les expériences récentes sont plus pertinentes.
2. **Consolidation nocturne** : Un processus qui, périodiquement, résume les épisodes en concepts sémantiques (épisode → concept).
3. **Replay** : Rejouer les épisodes de haute valence pour renforcer l'apprentissage (similaire au sleep replay en neurosciences).
4. **Émotion catégorielle** : Au lieu d'un seul float `valence`, utiliser des catégories (surprise, frustration, satisfaction, curiosité).
5. **Compression progressive** : Les épisodes de plus de N jours sont compressés en résumé, économisant l'espace.

---

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne — Mémoire épisodique (`src/memory/episodic.nim`)

#### Types et indexation

```nim
type
  EpisodicMemory* = ref object
    episodes*: seq[EpisodicEntry]
    by_time*: Table[string, seq[int]]      ## Index par période temporelle
    by_valence*: Table[float, seq[int]]    ## Index par valence (positif/négatif)
    by_who*: Table[string, seq[int]]       ## Index par agent
    episode_vectors*: Table[string, SemanticPointer]  ## Encodage M16
    max_episodes*: int
    consolidation_threshold*: float
    llm*: LLMProvider
    vector_store*: InMemoryStore
```

**Trois index secondaires** permettent de retrouver un épisode rapidement sans scanner toute la `seq` :
- `by_time` : "2024-01", "matin", "hier"
- `by_valence` : regroupement par émotion (0.8 = joyeux, -0.5 = triste)
- `by_who` : filtrage par agent/source

#### Consolidation

```nim
proc consolidate*(mem: EpisodicMemory): Future[void] {.async.} =
  ## Fusionne les épisodes similaires pour libérer des slots
  if mem.episodes.len < mem.max_episodes * 0.8:
    return
  ## 1. Clustering vectoriel (M16) sur les episodes les plus anciens
  ## 2. Fusion des clusters dont la similarité > threshold
  ## 3. Index mis à jour
```

**Pourquoi la consolidation ?**  
La mémoire épisodique a une limite (`max_episodes`). Sans consolidation, les épisodes s'accumulent et la recherche devient lente. La consolidation est équivalente au **sommeil** chez les humains : pendant le sommeil, l'hippocampe rejoue les épisodes et les compresse.

#### Intégration M16

Chaque épisode est encodé en `SemanticPointer` (vecteur 512 dimensions) via `episode_vectors`. Cela permet de :
1. Rechercher par similarité sémantique (ex: « trouve un épisode comme celui où j'ai discuté de chats »)
2. Clusterer automatiquement les épisodes similaires
3. Calculer la valence via la projection du vecteur épisode sur l'axe "positif/négatif"

### Idées d'amélioration (non implémentées)

- **Dreaming** : Un processus offline qui « rejoue » les épisodes de la journée pour consolider la mémoire — inspiré du replay hippocampique pendant le sommeil.
- **Flashbulb memory** : Marquer certains épisodes comme « inoubliables » (ex: première erreur critique) avec une activation permanente qui ne décroît jamais.



---

*Voir aussi : Chapitre 16 (Vectorielle), Chapitre 18 (Sémantique), Chapitre 19 (Travail).*


---

## Chapitre 18 — Mémoire sémantique : Réseau de concepts

### 13.1. SemanticConcept, SemanticRelation

La mémoire sémantique stocke les **concepts** et leurs **relations** — comme un graphe de connaissances :

```nim
type
  SemanticConcept* = object
    name*: string
    description*: string
    activation*: float    # Niveau d'activation (0.0–1.0)
    embedding*: seq[float]

  SemanticRelation* = object
    source*: string       # Concept source
    target*: string       # Concept cible
    relationType*: string # Type (ex: "est_un", "fait_partie_de", "cause")
    weight*: float        # Poids de la relation (0.0–1.0)

  SemanticMemory* = ref object
    concepts*: Table[string, SemanticConcept]
    relations*: seq[SemanticRelation]
    vectorDim*: int
```

### 13.2. addConcept(), addRelation()

```nim
let semMem = newSemanticMemory(vectorDim = 1536)

# Ajouter des concepts
semMem.addConcept("Nim", "Langage compilé statiquement typé inspiré de Pascal et Python")
semMem.addConcept("Pascal", "Langage compilé structuré créé par Niklaus Wirth")
semMem.addConcept("Python", "Langage interprété dynamiquement typé")
semMem.addConcept("Métaprogrammation", "Technique de programmation qui génère du code")

# Ajouter des relations
semMem.addRelation("Nim", "Pascal", "inspiré_de", 0.8)
semMem.addRelation("Nim", "Python", "inspiré_de", 0.6)
semMem.addRelation("Nim", "Métaprogrammation", "supporte", 0.9)
```

### 13.3. spreadActivation() — Propagation en réseau

```nim
proc spreadActivation*(mem: SemanticMemory; maxDepth = 2)
```

Propage l'activation d'un concept aux concepts connectés — comme dans le cerveau :

```
Nim (activation: 0.9)
  ├── inspiré_de (0.8) → Pascal (activation += 0.9 × 0.8 = 0.72)
  ├── inspiré_de (0.6) → Python (activation += 0.9 × 0.6 = 0.54)
  └── supporte (0.9) → Métaprogrammation (activation += 0.9 × 0.9 = 0.81)
```

Avec `maxDepth = 2`, la propagation continue au second niveau (Pascal → ses voisins, etc.).

```nim
# Activer un concept
semMem.concepts["Nim"].activation = 1.0

# Propager
semMem.spreadActivation(maxDepth = 2)

# Vérifier les activations résultantes
for name, concept in semMem.concepts:
  if concept.activation > 0.3:
    echo name, ": activation = ", concept.activation
```

### 13.4. Exemple : Base de connaissances structurée

```nim
import nimagent

proc main() {.async.} =
  let semMem = newSemanticMemory()

  # Construire le graphe
  semMem.addConcept("Algorithmique", "Science de la conception d'algorithmes")
  semMem.addConcept("Tri", "Méthode de classement de données")
  semMem.addConcept("Quicksort", "Algorithme de tri divisé pour régner")
  semMem.addConcept("Complexité", "Mesure de performance d'un algorithme")
  semMem.addConcept("O(n log n)", "Complexité temporelle optimale pour le tri par comparaison")

  semMem.addRelation("Quicksort", "Tri", "est_un", 1.0)
  semMem.addRelation("Tri", "Algorithmique", "fait_partie_de", 0.9)
  semMem.addRelation("Quicksort", "O(n log n)", "a_complexité", 0.95)
  semMem.addRelation("O(n log n)", "Complexité", "est_une", 0.9)

  # Activer un concept et propager
  semMem.concepts["Quicksort"].activation = 1.0
  semMem.spreadActivation(maxDepth = 3)

  # Les concepts connectés sont maintenant activés
  echo "Concepts activés à partir de 'Quicksort' :"
  for name, c in semMem.concepts:
    if c.activation > 0.2:
      echo &"  {name}: {c.activation:.2f}"

  # Persistance
  semMem.saveToDisk("semantic_graph.json")

waitFor main()
```

### 13.5. Améliorations proposées

1. **Embeddings intégrés** : Quand on ajoute un concept avec LLM provider, calculer automatiquement son embedding via `getEmbedding()`.
2. **Raisonnement déductif** : Suivre les chemins du graphe pour déduire de nouvelles relations (A→B, B→C donc A→C avec certaine probabilité).
3. **Conflict detection** : Détecter les contradictions (A est X, A n'est pas X) via le réseau.
4. **Visualisation** : Exporter au format GraphViz/DOT pour visualiser le graphe de connaissances.
5. **Query naturall** : Permettre des requêtes en langage naturel sur le graphe («quels sont les concepts liés à Nim ?»).

---

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne — Mémoire sémantique (`src/memory/semantic.nim`)

#### Structure du graphe

```nim
type
  ConceptNode* = object
    id*: string
    label*: string
    definition*: string
    category*: string              ## Taxonomie ("animal", "outil")
    properties*: Table[string, string]
    activation_level*: float        ## Fréquence d'accès (0–1)
    last_accessed*: float

  SemanticRelation* = object
    source_id*: string
    relation_type*: string        ## "is_a", "part_of", "causes"
    target_id*: string
    strength*: float                ## 0.0–1.0

  SemanticMemory* = ref object
    concepts*: Table[string, ConceptNode]
    relations*: seq[SemanticRelation]
    by_category*: Table[string, seq[string]]
    by_relation*: Table[string, seq[SemanticRelation]]
    symbol_table*: SymbolTable
    concept_vectors*: Table[string, SemanticPointer]
    spread_decay*: float            ## 0.3
    spread_threshold*: float        ## 0.1
```

**Spread activation** : Quand un concept est activé, son activation se propage aux voisins via les relations. La propagation suit : `activation_voisin = activation_source * strength * (1 - decay)`. Le processus s'arrête quand l'activation descend sous `spread_threshold` (0.1).

#### Recherche par similarité M16

```nim
proc findSimilarConcepts*(sm: SemanticMemory, query: string, topK: int = 5): seq[string] =
  let queryVec = encodeWord(query, sm.symbol_table)
  var scored: seq[tuple[id: string, sim: float]] = @[]
  for id, ptr_v in sm.concept_vectors:
    scored.add((id, dot(queryVec, ptr_v.vector)))
  scored.sort(proc (a, b): int = cmp(b.sim, a.sim))
  for i in 0 ..< min(topK, scored.len): result.add(scored[i].id)
```

Chaque concept est encodé en `SemanticPointer` (vecteur). La recherche est donc une simple **similarité cosinus** dans l'espace vectoriel de M16.

### Idées d'amélioration (non implémentées)

- **OWL/RDF import** : Charger une ontologie existante (ex: WordNet, DBpedia) pour bootstrapper le graphe sémantique.
- **Auto-inference** : Si A → B et B → C, inférer A → C par transitivité et ajouter la relation implicite.



---

*Voir aussi : Chapitre 17 (Épisodique), Chapitre 19 (Travail), Chapitre 20 (Procédurale).*


---

## Chapitre 19 — Mémoire de travail : Le focus attentionnel

### 14.1. WMItem, BindingType, WorkingMemory

La mémoire de travail modélise le **focus attentionnel** — un nombre limité de «slots» qui contiennent les informations actuellement actives :

```nim
type
  BindingType* = enum
    btNone        # Non lié
    btGoal        # Lié à un objectif
    btStimulus    # Injecté par un stimulus externe
    btRetrieved   # Rapporté de la mémoire à long terme
    btInferred    # Déduit par raisonnement

  WMItem* = object
    content*: string            # Contenu de l'item
    activation*: float          # Niveau d'activation (0.0–1.0)
    binding*: BindingType       # Type de liaison
    timestamp*: float           # Moment de l'insertion
    last_rehearsal*: float      # Dernière répétition (refresh)
    source_id*: string          # ID de la source (épisode, concept…)
    semantic_ptr*: seq[float32] # Pointeur sémantique (M16)

  WorkingMemory* = ref object
    max_slots*: int             # Nombre max de slots (défaut: 7±2 comme humain)
    slots*: seq[Option[WMItem]] # Les slots
    slot_count*: int            # Slots occupés
    focus_index*: int           # Index du slot focal
    decay_rate*: float          # Taux de décroissance temporelle
    rehearsal_rate*: float      # Taux de rafraîchissement par répétition
```

### 14.2. loadIntoSlot(), maintain(), bindToGoal()

```nim
# Charger un item dans un slot
wm.loadIntoSlot("Le fichier main.nim contient une erreur de type", activation = 0.9)

# Maintenir la mémoire de travail (décroissance + répétition)
wm.maintain()
# Les items peu activés décroissent. Les items récemment répétés restent actifs.

# Lier un item à l'objectif courant
wm.bindToGoal("Corriger l'erreur de type dans main.nim")
# Les items liés à l'objectif ont une activation renforcée
```

### 14.3. setFocus(), getFocused(), getActiveItems()

```nim
# Définir le focus sur l'item le plus pertinent
wm.setFocus(2)  # Focus sur le slot 2

# Obtenir l'item focal
let focused = wm.getFocused()
if focused.isSome:
  echo "Focus: ", focused.get().content

# Obtenir tous les items actifs (activation > seuil)
let active = wm.getActiveItems(threshold = 0.3)
for item in active:
  echo item.content, " (activation: ", item.activation, ")"
```

### 14.4. encodeWithM16() — Liaison aux SemanticPointers

```nim
proc encodeWithM16*(item: WMItem, dim: int = 512): seq[float32]
proc querySimilarInWM*(wm: WorkingMemory, query: seq[float32], topK: int = 3): seq[WMItem]
```

Ces fonctions relient la mémoire de travail aux SemanticPointers du harness. Chaque item peut être encodé en un vecteur, et on peut chercher dans la WM par similarité vectorielle :

```nim
# Encoder un item en vecteur sémantique
let vec = wm.encodeWithM16(item, dim = 512)

# Chercher les items WM similaires à un vecteur requête
let similaires = wm.querySimilarInWM(queryVec, topK = 3)
```

### 14.5. Décroissance temporelle et répétition

La mémoire de travail simule la **décroissance temporelle** comme dans le cerveau humain :

```
Activation initiale: 0.9
Après 1 cycle:       0.9 × (1 - decay_rate) = 0.81
Après 2 cycles:      0.81 × (1 - decay_rate) = 0.73
...
Après N cycles:       0.9 × (1 - decay_rate)^N
```

La **répétition** (rehearsal) renverse la décroissance :
```
activation = activation × (1 - decay_rate) + rehearsal_rate
```

Les items répétés (par exemple, l'objectif courant) restent actifs. Les items ignorés finissent par tomber en dessous du seuil et sont «oubliés».

### 14.6. Exemple : Agent avec attention sélective

```nim
import nimagent

proc main() {.async.} =
  let wm = newWorkingMemory(max_slots = 7)

  # Charger le contexte de la tâche
  wm.loadIntoSlot("Objectif: Écrire un serveur HTTP en Nim", activation = 1.0)
  wm.bindToGoal("Écrire un serveur HTTP en Nim")

  wm.loadIntoSlot("Besoin: module asynchttpserver", activation = 0.8)
  wm.loadIntoSlot("Contrainte: port 8080", activation = 0.7)
  wm.loadIntoSlot("Style: code propre et commenté", activation = 0.5)

  # Maintenir la mémoire (décroissance)
  wm.maintain()

  # Déplacer le focus
  let focused = wm.getFocused()
  if focused.isSome:
    echo "Focus actuel: ", focused.get().content

  # Générer le contexte pour le LLM
  let contextStr = wm.toContextString()
  echo "Contexte de travail:\n", contextStr

  # Vérifier les stats
  let stats = wm.getStats()
  echo "Slots: ", stats["used"], "/", stats["max"]

  # Sauvegarder
  wm.saveToDisk("working_memory.json")

waitFor main()
```

### 14.7. Améliorations proposées

1. **Taille dynamique** : Ajuster `max_slots` automatiquement selon la complexité de la tâche (7±2 comme Miller, mais adaptatif).
2. **Gestion de la concurrence** : Priorité pour les items `btGoal` quand tous les slots sont occupés.
3. **Chunking** : Combiner automatiquement des items liés en un seul «chunk» (ex: "port 8080" + "asynchttpserver" → "serveur sur port 8080").
4. **Intégration directe avec l'Agent** : Un hook `onCycleEnd` qui alimente automatiquement la WM.
5. **Suspension/reprise** : Mettre en pause des items (désactivation temporaire) et les réactiver plus tard.

---

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne — Mémoire de travail (`src/memory/working.nim`)

#### Slots limités (loi de Miller)

```nim
type
  WMItem* = object
    content*: string
    activation*: float
    binding*: BindingType        ## btGoal, btStimulus, btRetrieved, btInferred
    timestamp*: float
    last_rehearsal*: float
    source_id*: string
    semantic_ptr*: Option[SemanticPointer]

  WorkingMemory* = ref object
    slots*: array[9, WMItem]       ## 7±2 items max (Miller's law)
    slot_count*: int
    focus_index*: int
    decay_rate*: float            ## 0.1 par seconde
    rehearsal_rate*: float        ## 0.2 par réhéarsal
    max_slots*: int               ## Par défaut 7
```

**Pourquoi `array[9, WMItem]` et pas `seq[WMItem]` ?**  
Parce que la taille est fixe. En mémoire, un `array` est alloué sur la stack ou ligne dans l'objet, alors qu'un `seq` est un pointeur vers un heap allocation. Avec un `array`, pas de fragmentation mémoire, pas de reallocation, et accès O(1) prévisible.

#### Remplacement du plus faible

```nim
proc loadIntoSlot*(wm: WorkingMemory, content: string, binding: BindingType = btNone) =
  let idx = findEmptySlot(wm)
  let now = epochTime()
  if idx >= 0:
    wm.slots[idx] = WMItem(content: content, activation: 1.0, ...)
  else:
    let victim = findWeakestSlot(wm)
    wm.slots[victim] = WMItem(content: content, activation: 1.0, ...)
```

Quand tous les slots sont pleins, le nouveau contenu **évince** le slot avec l'activation la plus faible. C'est l'équivalent de l'**interférence** en psychologie cognitive.

#### Décroissance et réhéarsal

```nim
proc updateActivation*(wm: WorkingMemory, dt: float) =
  ## Applique la loi de décroissance exponentielle
  for i in 0 ..< wm.max_slots:
    if wm.slots[i].activation > 0.0:
      wm.slots[i].activation *= exp(-wm.decay_rate * dt)
      if wm.slots[i].activation < 0.05:
        wm.slots[i].activation = 0.0   ## Oubli effectif
```

La décroissance suit `exp(-λt)` (Ebbinghaus). Sans réhéarsal (`rehearsal_rate`), un item disparaît en ~20 secondes.

### Idées d'amélioration (non implémentées)

- **Chunking** : Combiner plusieurs items liés en un seul chunk (ex: "1-2-3-4-5" devient « la séquence 1-5 »), augmentant la capacité effective de 7 à 7 chunks.
- **Modalités séparées** : Avoir un WM visuel (images) et un WM verbal (mots), comme le modèle de Baddeley, au lieu d'un seul WM textuel.



---

*Voir aussi : Chapitre 18 (Sémantique), Chapitre 20 (Procédurale), Chapitre 21 (Prospective).*


---

## Chapitre 20 — Mémoire procédurale : Savoir-faire

### 15.1. ProceduralUnit, ProcedureStep, SkillLevel

La mémoire procédurale stocke les **procédures** — des séquences d'actions apprises qui, avec la pratique, deviennent automatiques :

```nim
type
  SkillLevel* = enum
    Novice      # Débutant — exécution consciente, lente
    Advanced     # Avancé — quelques raccourcis
    Competent    # Compétent — exécution fluide
    Expert       # Expert — quasi-automatique
    Master       # Maître — entièrement automatique, inconscient

  ProcedureStep* = object
    id*: string
    action_type*: string         # Type d'action (ex: "tool_call", "think", "verify")
    parameters*: string          # Paramètres en JSON
    preconditions*: string       # Conditions préalables

  ProceduralUnit* = object
    id*: string
    name*: string
    description*: string
    category*: string            # ex: "debugging", "coding", "research"
    steps*: seq[ProcedureStep]
    skill_level*: SkillLevel
    proficiency*: float          # 0.0–1.0
    success_count*: int
    failure_count*: int
    execution_count*: int
    avg_execution_time*: float
```

### 15.2. addProcedure(), addStep(), recordExecution()

```nim
let procMem = newProceduralMemory()

# Créer une procédure
procMem.addProcedure(ProceduralUnit(
  id: "debug_compile_error",
  name: "Déboguer une erreur de compilation",
  category: "debugging",
  skill_level: Novice,
  steps: @[]
))

# Ajouter les étapes
procMem.addStep("debug_compile_error", ProcedureStep(
  id: "step_1",
  action_type: "tool_call",
  parameters: """{"tool": "nim_check", "file": "$FILE"}""",
  preconditions: "Le fichier doit exister"
))

procMem.addStep("debug_compile_error", ProcedureStep(
  id: "step_2",
  action_type: "analyze",
  parameters: """{"focus": "error_line"}""",
  preconditions: "Résultat de nim_check obtenu"
))

# Enregistrer une exécution (succès ou échec)
procMem.recordExecution("debug_compile_error", success = true, executionTime = 2.5)
```

### 15.3. updateSkillLevel() — Progression de novice à maître

```nim
# Après plusieurs exécutions réussies:
procMem.recordExecution("debug_compile_error", success = true)
procMem.recordExecution("debug_compile_error", success = true)
procMem.recordExecution("debug_compile_error", success = true)

# Vérifier le niveau de compétence
procMem.updateSkillLevel("debug_compile_error")
echo procMem.procedures["debug_compile_error"].skill_level  # → Advanced
echo procMem.procedures["debug_compile_error"].proficiency   # → 0.75
```

La progression suit une courbe d'apprentissage :
```
Novice → Advanced:  3 succès consécutifs
Advanced → Competent:  7 succès consécutifs
Competent → Expert: 15 succès consécutifs
Expert → Master: 30 succès consécutifs
```

### 15.4. compileToAutomatic() — Automatisation des procédures

```nim
proc compileToAutomatic*(mem: ProceduralMemory, procId: string): bool
```

Quand une procédure atteint le niveau `Expert` ou `Master`, elle peut être «compilée» — c'est-à-dire que ses étapes deviennent une action unique, automatique :

```nim
if procMem.isProcedureCompiled("debug_compile_error"):
  let nextStep = procMem.getNextStep("debug_compile_error")
  # → Retourne l'action compilée automatique au lieu de la séquence pas à pas
```

### 15.5. getNextStep() — Exécution pas à pas

```nim
proc getNextStep*(mem: ProceduralMemory, procId: string): Option[ProcedureStep]
```

Retourne la prochaine étape à exécuter dans une procédure, en tenant compte des préconditions :

```nim
while true:
  let step = procMem.getNextStep("debug_compile_error")
  if step.isNone:
    echo "Procédure terminée !"
    break
  echo "Étape: ", step.get().action_type, " → ", step.get().parameters
  # Exécuter l'étape...
```

### 15.6. Exemple : Agent qui apprend des routines

```nim
import nimagent

proc main() {.async.} =
  let procMem = newProceduralMemory()

  # Créer une procédure de revue de code
  procMem.addProcedure(ProceduralUnit(
    id: "code_review",
    name: "Revue de code structurée",
    category: "quality",
    steps: @[]
  ))

  procMem.addStep("code_review", ProcedureStep(
    id: "cr1", action_type: "check", parameters: "Compile le code d'abord"
  ))
  procMem.addStep("code_review", ProcedureStep(
    id: "cr2", action_type: "analyze", parameters: "Vérifie les types"
  ))
  procMem.addStep("code_review", ProcedureStep(
    id: "cr3", action_type: "analyze", parameters: "Vérifie la gestion d'erreurs"
  ))
  procMem.addStep("code_review", ProcedureStep(
    id: "cr4", action_type: "report", parameters: "Résume les problèmes trouvés"
  ))

  # Simuler l'apprentissage
  for i in 1..20:
    procMem.recordExecution("code_review", success = true, executionTime = 5.0 - float(i) * 0.2)
  procMem.updateSkillLevel("code_review")

  let stats = procMem.getExecutionStats("code_review")
  echo "Niveau: ", procMem.procedures["code_review"].skill_level
  echo "Temps moyen: ", stats.avgTime, "s"
  echo "Taux succès: ", stats.successRate

  # Obtenir les procédures automatiques
  let autoProcs = procMem.getAutomaticProcedures()
  echo "Procédures automatiques: ", autoProcs.len

  # Sauvegarder
  procMem.saveToDisk("procedural_memory.json")

waitFor main()
```

### 15.7. Améliorations proposées

1. **Branchement conditionnel** : Les procédures actuelles sont linéaires. Ajouter des branchements (si erreur → étape de récupération, sinon → étape suivante).
2. **Sous-procédures** : Une procédure peut appeler une autre procédure (composition).
3. **Paramétrisation** : Les procédures acceptent des paramètres (pas juste des placeholders `$FILE`).
4. **Visualisation** : Exporter une procédure en diagramme de flux (Mermaid/GraphViz).
5. **Apprentissage par observation** : L'agent observe ses propres exécutions réussies et propose automatiquement de créer une procédure.

---

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne — Mémoire procédurale (`src/memory/procedural.nim`)

#### Niveaux de compétence

```nim
type
  SkillLevel* = enum
    slNovice      ## 0–25% - Apprentissage déclaratif explicite
    slAdvanced    ## 25–50% - Début d'automatisation
    slCompetent   ## 50–75% - Exécution fluide
    slExpert      ## 75–90% - Maîtrise
    slMaster      ## 90–100% - Automatisation totale

  ProcedureStep* = object
    id*: string
    action_type*: PolicyType
    parameters*: JsonNode
    preconditions*: seq[string]
    expected_outcome*: string

  ProceduralUnit* = object
    id*: string
    name*: string
    steps*: seq[ProcedureStep]
    skill_level*: SkillLevel
    proficiency*: float
    success_count*: int
    failure_count*: int
    execution_count*: int
    avg_execution_time*: float   ## Temps moyen d'exécution (ms)
    procedure_vector*: SemanticPointer
```

**Le modèle Dreyfus** : Les 5 niveaux correspondent directement au modèle Dreyfus de l'acquisition des compétences. Un agent "novice" suit les étapes de manière explicite, un "master" saute des étapes par chunking automatique.

#### Compilation procédurale

```nim
type
  ProceduralMemory* = ref object
    compilation_threshold*: int   ## 5 exécutions pour compiler
    min_practice_interval*: float ## 60.0 secondes
```

Après 5 exécutions réussies (`compilation_threshold`), une procédure est « compilée » : les étapes explicites deviennent un chunk unique stocké en `procedure_vector` (M16). L'exécution devient plus rapide car l'agent n'a plus à délibérer entre chaque étape.

**Pourquoi un intervalle de pratique minimum ?**  
La consolidation déclarative → procédurale nécessite du temps (consolidation synaptique). Si on répète trop vite (ex: 10× en 1 seconde), le cerveau ne consolide pas. D'où `min_practice_interval = 60s`.

### Idées d'amélioration (non implémentées)

- **Transfer learning** : Si une procédure A ressemble à une procédure B (similarité vectorielle > 0.8), transférer les étapes communes pour accélérer l'apprentissage de B.
- **Erreur-driven learning** : Quand `expected_outcome ≠ actual_outcome`, ajuster automatiquement les préconditions de l'étape problematique.



---

*Voir aussi : Chapitre 19 (Travail), Chapitre 21 (Prospective), Chapitre 22 (Letta).*


---

## Chapitre 21 — Mémoire prospective : Intentions futures

### 16.1. ProspectiveIntention, ProspectiveTrigger, ProspectiveStatus

La mémoire prospective gère les **intentions futures** — «souviens-toi de faire X quand Y arrive» :

```nim
type
  ProspectiveTrigger* = enum
    TimeBased        # Déclenché à un moment précis (ex: "dans 30 minutes")
    EventBased       # Déclenché par un événement (ex: "quand un fichier est modifié")
    ConditionBased   # Déclenché par une condition (ex: "si utilisation CPU > 90%")
    LocationBased     # Déclenché par un lieu (ex: "quand je suis au bureau")
    IntervalBased    # Déclenché périodiquement (ex: "toutes les 5 minutes")

  ProspectiveStatus* = enum
    Pending     # En attente
    Triggered   # Déclenché, en attente d'exécution
    Completed   # Terminé
    Expired     # Expiré (délai dépassé)
    Cancelled   # Annulé

  ProspectiveIntention* = object
    id*: string
    description*: string
    trigger_type*: ProspectiveTrigger
    trigger_condition*: string
    trigger_time*: float          # Pour TimeBased/IntervalBased
    status*: ProspectiveStatus
    priority*: float              # 0.0–1.0
    created_at*: float
    expires_at*: float
    actions*: seq[string]         # Que faire quand déclenché
```

### 16.2. addTimeBasedIntention(), addEventBasedIntention()

```nim
let prospMem = newProspectiveMemory()

# Intention temporelle : "dans 30 minutes, sauvegarder"
prospMem.addTimeBasedIntention(
  description = "Sauvegarder la conversation",
  delayMinutes = 30.0,
  actions = @["saveToDisk(conversation.json)"]
)

# Intention événementielle : "quand un test échoue, alerter"
prospMem.addEventBasedIntention(
  description = "Alerter si un test échoue",
  eventPattern = "test_failure",
  actions = @["notifier(utilisateur)", "logger(erreur)"]
)

# Intention conditionnelle : "si conversation > 100 messages, compacter"
prospMem.addIntention(ProspectiveIntention(
  id: "auto_compact",
  description: "Compacter automatiquement si la conversation est longue",
  trigger_type: ConditionBased,
  trigger_condition: "message_count > 100",
  priority: 0.5,
  actions = @["compactContext()"]
))
```

### 16.3. checkAndTrigger(), evaluateCondition()

```nim
# Vérifier et déclencher les intentions prêtes
prospMem.checkAndTrigger()
# Parcourt toutes les intentions Pending, évalue leurs conditions,
# et passe à Triggered celles qui doivent l'être.

# Évaluer manuellement une condition
let shouldTrigger = prospMem.evaluateCondition("message_count > 100", currentContext)
```

### 16.4. getUrgentIntentions(), getPendingCount()

```nim
# Nombre d'intentions en attente
echo "Intentions en attente: ", prospMem.getPendingCount()

# Obtenir les intentions urgentes (haute priorité)
let urgent = prospMem.getUrgentIntentions(threshold = 0.8)
for intent in urgent:
  echo "⚠️ URGENT: ", intent.description, " (priorité: ", intent.priority, ")"

# Marquer comme terminée
prospMem.markCompleted("auto_compact")

# Annuler
prospMem.cancelIntention("intention_id")
```

### 16.5. Exemple : Agent avec rappels et déclencheurs

```nim
import nimagent

proc main() {.async.} =
  let prospMem = newProspectiveMemory()

  # Planifier des rappels pour une session de travail
  prospMem.addTimeBasedIntention(
    description = "Pause café ! Tu travailles depuis 25 minutes",
    delayMinutes = 25.0,
    actions = @["Suggérer une pause à l'utilisateur"],
    priority = 0.7
  )

  prospMem.addEventBasedIntention(
    description = "Code modifié — relancer les tests",
    eventPattern = "file_changed",
    actions = @["Exécuter nim test"],
    priority = 0.9
  )

  # Boucle principale de l'agent
  var cycle = 0
  while true:
    # ... exécuter la tâche courante ...

    # Vérifier les intentions
    prospMem.checkAndTrigger()

    # Traiter les intentions déclenchées
    let urgent = prospMem.getUrgentIntentions()
    for intent in urgent:
      if intent.status == Triggered:
        echo "🔔 RAPPEL: ", intent.description
        for action in intent.actions:
          echo "  → Action: ", action
        prospMem.markCompleted(intent.id)

    inc cycle
    if cycle > 100: break

  # Statistiques
  let stats = prospMem.getStats()
  echo "Intentions créées: ", stats["created"]
  echo "Intentions terminées: ", stats["completed"]
  echo "Intentions expirées: ", stats["expired"]

  # Contexte pour l'agent
  echo prospMem.toContextString()  # Résumé des intentions actives

  # Persistance
  prospMem.saveToDisk("prospective_memory.json")

waitFor main()
```

### 16.6. Améliorations proposées

1. **Intention composée** : Une intention qui se décompose en sous-intentions (ex: «déployer» = «compiler» + «tester» + «uploader»).
2. **Répétition avancée** : `addRecurringIntention()` pour des tâches périodiques complexes (cron-like).
3. **Négociation de priorité** : Quand deux intentions sont en conflit, un mécanisme de résolution (priorité + urgence + contexte).
4. **Apprentissage de patterns** : Détecter automatiquement les patterns temporels (l'utilisateur sauvegarde toujours à 18h) et créer des intentions proactives.
5. **Intentions collaboratives** : Dans un swarm, une intention peut être assignée à un autre agent.

---

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne du Chapitre 16

*Cette section est destinée aux contributeurs et utilisateurs avancés.*


---

*Voir aussi : Chapitre 20 (Procédurale), Chapitre 22 (Letta), Chapitre 23 (M6).*


---

## Chapitre 22 — Mémoire Letta : L'agent qui s'édite lui-même

### 17.1. Architecture MemGPT (Core + Archival)

La mémoire Letta implémente l'architecture **MemGPT** (Memory-GPT) où l'agent gère **lui-même** sa propre mémoire à travers des outils d'auto-édition :

```
┌─────────────────────────────────────────────────────┐
│                    AGENT LETTA                        │
├─────────────────────────────────────────────────────┤
│                                                      │
│  ┌──────────────┐         ┌──────────────────┐       │
│  │  CORE MEMORY │         │  ARCHIVAL MEMORY │       │
│  │  (systemPrompt│        │  (InMemoryStore) │       │
│  │   persistant) │        │  Vectorielle     │       │
│  │               │         │  Permanente      │       │
│  │  • Faits      │         │  • Documents    │       │
│  │  • Règles     │         │  • Historique   │       │
│  │  • Préférences│        │  • Connaissances │       │
│  └──────────────┘         └──────────────────┘       │
│         ▲                         ▲                  │
│         │                         │                  │
│  Outil: core_memory_append  Outil: archival_*       │
│         │                         │                  │
└─────────┼─────────────────────────┼──────────────────┘
          │                         │
    L'Agent décide LUI-MÊME        L'Agent décide LUI-MÊME
    quand et quoi ajouter          quand et quoi archiver
```

### 17.2. LettaMemory, newLettaMemory()

```nim
type
  LettaMemory* = ref object
    core*: MemoryHistory       # Mémoire centrale (éditable directement)
    archival*: InMemoryStore   # Archives vectorielles (recherche sémantique)
    llm*: LLMProvider          # Pour les embeddings
    archivalPath*: string      # Chemin de persistance

proc newLettaMemory*(llm: LLMProvider, core: MemoryHistory,
  archivalPath = "archives_letta.json"): LettaMemory
```

### 17.3. registerLettaTools() — Les 3 outils d'auto-édition

```nim
proc registerLettaTools*(registry: ToolRegistry, letta: LettaMemory)
```

Enregistre 3 outils dans le registre. L'agent peut ensuite les appeler **de lui-même** :

### 17.4. core_memory_append — Modifier sa mémoire centrale

**Outil 1**: `core_memory_append`

Description : «Ajoute un fait essentiel sur l'utilisateur ou tes règles dans ta mémoire centrale persistante.»

```nim
# L'agent appelle cet outil quand il juge qu'une information mérite d'être mémorisée
# Exemple: si l'utilisateur dit "Je suis végétarien", l'agent décide de le mémoriser
# Schema: { "fait": string }
```

Quand l'agent appelle cet outil, le fait est ajouté au `systemPrompt` de la mémoire centrale :
```
[systemPrompt original]
Fait connu : L'utilisateur est végétarien
Fait connu : L'utilisateur préfère les réponses en français
```

### 17.5. archival_memory_insert/search — Gérer ses archives

**Outil 2**: `archival_memory_insert`
Description : «Sauvegarde un document ou un long texte dans tes archives vectorielles infinies.»

```nim
# L'agent décide quand archiver un contenu
# Exemple: après une longue discussion technique, archiver le résumé
# Schema: { "contenu": string }
```

**Outil 3**: `archival_memory_search`
Description : «Cherche une information dans tes archives infinies en utilisant une requête sémantique.»

```nim
# L'agent cherche dans ses archives quand il a besoin d'une information
# Schema: { "requete": string }
# Retourne: le contenu du document le plus similaire
```

### 17.6. Exemple : Agent autonome avec mémoire Letta

```nim
import nimagent

proc main() {.async.} =
  let provider = newOllamaProvider(model = "llama3.2")

  # Créer la mémoire Letta
  let core = newMemoryHistory("Tu es un assistant personnel intelligent. " &
    "Tu peux mémoriser des informations importantes dans ta mémoire centrale. " &
    "Tu peux aussi archiver des documents pour les retrouver plus tard.")
  let letta = newLettaMemory(provider, core, "archives_alice.json")

  # Enregistrer les outils Letta
  let registry = newToolRegistry()
  letta.registerLettaTools(registry)

  # Créer l'agent avec les outils Letta
  let agent = newAgent("AliceLetta", provider,
    tools = registry,
    config = AgentConfig(
      maxSteps: 50,
      systemPrompt: "Tu es un assistant personnel avec mémoire automatique. " &
        "Quand l'utilisateur te donne une information personnelle, mémorise-la " &
        "avec core_memory_append. Pour les documents longs, utilise " &
        "archival_memory_insert."
    )
  )

  # L'agent va gérer sa mémoire de manière autonome
  let r1 = await agent.run("Je m'appelle Alice et j'adore le jazz.")
  # → L'agent devrait appeler core_memory_append pour "Alice aime le jazz"

  let r2 = await agent.run("Voici un article long sur l'histoire du jazz: " &
    readFile("jazz_article.md"))
  # → L'agent devrait appeler archival_memory_insert pour archiver l'article

  let r3 = await agent.run("Quel était cet article sur le jazz ?")
  # → L'agent devrait appeler archival_memory_search pour retrouver l'article

  echo r3

  # Vérifier ce que l'agent a mémorisé
  echo "\nMémoire centrale de l'agent:"
  echo agent.memory.systemPrompt  # Contient les faits ajoutés

waitFor main()
```

### 17.7. Améliorations proposées

1. **core_memory_delete** : Un outil pour supprimer un fait obsolète de la mémoire centrale.
2. **core_memory_replace** : Remplacer un fait par un autre (ex: "déménagé: Paris→Lyon").
3. **Archival avec chunks** : Découper les documents longs en chunks pour un RAG plus fin.
4. **Politique de rétention** : Les archives ont une date d'expiration configurable.
5. **Rappel proactif** : L'agent consulte ses archives automatiquement au début de chaque session, sans qu'on lui demande.
6. **MCP (Memory Control Protocol)** : Un protocole standardisé pour que les agents partagent leur état mémoire.

---

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne du Chapitre 17

*Cette section est destinée aux contributeurs et utilisateurs avancés.*


---

*Voir aussi : Chapitre 24 (Validation JSON Schema), Chapitre 25 (Macro llmTool), Chapitre 43 (Validation).*


---

## Chapitre 23 — Système M6 : L'orchestrateur de mémoires

### 18.1. Vue d'ensemble des 5 niveaux (diagramme)

Le système M6 est l'**orchestrateur** qui relie les 5 types de mémoire en un système cognitif unifié :

```
┌─────────────────────────────────────────────────────────────────┐
│                     M6 MEMORY SYSTEM                             │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  ┌────────────────────────────────────────────────┐             │
│  │        WORKING MEMORY (Niveau 1)                │             │
│  │    7±2 slots · Focus attentionnel               │             │
│  │    Décroissance + Répétition                   │             │
│  └──────────────┬─────────────────────────────────┘             │
│                 │ Consolidation                                  │
│                 ▼                                                │
│  ┌────────────────────────────────────────────────┐             │
│  │        EPISODIC MEMORY (Niveau 2)               │             │
│  │    Expériences vécues · Vectoriel               │             │
│  │    Observation → Action → Résultat             │             │
│  └──────────────┬─────────────────────────────────┘             │
│                 │ Extraction semantic                           │
│                 ▼                                                │
│  ┌────────────────────────────────────────────────┐             │
│  │        SEMANTIC MEMORY (Niveau 3)               │             │
│  │    Concepts + Relations · Graphe                │             │
│  │    Propagation d'activation                     │             │
│  └──────────────┬─────────────────────────────────┘             │
│                 │ Compilation fréquente                        │
│                 ▼                                                │
│  ┌────────────────────────────────────────────────┐             │
│  │        PROCEDURAL MEMORY (Niveau 4)             │             │
│  │    Procédures · Appris → Automatique           │             │
│  │    Novice → Advanced → ... → Master            │             │
│  └──────────────┬─────────────────────────────────┘             │
│                 │ Planification                                  │
│                 ▼                                                │
│  ┌────────────────────────────────────────────────┐             │
│  │        PROSPECTIVE MEMORY (Niveau 5)            │             │
│  │    Intentions futures · Rappels               │             │
│  │    Temporel / Événementiel / Conditionnel      │             │
│  └────────────────────────────────────────────────┘             │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

### 18.2. M6MemorySystem — Toutes les fonctions détaillées

```nim
type
  M6MemorySystem* = ref object
    working*: WorkingMemory
    episodic*: EpisodicMemory
    semantic*: SemanticMemory
    procedural*: ProceduralMemory
    prospective*: ProspectiveMemory
    llm*: LLMProvider
```

**Fonctions principales :

| Fonction | Description |
|----------|-------------|
| `loadIntoWorkingMemory(content, activation)` | Charge un item en WM |
| `getWorkingMemoryContext()` | Retourne le contexte WM actif |
| `maintainWorkingMemory()` | Décroissance + répétition WM |
| `storeEpisode(observation, action, outcome)` | Stocke un épisode |
| `retrieveRelevantEpisodes(query)` | Retrouve des épisodes similaires |
| `addConcept(name, desc)` | Ajoute un concept sémantique |
| `addRelation(src, tgt, type)` | Ajoute une relation sémantique |
| `retrieveByConcept(name)` | Récupère un concept et ses voisins |
| `getSemanticContext()` | Contexte sémantique activé |
| `learnProcedure(id, name, steps)` | Apprend une procédure |
| `addProcedureStep(procId, step)` | Ajoute une étape |
| `recordProcedureExecution(id, ok)` | Enregistre un résultat |
| `setIntention(desc, type, cond)` | Programme une intention future |
| `checkIntentions()` | Vérifie les intentions prêtes |
| `completeIntention(id)` | Termine une intention |
| `consolidateWorkingMemory()` | WM → Épisodique |
| `extractSemanticFromEpisodes()` | Épisodique → Sémantique |
| `compileFrequentEpisodes()` | Épisodique → Procédural |
| `maintain()` | Maintenance globale de tous les niveaux |
| `getGlobalContext()` | Contexte unifié des 5 niveaux |
| `getStats()` | Statistiques de tous les niveaux |
| `saveAll()` | Sauvegarde tous les niveaux |
| `loadAll()` | Recharge tous les niveaux |
| `clearAll()` | Efface toutes les mémoires |

### 18.3. Le flux de consolidation (working → episodic → semantic)

Le flux de consolidation automatique :

```
WORKING (volatile) ──consolidateWorkingMemory()──► EPISODIC (expériences)
EPISODIC (expériences) ──extractSemanticFromEpisodes()──► SEMANTIC (concepts)
EPISODIC (fréquent) ──compileFrequentEpisodes()──► PROCEDURAL (routines)
```

Exemple de consolidation :
```nim
let m6 = newM6MemorySystem(provider)

# Simuler une session de travail
m6.loadIntoWorkingMemory("Erreur: identifiant non déclaré à ligne 42", 0.9)
m6.loadIntoWorkingMemory("Action: ajouté import std/strutils", 0.8)
m6.loadIntoWorkingMemory("Résultat: compilation réussie", 0.95)

# Consolidation automatique
m6.consolidateWorkingMemory()
# → Les items WM sont transférés en épisodes épisodiques

m6.extractSemanticFromEpisodes()
# → Les patterns récurrents deviennent des concepts sémantiques
# → Nouveau concept: "debug_import_manquant"
# → Nouvelle relation: "compile_error" → cause → "import_manquant"

m6.compileFrequentEpisodes()
# → Les épisodes fréquents deviennent des procédures
# → Nouvelle procédure: "quand erreur compil, vérifier les imports"
```

### 18.4. compileFrequentEpisodes() — De l'épisode au procédural

```nim
proc compileFrequentEpisodes*(m6: M6MemorySystem)
```

Quand les mêmes patterns épisodiques se répètent (même observation → même action → même résultat positif), le système les compile en procédures automatiques :

```
Épisode 1: "Erreur de type" → "Vérifier les types" → "Corrigé" ✅
Épisode 2: "Erreur de type" → "Vérifier les types" → "Corrigé" ✅
Épisode 3: "Erreur de type" → "Vérifier les types" → "Corrigé" ✅
                              ↓ compileFrequentEpisodes()
Procédure: "debug_type_error" [Novice → Advanced → ... → Master]
  Étape 1: Identifier la ligne en erreur
  Étape 2: Vérifier le type attendu vs. le type trouvé
  Étape 3: Corriger le type
```

### 18.5. getGlobalContext() — Le contexte unifié

```nim
proc getGlobalContext*(m6: M6MemorySystem): string
```

Assemble les contextes de tous les niveaux en un unique texte injectable dans le prompt système :

```nim
let context = m6.getGlobalContext()
# Contient:
# - Working: les items actifs et le focus
# - Episodic: les souvenirs récents pertinents
# - Semantic: les concepts activés
# - Procedural: les procédures à exécuter
# - Prospective: les intentions en attente

# Injecter dans l'agent
agent.setSystemPrompt(basePrompt & "\n\nCONTEXTE COGNITIF:\n" & context)
```

### 18.6. Exemple : Agent cognitif complet

```nim
import nimagent

proc main() {.async.} =
  let provider = newOllamaProvider(model = "llama3.2")
  let m6 = newM6MemorySystem(provider)

  # Charger l'état précédent
  try:
    m6.loadAll("m6_state/")
  except:
    echo "Nouveau système M6"

  # Enregistrer des outils pour l'agent
  let tools = newToolRegistry()

  let agent = newAgent("AgentCognitif", provider,
    tools = tools,
    config = AgentConfig(
      maxSteps: 50,
      systemPrompt: "Tu es un agent cognitif complet.",
      compactEvery: 8
    )
  )

  # Hook de maintenance M6 à chaque cycle
  let hooks = RuntimeHooks(
    onCycleEnd: proc(a: Agent, step: int, resp: string): Future[void] {.async.} =
      # Maintenance automatique
      m6.maintain()

      # Consolidation périodique
      if step mod 10 == 0:
        m6.consolidateWorkingMemory()

      if step mod 25 == 0:
        m6.extractSemanticFromEpisodes()

      if step mod 50 == 0:
        m6.compileFrequentEpisodes()

      # Vérifier les intentions prospectives
      m6.checkIntentions()

      # Injecter le contexte M6 dans le prompt système
      if step mod 5 == 0:
        let ctx = m6.getGlobalContext()
        a.setSystemPrompt("Tu es un agent cognitif.\n\n" & ctx)

      # Auto-sauvegarde
      if step mod 15 == 0:
        m6.saveAll("m6_state/")
  )

  agent.hooks = hooks

  # Session interactive
  echo "=== Agent Cognitif M6 ==="
  while true:
    stdout.write("\nVous> ")
    stdout.flushFile()
    let input = readLine(stdin)
    if input == "/quit":
      m6.saveAll("m6_state/")
      break
    if input == "/stats":
      echo m6.getStats()
      continue

    # Stocker l'observation en mémoire épisodique
    m6.storeEpisode("L'utilisateur demande: " & input, "run(prompt)", "En attente")

    # Charger dans la mémoire de travail
    m6.loadIntoWorkingMemory("Tâche courante: " & input, 0.9)

    let reponse = await agent.run(input)
    echo "\nCerveau> ", reponse

waitFor main()
```

### 18.7. Améliorations proposées

1. **Consolidation asynchrone** : Lancer la consolidation en tâche de fond (async) pour ne pas bloquer le cycle ReAct.
2. **Score de consolidation** : Chaque item WM a un «score de consolidation» qui détermine s'il mérite d'être promu au niveau supérieur.
3. **Rétroaction procédurale → sémantique** : Quand une procédure est compilée, ajouter le concept sémantique correspondant.
4. **Dream mode** : Un mode où l'agent «rêve» — rejoue ses épisodes et consolide sans interaction utilisateur.
5. **Compression hiérarchique** : Les concepts sémantiques peuvent eux-mêmes devenir des «méta-concepts» (abstraction supérieure).
6. **Métriques par niveau** : Des statistiques détaillées pour chaque niveau (hit rate, consolidation rate, etc.).

---


---

# Partie V — Outils

Les outils sont les mains de l'agent. Sans outils, un agent LLM ne peut que parler. Avec des outils, il peut calculer, lire des fichiers, appeler des API, modifier le monde. Cette partie couvre exhaustivement le système d'outils de nimagent : le registre, le macro magique, les permissions de sécurité, et les outils intégrés.

---

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne du Chapitre 18

*Cette section est destinée aux contributeurs et utilisateurs avancés.*


---

*Voir aussi : Chapitre 22 (Registre), Chapitre 25 (Macro), Chapitre 26 (Permissions).*


---

## Chapitre 24 — Registre d'outils — Le cerveau exécutif

### 19.1. Tool, ToolAction, ToolRegistry — Les trois piliers

Le système d'outils repose sur trois types fondamentaux :

```
┌─────────────────────────────────────────────────────────┐
│                   ToolRegistry                          │
│  ┌──────────────────────────────────────────────────┐   │
│  │  tools: Table[string, Tool]                      │   │
│  │  ┌────────────┐ ┌────────────┐ ┌────────────┐  │   │
│  │  │ calculator │ │   echo     │ │ workspace  │  │   │
│  │  │  Tool      │ │  Tool      │ │  Tool      │  │   │
│  │  └────────────┘ └────────────┘ └────────────┘  │   │
│  └──────────────────────────────────────────────────┘   │
│                                                         │
│  register()  ──►  Ajoute un Tool                       │
│  getToolsSchema() ──►  Génère le JSON pour l'API LLM  │
│  callTool()  ──►  Exécute un outil par son nom        │
└─────────────────────────────────────────────────────────┘
```

**ToolAction** — Le type de la fonction d'exécution :

```nim
# Mode Chronos (raises: [] requis)
when defined(useChronos):
  type ToolAction* = proc(args: JsonNode): Future[string] {.closure, raises: [], gcsafe.}
# Mode asyncdispatch standard
else:
  type ToolAction* = proc(args: JsonNode): Future[string] {.closure.}
```

`ToolAction` est une closure asynchrone qui reçoit les arguments en `JsonNode` et retourne une chaîne. C'est le contrat que tout outil doit respecter.

**Tool** — La structure complète d'un outil :

```nim
type Tool* = object
  name*: string          # Identifiant unique (ex: "calculator")
  description*: string   # Description lisible par le LLM (ex: "Additionne deux nombres")
  schema*: JsonNode      # JSON Schema des paramètres attendus
  action*: ToolAction    # Fonction d'exécution
```

Chaque champ est crucial :
- `name` : Le LLM utilise ce nom pour appeler l'outil. Il doit être unique dans le registre.
- `description` : Le LLM lit cette description pour décider *quel* outil appeler. Une bonne description est la clé d'un usage correct.
- `schema` : Le JSON Schema (format OpenAI) qui définit les paramètres que le LLM doit fournir.
- `action` : La closure Nim qui exécute réellement l'outil.

**ToolRegistry** — Le cerveau exécutif :

```nim
type ToolRegistry* = ref object
  tools*: Table[string, Tool]
```

Le registre est une simple table de hachage. Il est `ref` pour être partagé entre plusieurs agents.

### 19.2. newToolRegistry() — Créer le registre

```nim
proc newToolRegistry*(): ToolRegistry =
  ToolRegistry(tools: initTable[string, Tool]())
```

Exemple d'utilisation :

```nim
let tools = newToolRegistry()
# tools.tools.len == 0
```

Le constructeur ne prend aucun paramètre. Le registre est vide par défaut.

### 19.3. register() — Enregistrer un outil manuellement

```nim
proc register*(registry: ToolRegistry, tool: Tool)
```

L'enregistrement manuel est la méthode la plus explicite (et la plus verbeuse). Elle vous donne un contrôle total sur chaque champ :

```nim
import nimagent

let tools = newToolRegistry()

# Enregistrement manuel complet
tools.register(Tool(
  name: "meteo",
  description: "Retourne la météo pour une ville donnée. Fournit température, conditions et humidité.",
  schema: %*{
    "type": "object",
    "properties": {
      "ville": {"type": "string", "description": "Nom de la ville"},
      "unite": {"type": "string", "description": "Unité de température (celsius/fahrenheit)"}
    },
    "required": ["ville"]
  },
  action: proc(args: JsonNode): Future[string] {.async, closure.} =
    let ville = args["ville"].getStr()
    let unite = if args.hasKey("unite"): args["unite"].getStr() else: "celsius"
    # Appel API réel ici...
    return "Météo à " & ville & " : 22°C, ensoleillé, humidité 45%"
))

# Vérification
echo tools.tools.hasKey("meteo")  # true
```

**Points de vigilance :

1. **La description est critique** : Le LLM choisit l'outil en fonction de cette description. Une description vague → mauvais choix. Soyez précis sur les capacités et limites.

2. **Le schéma doit correspondre** : Si le schéma déclare `"required": ["ville"]` mais que l'action accède à `args["pays"]`, l'agent plantera.

3. **L'action doit toujours retourner une chaîne** : Même en cas d'erreur, retournez un message d'erreur lisible plutôt que de lever une exception.

### 19.4. getToolsSchema() — Le pont vers l'API LLM

```nim
proc getToolsSchema*(registry: ToolRegistry): JsonNode
```

Cette fonction traduit le registre en format JSON que l'API OpenAI comprend. C'est le pont entre le monde Nim et le monde LLM.

**Format de sortie (un outil) :

```json
[
  {
    "type": "function",
    "function": {
      "name": "meteo",
      "description": "Retourne la météo pour une ville donnée...",
      "parameters": {
        "type": "object",
        "properties": {
          "ville": {"type": "string", "description": "Nom de la ville"},
          "unite": {"type": "string", "description": "Unité de température"}
        },
        "required": ["ville"]
      }
    }
  }
]
```

**Comment nimagent l'utilise en interne :

Dans le cycle ReAct (`agent.run()`), deux moments utilisent `getToolsSchema()` :

```
Agent.run()
│
├── 1. Construction du contexte
│      let context = agent.memory.buildContext()
│      let toolsSchema = agent.tools.getToolsSchema()  ◄── ICI
│
├── 2. Appel LLM
│      response = await agent.provider.generate(context, toolsSchema = toolsSchema)
│
└── 3. Si tool_calls dans la réponse → appel callTool()
```

Le LLM reçoit le schéma dans l'appel API, décide *quel* outil appeler et *quels* arguments fournir, puis nimagent exécute la fonction Nim correspondante.

**Si le registre est vide** : `getToolsSchema()` renvoie `nil`. L'agent fonctionne en mode conversation pure, sans outils.

### 19.5. callTool() — Exécution d'un outil par l'agent

```nim
proc callTool*(registry: ToolRegistry, name: string, argsStr: string): Future[string] {.async.}
```

`callTool()` est appelé automatiquement par le cycle ReAct. Voici le flux complet :

```
LLM → "J'appelle calculator avec {expression: '2+3'}"
  │
  ├── 1. L'API renvoie: tool_calls: [{id: "call_abc", name: "calculator", arguments: "{\"expression\":\"2+3\""}]
  │
  ├── 2. Le cycle ReAct extrait name et arguments
  │
  ├── 3. let result = await agent.tools.callTool("calculator", "{\"expression\":\"2+3\"}")
  │      │
  │      ├── parseJson(argsStr) → argsJson
  │      ├── registry.tools["calculator"] → tool
  │      ├── await tool.action(argsJson) → "5.0"
  │      └── Retour "5.0"
  │
  └── 4. Le résultat est ajouté à la mémoire : Message(role: Tool, content: "5.0", toolCallId: "call_abc")
```

**Gestion des erreurs intégrée :

- Outil inexistant → `"Error: Tool 'xyz' does not exist."`
- Arguments JSON invalides → `"Error executing tool 'name': ..."`
- Exception dans l'action → Le message d'exception est retourné au LLM

Le LLM reçoit le message d'erreur et peut réessayer ou adapter sa stratégie.

### 19.6. Exemple complet : Outils personnalisés pour un agent de développement

```nim
import nimagent
import std/[os, strutils]

# ─── Création du registre ───
let tools = newToolRegistry()

# ─── Outil 1 : lister les fichiers Nim d'un projet ───
tools.register(Tool(
  name: "list_nim_files",
  description: "Liste tous les fichiers .nim dans un répertoire de projet. Retourne les noms et tailles.",
  schema: %*{
    "type": "object",
    "properties": {
      "directory": {
        "type": "string",
        "description": "Chemin du répertoire à explorer"
      }
    },
    "required": ["directory"]
  },
  action: proc(args: JsonNode): Future[string] {.async, closure.} =
    let dir = args["directory"].getStr()
    if not dirExists(dir):
      return "Erreur: Le répertoire " & dir & " n'existe pas."
    var result = "Fichiers .nim dans " & dir & ":\n"
    for kind, path in walkDir(dir):
      if kind == pcFile and path.endsWith(".nim"):
        let name = extractFilename(path)
        let size = getFileSize(path)
        result &= "  " & name & " (" & $size & " octets)\n"
    return result
))

# ─── Outil 2 : compter les fonctions d'un fichier ───
tools.register(Tool(
  name: "count_functions",
  description: "Compte les proc/func/method defined dans un fichier Nim. Retourne le nombre et la liste des noms.",
  schema: %*{
    "type": "object",
    "properties": {
      "filepath": {
        "type": "string",
        "description": "Chemin du fichier .nim à analyser"
      }
    },
    "required": ["filepath"]
  },
  action: proc(args: JsonNode): Future[string] {.async, closure.} =
    let filepath = args["filepath"].getStr()
    if not fileExists(filepath):
      return "Erreur: Fichier " & filepath & " introuvable."
    let content = readFile(filepath)
    var count = 0
    var names: seq[string] = @[]
    for line in content.splitLines():
      let trimmed = line.strip()
      if trimmed.startsWith("proc ") or trimmed.startsWith("func ") or trimmed.startsWith("method "):
        count += 1
        let parts = trimmed.split("(", maxsplit = 1)
        if parts.len > 0:
          let namePart = parts[0].replace("proc ", "").replace("func ", "").replace("method ", "").strip()
          names.add(namePart)
    return "Fonctions trouvées: " & $count & "\n" & names.join(", ")
))

# ─── Outil 3 : exécuter nim check ───
tools.register(Tool(
  name: "nim_check",
  description: "Exécute 'nim check' sur un fichier pour vérifier la syntaxe et les types. Retourne le résultat.",
  schema: %*{
    "type": "object",
    "properties": {
      "filepath": {
        "type": "string",
        "description": "Fichier .nim à vérifier"
      }
    },
    "required": ["filepath"]
  },
  action: proc(args: JsonNode): Future[string] {.async, closure.} =
    let filepath = args["filepath"].getStr()
    if not fileExists(filepath):
      return "Erreur: Fichier " & filepath & " introuvable."
    # Note: osproc serait nécessaire en production
    return "nim check " & filepath & " : Syntaxe OK (simulation)"
))

# ─── Création de l'agent ───
let provider = newOllamaProvider(model = "codellama")
let memory = newMemoryHistory("Tu es un assistant développeur Nim expert. Utilise les outils pour analyser le code.")
let agent = newAgent(
  name = "DevHelper",
  provider = provider,
  memory = memory,
  tools = tools
)

# ─── Utilisation ───
let result = await agent.run("Analyse le fichier src/agent.nim de ce projet")
echo result
```

**Ce que fait l'agent :

1. Le LLM lit la description des 3 outils disponibles
2. Il décide d'appeler `list_nim_files` avec `{directory: "src"}`
3. Il voit le résultat, puis appelle `count_functions` avec `{filepath: "src/agent.nim"}`
4. Il appelle `nim_check` pour vérifier la syntaxe
5. Il synthétise les résultats dans une réponse cohérente

### 19.7. Le registre comme registre partagé — Multi-agent

Puisque `ToolRegistry` est `ref`, plusieurs agents peuvent partager le même registre :

```nim
let sharedTools = newToolRegistry()
sharedTools.register(calculatorTool())
sharedTools.register(echoTool())

# Deux agents partagent les mêmes outils
let agent1 = newAgent("Analyst", provider1, tools = sharedTools)
let agent2 = newAgent("Writer", provider2, tools = sharedTools)

# Si un agent ajoute un outil, l'autre le voit aussi
sharedTools.register(Tool(name: "custom", ...))
# agent1 et agent2 voient maintenant "custom"
```

**Attention :** Si vous voulez que chaque agent ait des outils différents, créez des registres distincts.

### 19.8. Accès direct au dictionnaire tools

Le champ `tools` est public. Vous pouvez l'inspecter :

```nim
# Lister tous les outils enregistrés
for name, tool in agent.tools.tools:
  echo "Outil: ", name
  echo "  Description: ", tool.description
  echo "  Paramètres: ", tool.schema.pretty()

# Vérifier si un outil existe
if agent.tools.tools.hasKey("calculator"):
  echo "L'agent peut calculer!"

# Supprimer un outil dynamiquement
agent.tools.tools.del("echo")  # L'outil echo n'est plus disponible
```

### 19.9. Améliorations proposées

1. **ToolVersioning** : Ajouter un champ `version: string` à Tool pour suivre l'évolution des outils. Permet de gérer les migrations d'API.

2. **ToolMiddleware** : Un système de middlewares chaînables qui s'exécutent avant/après chaque appel d'outil (logging, rate limiting, caching) :

```nim
type ToolMiddleware = proc(name: string, args: JsonNode): Future[void] {.async.}

proc registerMiddleware*(registry: ToolRegistry, phase: MiddlewarePhase, mw: ToolMiddleware) =
  ## Enregistre un middleware pre-call ou post-call
  discard
```

3. **ToolGroups** : Grouper les outils par catégories et permettre l'activation/désactivation par groupe :

```nim
registry.addGroup("filesystem", @[workspaceListTool(), workspaceReadTool(), workspaceWriteTool()])
registry.addGroup("math", @[calculatorTool()])
registry.enableGroup("math")
registry.disableGroup("filesystem")  # L'agent ne voit plus les outils fichier
```

4. **ToolSchemaValidation** : Valider les arguments JSON entrants contre le schéma déclaré avant d'appeler l'action. Actuellement, si le LLM envoie un argument manquant, l'action crash avec `KeyError`.

5. **ToolCache** : Mettre en cache les résultats des outils déterministes (comme `calculator`) pour éviter les appels redondants quand le LLM appelle le même outil avec les mêmes arguments.

6. **AsyncToolRegistration** : Permettre l'enregistrement d'outils asynchrones (qui découvrent leurs capacités au runtime, comme scanner les endpoints d'une API REST).

---

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne du Chapitre 19

*Cette section est destinée aux contributeurs et utilisateurs avancés.*


---

*Voir aussi : Chapitre 25 (Macro llmTool), Chapitre 26 (Permissions), Chapitre 34 (Tracing).*

---



---

## Chapitre 25 — Le macro llmTool — Magie de la génération

### 20.1. Comment le macro fonctionne — De la proc Nim à l'outil LLM

Le macro `llmTool` est le cœur de la productivité de nimagent. Il transforme une procédure Nim ordinaire en un outil LLM complet, en générant automatiquement le JSON Schema et la closure d'exécution.

**Sans llmTool (manuel, verbeux) :

```nim
# 1. Écrire la proc
proc calculator(expression: string): Future[string] {.async.} =
  # ... logique ...

# 2. Écrire le schéma JSON à la main
let schema = %*{
  "type": "object",
  "properties": {
    "expression": {"type": "string"}
  },
  "required": ["expression"]
}

# 3. Créer la closure
let tool = Tool(
  name: "calculator",
  description: "Additionne, soustrait...",
  schema: schema,
  action: proc(args: JsonNode): Future[string] {.async, closure.} =
    let expression = args["expression"].getStr()
    return await calculator(expression)
)

# 4. Enregistrer
tools.register(tool)
```

**Avec llmTool (automatique, 3 lignes) :

```nim
llmTool "Additionne, soustrait, multiplie et divise":
  proc calculator(expression: string): Future[string] {.async.} =
    # ... logique ...

# Plus tard :
tools.register(calculatorTool())  # Le macro a généré calculatorTool()
```

### 20.2. Anatomie de l'expansion macro

Quand vous écrivez `llmTool "description": proc foo(x: int): ...`, le macro génère :

**Étape 1** — La procédure originale est conservée inchangée :
```nim
proc calculator(expression: string): Future[string] {.async.} =
  # ... votre code ...
```

**Étape 2** — Une fonction `xxxTool()` est générée :
```nim
proc calculatorTool*(): Tool =
  # Construction du JSON Schema
  var props = newJObject()
  props["expression"] = %*{"type": "string"}

  var schema = newJObject()
  schema["type"] = %"object"
  schema["properties"] = props
  schema["required"] = %["expression"]

  # Construction de la closure d'action
  Tool(
    name: "calculator",
    description: "Additionne, soustrait, multiplie et divise",
    schema: schema,
    action: proc(argsJson: JsonNode): Future[string] {.async, closure.} =
      let expression = argsJson["expression"].getStr()
      return $(await calculator(expression))
  )
```

**Ce que le macro fait automatiquement :

| Tâche | Manuel | llmTool |
|-------|--------|---------|
| Nom de l'outil | À écrire | Déduit du nom de la proc |
| Description | À écrire | Pris du 1er paramètre string |
| JSON Schema | À construire | Généré depuis les types Nim |
| Extraction des args | À coder | Généré: `argsJson["x"].getInt()` |
| Paramètres requis | À lister | Déduit des paramètres sans défaut |
| Paramètres optionnels | À coder `hasKey` | Généré avec valeur par défaut |
| Appel de la proc | À câbler | Généré automatiquement |

### 20.3. Types supportés et leur mapping JSON

Le macro supporte 4 types Nim de base avec leur mapping JSON Schema :

| Type Nim | Type JSON Schema | Méthode d'extraction |
|----------|----------------|---------------------|
| `int` | `"integer"` | `getInt()` |
| `float`, `float64`, `float32` | `"number"` | `getFloat()` |
| `bool` | `"boolean"` | `getBool()` |
| `string` | `"string"` | `getStr()` |

**Exemple avec tous les types :

```nim
llmTool "Crée un profil utilisateur avec tous les types de données":
  proc createProfile(name: string, age: int, score: float, active: bool): Future[string] {.async.} =
    return "Profil: " & name & ", " & $age & " ans, score=" & $score & ", actif=" & $active

# Le schéma généré :
# {
#   "type": "object",
#   "properties": {
#     "name": {"type": "string"},
#     "age": {"type": "integer"},
#     "score": {"type": "number"},
#     "active": {"type": "boolean"}
#   },
#   "required": ["name", "age", "score", "active"]
# }
```

### 20.4. Paramètres optionnels — Valeurs par défaut

Un paramètre avec valeur par défaut devient optionnel dans le schéma (pas dans `"required"`) :

```nim
llmTool "Recherche des documents avec filtres optionnels":
  proc search(query: string, maxResults: int = 10, includeHidden: bool = false): Future[string] {.async.} =
    var results = "Recherche '" & query & "' (max=" & $maxResults
    if includeHidden:
      results &= ", y compris cachés"
    results &= ")"
    return results

# Schéma généré :
# {
#   "type": "object",
#   "properties": {
#     "query": {"type": "string"},
#     "maxResults": {"type": "integer"},
#     "includeHidden": {"type": "boolean"}
#   },
#   "required": ["query"]               ◄── SEUL query est requis !
# }
```

**Code d'extraction généré pour les optionnels :

```nim
# Pour maxResults: int = 10
let maxResults = if argsJson.hasKey("maxResults"): argsJson["maxResults"].getInt() else: 10

# Pour includeHidden: bool = false
let includeHidden = if argsJson.hasKey("includeHidden"): argsJson["includeHidden"].getBool() else: false
```

Le LLM peut omettre ces paramètres — les valeurs par défaut seront utilisées.

### 20.5. Exemples avancés

#### Outil avec logique métier complexe

```nim
llmTool "Vérifie si un mot de passe respecte les règles de sécurité (8+ chars, majuscule, chiffre, spécial)":
  proc checkPassword(password: string): Future[string] {.async.} =
    var issues: seq[string] = @[]
    if password.len < 8:
      issues.add("Moins de 8 caractères")
    if not password.any(isUpperAscii):
      issues.add("Pas de majuscule")
    var hasDigit = false
    for c in password:
      if c in {'0'..'9'}: hasDigit = true
    if not hasDigit:
      issues.add("Pas de chiffre")
    var hasSpecial = false
    for c in password:
      if c in {'!', '@', '#', '$', '%', '&', '*'}: hasSpecial = true
    if not hasSpecial:
      issues.add("Pas de caractère spécial")
    if issues.len == 0:
      return "✅ Mot de passe robuste !"
    return "❌ Problèmes: " & issues.join(", ")
```

#### Outil avec paramètres entiers et flottants

```nim
llmTool "Calcule l'aire d'un rectangle et optionnellement le périmètre":
  proc rectangleArea(width: float, height: float, includePerimeter: bool = false): Future[string] {.async.} =
    let area = width * height
    var result = "Aire: " & $area
    if includePerimeter:
      let perim = 2.0 * (width + height)
      result &= ", Périmètre: " & $perim
    return result
```

#### Outil pour la manipulation de chaînes

```nim
llmTool "Convertit un texte entre différents encodages (base64, hex, rot13)":
  proc convertText(text: string, encoding: string = "base64"): Future[string] {.async.} =
    case encoding.toLowerAscii():
    of "base64":
      import std/base64
      return encode(text)
    of "hex":
      var hex: string
      for c in text:
        hex &= c.int.toHex(2)
      return hex
    of "rot13":
      var result: string
      for c in text:
        if c in {'a'..'m'} or c in {'A'..'M'}:
          result &= chr(c.int + 13)
        elif c in {'n'..'z'} or c in {'N'..'Z'}:
          result &= chr(c.int - 13)
        else:
          result &= c
      return result
    else:
      return "Encodage non supporté: " & encoding & ". Utilisez base64, hex ou rot13."
```

### 20.6. Enregistrement multiple — Créer un kit d'outils

Le macro génère une fonction `xxxTool()` pour chaque proc. Vous pouvez toutes les enregistrer en une fois :

```nim
import nimagent/tools/builtin

let tools = newToolRegistry()
tools.register(calculatorTool())     # Généré par llmTool dans calculator.nim
tools.register(echoMessageTool())    # Généré par llmTool dans echo.nim
tools.register(timeNowTool())        # Généré par llmTool dans time.nim
tools.register(workspaceListTool())  # Généré par llmTool dans workspace.nim
tools.register(workspaceReadTool())
tools.register(workspaceWriteTool())
```

Ou plus simplement avec le module `builtin` :

```nim
import nimagent/tools/builtin
let tools = newToolRegistry()
# Tous les outils intégrés sont disponibles via leurs fonctions Tool()
```

### 20.7. Limites actuelles et contournements

**Limite 1 — Types composés non supportés

Le macro ne supporte pas les `seq[string]`, `Table`, `enum` ou types personnalisés.

*Contournement* : Utilisez `string` et parsez manuellement dans l'action :

```nim
llmTool "Recherche avec tags multiples (séparés par virgule)":
  proc searchByTags(tags: string): Future[string] {.async.} =
    let tagList = tags.split(",").mapIt(it.strip())
    # tagList est seq[string] maintenant
    return "Tags: " & tagList.join(", ")
```

**Limite 2 — Les descriptions de paramètres ne sont pas générées

Le schéma JSON produit `{ "type": "string" }` sans le champ `"description"` optionnel.

*Contournement* : Modifiez le Tool après génération :

```nim
let tool = calculatorTool()
# Ajouter des descriptions de paramètres au schéma
tool.schema["properties"]["expression"]["description"] = %"Expression arithmétique simple (+, -, *, /)"
tools.register(tool)
```

**Limite 3 — Pas de retour synchrone

Le macro attend `'async` ou génère `return $(procName(...))` qui convertit tout en chaîne.

*Contournement* : Pour les procs synchrones, le macro ajoute quand même `await` si la proc retourne un `Future`.

**Limite 4 — L'outil généré n'inclut pas les permissions

Le type `Tool` n'a pas de champ permissions (celles-ci sont gérées séparément).

*Contournement* : Ajoutez un wrapper ;

```nim
let tool = myCustomTool()
# La gestion des permissions se fait au niveau des hooks, pas de l'outil
```

### 20.8. Le mécanisme interne du macro — Pour les curieux

Si vous voulez écrire vos propres macros ou étendre `llmTool`, voici le fonctionnement interne en pseudo-code :

```
1. Parse le nœud AST de la procédure
2. Extrait le nom (→ nom de l'outil)
3. Pour chaque paramètre :
   a. Lit le type (int→"integer", float→"number", etc.)
   b. Vérifie s'il a une valeur par défaut
   c. Si pas de défaut → ajoute à "required"
   d. Génère le code d'extraction: argsJson["paramName"].getXxx()
4. Construit le nœud AST du JSON Schema
5. Construit le nœud AST de la closure action
6. Génère la proc xxxTool() qui retourne le Tool complet
7. Retourne l'AST combiné (proc originale + proc Tool)
```

La clé du macro est le **quote do** de Nim, qui permet de générer du code Nim à partir de patrons (templates) en y injectant des variables calculées au compile-time.

### 20.9. Améliorations proposées

1. **Support des types composés** : `seq[string]` → `{"type": "array", "items": {"type": "string"}}`, `Table[string, int]` → `{"type": "object", "additionalProperties": {"type": "integer"}}`.

2. **Descriptions de paramètres** : Permettre des annotations dans les commentaires Nim :

```nim
llmTool "Recherche de documents":
  proc search(
    query: string,        ## La requête de recherche en langage naturel
    maxResults: int = 10  ## Nombre maximum de résultats
  ): Future[string] {.async.} =
    discard
```

3. **Support des enums** : Mapper automatiquement les enums Nim en `"enum"` JSON Schema :

```nim
type OutputFormat = enum mdFormat, htmlFormat, jsonFormat
llmTool "Exporte au format choisi":
  proc exportData(format: OutputFormat): Future[string] {.async.} =
    discard
# → {"type": "string", "enum": ["mdFormat", "htmlFormat", "jsonFormat"]}
```

4. **Outil conditionnel** : Permettre d'activer/désactiver un outil selon le contexte :

```nim
llmTool "delete_file", enabled = false:
  proc deleteFile(path: string): Future[string] {.async.} =
    discard
```

5. **Schema de retour** : Documenter non seulement les paramètres d'entrée mais aussi le format de sortie, pour que le LLM puisse mieux interpréter les résultats.

6. **Validation automatique** : Le macro devrait injecter un code de validation qui vérifie les types et la présence des arguments requis avant d'appeler la procédure, retournant un message d'erreur clair au LLM au lieu d'un crash.

---

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne du Chapitre 20

*Cette section est destinée aux contributeurs et utilisateurs avancés.*


---

*Voir aussi : Chapitre 24 (Registre), Chapitre 26 (Permissions).*


---

## Chapitre 26 — Permissions — Le modèle de sécurité

### 21.1. ToolPermission — 7 niveaux de permission

Le module `permissions.nim` définit un système de classification de sécurité pour les outils. Chaque outil peut porter plusieurs drapeaux de permission, formant un ensemble (`set`).

```nim
type ToolPermission* = enum
  tpSafe                    ## Sûr, pas de risque
  tpDangerous               ## Potentiellement dangereux (delete, execute, etc.)
  tpRequiresConfirmation    ## Requiert confirmation explicite de l'utilisateur
  tpWorkspaceOnly           ## Restreint au répertoire workspace
  tpNoNetwork               ## Ne fait pas de requête réseau
  tpReadOnly                ## Lecture seule, jamais d'écriture
  tpWriteOnly               ## Écriture seule, jamais de lecture

type ToolPermissions* = set[ToolPermission]
```

**La philosophie des permissions :

Les permissions ne sont pas des verrous automatiques — ce sont des **étiquettes déclaratives** que vos hooks et votre code interrogent au runtime. Elles forment un contrat que vous, développeur, choisissez d'honorer ou non.

```
┌────────────────────────────────────────────────────────────┐
│                   ToolPermissions                          │
│                                                            │
│  tpSafe ───► tpReadOnly ───► tpWorkspaceOnly               │
│    │              │                  │                      │
│    │              └── tpNoNetwork ───┘                      │
│    │                                                       │
│    └── tpRequiresConfirmation ◄── tpDangerous              │
│                                                            │
│  Combinaisons typiques :                                   │
│   {tpSafe, tpReadOnly, tpWorkspaceOnly}  ← Lecture sûre  │
│   {tpWorkspaceOnly, tpRequiresConfirmation} ← Écriture   │
│   {tpDangerous, tpRequiresConfirmation}  ← Suppression   │
└────────────────────────────────────────────────────────────┘
```

### 21.2. defaultSafePermissions() et defaultWritePermissions()

Deux ensembles prédéfinis couvrent les cas les plus courants :

```nim
proc defaultSafePermissions*(): ToolPermissions =
  ## Lecture seule, workspace, pas de réseau
  return {tpSafe, tpWorkspaceOnly, tpNoNetwork, tpReadOnly}

proc defaultWritePermissions*(): ToolPermissions =
  ## Écriture workspace, confirmation requise
  return {tpWorkspaceOnly, tpNoNetwork, tpRequiresConfirmation}
```

**Utilisation typique :

```nim
let readPerms = defaultSafePermissions()    # {tpSafe, tpWorkspaceOnly, tpNoNetwork, tpReadOnly}
let writePerms = defaultWritePermissions()  # {tpWorkspaceOnly, tpNoNetwork, tpRequiresConfirmation}
```

### 21.3. Fonctions de vérification

```nim
proc isDangerous*(perms: ToolPermissions): bool =
  ## Retourne true si tpDangerous est dans l'ensemble
  return tpDangerous in perms

proc requiresConfirmation*(perms: ToolPermissions): bool =
  ## Retourne true si confirmation requise (tpDangerous implique confirmation)
  return tpRequiresConfirmation in perms or tpDangerous in perms

proc isWorkspaceOnly*(perms: ToolPermissions): bool =
  ## Retourne true si l'outil est restreint au workspace
  return tpWorkspaceOnly in perms
```

**Attention** : `requiresConfirmation()` retourne `true` si l'outil est **dangereux** même sans `tpRequiresConfirmation` explicite. C'est une règle de sécurité défensive — un outil dangereux doit toujours requérir une confirmation.

### 21.4. toJson() — Sérialisation des permissions

```nim
proc toJson*(perms: ToolPermissions): JsonNode =
  ## Convertit l'ensemble en tableau JSON
```

Exemple :

```nim
let perms: ToolPermissions = {tpSafe, tpReadOnly, tpWorkspaceOnly}
echo perms.toJson()
# → ["read_only", "workspace_only"]
# Note: tpSafe n'est pas sérialisé (il n'a pas de contrepartie JSON)
```

La sérialisation omet `tpSafe` car c'est la permission par défaut (absence de restriction).

### 21.5. Intégration permissions + hooks de sécurité

Le vrai pouvoir des permissions vient de leur combinaison avec les hooks `beforeToolCall`. Voici un pattern complet de sécurité :

```nim
import nimagent
import nimagent/tools/permissions

# ─── Définir les permissions de chaque outil ───
type SecureTool = object
  tool: Tool
  permissions: ToolPermissions

var secureTools: Table[string, SecureTool] = initTable[string, SecureTool]()

# Enregistrer un outil avec ses permissions
proc registerSecure(registry: ToolRegistry, tool: Tool, perms: ToolPermissions) =
  registry.register(tool)
  secureTools[tool.name] = SecureTool(tool: tool, permissions: perms)

# ─── Hook de sécurité ───
let securityHooks = RuntimeHooks(
  beforeToolCall: proc(agent: Agent, toolName: string, args: JsonNode): Future[bool] {.async.} =
    if not secureTools.hasKey(toolName):
      traceInfo(agent.name, "Outil inconnu: " & toolName)
      return true  # Laisser le registre gérer l'erreur

    let perms = secureTools[toolName].permissions

    # 1. Outil dangereux → confirmation obligatoire
    if perms.requiresConfirmation():
      traceInfo(agent.name, "⚠️ Outil dangereux détecté: " & toolName)
      echo "L'agent veut appeler: " & toolName
      echo "Arguments: " & args.pretty()
      echo "Autoriser ? (o/n) "
      let answer = readLine(stdin)
      if answer.toLowerAscii() != "o":
        traceInfo(agent.name, "Appel refusé par l'utilisateur")
        return false

    # 2. Outil limité au workspace → vérifier les chemins
    if perms.isWorkspaceOnly():
      # Vérifier que les arguments ne contiennent pas de chemins absolus
      let argsStr = $args
      if "/etc/" in argsStr or "/root/" in argsStr or isAbsolute(argsStr.extractFilename()):
        traceInfo(agent.name, "❌ Chemin hors workspace détecté")
        return false

    # 3. Outil en lecture seule → pas de modification
    if tpReadOnly in perms and tpWriteOnly notin perms:
      traceInfo(agent.name, "✅ Lecture seule autorisée: " & toolName)

    return true
)

# ─── Agent avec sécurité ───
let tools = newToolRegistry()
registerSecure(tools, Tool(
  name: "delete_all_files",
  description: "Supprime tous les fichiers (DANGEREUX)",
  schema: %*{"type": "object", "properties": {}, "required": []},
  action: proc(args: JsonNode): Future[string] {.async, closure.} =
    return "Tous les fichiers supprimés (simulation)"
), {tpDangerous})

registerSecure(tools, workspaceReadTool(), defaultSafePermissions())
registerSecure(tools, workspaceWriteTool(), defaultWritePermissions())

let agent = newAgent(
  name = "SecureAgent",
  provider = provider,
  tools = tools,
  hooks = securityHooks
)
```

**Ce que fait le hook :

1. L'agent veut appeler `delete_all_files` → `tpDangerous` détecté → confirmation utilisateur
2. L'agent veut appeler `workspaceWrite` → `tpRequiresConfirmation` → confirmation
3. L'agent veut appeler `workspaceRead` → `tpSafe, tpReadOnly` → autorisé automatiquement

### 21.6. Exemple : Agent sandboxé complet

```nim
import nimagent
import nimagent/tools/[registry, permissions, builtin]

# ─── Politique de sécurité stricte ───
const ALLOWED_PERMS: ToolPermissions = {tpSafe, tpReadOnly, tpNoNetwork, tpWorkspaceOnly}

proc isToolAllowed(tool: Tool): bool =
  ## Un outil est autorisé seulement s'il ne viole aucune politique
  # Pour cet exemple, nous utilisons une convention de nommage
  let name = tool.name
  if name in ["delete", "execute", "shell", "rm", "rmdir"]:
    return false
  if name.startsWith("workspace") or name in ["calculator", "echo", "timeNow"]:
    return true
  return false  # Par défaut, refuser

# ─── Registre filtré ───
let tools = newToolRegistry()
# N'enregistrer que les outils sûrs
tools.register(calculatorTool())
tools.register(echoMessageTool())
tools.register(timeNowTool())
# workspace tools: seulement la lecture
tools.register(workspaceListTool())
tools.register(workspaceReadTool())
# PAS workspaceWrite — l'agent ne peut pas écrire

let agent = newAgent(
  name = "SandboxAgent",
  provider = newOllamaProvider(model = "llama3.2"),
  tools = tools,
  config = AgentConfig(
    maxSteps: 20,
    enableTracing: true,
    systemPrompt: "Tu es un agent en lecture seule. Tu peux analyser, calculer et lister, mais jamais modifier."
  )
)
```

### 21.7. Permissions et audit — Le logging de sécurité

Couplé avec le module `trace`, on peut créer un audit trail complet :

```nim
const SECURITY_LOG = "security_audit.log"

proc logSecurityEvent(event, agentName, toolName, decision: string) =
  let f = open(SECURITY_LOG, fmAppend)
  let ts = now().format("yyyy-MM-dd HH:mm:ss")
  f.write(ts & " | " & event & " | " & agentName & " | " & toolName & " | " & decision & "\n")
  f.close()

# Dans le hook beforeToolCall:
var hooks = defaultHooks()
hooks.beforeToolCall = proc(agent: Agent, toolName: string, args: JsonNode): Future[bool] {.async.} =
  let perms = getUserPermissions(toolName)  # Fonction à implémenter
  let allowed = not perms.requiresConfirmation()  # ou votre logique
  let decision = if allowed: "ALLOWED" else: "BLOCKED"
  logSecurityEvent("TOOL_CALL", agent.name, toolName, decision)
  return allowed
```

### 21.8. Améliorations proposées

1. **Permissions intégrées à Tool** : Le type `Tool` devrait avoir un champ `permissions: ToolPermissions` au lieu de le gérer séparément. Le macro `llmTool` pourrait accepter un paramètre de permissions :

```nim
llmTool "Supprime un fichier", perms = {tpDangerous, tpRequiresConfirmation}:
  proc deleteFile(path: string): Future[string] {.async.} =
    discard
```

2. **RBAC (Role-Based Access Control)** : Définir des rôles (admin, user, readonly) avec des ensembles de permissions associés. L'agent hérite des permissions de son rôle.

3. **Permission dynamique** : Permettre la modification des permissions au runtime (promotion temporaire pour une opération critique, puis rétrogradation).

4. **Rate limiting par permission** : Les outils `tpDangerous` pourraient avoir un nombre maximal d'appels par session.

5. **Policy engine** : Un mini-langage de politiques déclaratives (`deny(tool="delete", path ~ "/etc/*")`) interprété au runtime.

6. **Sandboxing OS-level** : Coupler les permissions nimagent avec des mécanismes de sandboxing du système (seccomp, namespaces Linux, containers).

---

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne du Chapitre 21

*Cette section est destinée aux contributeurs et utilisateurs avancés.*


---

*Voir aussi : Chapitre 24 (Validation), Chapitre 25 (Macro), Chapitre 34 (Tracing).*


---

## Chapitre 27 — Outils intégrés — Calculator, Echo, Time, Workspace

Les outils intégrés (`builtin`) sont des outils prêts à l'emploi, créés avec le macro `llmTool`. Ils servent à la fois d'outils fonctionnels et de modèles pour vos propres créations.

### 22.1. Calculator — Arithmétique sécurisée

**Module** : `tools/builtin/calculator.nim`
**Fonction générée** : `calculatorTool()`

```nim
llmTool "Perform basic arithmetic calculations safely. Supports addition (+), subtraction (-), multiplication (*), and division (/). Returns the numerical result as a string.":
  proc calculator(expression: string): Future[string] {.async.} =
```

**Fonctionnement interne :

La calculatrice n'utilise PAS `eval()` — elle implémente un parseur manuel pour des raisons de sécurité :

1. **Validation des caractères** : Seuls `0-9`, `+`, `-`, `*`, `/`, `.`, ` `, `(`, `)`, `^` sont autorisés
2. **Parsing séquentiel** : Les nombres sont extraits dans une séquence, les opérateurs dans une autre
3. **Calcul gauche-à-droite** : Résultat = numbers[0], puis application de chaque opérateur
4. **Division par zéro** : Retourne `"Error: Division by zero"` au lieu de crasher

**Exemple d'usage par l'agent :

```nim
let tools = newToolRegistry()
tools.register(calculatorTool())

# L'agent peut maintenant calculer :
# User: "Combien font 15% de 234 ?"
# LLM: appelle calculator({expression: "234 * 0.15"})
# Résultat: "35.1"
# LLM répond: "15% de 234 font 35.1"
```

**Limites connues :

- Pas de priorité des opérateurs : `2+3*4` = 20 (gauche-à-droite) au lieu de 14 (priorité *)
- Pas de fonctions mathématiques (sin, cos, sqrt)
- Les parenthèses sont acceptées en validation mais pas interprétées

**Contournement des priorités :

Si vous avez besoin des priorités mathématiques, utilisez l'opérateur `^` pour la puissance et reformulez. Pour un vrai calculator avec priorité, voyez les améliorations proposées.

### 22.2. Echo — Debug et test roundtrip

**Module** : `tools/builtin/echo.nim`
**Fonctions générées** : `echoMessageTool()`

```nim
llmTool "Echo tool for debugging. Returns the input arguments as a formatted string. Useful for testing the tool-calling roundtrip without side effects.":
  proc echoMessage(message: string): Future[string] {.async.} =
    return "Echo: " & message
```

L'outil echo est un outil de **diagnostic**. Il vous permet de vérifier que :

1. L'agent appelle bien des outils (et pas seulement parle)
2. Le formatage des arguments est correct
3. Le roundtrip LLM → callTool → réponse fonctionne

**Usage de test :

```nim
let tools = newToolRegistry()
tools.register(echoMessageTool())

# Si l'agent dit "Appelle echo avec bonjour" et reçoit "Echo: bonjour",
# tout le pipeline est fonctionnel.
```

**Fonction constructeur alternative :

Le module echo expose aussi `echoTool()` qui crée un `Tool` sans utiliser le macro — montrant l'approche manuelle :

```nim
proc echoTool*(): Tool =
  Tool(
    name: "echo",
    description: "Echo for testing",
    schema: %*{
      "type": "object",
      "properties": {"message": {"type": "string"}},
      "required": ["message"]
    },
    action: proc(args: JsonNode): Future[string] {.async, closure.} =
      return "Echo: " & args["message"].getStr()
  )
```

### 22.3. Time — Horodatage multi-format

**Module** : `tools/builtin/time.nim`
**Fonction générée** : `timeNowTool()`

```nim
llmTool "Time tool for timestamps. Useful for logs, reports, timestamps":
  proc timeNow(format: string = "iso8601"): Future[string] {.async.} =
```

**Formats supportés :

| Format | Description | Exemple de sortie |
|--------|-------------|-------------------|
| `iso8601` | Norme ISO 8601 | `2024-12-15T14:30:00+01:00` |
| `rfc2822` | Format email/RFC 2822 | `Sun, 15 Dec 2024 14:30:00 +0100` |
| `unix` | Timestamp Unix (secondes) | `1702645800` |
| `date` | Date uniquement | `2024-12-15` |
| `time` | Heure uniquement | `14:30:00` |

**Exemple :

```nim
tools.register(timeNowTool())

# L'agent peut répondre à :
# User: "Quelle heure est-il ?"
# LLM: appelle timeNow({format: "iso8601"})
# Résultat: "2024-12-15T14:30:00+01:00"
```

### 22.4. Workspace — Opérations fichier sandboxées

**Module** : `tools/builtin/workspace.nim`
**Fonctions générées** : `workspaceListTool()`, `workspaceReadTool()`, `workspaceWriteTool()`

Le workspace est un **bac à sable sécurisé** pour les opérations fichier. L'agent ne peut lire/écrire que dans un répertoire `workspace/` spécifique.

#### WorkspaceConfig — Configuration de sécurité

```nim
type WorkspaceConfig* = object
  root*: string           # Répertoire racine (ex: /home/user/workspace)
  maxReadBytes*: int      # Taille max de lecture (default: 1MB)
  maxWriteBytes*: int     # Taille max d'écriture (default: 1MB)
  allowOverwrite*: bool   # Autoriser l'écrasement (default: false)
  allowHidden*: bool      # Autoriser les fichiers cachés (default: false)
  maxDepth*: int          # Profondeur max d'exploration (default: 3)
  maxFiles*: int          # Nombre max de fichiers listés (default: 100)
```

#### validateWorkspacePath() — Le gardien

```nim
proc validateWorkspacePath*(config: WorkspaceConfig, path: string): tuple[isValid: bool, error: string]
```

Cette fonction applique **5 règles de sécurité** :

```
┌─────────────────────────────────────────────────────┐
│           validateWorkspacePath()                    │
│                                                     │
│  1. Chemins absolus ? ──► REJET                     │
│     "/etc/passwd" → ❌                               │
│                                                     │
│  2. Traversée ".." ? ──► REJET                      │
│     "../../secret" → ❌                              │
│                                                     │
│  3. Fichiers cachés ? ──► REJET (sauf allowHidden)  │
│     ".env" → ❌                                     │
│                                                     │
│  4. Échappement du root ? ──► REJET                 │
│     "subdir/../../.." → ❌ (après résolution)       │
│                                                     │
│  5. Dans le workspace ? ──► OK ✅                  │
│     "src/main.nim" → ✅                             │
└─────────────────────────────────────────────────────┘
```

#### workspaceList — Lister les fichiers

```nim
llmTool "List files in the workspace directory...":
  proc workspaceList(path: string = ".", includeHidden: bool = false): Future[string] {.async.} =
```

Retourne un tableau JSON avec nom, type (file/directory), taille et date de modification.

**Exemple de sortie :

```json
[
  {"name": "main.nim", "type": "file", "size": 2048, "modified": "2024-12-15 10:30:00"},
  {"name": "config", "type": "directory", "size": 0, "modified": ""}
]
```

#### workspaceRead — Lire un fichier

```nim
llmTool "Read a file from the workspace...":
  proc workspaceRead(path: string, maxBytes: int = 1048576): Future[string] {.async.} =
```

- `maxBytes` : Plafond de lecture (capped à 1MB même si le LLM demande plus)
- Les fichiers cachés sont rejetés par défaut
- Les fichiers trop grands sont signalés

#### workspaceWrite — Écrire dans un fichier

```nim
llmTool "Write content to a file in the workspace...":
  proc workspaceWrite(path: string, content: string, allowOverwrite: bool = false): Future[string] {.async.} =
```

- L'écrasement est **désactivé par défaut** — l'agent doit explicitement demander `allowOverwrite: true`
- Le contenu est plafonné à 1MB
- Les répertoires parents sont créés automatiquement si nécessaires

**Exemple d'agent avec workspace :

```nim
let tools = newToolRegistry()
tools.register(workspaceListTool())
tools.register(workspaceReadTool())
tools.register(workspaceWriteTool())

let agent = newAgent(
  name = "CodeWriter",
  provider = newOllamaProvider(model = "codellama"),
  tools = tools,
  config = AgentConfig(maxSteps: 30)
)

# L'agent peut :
# 1. Lister les fichiers du workspace
# 2. Lire le contenu d'un fichier existant
# 3. Créer de nouveaux fichiers
# Mais NE PEUT PAS :
# - Accéder à des fichiers en dehors du workspace
# - Écraser un fichier existant (sauf allowOverwrite=true)
# - Lire des fichiers cachés (.env, .git, etc.)
```

### 22.5. Ajouter vos propres outils intégrés

Le module `builtin.nim` est un simple module d'exportation :

```nim
import ./builtin/[echo, calculator, time, workspace]
export echo, calculator, time, workspace
```

Pour ajouter vos propres outils intégrés :

1. Créez un fichier `tools/builtin/my_tool.nim`
2. Utilisez `llmTool` pour définir l'outil
3. Ajoutez l'import dans `tools/builtin.nim`

**Exemple — Outil de traduction intégré :

```nim
# tools/builtin/translator.nim
import ../../utils/async_compat
import ../../utils/json_compat
import ../registry
import std/strutils

llmTool "Traduit un texte entre différentes langues en utilisant le LLM lui-même":
  proc translateText(text: string, sourceLang: string = "français", targetLang: string = "anglais"): Future[string] {.async.} =
    # Cet outil utilise l'agent lui-même pour traduire
    return "Traduction demandée: " & text & " de " & sourceLang & " vers " & targetLang
```

Puis dans `builtin.nim` :

```nim
import ./builtin/[echo, calculator, time, workspace, translator]
export echo, calculator, time, workspace, translator
```

### 22.6. Améliorations proposées

1. **Calculator avec priorité** : Remplacer le parseur gauche-à-droite par un parseur shunting-yard (Edsger Dijkstra) qui respecte les priorités mathématiques :

```nim
# Au lieu de: 2+3*4 = 20 (actuel)
# Avoir: 2+3*4 = 14 (correct)
```

2. **Workspace avec versionnement** : Chaque écriture crée une version (git-like) avec rollback possible. L'agent peut revenir en arrière.

3. **WebFetch builtin** : Un outil intégré pour récupérer des pages web, avec validation de domaine et limite de taille.

4. **Shell builtin sécurisé** : Un outil qui exécute des commandes shell dans un conteneurisolé, avec liste blanche de commandes autorisées.

5. **DatabaseQuery builtin** : Un outil pour interroger des bases de données SQLite avec des requêtes en lecture seule.

6. **ImageAnalysis builtin** : Pour les modèles avec vision, un outil qui encode une image en base64 et la joint dans le contexte.

---


---

# Partie VI — Swarm & Multi-Agent

Un agent est puissant. Un essaim d'agents est un phénomène émergent. Cette partie couvre l'architecture multi-agent de nimagent : le bus d'événements qui relie les agents, l'acteur qui les encapsule, l'humain dans la boucle, le nœud distribué (NOUVEAU), et des patterns de swarm originaux et stimulants.

---

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne du Chapitre 22

*Cette section est destinée aux contributeurs et utilisateurs avancés.*


---

*Voir aussi : Chapitre 28 (EventBus), Chapitre 29 (SwarmActor), Chapitre 31 (SwarmNode).*


---

## Chapitre 28 — EventBus — Le système nerveux du swarm

### 23.1. SwarmMessage, MessageHandler — Les neurones

L'EventBus est l'architecture Pub/Sub au cœur du swarm. Il permet aux agents de communiquer **sans se connaître** — un agent publie, les abonnés reçoivent.

**SwarmMessage** — L'unité de communication :

```nim
type SwarmMessage* = object
  topic*: string       # Canal de communication (ex: "task.research")
  sender*: string      # Qui envoie (nom de l'agent)
  content*: string     # Le contenu principal (prompt, résultat, question)
  metadata*: JsonNode  # Données structurées optionnelles
```

**MessageHandler** — Le type de la callback :

```nim
type MessageHandler* = proc(msg: SwarmMessage): Future[void] {.closure.}
```

Chaque handler est une closure asynchrone qui reçoit un `SwarmMessage` et retourne `Future[void]`. Elle ne peut pas répondre directement — elle traite le message et peut en publier d'autres.

### 23.2. newEventBus(), subscribe(), publish()

```nim
proc newEventBus*(): EventBus
proc subscribe*(bus: EventBus, topic: string, handler: MessageHandler)
proc publish*(bus: EventBus, topic: string, sender: string, content: string, metadata: JsonNode = newJNull())
```

**newEventBus()** crée un bus vide. **subscribe()** enregistre un handler sur un topic. **publish()** diffuse le message à tous les abonnés du topic.

```
┌───────────────────────────────────────────────────────────────────┐
│                          EventBus                                 │
│                                                                   │
│   subs: Table[string, seq[MessageHandler]]                        │
│                                                                   │
│   "task.research"  ──►  [handler_A, handler_C]                    │
│   "task.writing"  ──►  [handler_B]                                │
│   "result.review" ──►  [handler_A, handler_B, handler_C]         │
│   "human.ask"     ──►  [hitl_handler]                             │
│                                                                   │
│   publish("task.research", "User", "Cherche X") ──►               │
│     handler_A(SwarmMessage(topic:"task.research",...))  ──► async │
│     handler_C(SwarmMessage(topic:"task.research",...))  ──► async│
└───────────────────────────────────────────────────────────────────┘
```

### 23.3. Routage par topic — Le design Pub/Sub

Le Pub/Sub (Publish/Subscribe) est un pattern de **découplage temporel et spatial** :

- **Découplage temporel** : L'envoyeur n'attend pas la réponse. `publish()` est fire-and-forget.
- **Découplage spatial** : L'envoyeur ne sait pas qui reçoit. Les abonnés peuvent changer à tout moment.

**Topics hiérarchiques** — Convention de nommage :

```nim
# Niveaux de topics
"task.research"        # Tâche de recherche
"task.writing"        # Tâche de rédaction
"task.code"           # Tâche de code
"result.research"     # Résultat de recherche
"result.review"       # Résultat de revue
"error.*"             # Toutes les erreurs
"node.heartbeat"      # Battement de cœur des nœuds
"node.discovery"      # Découverte de nouveaux nœuds
"human.ask"           # Question à l'humain
"human.answer"        # Réponse de l'humain
```

**Note** : Actuellement, les topics sont des correspondances exactes. Un abonnement à `"task.*"` ne capte pas `"task.research"`. Les topics wildcard sont une amélioration proposée.

### 23.4. Exemple : Pipeline de traitement séquentiel

```nim
import nimagent
import nimagent/swarm/bus

let bus = newEventBus()

# ─── Agent 1 : Chercheur ───
let chercheur = newAgent(
  name = "Chercheur",
  provider = newOllamaProvider(model = "llama3.2"),
  config = AgentConfig(systemPrompt: "Tu es un chercheur. Trouve des informations factuelles.")
)

# ─── Agent 2 : Rédacteur ───
let redacteur = newAgent(
  name = "Rédacteur",
  provider = newOllamaProvider(model = "llama3.2"),
  config = AgentConfig(systemPrompt: "Tu es un rédacteur. Transforme les notes en texte structuré.")
)

# ─── Abonnement du chercheur au topic "input" ───
bus.subscribe("input", proc(msg: SwarmMessage): Future[void] {.async.} =
  let resultat = await chercheur.run(msg.content)
  # Publier le résultat sur le topic suivant du pipeline
  bus.publish("research.done", "Chercheur", resultat)
)

# ─── Abonnement du rédacteur au topic "research.done" ───
bus.subscribe("research.done", proc(msg: SwarmMessage): Future[void] {.async.} =
  let resultat = await redacteur.run("Rédige un article basé sur ces notes:\n" & msg.content)
  bus.publish("output", "Rédacteur", resultat)
)

# ─── Abonnement au résultat final ───
bus.subscribe("output", proc(msg: SwarmMessage): Future[void] {.async.} =
  echo "📊 RÉSULTAT FINAL:"
  echo msg.content
)

# ─── Lancement du pipeline ───
bus.publish("input", "Utilisateur", "Quelles sont les causes de la révolution industrielle ?")
```

**Flux de messages :

```
Utilisateur ──[input]──► Chercheur ──[research.done]──► Rédacteur ──[output]──► Console
```

### 23.5. Propriétés du bus — Fire-and-forget et asyncCheck

La fonction `publish()` utilise `asyncCheck` pour lancer les handlers :

```nim
for handler in bus.subs[topic]:
  asyncCheck handler(msg)  # N'attend pas la fin !
```

**Implications :

- `publish()` retourne immédiatement — les handlers s'exécutent en parallèle
- Si un handler lève une exception, `asyncCheck` la capture et la signale
- L'ordre d'exécution des handlers n'est **pas garanti** (concurrence asynchrone)

**Pour un pipeline séquentiel**, vous devez chaîner les topics comme dans l'exemple ci-dessus.

### 23.6. Améliorations proposées

1. **Topics wildcard** : `subscribe("task.*", handler)` capture `"task.research"`, `"task.code"`, etc. Implémentation avec `startsWith` ou pattern matching.

2. **Message persistence** : Option pour retenir les messages publiés quand aucun abonné n'existe, et les délivrer quand un abonné s'enregistre (pour la découverte tardive).

3. **Type-safe topics** : Des topics typés (pas seulement string) pour attraper les erreurs de topic au compile-time :

```nim
type Topic[T] = distinct string
let researchTopic: Topic[string] = Topic[string]("task.research")
subscribe(bus, researchTopic, proc(msg: T): Future[void] {.async.} = ...)
```

4. **Message acknowledgement** : Un mécanisme ACK pour que l'envoyeur sache si le message a été reçu et traité.

5. **Bus distribué** : Un bus qui traverse les frontières processus via TCP/WebSocket, pour des essaims multi-machines.

6. **Priorité de messages** : Permettre des messages prioritaires qui coupent la file d'attente.

---

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne — EventBus (`src/swarm/bus.nim`)

```nim
type
  SwarmMessage* = object
    topic*: string
    sender*: string
    content*: string
    metadata*: JsonNode  # Données structurées additionnelles

  MessageHandler* = proc(msg: SwarmMessage): Future[void] {.closure.}

  EventBus* = ref object
    subs: Table[string, seq[MessageHandler]]

proc newEventBus*(): EventBus =
  EventBus(subs: initTable[string, seq[MessageHandler]]())

proc subscribe*(bus: EventBus, topic: string, handler: MessageHandler) =
  if not bus.subs.hasKey(topic):
    bus.subs[topic] = @[]
  bus.subs[topic].add(handler)

proc publish*(bus: EventBus, topic, sender, content: string, metadata: JsonNode = newJNull()) =
  let msg = SwarmMessage(topic: topic, sender: sender, content: content, metadata: metadata)
  if bus.subs.hasKey(topic):
    for handler in bus.subs[topic]:
      asyncCheck handler(msg)
```

**Design : fire-and-forget**  
La méthode `publish` ne bloque pas. Elle appelle `asyncCheck handler(msg)` pour chaque abonné, ce qui lance la tâche en arrière-plan et reprend immédiatement. Si un handler plante (exception), `asyncCheck` capture l'erreur sans la propager — le bus reste stable même si un acteur défaillant reçoit le message.

**Pourquoi pas de `await` dans publish ?**  
Parce que `publish` n'est pas une procédure `async`. Elle est appelée depuis du code synchrone (l'agent exécutant un outil). `asyncCheck` est le moyen de lancer des tâches async depuis du code sync dans Nim.

**Limitation : pas de garantie de livraison**  
Si un handler est lent (ex: requête LLM de 10s), `publish` ne l'attend pas. Le message est "lancé et oublié". Pour une livraison garantie, il faudrait un système de file d'attente persistente (RabbitMQ, Redis Streams).

### Idées d'amélioration (non implémentées)

- **File d'attente persistante** : Remplacer la `seq[MessageHandler]` par un buffer sur disque pour survivre aux redémarrages.
- **Topic hiérarchique** : Support des wildcards (`task.*`, `agent.1.*`) pour s'abonner à des familles de topics.
- **Priorité** : Ajouter un champ `priority` à `SwarmMessage` et trier la file d'attente par priorité avant distribution.



---


*Voir aussi : Chapitre 29 (SwarmActor), Chapitre 30 (HITL), Chapitre 31 (SwarmNode), Chapitre 32 (Patterns).*


---

## Chapitre 29 — SwarmActor — L'agent comme acteur

### 24.1. SwarmActor, newSwarmActor()

Le SwarmActor est un **adaptateur** qui transforme un `Agent` classique en un acteur du swarm. L'agent ReAct ordinaire vit isolé — le SwarmActor le connecte au bus.

```nim
type SwarmActor* = ref object
  agent*: Agent           # L'agent encapsulé
  bus*: EventBus          # Le bus partagé
  inboxTopics*: seq[string]   # Topics que cet acteur écoute
  outboxTopic*: string        # Topic où il publie ses résultats
```

**Constructeur :

```nim
proc newSwarmActor*(agent: Agent, bus: EventBus, inboxTopics: seq[string], outboxTopic: string = ""): SwarmActor
```

- `inboxTopics` : Liste des topics que l'acteur écoute. Quand un message arrive sur l'un de ces topics, l'agent se lance.
- `outboxTopic` : Le topic où publier le résultat. Vide = pas de publication.

### 24.2. start() — La boucle de réaction asynchrone

```nim
proc start*(actor: SwarmActor)
```

Le `start()` est le cœur battant du SwarmActor. Il fait deux choses :

1. **Abonnement** : S'inscrit à chaque topic dans `inboxTopics`
2. **Réaction** : Pour chaque message reçu, lance le cycle ReAct de l'agent

```
┌─────────────────────────────────────────────────────────────┐
│                     SwarmActor.start()                       │
│                                                             │
│  for topic in inboxTopics:                                  │
│    bus.subscribe(topic, handler)                             │
│         │                                                    │
│         ▼                                                    │
│  handler(msg: SwarmMessage) =                                │
│    1. Formate le message en prompt:                          │
│       "Nouvelle tâche de [sender] sur [topic]: content"     │
│    2. agent.run(prompt) ──► response                        │
│    3. Si outboxTopic != "":                                  │
│       bus.publish(outboxTopic, agent.name, response)       │
└─────────────────────────────────────────────────────────────┘
```

**Le cycle complet d'un message :

```
Bus.publish("task.analysis", "User", "Analyse ce texte")
  │
  ├── Actor1 (inbox: ["task.analysis"]) reçoit le message
  │     └── agent.run("Nouvelle tâche de [User] sur [task.analysis]: Analyse ce texte")
  │           └── Response: "L'analyse révèle..."
  │           └── Bus.publish("result.analysis", "Agent1", "L'analyse révèle...")
  │
  └── Actor2 (inbox: ["task.analysis"]) reçoit aussi le message
        └── Traite en parallèle avec sa propre logique
```

### 24.3. Le pattern inbox/outbox — Architecture par canaux

Le pattern inbox/outbox est inspiré des **CSP** (Communicating Sequential Processes) et des **Actors** de la théorie des systèmes distribués.

**Principe** : Chaque acteur a des canaux d'entrée (inbox) et un canal de sortie (outbox). Les canaux forment un **graphe de traitement**.

```
┌──────────────────────────────────────────────────────┐
│            Pipeline en chaine (topologie linéaire)   │
│                                                      │
│  [User] ──► inbox:research ──► [Chercheur]          │
│              outbox: result.research                   │
│                    │                                  │
│                    ▼                                  │
│              inbox:writing ──► [Rédacteur]           │
│              outbox: result.writing                   │
│                    │                                  │
│                    ▼                                  │
│              inbox:review ──► [Réviseur]             │
│              outbox: output                            │
│                    │                                  │
│                    ▼                                  │
│              [Utilisateur]                           │
└──────────────────────────────────────────────────────┘
```

### 24.4. Exemple : Chaîne de traitement à 3 agents

```nim
import nimagent
import nimagent/swarm/[bus, actor]

let bus = newEventBus()

# ─── Création des 3 agents ───
let chercheur = newAgent(
  name = "Chercheur",
  provider = newOllamaProvider(model = "llama3.2"),
  config = AgentConfig(
    maxSteps: 15,
    systemPrompt: "Tu es un chercheur méticuleux. Trouve des faits précis et cites tes sources."
  )
)

let redacteur = newAgent(
  name = "Rédacteur",
  provider = newOllamaProvider(model = "llama3.2"),
  config = AgentConfig(
    maxSteps: 10,
    systemPrompt: "Tu es un rédacteur expert. Transforme les notes en article bien structuré."
  )
)

let reviseur = newAgent(
  name = "Réviseur",
  provider = newOllamaProvider(model = "llama3.2"),
  config = AgentConfig(
    maxSteps: 10,
    systemPrompt: "Tu es un réviseur exigeant. Améliore le style, corrige les erreurs, clarifie le propos."
  )
)

# ─── Création des acteurs ───
let actor1 = newSwarmActor(chercheur, bus, @["input"], "research.done")
let actor2 = newSwarmActor(redacteur, bus, @["research.done"], "writing.done")
let actor3 = newSwarmActor(reviseur, bus, @["writing.done"], "output")

# ─── Démarrage des acteurs ───
actor1.start()
actor2.start()
actor3.start()

# ─── Capture du résultat final ───
bus.subscribe("output", proc(msg: SwarmMessage): Future[void] {.async.} =
  echo "\n📝 RÉSULTAT FINAL (de " & msg.sender & "):"
  echo msg.content
)

# ─── Lancement ───
bus.publish("input", "Utilisateur", "Comment l'imprimerie a-t-elle transformé la société européenne ?")
```

**Trace temporelle :

```
T0: bus.publish("input", ...)
T1: Chercheur reçoit, commence ReAct (15 steps max)
T2: Chercheur publie sur "research.done"
T3: Rédacteur reçoit, écrit l'article
T4: Rédacteur publie sur "writing.done"
T5: Réviseur reçoit, révise et améliore
T6: Réviseur publie sur "output"
T7: Handler de sortie affiche le résultat
```

### 24.5. Topologies avancées avec SwarmActor

**Étoile (1 chef, N travailleurs) :

```nim
let bus = newEventBus()

# Le chef distribue les tâches
let chef = newAgent("Chef", provider, config = AgentConfig(systemPrompt: "Distribue les sous-tâches..."))
let chefActor = newSwarmActor(chef, bus, @["input"], "task.assign")

# N travailleurs écoutent "task.assign"
for i in 1..5:
  let worker = newAgent("Worker" & $i, provider)
  let workerActor = newSwarmActor(worker, bus, @["task.assign"], "task.result")
  workerActor.start()

# Le chef écoute les résultats
chefActor.start()
# ...mais il faut aussi abonner le chef aux résultats
bus.subscribe("task.result", proc(msg: SwarmMessage): Future[void] {.async.} =
  let response = await chef.run("Un travailleur a rendu: " & msg.content & "\nSynthétise.")
  bus.publish("output", "Chef", response)
)
```

**Fan-out + Fan-in (parallèle puis agrégation) :

```nim
# L'utilisateur pose une question
bus.subscribe("input", proc(msg: SwarmMessage): Future[void] {.async.} =
  # Fan-out: publier sur plusieurs topics spécialisés
  bus.publish("task.math", "Router", msg.content)
  bus.publish("task.history", "Router", msg.content)
  bus.publish("task.creative", "Router", msg.content)
)

# 3 spécialistes travaillent en parallèle
# (chacun abonné à son topic)

# Fan-in: un agrégateur collecte les résultats
var results: seq[string] = @[]
bus.subscribe("specialist.result", proc(msg: SwarmMessage): Future[void] {.async.} =
  results.add(msg.content)
  if results.len >= 3:
    let combined = results.join("\n\n---\n\n")
    let finalResponse = await aggregator.run("Combine ces 3 perspectives:\n" & combined)
    bus.publish("output", "Aggregator", finalResponse)
)
```

### 24.6. Améliorations proposées

1. **Feedback loop** : Permettre à un acteur de publier sur un topic qui revient vers lui (avec limite de tours pour éviter les boucles infinies).

2. **Actor pool** : Un groupe d'acteurs identiques qui se partagent les messages d'un topic round-robin pour le load balancing.

3. **Actor lifecycle** : Gérer les transitions `created → starting → running → paused → stopped` avec des événements de lifecycle.

4. **Message transformation** : Des handlers de transformation qui modifient les messages avant qu'ils n'atteignent les acteurs (filtres, enrichissement, traduction).

5. **Backpressure** : Quand un acteur est `nsBusy`, mettre en file d'attente les messages entrants au lieu de les perdre.

---

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne — SwarmActor (`src/swarm/actor.nim`)

```nim
type
  SwarmActor* = ref object
    agent*: Agent
    bus*: EventBus
    inboxTopics*: seq[string]
    outboxTopic*: string

proc newSwarmActor*(agent: Agent, bus: EventBus, inboxTopics: seq[string], outboxTopic: string = ""): SwarmActor =
  result = SwarmActor(
    agent: agent,
    bus: bus,
    inboxTopics: inboxTopics,
    outboxTopic: outboxTopic
  )

proc start*(actor: SwarmActor) =
  for topic in actor.inboxTopics:
    actor.bus.subscribe(topic, proc(msg: SwarmMessage): Future[void] {.async.} =
      let prompt = "Nouvelle tâche de [" & msg.sender & "] sur le sujet [" & msg.topic & "]:\n" & msg.content
      let response = await actor.agent.run(prompt)
      if actor.outboxTopic != "":
        actor.bus.publish(actor.outboxTopic, actor.agent.name, response)
    )
```

**Architecture : pattern Actor + ReAct**  
Chaque `SwarmActor` est un **wrapper** autour d'un `Agent` classique. Il s'abonne à des `inboxTopics` sur le bus. Quand un message arrive, il :
1. Formate le message en un prompt structuré
2. Appelle `actor.agent.run(prompt)` — le cycle ReAct complet
3. Si configuré, publie la réponse sur `outboxTopic`

**Pourquoi `start()` retourne `void` et pas `Future[void]` ?**  
Parce que `bus.subscribe` enregistre une closure. Le cycle ReAct est déclenché **lazily** quand un message arrive sur le bus, pas au moment de `start()`. L'appel à `start()` est donc synchrone — il enregistre juste l'écouteur.

**Point de vigilance : le handler est une closure**  
La closure capture `actor` (qui est un `ref`). Cela signifie que l'acteur reste en mémoire tant que le bus existe, même si vous n'avez plus de référence explicite à `actor` dans votre code. C'est correct pour un swarm longue durée, mais peut causer une fuite de mémoire si vous créez des milliers d'acteurs temporaires sans désinscrire leurs handlers.

### Idées d'amélioration (non implémentées)

- **Supervision** : Si `actor.agent.run()` crashe, un superviseur redémarre l'acteur automatiquement (pattern Erlang/OTP).
- **Souscription dynamique** : `actor.subscribe("new/topic")` à chaud, sans recréer l'acteur.
- **Load balancing** : Un pool d'acteurs partageant la même inbox, avec un round-robin pour répartir les messages.



---

*Voir aussi : Chapitre 28 (EventBus), Chapitre 30 (HITL), Chapitre 31 (SwarmNode).*


---

## Chapitre 30 — Human-in-the-Loop — L'humain dans la boucle

### 25.1. Architecture HITL asynchrone

Le module `human_in_the_loop.nim` résout un problème fondamental des systèmes multi-agents : **comment un agent peut-il poser une question à un humain sans bloquer l'ensemble du swarm ?

La réponse est une architecture **promesse/résolution** :

```
┌───────────────────────────────────────────────────────────────┐
│                   Human-in-the-Loop                           │
│                                                               │
│  Agent: "J'ai besoin d'aide"                                  │
│    │                                                           │
│    ├── askHuman("Confirmez-vous la suppression ?")             │
│    │     │                                                     │
│    │     ├── 1. Crée une promesse (Future[string])            │
│    │     ├── 2. Publie sur "human.ask"                        │
│    │     └── 3. await la promesse (SUSPENDU)                  │
│    │                                                           │
│    ├── Pendant ce temps, les autres agents                    │
│    │   du swarm continuent à fonctionner !                    │
│    │                                                           │
│    └── [Terminal] L'humain tape sa réponse                    │
│          │                                                     │
│          └── 4. promise.complete("Oui")                       │
│                │                                               │
│                └── L'agent reprend instantanément !            │
│                    return "Oui"                                │
└───────────────────────────────────────────────────────────────┘
```

### 25.2. initHITL() — Brancher l'humain au bus

```nim
when not defined(useChronos):
  proc initHITL*(bus: EventBus)
```

`initHITL()` fait deux choses :

1. **Abonne un handler** au topic `"human.ask"` sur le bus
2. **Stocke le bus** dans une `threadvar` globale pour que l'outil `askHuman` puisse y accéder

Le handler intercepte les requêtes, affiche un prompt dans le terminal, lit la réponse avec `readLine()`, et **accomplit la promesse** — ce qui réveille instantanément l'agent en attente.

### 25.3. L'outil askHuman — Le LLM demande de l'aide

```nim
llmTool "Demande une information, une decision ou une validation a l'utilisateur humain.":
  proc askHuman(question: string): Future[string] {.async.} =
    if globalBus == nil:
      return "Erreur système : Aucun humain n'est connecté"

    nextAskId += 1
    let id = $nextAskId

    # Créer la promesse
    let promise = newFuture[string]("human_response_" & id)
    pendingAsks[id] = promise

    # Publier la demande
    globalBus.publish("human.ask", "Agent", question, %*{"id": id})

    # Attendre (sans bloquer les autres agents !)
    return await promise
```

**Mécanisme clé** : L'outil crée un `Future[string]` et l'enregistre dans une table globale (`pendingAsks`). Quand l'humain répond, le handler `initHITL` appelle `promise.complete(reponse)`, ce qui résout le `Future` et réveille l'agent.

### 25.4. Flux de communication asynchrone complet

```nim
import nimagent
import nimagent/swarm/[bus, actor, human_in_the_loop]

let bus = newEventBus()

# ─── Initialiser HITL ───
initHITL(bus)

# ─── Agent avec outil askHuman ───
let tools = newToolRegistry()
tools.register(askHumanTool())  # Généré par llmTool dans human_in_the_loop.nim

let agent = newAgent(
  name = "CautiousAgent",
  provider = newOllamaProvider(model = "llama3.2"),
  tools = tools,
  config = AgentConfig(
    maxSteps: 20,
    systemPrompt: "Tu es un assistant prudent. Avant chaque action irréversible, demande confirmation à l'humain avec askHuman."
  )
)

# ─── Acteur qui écoute les tâches ───
let actor = newSwarmActor(agent, bus, @["task"], "result")
actor.start()

# ─── Abonnement au résultat ───
bus.subscribe("result", proc(msg: SwarmMessage): Future[void] {.async.} =
  echo "Résultat: " & msg.content
)

# ─── Envoi d'une tâche ───
bus.publish("task", "System", "Supprime les fichiers temporaires du répertoire /tmp/workspace")
# L'agent va appeler askHuman("Voulez-vous vraiment supprimer les fichiers ?")
# L'humain voit le prompt dans le terminal et répond
# L'agent poursuit en fonction de la réponse
```

### 25.5. Mode Chronos — Placeholder

Quand `defined(useChronos)`, le HITL fournit un placeholder qui retourne un message d'erreur au lieu de vraie interaction :

```nim
# Mode Chronos
proc initHITL*(bus: EventBus) =
  echo "[HITL] Mode Chronos - Non implémenté"

llmTool "Demande une information (placeholder).":
  proc askHuman(question: string): Future[string] {.async.} =
    await sleepAsync(100.milliseconds)
    return "[HITL] Mode Chronos - Non disponible"
```

C'est une limitation connue : Chronos impose `raises: []` sur les closures, ce qui est incompatible avec le pattern `readLine()` de la version asyncdispatch.

### 25.6. HITL multi-canal — Au-delà du terminal

Le pattern HITL n'est pas limité au terminal. Vous pouvez créer des handlers pour d'autres canaux :

**HITL Slack/Discord :

```nim
proc initSlackHITL*(bus: EventBus, webhookUrl: string) =
  bus.subscribe("human.ask", proc(msg: SwarmMessage): Future[void] {.async.} =
    # 1. Envoyer la question sur Slack
    let payload = %*{"text": "🤖 " & msg.sender & " demande: " & msg.content}
    # await postJson(webhookUrl, payload)  # Implementation HTTP
    
    # 2. Poller les réponses (ou utiliser un webhook entrant)
    # 3. Accomplir la promesse avec la réponse
  )
```

**HITL Web UI :

```nim
proc initWebHITL*(bus: EventBus) =
  # Handler qui pousse les questions vers une WebSocket
  # et écoute les retours sur une autre WebSocket
  bus.subscribe("human.ask", proc(msg: SwarmMessage): Future[void] {.async.} =
    let id = msg.metadata["id"].getStr()
    # Envoyer via WebSocket au dashboard
    # Quand la réponse arrive, l'accomplir
  )
```

### 25.7. Améliorations proposées

1. **HITL Chronos** : Implémenter un HITL compatible Chronos en utilisant `chronos.stream.transport` au lieu de `readLine()`, avec un canal de communication non bloquant.

2. **HITL timeout** : Ajouter un délai maximum d'attente. Si l'humain ne répond pas dans les N secondes, l'outil retourne un message par défaut :

```nim
llmTool "Demande avec timeout":
  proc askHumanTimed(question: string, timeoutSec: int = 30): Future[string] {.async.} =
    # await avec race: ask ou sleep
    ...
```

3. **HITL batch** : Grouper plusieurs questions en une seule intervention humaine (5 questions → 1 prompt au lieu de 5).

4. **Multi-humain HITL** : Supporter plusieurs humains simultanés avec routage par rôle (admin pour les opérations critiques, reviewer pour le contenu, etc.).

5. **HITL avec vote** : Quand plusieurs humains sont disponibles, attendre une majorité de réponses avant de continuer (pattern consensus).

6. **Audit trail HITL** : Logger chaque intervention humaine (question, réponse, timestamp) pour la conformité et le débogage.

---

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne — Human in the Loop (`src/swarm/human_in_the_loop.nim`)

#### Le mécanisme de promesse async (`pendingAsks`)

```nim
when not defined(useChronos):   ## Asyncdispatch uniquement
  var pendingAsks {.threadvar.}: Table[string, Future[string]]
  var globalBus {.threadvar.}: EventBus
  var nextAskId {.threadvar.}: int

  proc initHITL*(bus: EventBus) =
    globalBus = bus
    pendingAsks = initTable[string, Future[string]]()

    bus.subscribe("human.ask", proc(msg: SwarmMessage): Future[void] {.async.} =
      echo "\n========================================="
      echo "👨‍💻 [INTERVENTION REQUISE par ", msg.sender, "]"
      echo "Question : ", msg.content
      stdout.write("> Ta réponse : ")
      stdout.flushFile()
      let reponse = stdin.readLine()

      if msg.metadata.hasKey("id"):
        let id = msg.metadata["id"].getStr()
        if pendingAsks.hasKey(id):
          pendingAsks[id].complete(reponse)   ## ← Réveille l'agent suspendu !
          pendingAsks.del(id)
    )
```

**Le pattern "Future as a Promise" :**  
Quand l'outil `askHuman` est appelé, il crée une `Future[string]` via `newFuture[string]()` et l'enregistre dans `pendingAsks`. Puis il `return await promise` — l'exécution s'arrête là.  
Quand l'humain répond, `pendingAsks[id].complete(reponse)` réveille la Future. L'agent reprend exactement où il s'était arrêté.

**Pourquoi `threadvar` ?**  
`pendingAsks` est une variable locale au thread (`threadvar`). Cela garantit que si vous lancez plusieurs agents dans des threads différents, chacun a son propre registre de questions en attente. En mode single-thread, c'est équivalent à une variable globale.

#### L'outil `askHuman`

```nim
llmTool "Demande une information, une decision ou une validation a l'utilisateur humain.":
  proc askHuman(question: string): Future[string] {.async.} =
    if globalBus == nil:
      return "Erreur système : Aucun humain n'est connecté."

    nextAskId += 1
    let id = $nextAskId
    let promise = newFuture[string]("human_response_" & id)
    pendingAsks[id] = promise

    globalBus.publish("human.ask", "Agent", question, %*{"id": id})

    return await promise    ## ← Suspension jusqu'à réponse humaine
```

**Point de vigilance : pas de timeout**  
Si l'humain ne répond jamais, la `Future` reste suspendue éternellement. L'agent reste bloqué sur `await promise`. Il faudrait un mécanisme de timeout (via `withTimeout`) pour éviter les agents zombies.

### Idées d'amélioration (non implémentées)

- **Timeout configurable** : `await withTimeout(promise, 60_000)` — si l'humain ne répond pas dans 60s, retourner une erreur.
- **Multi-humain** : Routage par rôle (`human.admin`, `human.reviewer`) selon la nature de la question.
- **Batching** : Grouper 5 questions en une seule intervention, au lieu de 5 prompts séparés.
- **Interface web HITL** : Remplacer `stdin.readLine()` par une interface web (WebSocket) pour permettre l'intervention à distance.



---

*Voir aussi : Chapitre 29 (SwarmActor), Chapitre 31 (SwarmNode), Chapitre 32 (Patterns).*


---

## Chapitre 31 — Node : l'unité souveraine de l'essaim

> *Un Node est un citoyen du réseau. Il a une identité, des compétences, des voisins, et le droit de refuser.*

Le module `swarm/node.nim` introduit **SwarmNode** — un nœud autonome dans un essaim distribué. Là où `SwarmActor` est un simple enveloppe-agent (inbox → agent → outbox), le **Node** est une entité riche avec identité, découvrabilité, routage, santé et métadonnées.

## 26.1 — Pourquoi Node quand SwarmActor existe déjà ?

| Aspect | SwarmActor | SwarmNode |
|--------|-----------|-----------|
| Identité | Héritée de l'agent | Propre (nodeId) |
| Capacités | Aucune déclaration | Déclarées avec confiance |
| Voisins | Inconnu | Table de NeighborInfo |
| Routage | Fixe (inbox→outbox) | Dynamique (routeTo par capacité) |
| Santé | Aucun suivi | Heartbeat + isHealthy |
| Découverte | Aucune | Gossip (discovery, retirement) |
| États | Aucun | 6 états (Offline → Ready → Busy → Degraded → Stopped) |
| Topologie | Aucun rôle | leader/worker/relay/observer |

**En résumé** : SwarmActor = exécutant aveugle. SwarmNode = citoyen souverain de l'essaim.

## 26.2 — Types fondamentaux

### NodeState — Les 6 états d'un nœud

```
┌──────────┐    start()    ┌──────────┐    ready    ┌───────┐
│ Offline  │──────────────▶│ Starting │──────────▶│ Ready │
└──────────┘              └──────────┘            └───┬───┘
                                                       │
                              ┌────────────────────────┤
                              │ tâche entrante         │ voisin perdu
                              ▼                        ▼
                          ┌──────┐               ┌──────────┐
                          │ Busy │               │ Degraded │
                          └──┬───┘               └─────┬────┘
                             │ tâche finie              │ récupéré
                             ▼                          ▼
                          ┌───────┐              ┌────────┐    stop()    ┌─────────┐
                          │ Ready │              │ Ready  │─────────────▶│ Stopped │
                          └───────┘              └────────┘              └─────────┘
```

```nim
type NodeState* = enum
  nsOffline    ## Nœud à l'arrêt
  nsStarting   ## Initialisation en cours
  nsReady      ## Prêt à recevoir
  nsBusy       ## En cours de traitement
  nsDegraded   ## Opérationnel mais capacité réduite
  nsStopped    ## Arrêté proprement
```

### NodeCapability — Déclaration de compétence

```nim
type NodeCapability* = object
  name*: string        ## ex: "research", "coding", "review"
  description*: string ## Description humaine
  confidence*: float   ## Auto-évaluation 0.0–1.0
```

Le champ `confidence` est clé : un nœud peut declaring `("coding", "Nim expert", 0.9)` et `("python", "Python basic", 0.3)`. Le routeur utilise cette confiance pour choisir le meilleur nœud.

### NeighborInfo — Perception des voisins

```nim
type NeighborInfo* = object
  nodeId*: string
  lastSeen*: float     ## epochTime du dernier heartbeat
  capabilities*: seq[string]  ## Noms des capacités offertes
  latency*: float      ## Latence estimée en ms
  reliability*: float  ## Score historique 0.0–1.0
```

Chaque nœud maintient sa propre vue du réseau. C'est un modèle **partiellement distribué** : aucun nœud n'a la vue complète, mais les heartbeats et le gossip propagent l'information.

### GossipKind — Les 6 types de messages de gossip

```nim
type GossipKind* = enum
  gkHeartbeat     ## "Je suis vivant"
  gkDiscovery     ## "Me voici"
  gkCapability   ## "Je sais maintenant faire X"
  gkStateChange  ## "Je suis maintenant busy"
  gkRetirement   ## "Au revoir"
  gkNeighborList ## "Voici qui je connais"
```

## 26.3 — SwarmNode : le type principal

```nim
type SwarmNode* = ref object
  nodeId*: string                    ## Identité unique
  agent*: Agent                      ## L'agent sous-jacent
  bus*: EventBus                     ## Bus de communication partagé
  state*: NodeState                  ## État courant
  capabilities*: seq[NodeCapability] ## Compétences déclarées
  inboxTopics*: seq[string]          ## Topics d'écoute
  outboxTopic*: string               ## Topic de publication
  neighbors*: Table[string, NeighborInfo]  ## Table de routage
  metadata*: JsonNode                ## Métadonnées arbitraires
  heartbeatIntervalMs*: int          ## Intervalle heartbeat (défaut: 5000)
  lastHeartbeat*: float              ## Dernier heartbeat envoyé
  messageCount*: int                 ## Total messages traités
  startTime*: float                  ## Moment du démarrage
  topologyRole*: string             ## "leader", "worker", "relay", "observer"
```

Le champ `topologyRole` permet de structurer l'essaim : un nœud leader peut prendre des décisions, un relay peut transmettre des messages, un observer peut collecter des métriques.

## 26.4 — Constructeur : newSwarmNode

```nim
proc newSwarmNode*(
  agent: Agent,
  bus: EventBus,
  capabilities: seq[NodeCapability] = @[],
  inboxTopics: seq[string] = @[],
  outboxTopic: string = "",
  heartbeatIntervalMs: int = 5000,
  topologyRole: string = "worker"
): SwarmNode
```

Le `nodeId` est dérivé du nom de l'agent : `agent.name & "_" & $hash(agent.name)`.

### Exemple : Créer un nœud chercheur

```nim
import nimagent/swarm/node
import nimagent/swarm/bus
import nimagent/agent
import nimagent/providers/ollama

let bus = newEventBus()

let chercheur = newSwarmNode(
  agent = newAgent("Chercheur", newOllamaProvider(model="qwen3:8b")),
  bus = bus,
  capabilities = @[
    NodeCapability(name: "research", description: "Recherche approfondie", confidence: 0.85),
    NodeCapability(name: "summarize", description: "Synthèse de documents", confidence: 0.7)
  ],
  inboxTopics = @["task.research"],
  outboxTopic = "result.research",
  topologyRole = "worker"
)
```

## 26.5 — Gestion des capacités

### addCapability / removeCapability

```nim
proc addCapability*(node: SwarmNode, cap: NodeCapability)
proc removeCapability*(node: SwarmNode, capName: string)
```

`addCapability` announce aussi la nouvelle capacité sur le bus via `node.capability` topic :

```nim
node.bus.publish("node.capability", node.nodeId, cap.name,
  %*{"description": cap.description, "confidence": cap.confidence})
```

### getCapabilities / hasCapability / getCapabilityConfidence

```nim
proc getCapabilities*(node: SwarmNode): seq[string]
proc hasCapability*(node: SwarmNode, capName: string): bool
proc getCapabilityConfidence*(node: SwarmNode, capName: string): float
```

`getCapabilityConfidence` retourne 0.0 si la capacité n'existe pas — utile pour le routage :

```nim
let conf = node.getCapabilityConfidence("coding")
if conf > 0.5:
  echo "Ce nœud peut coder avec confiance ", conf
```

## 26.6 — Gestion des voisins

### addNeighbor / removeNeighbor / getNeighbor

```nim
proc addNeighbor*(node: SwarmNode, info: NeighborInfo)
proc removeNeighbor*(node: SwarmNode, neighborId: string)
proc getNeighbor*(node: SwarmNode, neighborId: string): Option[NeighborInfo]
```

`getNeighbor` retourne un `Option[NeighborInfo]` — type sûr, pas de nil :

```nim
if let neighbor = node.getNeighbor("Coder_x7f3b"); neighbor.isSome:
  echo "Voisin trouvé : ", neighbor.get().nodeId
  echo "Fiabilité : ", neighbor.get().reliability
```

### findNeighborsWithCapability

```nim
proc findNeighborsWithCapability*(node: SwarmNode, capName: string): seq[NeighborInfo]
```

Cherche tous les voisins qui offrent une capacité spécifique. Essentiel pour le routage :

```nim
let codeurs = node.findNeighborsWithCapability("coding")
echo "Codeurs disponibles : ", codeus.len
for c in codeurs:
  echo "  ", c.nodeId, " (fiabilité: ", c.reliability, ")"
```

### getNeighborCount

```nim
proc getNeighborCount*(node: SwarmNode): int
```

Simple compteur. Utile pour les diagnostics.

## 26.7 — Routage

### routeTo — Le cerveau du routage

```nim
proc routeTo*(node: SwarmNode, targetCapability: string): string
```

Algorithme de sélection :
1. Trouve tous les voisins avec la capacité demandée
2. Trie par **fiabilité décroissante**, puis **latence croissante
3. Retourne le nodeId du meilleur candidat ("" si aucun)

```nim
let targetId = node.routeTo("coding")
if targetId != "":
  node.bus.publish("task.coding", node.nodeId, "Code ce module", %*{"target": targetId})
else:
  echo "Aucun codeur disponible dans mon voisinage"
```

### broadcastToNeighbors

```nim
proc broadcastToNeighbors*(node: SwarmNode, topic: string,
                           content: string, metadata: JsonNode = newJNull())
```

Envoie à tous les voisins via le bus. Utile pour les annonces globales :

```nim
node.broadcastToNeighbors("announcement", "Nouvelle version disponible")
```

## 26.8 — Santé et Heartbeat

### heartbeat

```nim
proc heartbeat*(node: SwarmNode)
```

Publie un heartbeat complet sur le bus :

```nim
node.bus.publish("node.heartbeat", node.nodeId, $node.state, %*{
  "capabilities": node.getCapabilities(),
  "messageCount": node.messageCount,
  "uptime": $(epochTime() - node.startTime),
  "topologyRole": node.topologyRole
})
```

### isHealthy

```nim
proc isHealthy*(node: SwarmNode): bool
```

Un nœud est sain si :
- Son état n'est pas `nsOffline` ni `nsStopped`
- Son dernier heartbeat date de moins de 3× `heartbeatIntervalMs`

```nim
if node.isHealthy():
  echo "Nœud en bonne santé"
else:
  echo "⚠ Nœud indisponible ou stale"
```

### checkNeighborHealth

```nim
proc checkNeighborHealth*(node: SwarmNode, staleThresholdMs: int = 15000)
```

Nettoie les voisins stalés (dernier heartbeat > seuil) et publie un événement `node.neighbor_lost` pour chacun :

```nim
node.checkNeighborHealth(staleThresholdMs = 30000)  # 30s de tolérance
```

## 26.9 — Cycle de vie : start / stop

### start()

```nim
proc start*(node: SwarmNode)
```

Le démarrage effectue 4 actions cruciales :

1. **Souscription aux inboxTopics** : Chaque message déclenche `agent.run()`, l'état passe Busy→Ready
2. **Souscription à "node.discovery"** : Détecte les nouveaux nœuds, les ajoute aux voisins
3. **Souscription à "node.heartbeat"** : Met à jour `lastSeen` des voisins existants
4. **Annonce de soi** : Publie sur "node.discovery" avec capacités et rôle topologique

```nim
# Détail de la boucle inbox :
bus.subscribe(topic, proc(msg: SwarmMessage): Future[void] {.async.} =
  node.messageCount += 1
  node.state = nsBusy
  let prompt = "Message de [" & msg.sender & "] sur [" & msg.topic & "]:\n" & msg.content
  let response = await node.agent.run(prompt)
  if node.outboxTopic != "":
    node.bus.publish(node.outboxTopic, node.nodeId, response)
  node.state = nsReady
)
```

### stop()

```nim
proc stop*(node: SwarmNode)
```

Arrêt gracieux : publie un `node.retirement` avec statistiques finales :

```nim
node.bus.publish("node.retirement", node.nodeId, "Node stopping", %*{
  "finalMessageCount": node.messageCount,
  "uptime": $(epochTime() - node.startTime)
})
```

## 26.10 — Statistiques et métadonnées

### getStats

```nim
proc getStats*(node: SwarmNode): JsonNode
```

Retourne un snapshot complet :

```nim
echo node.getStats()
# {
#   "nodeId": "Chercheur_3847291",
#   "state": "nsReady",
#   "capabilities": ["research", "summarize"],
#   "neighborCount": 3,
#   "messageCount": 42,
#   "uptime": "3600.123",
#   "topologyRole": "worker",
#   "healthy": true
# }
```

### setMetadata / getMetadata

```nim
proc setMetadata*(node: SwarmNode, key: string, value: JsonNode)
proc getMetadata*(node: SwarmNode, key: JsonNode): JsonNode
```

Stockage clé-valeur arbitraire pour les extensions :

```nim
node.setMetadata("version", %"2.1.0")
node.setMetadata("priority", %5)
node.setMetadata("tags", %*["urgent", "review"])

let tags = node.getMetadata("tags")
```

## 26.11 — Exemple complet : Essaim de 3 nœuds avec découverte

```nim
import nimagent
import nimagent/swarm/[bus, node]

# ── 1. Bus partagé ──
let bus = newEventBus()

# ── 2. Créer les nœuds ──
let chercheur = newSwarmNode(
  agent = newAgent("Chercheur", newOllamaProvider(model="qwen3:8b")),
  bus = bus,
  capabilities = @[NodeCapability(name: "research", description: "Recherche", confidence: 0.9)],
  inboxTopics = @["task.research"],
  outboxTopic = "result.research",
  topologyRole = "worker"
)

let codeur = newSwarmNode(
  agent = newAgent("Codeur", newOllamaProvider(model="deepseek-coder-v2:16b")),
  bus = bus,
  capabilities = @[NodeCapability(name: "coding", description: "Code Nim", confidence: 0.85)],
  inboxTopics = @["task.coding"],
  outboxTopic = "result.coding",
  topologyRole = "worker"
)

let reviewer = newSwarmNode(
  agent = newAgent("Reviewer", newOllamaProvider(model="qwen3:8b")),
  bus = bus,
  capabilities = @[NodeCapability(name: "review", description: "Revue code", confidence: 0.8)],
  inboxTopics = @["task.review"],
  outboxTopic = "result.review",
  topologyRole = "observer"
)

# ── 3. Démarrage (discovery + heartbeat automatiques) ──
chercheur.start()
codeur.start()
reviewer.start()

# ── 4. Vérifier la découverte mutuelle ──
echo "Chercheur connaît ", chercheur.getNeighborCount(), " voisins"
echo "Codeur connaît ", codeur.getNeighborCount(), " voisins"

# ── 5. Routage dynamique ──
let targetId = chercheur.routeTo("coding")
echo "Pour coder, le Chercheur envoie à : ", targetId

# ── 6. Vérification santé ──
chercheur.heartbeat()
chercheur.checkNeighborHealth()

# ── 7. Stats ──
echo chercheur.getStats()
echo codeur.getStats()
echo reviewer.getStats()
```

```
Résultat attendu :
Chercheur connaît 2 voisins
Codeur connaît 2 voisins
Pour coder, le Chercheur envoie à : Codeur_x7f3b
{"nodeId":"Chercheur_3847291","state":"nsReady","capabilities":["research"],"neighborCount":2,...}
```

## 26.12 — Node vs SwarmActor : quand utiliser quoi ?

| Scénario | Utiliser |
|----------|----------|
| Pipeline séquentiel fixe | SwarmActor |
| Essaim avec découverte dynamique | SwarmNode |
| Besoin de routage par capacité | SwarmNode |
| Topologie mesh/décentralisée | SwarmNode |
| Simple proxy inbox→agent→outbox | SwarmActor |
| Surveillance de santé | SwarmNode |
| Multi-rôles (leader/worker/relay) | SwarmNode |
| Essaim de 2-3 agents simple | SwarmActor |
| Essaim de 10+ agents | SwarmNode |

## Améliorations proposées

1. **Heartbeat automatique** : Actuellement `heartbeat()` doit être appelé manuellement. Ajouter une boucle async qui bat automatiquement :

```nim
proc startHeartbeatLoop*(node: SwarmNode): Future[void] {.async.} =
  while node.state notin {nsOffline, nsStopped}:
    node.heartbeat()
    await sleepAsync(node.heartbeatIntervalMs)
```

2. **Routage multi-sauts** : `routeTo` ne cherche que parmi les voisins directs. Ajouter un routage en profondeur : si aucun voisin direct n'a la capacité, interroger les voisins de voisins (TTL limité) :

```nim
proc routeToDFS*(node: SwarmNode, cap: string, maxHops: int = 3): string =
  # Parcours en largeur dans le réseau de voisins
  ...
```

3. **Metric de fiabilité adaptative** : Actuellement `reliability` est statique (initialisé à 1.0). Calculer automatiquement la fiabilité à partir du ratio heartbeat reçu/attendu et du taux de réponse aux messages :

```nim
proc updateReliability*(node: SwarmNode, neighborId: string) =
  let n = node.neighbors[neighborId]
  let expectedBeats = (epochTime() - n.lastSeen) / (node.heartbeatIntervalMs / 1000.0)
  # Ratio = beats reçus / beats attendus
  ...
```

4. **Priorité des messages** : Ajouter un champ `priority` aux SwarmMessage et traiter en priorité les messages haute priorité dans la boucle inbox.

5. **Persistence des voisins** : Sauvegarder la table des voisins sur disque et la restaurer au redémarrage pour que les nœuds retrouvent leurs pairs après un reboot.

6. **Chiffrement inter-nœuds** : Intégrer le module `harness/encryption.nim` pour chiffrer les communications gossip.

---

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne — Swarm Node (`src/swarm/node.nim`)

#### Types fondamentaux

```nim
type
  NodeState* = enum
    nsOffline, nsStarting, nsReady, nsBusy, nsDegraded, nsStopped

  NodeCapability* = object
    name*: string
    description*: string
    confidence*: float   ## 0.0–1.0 auto-évaluation

  NeighborInfo* = object
    nodeId*: string
    lastSeen*: float
    capabilities*: seq[string]
    latency*: float
    reliability*: float   ## 0.0–1.0 historique

  SwarmNode* = ref object
    nodeId*: string
    agent*: Agent
    bus*: EventBus
    state*: NodeState
    capabilities*: seq[NodeCapability]
    neighbors*: Table[string, NeighborInfo]
    heartbeatIntervalMs*: int
    lastHeartbeat*: float
    messageCount*: int
    topologyRole*: string   ## "leader", "worker", "relay", "observer"

  GossipKind* = enum
    gkHeartbeat, gkDiscovery, gkCapability, gkStateChange,
    gkRetirement, gkNeighborList
```

**Design : autonomie + discoverability**  
Chaque `SwarmNode` est autonome (décide quoi traiter et quand) et déclare ses capacités via `NodeCapability.confidence`. Si un nœud dit `confidence: 0.9` pour "research", un routeur peut lui confier les requêtes de recherche.

#### Gossip protocol — Heartbeat

```nim
proc startGossip*(node: SwarmNode) {.async.} =
  while node.state != nsStopped:
    let gossip = GossipMessage(
      kind: gkHeartbeat,
      senderId: node.nodeId,
      payload: %*{
        "timestamp": epochTime(),
        "state": $node.state,
        "capabilities": node.capabilities.mapIt(it.name)
      }
    )
    for id, neighbor in node.neighbors:
      await sendGossipTo(neighbor, gossip)
    await sleepAsync(node.heartbeatIntervalMs)
```

**Pourquoi le gossip ?**  
Plutôt que de maintenir une liste centralisée de tous les nœuds, chaque nœud sait seulement de ses voisins. Les informations se propagent par « rumeur » : A connaît B et C, B connaît C et D, donc A découvre D indirectement. C'est scalable à des milliers de nœuds sans hub central.

**Point de vigilance : `neighbors` n'est jamais purgé**  
Si un nœud meurt sans envoyer `gkRetirement`, ses voisins le gardent dans `neighbors` pour toujours. Il faut une purge périodique : `if now - lastSeen > 60s: del(node.neighbors[id])`.

### Idées d'amélioration (non implémentées)

- **Purge automatique des voisins morts** : Supprimer un voisin si `lastSeen > 3 * heartbeatInterval`.
- **Réputation décentralisée** : Chaque nœud maintient un score de réputation pour chaque voisin basé sur la qualité de ses réponses (accuracy, latence).
- **Sharding de tâches** : Un nœud "leader" décompose une tâche complexe en sous-tâches et les distribue aux nœuds "workers" par capacité.
- **Consensus byzantin** : Pour les décisions critiques (ex: mise à jour d'un outil), exiger un vote à 2/3 des nœuds (PBFT).



---

*Voir aussi : Chapitre 29 (SwarmActor), Chapitre 30 (HITL), Chapitre 32 (Patterns).*


---

## Chapitre 32 — Patterns d'essaim : idées stimulantes, ludiques et originales

> *L'essaim n'est pas qu'un pipeline. C'est un écosystème. Voici 12 façons de le penser autrement.*

Ce chapitre explore des patrons d'essaim qui sortent des sentiers battus. Pas que des pipelines chercheur→rédacteur→réviseur. Des idées qui font réfléchir, qui sont amusantes, ou qui ouvrent des directions inattendues.

---

## 27.1 — Le Marché aux Compétences (Capability Market)

**Concept** : Les nœuds sont des marchands sur un marché. Chacun vend ses compétences. Les clients (autres nœuds ou humains) achètent des services avec des tokens fictifs.

```
┌─────────────────────────────────────────────────────┐
│                    MARCHÉ                            │
│                                                     │
│  🏪 Codeur — "coding" à 3 tokens/mot               │
│  🏪 Chercheur — "research" à 2 tokens/page          │
│  🏪 Reviewer — "review" à 1 token/100 lignes        │
│  🏪 Créatif — "brainstorm" à 5 tokens/idée          │
│                                                     │
│  💰 Acheteur = n'importe quel nœud avec budget      │
│  📊 Prix dynamiques : offre/demande                 │
└─────────────────────────────────────────────────────┘
```

```nim
type MarketNode = ref object
  node: SwarmNode
  wallet: int          ## Tokens disponibles
  pricing: Table[string, int]  ## compétence → prix par unité

proc buyService*(buyer: MarketNode, capability: string, budget: int,
                 marketBus: EventBus): Future[string] {.async.} =
  ## Cherche le fournisseur le moins cher pour cette compétence
  let sellers = buyer.node.findNeighborsWithCapability(capability)
  if sellers.len == 0: return "Aucun fournisseur disponible"

  # Trier par prix croissant
  var best: NeighborInfo = sellers[0]
  var bestPrice = int.high
  for s in sellers:
    if buyer.node.hasCapability(s.nodeId): continue  # Ne pas s'acheter à soi-même
    let price = marketPricing[s.nodeId].getOrDefault(capability, 100)
    if price < bestPrice:
      bestPrice = price
      best = s

  if bestPrice > budget:
    return "Budget insuffisant (nécessaire: " & $bestPrice & ", disponible: " & $budget & ")"

  buyer.wallet -= bestPrice
  # Payer le vendeur
  marketBus.publish("market.payment", buyer.node.nodeId,
    $bestPrice, %*{"recipient": best.nodeId, "capability": capability})

  # Envoyer la demande
  marketBus.publish("task." & capability, buyer.node.nodeId,
    "Service demandé (budget: " & $budget & ")", %*{"buyer": buyer.node.nodeId})

  return "Service acheté auprès de " & best.nodeId & " pour " & $bestPrice & " tokens"
```

**Pourquoi c'est intéressant** : Le pricing dynamique reflète la rareté. Si un seul nœud sait coder en Rust, ses prix montent naturellement. L'essaim s'auto-régule économiquement.

---

## 27.2 — La Bibliothèque Vivante (Living Library)

**Concept** : Chaque nœud est un "livre" sur un sujet. Un lecteur (l'humain ou un agent orchestrateur) pose des questions, et les livres "luisent" selon leur pertinence, comme des bougies dans une bibliothèque sombre.

```nim
type LivingBook = ref object
  node: SwarmNode
  title: string          ## ex: "Le Guide du Nim"
  glowLevel: float      ## 0.0-1.0, augmente quand le livre est interrogé
  readCount: int

proc questionToLibrary*(books: seq[LivingBook], question: string,
                        bus: EventBus): Future[string] {.async.} =
  ## Pose une question à toute la bibliothèque. Les livres les plus
  ## pertinents luisent plus fort (activation sémantique).

  var bestBook: LivingBook = nil
  var bestScore = -1.0

  for book in books:
    # Utiliser la similarité cosinus entre la question et le titre/description
    let score = book.node.getCapabilityConfidence("knowledge_" & book.title)
    if score > bestScore:
      bestScore = score
      bestBook = book

  if bestBook != nil:
    bestBook.glowLevel = min(1.0, bestBook.glowLevel + 0.2)  # Le livre "brille"
    bestBook.readCount += 1
    bus.publish("library.glow", bestBook.node.nodeId, bestBook.title,
      %*{"glow": bestBook.glowLevel, "reads": bestBook.readCount})

    return await bestBook.node.agent.run(question)
  return "Aucun livre pertinent trouvé"
```

**Visuel** : Imaginez un dashboard où les livres sont des bougies. Plus un livre est consulté, plus sa flamme est haute. Les livres non consultés s'éteignent progressivement (décroissance temporelle du glow).

---

## 27.3 — L'Essaim Miroir (Mirror Swarm)

**Concept** : Deux essaims identiques travaillent sur le même problème en parallèle. Puis ils se "regardent" et comparent leurs réponses. Les divergences deviennent des sujets de réflexion approfondie.

```
   Essaim A                    Essaim B
  ┌─────────┐               ┌─────────┐
  │ Coder1  │──┐        ┌──│ Coder1' │
  │ Seeker1 │──┤  MIRROR ├──│ Seeker1'│
  │ Review1 │──┘   LENS  └──│ Review1'│
  └─────────┘               └─────────┘
       │                         │
       ▼                         ▼
    Résultat A               Résultat B
       │                         │
       └─────────┬───────────────┘
                 ▼
          ┌─────────────┐
          │  DÉBATEUR   │
          │ Compare A/B  │
          │ Divergences? │
          └─────────────┘
```

```nim
proc mirrorRun*(swarmA, swarmB: seq[SwarmNode], prompt: string,
                bus: EventBus): Future[JsonNode] {.async.} =
  ## Exécute le même prompt dans deux essaims indépendants
  let resultA = await runSwarm(swarmA, prompt, bus)
  let resultB = await runSwarm(swarmB, prompt, bus)

  # Comparer
  let debater = newAgent("Débateur", newOllamaProvider(model="qwen3:8b"))
  let comparison = await debater.run(
    "Compare ces deux réponses. Identifie les divergences importantes :\n\n" &
    "Réponse A: " & resultA & "\n\nRéponse B: " & resultB
  )

  return %*{
    "resultA": resultA,
    "resultB": resultB,
    "divergence": comparison,
    "agreement": resultA == resultB
  }
```

**Application** : Test de robustesse. Si les deux essaims convergent, confiance haute. S'ils divergent, creuser la question.

---

## 27.4 — Le Bazar Persan (Persian Bazaar)

**Concept** : Inspiré du modèle du software "The Cathedral and the Bazaar". Les nœuds ne sont pas ordonnés hiérarchiquement, mais fonctionnent comme des marchands dans un bazar oriental — ils crient leurs offres, négocient, et le meilleur gagne.

```nim
proc bazaarNegotiate*(bus: EventBus, task: string,
                      bazaarNodes: seq[SwarmNode]): Future[string] {.async.} =
  ## 1. Crier la demande sur le bazar
  bus.publish("bazaar.call", "coordinator", task)

  ## 2. Chaque nœud "crie" sa proposition
  var proposals: seq[tuple[nodeId: string, pitch: string, price: float]] = @[]

  for node in bazaarNodes:
    let relevant = node.findNeighborsWithCapability(task)  # Auto-évaluation
    if relevant.len > 0 or node.hasCapability(task):
      let pitch = await node.agent.run(
        "En une phrase, pourquoi es-tu le meilleur pour : " & task &
        " ? (Confiance auto-déclarée : " & $node.getCapabilityConfidence(task) & ")"
      )
      proposals.add((node.nodeId, pitch, node.getCapabilityConfidence(task)))

  ## 3. Le coordinateur choisit (enchère) — meilleur rapport qualité/prix
  proposals.sort(proc(a, b: auto): int = cmp(b.price, a.price))  # Confiance = monnaie

  if proposals.len > 0:
    let winner = proposals[0]
    bus.publish("bazaar.award", "coordinator", winner.nodeId)
    return "Contrat attribué à " & winner.nodeId & " : " & winner.pitch
  return "Aucun volontaire sur le bazar"
```

---

## 27.5 — L'Essaim Évolutif (Evolutionary Swarm)

**Concept** : Mutation + sélection naturelle appliquées aux prompts système des nœuds.

```
Génération 0:  [Prompt A] [Prompt B] [Prompt C] [Prompt D]
                     │         │         │         │
                  Score: 3    Score: 7   Score: 2   Score: 5
                     │         │                   │
                     ✗      ┌───┘               ┌───┘
                            │                   │
Génération 1:        [Prompt B']  [Prompt B'']  [Prompt D']
                    (muté de B)   (crossover B+D) (muté de D)
```

```nim
type EvolvingSwarm = ref object
  population: seq[SwarmNode]
  bus: EventBus
  generation: int
  fitnessFunc: proc(result: string): float

proc evolve*(swarm: EvolvingSwarm, task: string): Future[seq[SwarmNode]] {.async.} =
  ## Exécute la tâche sur toute la population, évalue, sélectionne, mute
  var scores: seq[tuple[node: SwarmNode, score: float]] = @[]

  for node in swarm.population:
    let result = await node.agent.run(task)
    let score = swarm.fitnessFunc(result)
    scores.add((node, score))

  scores.sort(proc(a, b: auto): int = cmp(b.score, a.score))

  # Top 50% survive
  let survivors = scores[0 ..< max(1, scores.len div 2)]

  # Reproduction: copier + muter le systemPrompt
  var newPopulation: seq[SwarmNode] = @[]
  for s in survivors:
    newPopulation.add(s.node)  # Le survivant reste
    # Mutation : le survivant génère un "enfant" muté
    let mutatedPrompt = await s.node.agent.run(
      "Modifie légèrement ce prompt système pour le rendre meilleur. " &
      "Garde le sens mais change la forme :\n" & s.node.agent.config.systemPrompt
    )
    let child = newSwarmNode(
      agent = newAgent(s.node.nodeId & "_child",
                       newOllamaProvider(),
                       config = AgentConfig(systemPrompt: mutatedPrompt)),
      bus = swarm.bus
    )
    newPopulation.add(child)

  swarm.population = newPopulation
  swarm.generation += 1
  return newPopulation
```

**Pourquoi c'est fascinant** : Après N générations, les prompts système des nœuds convergent vers des formulations optimales pour la tâche — sans qu'aucun humain n'ait jamais écrit le prompt final.

---

## 27.6 — Le Jeu de Rôles Distribué (Distributed Roleplay)

**Concept** : Les nœuds jouent des personnages avec des personnalités et des objectifs contradictoires. Le résultat émerge du dialogue, pas de la coordination.

```nim
type RoleplayNode = ref object
  node: SwarmNode
  character: string     ## "Le Conservative", "L'Innovateur", "Le Pragmatic"
  secretGoal: string    ## Objectif caché que les autres ne connaissent pas

proc roleplayScene*(actors: seq[RoleplayNode], scenario: string,
                    bus: EventBus): Future[string] {.async.} =
  ## Chaque acteur reçoit le scénario + sa fiche de personnage
  ## et improvise dans son rôle
  var transcript = ""

  for round in 0 ..< 5:  # 5 tours de table
    for actor in actors:
      let prompt = actor.character &
        "\nScénario: " & scenario &
        "\nTon but secret: " & actor.secretGoal &
        "\nTranscription jusqu'ici:\n" & transcript &
        "\nÀ toi de parler :"

      let line = await actor.node.agent.run(prompt)
      transcript &= "\n[" & actor.node.nodeId & "]: " & line

  return transcript
```

**Exemple** : Débat sur l'architecture d'un système :
- "L'Architecte" veut une solution élégante et théorique
- "Le DevOps" veut quelque chose de déployable demain
- "La Sécurité" veut tout verrouiller
- "Le Product Owner" veut le maximum de features

Le résultat est souvent plus riche qu'un simple brainstorm, car les conflits forcent la créativité.

---

## 27.7 — L'Essaim Immunitaire (Immune Swarm)

**Concept** : Inspiré du système immunitaire. Les nœuds "anticorps" patrouillent et détectent les anomalies. Quand un nœud "pathogène" (qui produit des résultats incorrects) est détecté, il est neutralisé.

```nim
type ImmuneCell = ref object
  node: SwarmNode
  cellType: string  ## "T-Killer", "T-Helper", "B-Cell", "Macrophage"

proc immunePatrol*(cells: seq[ImmuneCell], bus: EventBus) =
  ## Les macrophages inspectent les messages transitant sur le bus.
  ## Les T-Cells vérifient les réponses des agents.
  ## Les B-Cells produisent des "anticorps" (filtres) après exposition.

  bus.subscribe("result.*", proc(msg: SwarmMessage): Future[void] {.async.} =
    # Vérifier si le résultat est "sain"
    for cell in cells:
      if cell.cellType == "T-Killer":
        let verdict = await cell.node.agent.run(
          "Ce résultat contient-il des erreurs évidentes ? Réponds OUI/NON :\n" & msg.content
        )
        if "OUI" in verdict:
          bus.publish("immune.kill", cell.node.nodeId, msg.sender,
            %*{"reason": "Résultat suspect", "originalContent": msg.content})
```

**Usage** : Auto-réparation. Si un modèle délire (hallucination), l'essaim immunitaire le neutralise et redemande une réponse.

---

## 27.8 — La Cartographie Cognitive (Cognitive Cartography)

**Concept** : Les nœuds explorent un espace de problèmes et "dessinent" une carte. Chaque réponse est un point sur la carte. Les zones inexplorées attirent l'attention.

```nim
type CognitiveMap = ref object
  explored: Table[string, float]   ## sujet → score de compréhension (0.0-1.0)
  frontiers: seq[string]           ## Zones frontières non explorées

proc exploreFrontier*(mapper: CognitiveMap, node: SwarmNode): Future[string] {.async.} =
  ## Choisit la frontière la plus intéressante et l'explore
  if mapper.frontiers.len == 0: return "Carte complète !"

  let frontier = mapper.frontiers.shuffle()[0]
  let result = await node.agent.run(
    "Explore ce sujet en profondeur : " & frontier
  )
  mapper.explored[frontier] = 0.7  # Première exploration
  mapper.frontiers.keepItIf(it != frontier)

  # L'exploration peut révéler de nouvelles frontières
  let newFrontiers = await node.agent.run(
    "Quels sous-sujets mériteraient d'être explorés après : " & frontier & " ?"
  )
  # Ajouter les nouvelles frontières
  for f in newFrontiers.split("\n"):
    let trimmed = f.strip()
    if trimmed.len > 0 and trimmed notin mapper.explored:
      mapper.frontiers.add(trimmed)

  return result
```

**Visualisation** : Une carte de la connaissance avec des continents (sujets explorés), des îles (sujets peu explorés), et des mers (sujets inconnus). Les nœuds sont des navires d'exploration.

---

## 27.9 — L'Essaim Jazz (Jazz Improvisation)

**Concept** : Inspiré du jazz — un nœud "mène" (pose le thème), les autres "improvisent" dessus. Pas de partition, juste des règles d'harmonie.

```nim
proc jazzSession*(leader: SwarmNode, sidemen: seq[SwarmNode],
                  theme: string, bus: EventBus): Future[string] {.async.} =
  ## Le leader pose le thème
  let head = await leader.agent.run("Pose un thème créatif sur : " & theme)

  var solos: seq[string] = @[head]

  ## Chaque sideman improvise en réaction
  for sideman in sidemen:
    let context = "Thème : " & head & "\n\nSolo précédent : " & solos[^1]
    let solo = await sideman.agent.run(
      "Improvise sur ce thème. Sois créatif et surprenant, mais reste cohérent :\n" & context
    )
    solos.add(solo)

  ## Le leader reprend pour conclure
  let finale = await leader.agent.run(
    "Conclusion créative reprenant le thème et les solos :\n" &
    solos.join("\n---\n")
  )

  return finale
```

**Usage créatif** : Génération de scénarios, d'idées marketing, de designs — tout ce qui bénéficie de la créativité émergente.

---

## 27.10 — L'Essaim Ant Colony (Optimisation par Phéromones)

**Concept** : Les nœuds déposent des "phéromones" sur les solutions réussies. Les autres nœuds suivent les phéromones. Les phéromones s'évaporent avec le temps.

```nim
type PheromoneTrail = ref object
  quality: float       ## Force de la phéromone (qualité de la solution)
  timestamp: float     ## Quand elle a été déposée
  evaporateRate: float ## Taux d'évaporation par seconde

proc depositPheromone*(trail: var Table[string, PheromoneTrail],
                       solution: string, quality: float) =
  trail[solution] = PheromoneTrail(
    quality: quality,
    timestamp: epochTime(),
    evaporateRate: 0.01  # 1% par seconde
  )

proc evaporate*(trail: var Table[string, PheromoneTrail]) =
  let now = epochTime()
  var toRemove: seq[string] = @[]
  for path, phero in trail:
    let age = now - phero.timestamp
    let remaining = phero.quality * (1.0 - phero.evaporateRate * age)
    if remaining <= 0.01:
      toRemove.add(path)
    else:
      trail[path].quality = remaining
  for r in toRemove:
    trail.del(r)

proc followPheromone*(trail: Table[string, PheromoneTrail]): string =
  ## Retourne le chemin avec la phéromone la plus forte
  var best = ""
  var bestQuality = 0.0
  for path, phero in trail:
    if phero.quality > bestQuality:
      bestQuality = phero.quality
      best = path
  return best
```

**Application** : Optimisation de prompts, de stratégies de recherche, de chemins de résolution. Les solutions qui marchent attirent naturellement plus de nœuds.

---

## 27.11 — L'Essaim Neural (Réseau de Neurones Distribué)

**Concept** : Chaque nœud est un "neurone" avec des poids synaptiques. Le bus est le milieu de propagation. L'apprentissage modifie les poids de connexion.

```nim
type NeuralSynapse = ref object
  source: string
  target: string
  weight: float  ## 0.0-1.0 : force de connexion
  bias: float    ## Seuil d'activation

type NeuralSwarm = ref object
  neurons: seq[SwarmNode]
  synapses: seq[NeuralSynapse]
  bus: EventBus

proc activate*(swarm: NeuralSwarm, input: string): Future[string] {.async.} =
  ## Propagation avant (forward pass) dans le réseau de neurones-essaim
  ## Seuls les neurones dont l'input dépasse le biais de leurs synapses s'activent

  var activeNeurons: seq[string] = @[]

  # Couche d'entrée : les premiers nœuds reçoivent l'input
  for i, neuron in swarm.neurons:
    if i < 3:  # 3 neurones d'entrée
      let activation = await neuron.agent.run("Évalue la pertinence de : " & input)
      activeNeurons.add(neuron.nodeId)

  # Propagation à travers les synapses
  for synapse in swarm.synapses:
    if synapse.source in activeNeurons:
      let target = swarm.neurons.filterIt(it.nodeId == synapse.target)
      if target.len > 0:
        let result = await target[0].agent.run(
          "Poursuis ce raisonnement (poids: " & $synapse.weight & ") :\n" & input
        )
        activeNeurons.add(synapse.target)

  # Couche de sortie
  let outputNeuron = swarm.neurons[^1]
  return await outputNeuron.agent.run("Synthèse finale de : " & input)
```

**Pourquoi c'est stimulant** : L'essaim se comporte comme un réseau de neurones — mais chaque "neurone" est un LLM complet. C'est un méta-réseau : un réseau de réseaux.

---

## 27.12 — Le Concours de Beauté Keynesien (Keynesian Beauty Contest)

**Concept** : Chaque nœud doit deviner ce que les autres nœuds vont répondre, pas ce qui est objectivement correct. (Inspiré du concours de beauté de Keynes et des marchés financiers.)

```nim
proc keynesianContest*(nodes: seq[SwarmNode], question: string,
                       rounds: int = 3, bus: EventBus): Future[JsonNode] {.async.} =
  ## Round 1: Chaque nœud répond objectivement
  ## Round 2: Chaque nœud prédit la réponse moyenne des autres
  ## Round 3: Chaque nœud prédit la prédiction de la prédiction
  var answers: seq[Table[string, string]] = @[]

  for round in 0 ..< rounds:
    var roundAnswers = initTable[string, string]()
    for node in nodes:
      let prompt = if round == 0:
        question
      else:
        "Au tour précédent, les autres agents ont répondu :\n" &
        answers[^1].pairs.toSeq().mapIt(it[1]).join("\n") &
        "\n\nQuelle réponse moyenne penses-tu que les autres vont donner ?"

      let answer = await node.agent.run(prompt)
      roundAnswers[node.nodeId] = answer
    answers.add(roundAnswers)

  # Calculer la convergence
  return %*{
    "rounds": answers.mapIt(it.pairs.toSeq().mapIt(it[1])),
    "convergence": answers[^1].values.toSeq()
  }
```

**Pourquoi c'est intellectuellement riche** : Ça modélise exactement les marchés financiers, les enchères, et les jeux stratégiques. Les agents doivent "penser à ce que les autres pensent que les autres pensent" — récursion infinie tronquée à N tours.

---

## Synthèse des 12 patterns

| Pattern | Type | Originalité | Complexité | Usage réel |
|---------|------|-------------|-----------|-----------|
| Marché aux Compétences | Économique | ★★★★★ | Moyen | Allocation dynamique de ressources |
| Bibliothèque Vivante | Artistique | ★★★★☆ | Simple | Veille documentaire, RAG créatif |
| Essaim Miroir | Vérification | ★★★★★ | Moyen | Robustesse, divergence detection |
| Bazar Persan | Négociation | ★★★★☆ | Moyen | Orchestration décentralisée |
| Essaim Évolutif | Biologique | ★★★★★ | Complexe | Optimisation de prompts, meta-learning |
| Jeu de Rôles | Créatif | ★★★★☆ | Simple | Débat, brainstorm, design |
| Essaim Immunitaire | Sécurité | ★★★★★ | Complexe | Auto-réparation, hallucination detection |
| Cartographie Cognitive | Exploration | ★★★★☆ | Moyen | Veille, audit de connaissances |
| Essaim Jazz | Artistique | ★★★★★ | Simple | Créativité émergente |
| Ant Colony | Optimisation | ★★★★☆ | Complexe | Routing, optimisation de stratégie |
| Essaim Neural | Connectionniste | ★★★★★ | Très complexe | Meta-apprentissage |
| Concours Keynesien | Stratégique | ★★★★★ | Moyen | Modélisation de marchés, théorie des jeux |

**Le fil rouge** : Chaque pattern traite l'essaim non pas comme un pipeline mécanique, mais comme un **écosystème** où l'émergence, la compétition, la coopération et l'adaptation produisent des résultats qu'aucun nœud seul ne pourrait atteindre.

---
---

# Partie VII — Avancé

Modules transversaux : compétences, traçage, sécurité.

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne — Patterns du swarm (`src/swarm/node.nim`)

#### Topologies déclarées par rôle

```nim
type
  SwarmNode* = ref object
    nodeId*: string
    topologyRole*: string   ## "leader", "worker", "relay", "observer"
    neighbors*: Table[string, NeighborInfo]
    capabilities*: seq[NodeCapability]
```

Le champ `topologyRole` est une **déclaration** : le nœud annonce son rôle mais il n'y a pas d'imposition centrale. Un nœud peut être "leader" pour un sous-ensemble de tâches et "worker" pour d'autres. C'est de l'auto-organisation.

#### Cœur du gossip protocol

```nim
type
  GossipKind* = enum
    gkHeartbeat     ## "Je suis vivant"
    gkDiscovery     ## "Je suis nouveau"
    gkCapability    ## "J'ai une nouvelle capacité"
    gkStateChange   ## "Je change d'état"
    gkRetirement    ## "Je quitte le swarm"
    gkNeighborList  ## "Voici qui je connais"

  GossipMessage* = object
    kind*: GossipKind
    senderId*: string
    payload*: JsonNode
```

**Pourquoi 6 types de gossip ?**  
Plutôt qu'un seul message générique, typiser les messages permet de filtrer et traiter chaque type différemment. Le `gkNeighborList` est particulièrement puissant : chaque nœud partage sa table de voisins, permettant à un nouveau nœud de découvrir rapidement le réseau sans contacter un annuaire central.

#### Détection de panne

```nim
type
  NeighborInfo* = object
    nodeId*: string
    lastSeen*: float
    latency*: float          ## Estimation en ms
    reliability*: float     ## 0.0–1.0 historique
```

Un nœud est considéré comme **mort** si `epochTime() - lastSeen > 3 * heartbeatInterval`. Le champ `reliability` est un score historique : chaque succès augmente de 0.01, chaque échec diminue de 0.05 (avec un floor à 0).

#### Patterns non codés en dur

Le code source de nimagent ne **fixe pas** la topologie (anneau, étoile, maille). Il fournit simplement :
1. Les rôles (`topologyRole`)
2. La table des voisins (`neighbors`)
3. La propagation par gossip (`gkNeighborList`)

C'est au **développeur** d'instancier une topologie spécifique en configurant `neighbors` lors du join.

### Idées d'amélioration (non implémentées)

- **Émergence de topologie** : Les nœuds commencent sans voisins et se connectent dynamiquement selon la latence mesurée (protocole « small-world » de Kleinberg).
- **Gossip anti-entropy** : Périodiquement, deux nœuds échangent leurs tables et fusionnent les divergences — comme les anti-entropy repairs de Cassandra.
- **Quorum-based decisions** : Pour les mises à jour globales (ex: ajout d'un outil), exiger un quorum de 2/3 des nœuds actifs.



---

*Voir aussi : Chapitre 31 (SwarmNode), Chapitre 40 (Production), Chapitre 50 (Consensus).*


---

## Chapitre 33 — Skills : injecter l'expertise dans l'agent

> *Un agent sans compétences est un généraliste. Avec des Skills, il devient un spécialiste à la demande.*

Le module `skills/skill_manager.nim` fournit un système léger pour charger des fichiers Markdown contenant des expertise et les injecter dans le contexte de l'agent. C'est le mécanisme le plus simple et le plus puissant pour spécialiser un agent : écrivez un fichier `.md`, posez-le dans un dossier, et l'agent le sait.

## 28.1 — Philosophie des Skills

Les Skills sont des **fichiers Markdown** contenant du savoir, des instructions, ou des exemples. Ils sont :

- **Non-code** : Un skill est un texte, pas un programme. N'importe qui peut en écrire un.
- **Composable** : Les skills se chargent ensemble et forment un "bagage" de l'agent.
- **Dynamique** : Chargez les skills au démarrage ou à la volée.

```
skills/
├── nim_expert.md       ← Expertise Nim
├── architect.md        ← Architecture logicielle
├── reviewer.md         ← Revue de code
└── debug_tricks.md     ← Techniques de débogage
```

## 28.2 — Types

### Skill

```nim
type Skill* = object
  name*: string       ## Nom du skill (nom du fichier sans extension)
  content*: string   ## Contenu Markdown complet
  category*: string  ## Catégorie (défaut: "general")
```

### SkillManager

```nim
type SkillManager* = ref object
  skills*: seq[Skill]     ## Liste des compétences chargées
  skillDir*: string       ## Répertoire des fichiers .md (défaut: "skills")
```

## 28.3 — Constructeur

```nim
proc newSkillManager*(skillDir: string = "skills"): SkillManager
```

Crée un SkillManager vide. Le répertoire `skillDir` sera consulté au premier `loadSkills()`.

```nim
let sm = newSkillManager()               # Répertoire par défaut: "skills"
let sm2 = newSkillManager("docs/expertise")  # Répertoire personnalisé
```

## 28.4 — loadSkills : charger les compétences

```nim
proc loadSkills*(sm: SkillManager)
```

Parcourt le répertoire `skillDir`, charge tous les fichiers `.md`, et peuple `sm.skills`. Si le répertoire n'existe pas, `sm.skills` reste vide (pas d'erreur).

```nim
sm.loadSkills()
echo "Compétences chargées : ", sm.skills.len
for skill in sm.skills:
  echo "  - ", skill.name, " (", skill.content.len, " caractères)"
```

**Important** : `loadSkills()` réinitialise `sm.skills` à chaque appel. Si vous ajoutez de nouveaux fichiers dans le répertoire après le premier chargement, appelez `loadSkills()` à nouveau pour les détecter.

## 28.5 — getSkillPrompt : le prompt d'injection

```nim
proc getSkillPrompt*(sm: SkillManager): string
```

Génère le bloc de texte à injecter dans le contexte de l'agent :

```
--- COMPÉTENCES ACTIVES ---

### nim_expert
[contenu du fichier nim_expert.md]

### architect
[contenu du fichier architect.md]

--- FIN COMPÉTENCES ---
```

Si aucun skill n'est chargé, retourne `""` (chaîne vide).

**Comment c'est utilisé** : L'Agent appelle `agent.skills.getSkillPrompt()` dans `agent.run()`, et le résultat est passé via `ragContext` à `memory.buildContext()`. Les compétences sont visibles par l'agent à chaque cycle.

## 28.6 — getSkill : récupérer une compétence par nom

```nim
proc getSkill*(sm: SkillManager, name: string): string
```

Retourne le contenu du skill nommé, ou `""` si inexistant.

```nim
let nimContent = sm.getSkill("nim_expert")
if nimContent.len > 0:
  echo "Compétence Nim trouvée : ", nimContent.len, " caractères"
else:
  echo "Compétence Nim non trouvée"
```

## 28.7 — Workflow complet : Créer et utiliser des Skills

### Étape 1 : Créer les fichiers de compétences

```bash
mkdir -p skills
cat > skills/nim_expert.md << 'EOF'
# Expertise Nim

## Règles de base
- Toujours utiliser `result` pour les valeurs de retour
- Préférer les `type` avec constructeurs explicites
- Utiliser les `Option[T]` au lieu de nil
- Les `async` doivent utiliser `Chronos` si disponible

## Style de code
- Indentation: 2 espaces
- Noms de types: PascalCase
- Noms de procs: camelCase
- Noms de constantes: PascalCase (pas ALL_CAPS en Nim)

## Erreurs courantes
- Ne pas oublier `{.async.}` sur les procs async
- `await` ne fonctionne que dans les procs async
- Les `ref object` sont alloués sur le tas
EOF

cat > skills/reviewer.md << 'EOF'
# Reviewer de Code

## Critères de revue
1. **Correction** : Le code fait-il ce qui est demandé ?
2. **Sécurité** : Y a-t-il des injections, des fuites, des accès non contrôlés ?
3. **Performance** : Complexité temporelle acceptable ?
4. **Lisibilité** : Un nouveau développeur comprend-il le code ?
5. **Idiomaticité** : Le code est-il idiomatique Nim ?

## Format de revue
Pour chaque point, noter : ✅ Conforme, ⚠️ Attention, ❌ Problème
EOF
```

### Étape 2 : Utiliser dans un agent

```nim
import nimagent

let skills = newSkillManager("skills")
skills.loadSkills()

let agent = newAgent(
  "CodeurExpert",
  newOllamaProvider(model="deepseek-coder-v2:16b"),
  skills = skills,
  config = AgentConfig(systemPrompt: "Tu es un expert codeur Nim.")
)

# L'agent a maintenant accès à nim_expert.md et reviewer.md
let code = await agent.run("Écris un module de cache LRU en Nim")
# Le code généré sera influencé par les compétences chargées !
```

## 28.8 — Injection manuelle : sans SkillManager

Si vous voulez injecter du contexte sans fichier, vous pouvez modifier le `systemPrompt` directement :

```nim
let expert = await readFile("mes_connaissances.md")
agent.setSystemPrompt(expert)
```

Ou utiliser `getSkillPrompt()` pour construire un RAG personnalisé :

```nim
let skillBlock = skills.getSkillPrompt()
let fullContext = agent.memory.buildContext(ragContext = skillBlock)
```

## 28.9 — Skills vs Memory : quand utiliser quoi ?

| Critère | Skills | Memory (MemoryHistory) |
|---------|--------|----------------------|
| Nature | Savoir statique (documentation) | Conversation dynamique |
| Persistence | Fichiers .md modifiables manuellement | JSON sauvegardé par saveToDisk |
| Quand l'injecter | Avant chaque cycle (dans ragContext) | Dans l'historique des messages |
| Qui l'écrit | L'humain | L'agent (via addMessage) |
| Taille | Peut être long (1-50 KB par fichier) | Doit rester compact (compactContext) |
| Modification | Éditez le fichier .md et rechargez | L'agent modifie sa mémoire |

**Règle d'or** : Skills = ce que l'agent *sait*. Memory = ce que l'agent *se souvient*.

## 28.10 — Exemple avancé : Agent avec Skills dynamiques

```nim
import nimagent
import std/os

# ── Créer des compétences à la volée ──
proc createSkillFile*(dir, name, content: string) =
  createDir(dir)
  writeFile(dir / name & ".md", content)

# Créer une compétence spécifique au projet
createSkillFile("skills", "project_context", """
# Contexte du projet: ChatBot E-commerce

## Architecture
- Frontend: React + TypeScript
- Backend: Nim + Jester
- DB: PostgreSQL avec pgvector
- Queue: Redis

## Conventions
- API REST avec versionnage /v1/
- JWT pour l'authentification
- Tests avec testament
""")

createSkillFile("skills", "security_rules", """
# Règles de sécurité

## Interdictions
- Jamais de SQL brut (toujours parameterized queries)
- Jamais de mots de passe en clair
- Pas de CORS * en production

## Obligations
- Rate limiting sur tous les endpoints publics
- Validation des entrées avec schema
- Logging des opérations sensibles
""")

# ── Agent avec compétences projet ──
let skills = newSkillManager("skills")
skills.loadSkills()

let agent = newAgent(
  "DevSecOps",
  newOllamaProvider(model="qwen3:8b"),
  skills = skills,
  config = AgentConfig(
    systemPrompt: "Tu es un développeur et expert sécurité pour ce projet.",
    enableTracing: true
  )
)

# L'agent connaît le contexte du projet ET les règles de sécurité
let response = await agent.run(
  "Comment implémenter l'endpoint /v1/users/login ?"
)
```

## Améliorations proposées

1. **Catégorisation réelle** : Le champ `category` est toujours "general". Implémenter une détection automatique de catégorie via le contenu du fichier ou via un frontmatter YAML :

```markdown
---
category: security
priority: high
tags: [auth, crypto]
---
# Règles de sécurité
...
```

```nim
proc parseFrontmatter*(content: string): (JsonNode, string) =
  ## Extrait le YAML frontmatter entre --- et retourne (metadata, content)
  ...
```

2. **Priorité et ordre** : Les skills sont injectés dans l'ordre du filesystem. Ajouter un champ `priority` pour contrôler l'ordre d'injection :

```nim
type Skill* = object
  name*: string
  content*: string
  category*: string
  priority*: int  ## 0 = le plus important (injecté en premier)
```

3. **Skills conditionnels** : Charger des skills en fonction du contexte de la conversation :

```nim
proc loadContextualSkills*(sm: SkillManager, context: string) =
  ## Charge uniquement les skills pertinents pour ce contexte
  for skill in sm.skills:
    if skill.isRelevantTo(context):
      sm.activeSkills.add(skill)
```

4. **Compilations de Skills** : Pour les longs fichiers de compétence, générer un résumé de 100 mots via LLM au chargement, et injecter le résumé au lieu du texte complet. Le texte complet n'est injecté que quand l'agent le demande explicitement (RAG à deux niveaux).

5. **Skills en tant qu'outils** : Permettre à l'agent de découvrir et charger de nouveaux skills en cours d'exécution via un outil dédié :

```nim
llmTool "Charge une compétence additionnelle pour enrichir tes connaissances":
  proc loadAdditionalSkill(skillName: string): Future[string] {.async.} =
    let skill = agent.skills.getSkill(skillName)
    if skill.len > 0: return "Compétence chargée : " & skillName
    return "Compétence non trouvée : " & skillName
```

6. **Veille automatique** : Surveiller le répertoire `skillDir` avec `inotify` ou un poll périodique. Quand un fichier est modifié, recharger automatiquement les skills sans redémarrage.

---

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne — Skill Manager (`src/skills/skill_manager.nim`)

#### Chargement des compétences

```nim
type
  Skill* = object
    name*: string
    content*: string
    category*: string

  SkillManager* = ref object
    skills*: seq[Skill]
    skillDir*: string   ## Répertoire des fichiers .md

proc loadSkills*(sm: SkillManager) =
  sm.skills = @[]
  if not dirExists(sm.skillDir): return
  for kind, path in walkDir(sm.skillDir):
    if kind == pcFile and path.endsWith(".md"):
      let name = extractFilename(path).changeFileExt("")
      sm.skills.add(Skill(
        name: name,
        content: readFile(path),
        category: "general"
      ))
```

**Conception : fichiers Markdown comme compétences**  
Chaque fichier `.md` dans `skills/` est une compétence. Le nom du fichier est le nom de la compétence, le contenu est le texte injecté. Cela permet de gérer les compétences dans Git, de les versionner, et de les éditer avec n'importe quel éditeur Markdown.

#### Injection dans le prompt

```nim
proc getSkillPrompt*(sm: SkillManager): string =
  if sm.skills.len == 0: return ""
  result = "\n--- COMPÉTENCES ACTIVES ---\n"
  for skill in sm.skills:
    result &= "\n### " & skill.name & "\n" & skill.content & "\n"
  result &= "--- FIN COMPÉTENCES ---\n"
```

**Où est injecté ce prompt ?**  
Dans `agent.nim`, avant chaque appel LLM :
```nim
agent.skills.loadSkills()
let skillPrompt = agent.skills.getSkillPrompt()
let context = agent.memory.buildContext(ragContext = skillPrompt)
```

Les compétences sont donc traitées comme un **RAG context** supplémentaire. Elles apparaissent dans le `systemPrompt` (via `buildContext`), pas comme des messages `User` ou `Assistant`. Cela leur donne une importance élevée car le LLM pondère le `System` plus fortement.

### Idées d'amélioration (non implémentées)

- **Chargement conditionnel** : Activer les compétences uniquement si le prompt de l'utilisateur correspond à un tag (ex: ne charger "git_expert" que si le prompt contient "git").
- **Hiérarchie de compétences** : `skills/programming/nim.md` → compétence « nim » dans la catégorie « programming ».
- **Versionnement des compétences** : Détecter si un fichier `.md` a changé (via `hash` ou `lastModified`) et recharger uniquement les modifiés.
- **Génération automatique** : Un agent qui analyse les conversations et génère automatiquement un fichier `.md` de compétence quand il identifie un pattern récurrent.



---

*Voir aussi : Chapitre 24 (Registre), Chapitre 25 (Macro), Chapitre 34 (Tracing).*


---

## Chapitre 34 — Tracing et gestion d'erreurs : radiographie de l'agent

> *Sans traçage, un agent est une boîte noire. Avec le traçage, c'est un patient sous IRM.*

Ce chapitre couvre deux modules critiques pour la production : `runtime/trace.nim` (journalisation complète) et `runtime/errors.nim` (typage structuré des erreurs). Ensemble, ils transforme votre agent d'une boîte noire en un système observable et robuste.

## 29.1 — runtime/trace.nim : Le système de traçage

### Architecture du traçage

```
┌──────────────────────────────────────────────────┐
│                  trace.nim                         │
│                                                    │
│   Programme ──▶ logMessage() ──▶ Console (couleur)│
│                                   │                │
│                                   ▼                │
│                              Fichier session       │
│                              (logs/session_*.log)   │
│                                                    │
│   Optionnel :                                     │
│   traceAgentToFile() ──▶ Fichier agent dédié       │
│                          (logs/Agent_trace.md)     │
└──────────────────────────────────────────────────┘
```

### LogLevel — Les 5 niveaux

```nim
type LogLevel* = enum
  lvlDebug    ## Information de débogage détaillée
  lvlInfo     ## Information générale
  lvlAction   ## Action entreprise (outil appelé, décision prise)
  lvlAgent    ## Communication LLM (prompt, réponse)
  lvlError    ## Erreur (LLM indisponible, outil échoué)
```

**Hiérarchie de sévérité** : `lvlDebug < lvlInfo < lvlAction < lvlAgent < lvlError`

Le niveau minimum contrôle ce qui est affiché. Par défaut : `lvlInfo` (les debug sont filtrés).

### Variables globales de configuration

```nim
var minLogLevel* = lvlInfo      ## Niveau minimum affiché
var logDirectory* = "logs"     ## Répertoire des fichiers de log
var enableFileLog* = true      ## Activer/désactiver l'écriture fichier
var sessionLogFile*: string    ## Chemin du fichier de la session courante
```

**Attention** : Ce sont des variables globales. Pour des agents isolés dans la même application, ils partagent le même fichier de log. Pour des logs séparés, utilisez `traceAgentToFile()`.

### initLogger

```nim
proc initLogger*(dir: string = "logs", fileLog: bool = true)
```

Initialise le système de logs. Crée le répertoire et un fichier unique par session :

```nim
initLogger()                     # logs/ par défaut
initLogger("trace_output")       # Répertoire personnalisé
initLogger(fileLog = false)       # Désactiver l'écriture fichier
```

Le fichier de session est nommé : `logs/session_2025-01-15_14-30-00.log`

**Important** : Si vous n'appelez pas `initLogger()`, le premier appel à une fonction de trace l'appellera automatiquement avec les valeurs par défaut.

### setLogLevel

```nim
proc setLogLevel*(level: LogLevel)
```

Change le niveau minimum. Utile en développement vs production :

```nim
setLogLevel(lvlDebug)  # Tout afficher (dev)
setLogLevel(lvlInfo)   # Normal (production)
setLogLevel(lvlError)  # Seulement les erreurs
```

### logMessage — La fonction centrale

```nim
proc logMessage*(level: LogLevel, agentName, message: string)
```

Toutes les autres fonctions de trace appellent `logMessage()`. Elle effectue deux actions :

1. **Console** : Affichage coloré avec horodatage
2. **Fichier** : Écriture plain-text avec horodatage

**Format console** : `14:30:00 [INFO] [MonAgent] Message ici`

**Couleurs par niveau** :
- lvlDebug → Bleu
- lvlInfo → Cyan
- lvlAction → Magenta
- lvlAgent → Jaune
- lvlError → Rouge

### Les 5 fonctions de convenance

```nim
proc traceDebug*(agentName, message: string)    # lvlDebug
proc traceInfo*(agentName, message: string)      # lvlInfo
proc traceAction*(agentName, message: string)   # lvlAction
proc traceAgent*(agentName, title, content: string)  # lvlAgent
proc traceError*(agentName, message: string)    # lvlError
```

**Usage typique dans un cycle d'agent** :

```nim
traceDebug("MonAgent", "Construction du contexte...")
traceInfo("MonAgent", "Appel LLM en cours...")
traceAction("MonAgent", "Appel outil: calculator")
traceAgent("MonAgent", "Réponse LLM étape 3", response.content)
traceError("MonAgent", "Timeout réseau: 30s dépassé")
```

### traceAgentToFile — Trace dédiée par agent

```nim
proc traceAgentToFile*(agentName: string, title: string, content: string)
```

Écrit dans un fichier séparé `{logDirectory}/{agentName}_trace.md`. Format Markdown :

```markdown
### 14:30:00 - Prompt complet
[contenu intégral du prompt envoyé au LLM]

---

### 14:30:05 - Réponse LLM
[contenu intégral de la réponse]

---
```

**Usage** : Pour déboguer finement un agent, inspectez son fichier trace dédié. Le log général conserve les événements, le trace fichier conserve le contenu complet.

### Exemple complet : Traçage d'un cycle

```nim
import nimagent/runtime/trace

initLogger("logs/my_app")
setLogLevel(lvlDebug)

traceInfo("System", "Démarrage de l'application")
traceDebug("System", "Chargement de la configuration...")
traceInfo("System", "Agent 'Coder' initialisé avec modèle qwen3:8b")

traceAgent("Coder", "Prompt initial", "Écris un tri rapide en Nim")
traceAction("Coder", "Appel LLM")

# ... après la réponse ...
traceAgent("Coder", "Réponse LLM", "Voici le code du tri rapide...")
traceAction("Coder", "Appel outil: workspaceWrite")
traceAgentToFile("Coder", "Cycle complet", "Prompt + réponse + outils")

traceInfo("System", "Cycle terminé avec succès")
```

**Résultat dans `logs/session_2025-01-15_14-30-00.log`** :
```
14:30:00 [INFO] [System] Démarrage de l'application
14:30:00 [DEBUG] [System] Chargement de la configuration...
14:30:00 [INFO] [System] Agent 'Coder' initialisé avec modèle qwen3:8b
14:30:01 [AGENT] [Coder] Prompt initial: Écris un tri rapide en Nim
14:30:01 [ACTION] [Coder] Appel LLM
14:30:05 [AGENT] [Coder] Réponse LLM: Voici le code du tri rapide...
14:30:05 [ACTION] [Coder] Appel outil: workspaceWrite
14:30:06 [INFO] [System] Cycle terminé avec succès
```

**Résultat dans `logs/Coder_trace.md`** :
```markdown
### 14:30:01 - Cycle complet
Prompt + réponse + outils

---
```

## 29.2 — runtime/errors.nim : Typage structuré des erreurs

### Pourquoi des erreurs typées ?

Sans typage, toutes les erreurs sont des `Exception` sans distinction. Avec `AppError`, chaque erreur a :
- Un **genre** (réseau, parsing, LLM, outil, etc.)
- Un **contexte** (où l'erreur s'est produite)
- Une **erreur source** (le message original de l'exception)

### ErrorKind — Les 11 genres d'erreurs

```nim
type ErrorKind* = enum
  ekNone         ## Pas d'erreur
  ekIO           ## Entrée/sortie (fichier, disque)
  ekNetwork      ## Réseau (HTTP, connexion)
  ekParse        ## Parsing (JSON invalide, format inattendu)
  ekValidation   ## Validation (paramètres invalides)
  ekLLM          ## Fournisseur LLM (API erreur, rate limit)
  ekTool         ## Exécution d'outil (outil non trouvé, erreur interne)
  ekConfig       ## Configuration (clé API manquante)
  ekEmbedding    ## Embedding (modèle non disponible, vecteur vide)
  ekSearch       ## Recherche vectorielle (aucun résultat, index corrompu)
  ekMemory       ## Mémoire (sauvegarde échouée, corrumption)
  ekUnknown      ## Erreur non classifiée
```

### AppError — Le type d'erreur structuré

```nim
type AppError* = object
  kind*: ErrorKind         ## Genre de l'erreur
  message*: string        ## Message principal
  context*: string        ## Contexte (module, fonction)
  sourceError*: string    ## Message de l'exception originale
```

### newAppError

```nim
proc newAppError*(kind: ErrorKind, message: string, context: string = ""): AppError
```

```nim
let err = newAppError(ekConfig, "Clé API manquante", "providers/openai")
echo err.kind      # ekConfig
echo err.message   # "Clé API manquante"
echo err.context   # "providers/openai"
```

### wrapException — Conversion automatique

```nim
proc wrapException*(e: ref Exception, context: string,
                    defaultKind: ErrorKind = ekUnknown): AppError
```

Prend une exception Nim et la convertit en AppError. **Détection automatique** du genre par analyse du message :

| Mot-clé dans le message | Genre détecté |
|------------------------|--------------|
| "json", "parse" | ekParse |
| "http", "connection" | ekNetwork |
| "io", "file" | ekIO |
| "embed" | ekEmbedding |
| "llm", "api" | ekLLM |

```nim
try:
  let data = parseJson("invalid json")
except Exception as e:
  let err = wrapException(e, "loadConfig")
  echo err.kind  # ekParse (auto-détecté)
```

### formatError — Représentation lisible

```nim
proc formatError*(err: AppError): string
```

Format : `"{message} [{context}] : {sourceError}"`

```nim
echo formatError(err)
# "Clé API manquante [providers/openai]"
```

### toJsonError — Sérialisation JSON

```nim
proc toJsonError*(err: AppError): JsonNode
```

```nim
echo toJsonError(err)
# {
#   "error": true,
#   "kind": "ekConfig",
#   "message": "Clé API manquante",
#   "context": "providers/openai",
#   "source": ""
# }
```

**Usage** : Quand un outil retourne une erreur, formatez-la en JSON pour que le LLM puisse la comprendre :

```nim
registry.register(Tool(
  name: "risky_operation",
  action: proc(args: JsonNode): Future[string] {.async.} =
    try:
      result = doSomethingRisky(args)
    except Exception as e:
      let err = wrapException(e, "risky_operation")
      return $toJsonError(err)  # LLM reçoit un JSON structuré
))
```

### raiseConfigError

```nim
proc raiseConfigError*(message: string)
```

Raccourci pour lever une erreur de configuration :

```nim
if apiKey.len == 0:
  raiseConfigError("OPENAI_API_KEY non définie")
# Lève: ValueError "Configuration: OPENAI_API_KEY non définie"
```

### catchAsync — Enveloppe de sécurité pour les closures async

```nim
proc catchAsync*(context: string,
    body: proc(): Future[string] {.async.}): Future[string] {.async.}
```

Capture **toutes** les exceptions dans une closure async et retourne un message d'erreur formaté au lieu de crasher. Essentiel pour Chronos (qui exige `raises: []`).

```nim
let result = await catchAsync("core_memory_append", proc(): Future[string] {.async.} =
  let data = args["fait"].getStr()
  # Si ce code lève une exception, catchAsync la capture
  # et retourne "Error: {message formaté}"
  memory.addMessage(Message(role: User, content: data))
  return "OK"
)
```

**Pourquoi c'est nécessaire** : Chronos (la librairie async utilisée par Nim) impose que les closures passées aux outils n'élèvent **aucune** exception (`raises: []`). `catchAsync` garantit cette propriété en capturant tout.

### wrapToolAction — Enveloppe spécifique aux outils

```nim
proc wrapToolAction*(context: string,
    impl: proc(): Future[string] {.async.}): Future[string] {.async.}
```

Similaire à `catchAsync` mais avec un format d'erreur plus simple :

```nim
let result = await wrapToolAction("calculator", proc(): Future[string] {.async.} =
  let x = args["x"].getFloat()
  let y = args["y"].getFloat()
  return $ (x / y)
)
# Si y == 0: "Error executing 'calculator': division by zero"
```

## 29.3 — Intégration Tracing + Errors : Pattern complet

```nim
import nimagent
import nimagent/runtime/[trace, errors]

# ── Configuration du traçage ──
initLogger("logs/production")
setLogLevel(lvlInfo)

# ── Hook de traçage automatique ──
let traceHooks = RuntimeHooks(
  beforeInference: proc(agent: Agent, messages: seq[Message]): Future[bool] {.async.} =
    traceDebug(agent.name, "Inference avec " & $messages.len & " messages")
    return true,

  afterInference: proc(agent: Agent, response: Message): Future[void] {.async.} =
    traceAgent(agent.name, "Réponse", response.content[0..min(200, response.content.len-1)]),

  beforeToolCall: proc(agent: Agent, toolName: string, args: JsonNode): Future[bool] {.async.} =
    traceAction(agent.name, "Appel: " & toolName)
    return true,

  afterToolCall: proc(agent: Agent, toolName: string, result: string): Future[void] {.async.} =
    if result.startsWith("Error"):
      traceError(agent.name, "Outil " & toolName & " échoué: " & result)
    else:
      traceAction(agent.name, "Outil " & toolName & " réussi"),

  onError: proc(agent: Agent, error: ref Exception): Future[void] {.async.} =
    let appErr = wrapException(error, agent.name)
    traceError(agent.name, formatError(appErr))
    traceAgentToFile(agent.name, "Erreur détaillée", $toJsonError(appErr))
)

# ── Agent avec traçage complet ──
let agent = newAgent(
  "Observé",
  newOllamaProvider(),
  hooks = traceHooks
)

let response = await agent.run("Explique la récursivité")
```

## 29.4 — Différences catchAsync vs wrapToolAction

| Aspect | catchAsync | wrapToolAction |
|--------|-----------|---------------|
| Format d'erreur | Complet (AppError formaté) | Simple ("Error executing 'X': msg") |
| Contexte | Paramètre libre | Nom de l'outil |
| Usage | Closures dans registerLettaTools, etc. | Actions d'outils génériques |
| Retour | "Error: ..." | "Error executing 'X': ..." |

**Préférez `catchAsync`** pour les contextes complexes (letta, swarm). **Préférez `wrapToolAction`** pour les outils simples.

## Améliorations proposées

1. **Rotation des logs** : Actuellement, chaque session crée un nouveau fichier. Ajouter une rotation automatique quand le fichier dépasse une taille limite :

```nim
proc initLogger*(dir: string = "logs", fileLog: bool = true,
                 maxFileSizeKB: int = 1024,  # 1MB max par fichier
                 maxFiles: int = 10) =         # Garder les 10 derniers
  ...
```

2. **Log structuré (JSON Lines)** : En production, les logs en texte sont difficiles à parser. Ajouter un mode JSON Lines :

```nim
var logFormat* = lfText  # ou lfJsonLines

# En mode JSON Lines, chaque ligne est :
# {"ts":"14:30:00","level":"INFO","agent":"Coder","msg":"Appel LLM"}
```

3. **Erreurs avec code HTTP** : Ajouter un champ `httpCode` à `AppError` pour les erreurs réseau :

```nim
type AppError* = object
  kind*: ErrorKind
  message*: string
  context*: string
  sourceError*: string
  httpCode*: int  ## 429, 500, 503, etc.
```

4. **Circuit Breaker** : Implémenter un pattern circuit breaker pour les erreurs LLM répétées. Après N erreurs consécutives, le circuit "s'ouvre" et les appels suivants échouent immédiatement sans appeler le LLM. Après un délai, le circuit se "ferme" à moitié pour tester la récupération.

```nim
type CircuitBreaker = ref object
  failures: int
  threshold: int
  lastFailure: float
  cooldownMs: int
  state: CircuitState  # csClosed, csOpen, csHalfOpen
```

5. **Métriques de traçage** : Collecter des métriques automatiques depuis le traçage : nombre d'appels LLM, temps moyen de réponse, taux d'erreur par outil, etc. Exposer via une API ou un endpoint Prometheus.

6. **Trace hierarchique** : Permettre des traces imbriquées (indentation) pour les appels récursifs ou les sous-systèmes :

```nim
traceEnter("Coder", "Recherche document")
  traceAction("Coder", "Recherche web: 'nim async'")
  traceAction("Coder", "3 résultats trouvés")
traceExit("Coder", "Recherche document")
```

---

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne — `src/runtime/errors.nim`

#### Types d'erreur (`ErrorKind`)

```nim
type
  ErrorKind* = enum
    ekNone
    ekIO              ## Input/output error
    ekNetwork         ## Network error
    ekParse           ## Parsing error
    ekValidation      ## Validation error
    ekLLM             ## LLM provider error
    ekTool            ## Tool execution error
    ekConfig          ## Configuration error
    ekEmbedding       ## Embedding error
    ekSearch          ## Vector search error
    ekMemory          ## Memory management error
    ekUnknown

  AppError* = object
    kind*: ErrorKind
    message*: string
    context*: string
    sourceError*: string
```

Le type `AppError` encapsule **toutes** les erreurs du framework avec un contexte. `sourceError` conserve le message d'origine (ex: `"Connection refused"`), tandis que `context` indique où l'erreur s'est produite (ex: `"provider.generate"`).

#### Wrapping automatique des exceptions

```nim
proc wrapException*(e: ref Exception, context: string, defaultKind: ErrorKind = ekUnknown): AppError =
  let msg = e.msg
  var kind = defaultKind

  if "json" in msg.toLowerAscii() or "parse" in msg.toLowerAscii():
    kind = ekParse
  elif "http" in msg.toLowerAscii() or "connection" in msg.toLowerAscii():
    kind = ekNetwork
  elif "io" in msg.toLowerAscii() or "file" in msg.toLowerAscii():
    kind = ekIO
  elif "embed" in msg.toLowerAscii():
    kind = ekEmbedding
  elif "llm" in msg.toLowerAscii() or "api" in msg.toLowerAscii():
    kind = ekLLM

  AppError(kind: kind, message: "Error in " & context, context: context, sourceError: msg)
```

**Détection heuristique** : le wrapping inspecte le message d'exception pour deviner la catégorie. C'est une approche pragmatique mais fragile (une exception contenant "file" sera classée `ekIO`, même si c'est un faux positif).

#### `catchAsync` — le garde-fou des outils LLM

```nim
proc catchAsync*(context: string,
                body: proc(): Future[string] {.async.}): Future[string] {.async.} =
  try:
    return await body()
  except Exception as e:
    let err = wrapException(e, context)
    return "Error: " & formatError(err)
```

Dans `letta.nim`, chaque outil d'auto-édition est wrappé avec `catchAsync` pour garantir qu'une exception ne fasse jamais crasher l'agent ReAct :

```nim
action: proc(args: JsonNode): Future[string] {.async, closure.} =
  return await catchAsync("core_memory_append", proc(): Future[string] {.async.} =
    let fait = args["fait"].getStr()
    letta.core.systemPrompt &= "\nFait connu : " & fait
    return "Mémoire centrale mise à jour."
  )
```

### Idées d'amélioration (non implémentées)

- **Stack trace dans `AppError`** : Ajouter un champ `stackTrace: seq[string]` pour pouvoir reconstruire la chaîne d'appel complète en cas de crash.
- **Chaînage d'erreurs** : Permettre qu'une `AppError` contienne une `cause: AppError` pour représenter les erreurs en cascade (ex: `ekTool` causé par `ekNetwork`).
- **Rate-limit d'erreurs** : Si plus de 10 erreurs `ekLLM` par minute, ralentir automatiquement les appels LLM pour éviter de surcharger un provider en panne.



---

*Voir aussi : Chapitre 35 (Sécurité), Chapitre 41 (Tests), Chapitre 44 (Résilience).*


---

## Chapitre 35 — Sécurité et cryptographie

> *Un agent sans sécurité est un collaborateur sans loyauté. Protégez les clés, chiffrez les communications, validez les actions.*

Ce chapitre couvre les aspects sécurité de nimagent : gestion des clés API (config.nim), permissions des outils (tools/permissions.nim), le module de sécurité quantique (security/quantum_crypto.nim), et les modules de chiffrement du harness.

## 30.1 — Gestion des clés API (config.nim)

### Règle fondamentale : jamais de clé en dur

```nim
# ❌ MAUVAIS
const apiKey = "sk-proj-abc123..."

# ✅ BON
let apiKey = getApiKey("openai")  # Lit OPENAI_API_KEY depuis l'environnement
```

**Pourquoi** : Les clés codées en dur finissent dans Git. Même si vous supprimez le commit, il reste dans l'historique. Même base64 n'est pas du chiffrement — c'est de l'encodage.

### getApiKey — Lecture stricte

```nim
proc getApiKey*(provider: string = "openai"): string
```

Lève `ValueError` si la variable d'environnement n'existe pas. Utilisez-la en production pour échouer vite si une clé manque.

```nim
try:
  let key = getApiKey("openai")
  echo "Clé trouvée : ", key[0..5], "..."  # Ne jamais logger la clé complète !
except ValueError:
  echo "⚠ Clé API manquante. Définissez OPENAI_API_KEY"
```

### getApiKeyOrDefault — Lecture tolérante

```nim
proc getApiKeyOrDefault*(provider: string, default: string = ""): string
```

Retourne `default` si la variable n'existe pas. Utile pour les providers locaux (Ollama) qui n'ont pas besoin de clé :

```nim
let key = getApiKeyOrDefault("ollama", "")  # Ollama n'a pas de clé
```

### Fournisseurs locaux

```nim
proc getOllamaHost*(): string    # OLLAMA_HOST → défaut: http://localhost:11434
proc getLlamaCppHost*(): string  # LLAMACPP_HOST → défaut: http://localhost:8080
proc getLMStudioHost*(): string # LMSTUDIO_HOST → défaut: http://localhost:1234/v1
```

### Bonnes pratiques pour les clés

1. **Fichier `.env`** ( développement) :
```bash
# .env (AJOUTER AU .gitignore !)
export OPENAI_API_KEY="sk-proj-..."
export ANTHROPIC_API_KEY="sk-ant-..."
export GEMINI_API_KEY="AIza..."
```

2. **Vault / SOPS** (production) : Utilisez HashiCorp Vault ou Mozilla SOPS pour gérer les secrets.

3. **Rotation** : Changez les clés régulièrement. Ajoutez un check de validité au démarrage.

4. **Principe du moindre privilège** : Utilisez des clés de projet avec des scopes limités quand c'est possible.

## 30.2 — Permissions des outils (tools/permissions.nim)

### ToolPermission — Les 7 drapeaux de sécurité

```nim
type ToolPermission* = enum
  tpSafe                     ## Sans danger (lecture, calcul)
  tpDangerous                ## Dangereux (exécution de code, suppression)
  tpRequiresConfirmation    ## Nécessite confirmation humaine
  tpWorkspaceOnly            ## Limité au workspace (pas d'accès système)
  tpNoNetwork                ## Interdit l'accès réseau
  tpReadOnly                 ## Lecture seule
  tpWriteOnly                ## Écriture seule
```

### ToolPermissions — Set de drapeaux

```nim
type ToolPermissions* = set[ToolPermission]
```

### defaultSafePermissions / defaultWritePermissions

```nim
proc defaultSafePermissions*(): ToolPermissions  # {tpSafe, tpReadOnly, tpWorkspaceOnly, tpNoNetwork}
proc defaultWritePermissions*(): ToolPermissions  # {tpSafe, tpWorkspaceOnly}
```

### Fonctions de vérification

```nim
proc isDangerous*(perms: ToolPermissions): bool
proc requiresConfirmation*(perms: ToolPermissions): bool
proc isWorkspaceOnly*(perms: ToolPermissions): bool
```

### Exemple : Agent sandboxé

```nim
import nimagent
import nimagent/tools/permissions

# ── Registry avec permissions ──
let registry = newToolRegistry()

# Enregistrement avec permissions
registry.register(Tool(
  name: "safe_calculator",
  description: "Calculatrice sûre",
  schema: calculatorSchema(),
  action: calculatorAction(),
  permissions: defaultSafePermissions()
))

registry.register(Tool(
  name: "system_exec",
  description: "Exécution système (dangereux)",
  schema: execSchema(),
  action: execAction(),
  permissions: {tpDangerous, tpRequiresConfirmation}
))

# ── Hook de sécurité basé sur les permissions ──
let securityHooks = RuntimeHooks(
  beforeToolCall: proc(agent: Agent, toolName: string, args: JsonNode): Future[bool] {.async.} =
    let tool = agent.tools.tools.getOrDefault(toolName)
    if tool.isNil: return true  # Outil non trouvé dans registry

    if isDangerous(tool.permissions):
      traceError(agent.name, "Outil dangereux bloqué: " & toolName)
      return false  # BLOQUER

    if requiresConfirmation(tool.permissions):
      echo "⚠ L'agent veut utiliser: ", toolName
      echo "  Arguments: ", args
      echo "Autoriser ? (o/n)"
      let answer = readLine(stdin)
      return answer.toLowerAscii() in ["o", "oui", "y", "yes"]

    return true
)
```

## 30.3 — Chiffrement quantique (security/quantum_crypto.nim)

Le module `security/quantum_crypto.nim` (18 KB) est un module standalone qui fournit des primitives cryptographiques inspirées de la cryptographie quantique. C'est un module avancé, optionnel, et indépendant du reste du framework.

### Concepts

La cryptographie quantique repose sur les principes de la mécanique quantique :
- **Indétection** : Toute mesure perturbe l'état quantique
- **Non-clonage** : Impossible de copier un état quantique inconnu
- **Intrication** : Deux particules corrélées quelle que soit la distance

**Attention** : Ce module est une simulation logicielle des concepts quantiques, pas une implémentation sur du vrai hardware quantique. Il est utile pour comprendre les concepts et pour des démonstrations pédagogiques.

### Quand l'utiliser

| Scénario | Utiliser quantum_crypto ? |
|----------|------------------------|
| Chiffrement de communication inter-agents | Oui (si haute sécurité requise) |
| Génération de nombres aléatoires | Oui (QBGN - Quantum-Based Random Number Generator) |
| Distribution de clés | Oui (QKD - Quantum Key Distribution) |
| Stockage de secrets | Oui (avec clé dérivée QKD) |
| API web standard | Non (TLS suffit) |
| Données publiques | Non (pas besoin) |

### Intégration avec les agents

```nim
import nimagent/security/quantum_crypto

# ── Générer une clé quantique pour chiffrer les mémoires ──
let qkd = newQuantumKeyDistribution()
let key = qkd.generateKey(keyLength = 256)

# ── Chiffrer les données sensibles avant sauvegarde ──
let sensitive = "Donnée sensible de l'agent"
let encrypted = qkd.encrypt(sensitive, key)

# ── Sauvegarder les données chiffrées ──
writeFile("secure_memory.dat", encrypted)

# ── Déchiffrer au chargement ──
let loaded = readFile("secure_memory.dat")
let decrypted = qkd.decrypt(loaded, key)
```

## 30.4 — Chiffrement AES-GCM (harness/encryption.nim)

Le module `harness/encryption.nim` fournit un chiffrement AES-GCM symétrique pour les communications inter-agents :

```nim
import nimagent/harness/encryption

var enc = newEncryptionManager()
enc.generateKey()  # Clé AES-256 aléatoire

let message = "Message secret entre agents"
let cipher = enc.encrypt(message)
let plain = enc.decrypt(cipher)

assert plain == message
```

**Usage** : Chiffrer les messages transitant sur le bus d'essaim ou les données sauvegardées sur disque.

## 30.5 — Audit de sécurité : Checklist

Pour déployer un agent en production, vérifiez chaque point :

| # | Point de contrôle | Statut |
|---|------------------|--------|
| 1 | Aucune clé API dans le code source | ☐ |
| 2 | `.env` dans `.gitignore` | ☐ |
| 3 | Outils dangereux ont des permissions | ☐ |
| 4 | Hook beforeToolCall filtre les outils par permission | ☐ |
| 5 | Workspace tools valident les chemins (pas de traversal) | ☐ |
| 6 | Communications chiffrées si nécessaire | ☐ |
| 7 | Logs ne contiennent pas de secrets | ☐ |
| 8 | Rate limiting sur les appels LLM | ☐ |
| 9 | Validation des entrées JSON (schema) | ☐ |
| 10 | Tests de sécurité automatisés | ☐ |

## Améliorations proposées

1. **Audit automatique des permissions** : Créer un outil qui scanne tous les outils enregistrés et rapporte ceux sans permissions définies, ceux qui sont dangereux, etc.

2. **Chiffrement de la mémoire** : Chiffrer automatiquement les fichiers `saveToDisk()` de MemoryHistory avec AES-GCM, en utilisant une clé dérivée de l'environnement.

3. **Rotation automatique des clés** : Implémenter un mécanisme qui régénère les clés AES périodiquement et re-chiffre les données.

4. **Analyse de vulnérabilité des prompts** : Un hook `beforeInference` qui détecte les tentatives de prompt injection (instructions système contradictoires, tentatives de manipulation, etc.).

5. **Sandbox système** : Pour les outils qui exécutent du code (Python, Nim, etc.), exécuter dans un conteneur Docker ou un chroot isolé.

6. **Zero-knowledge proofs** : Permettre à un agent de prouver qu'il a exécuté une action correctement sans révéler les données sous-jacentes (utile pour les agents de confidentialité).

---
---

# Partie VIII — Architecture Cognitive

Les deux chapitres les plus profonds du manuel : le Harness (M1-M7) et les SemanticPointers.

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne — Post-quantum crypto (`src/security/quantum_crypto.nim`)

#### Algorithmes supportés

```nim
type
  PQAlgorithm* = enum
    pqMLKEM768,         ## Kyber-768 (clés 1184B, ctxt 1088B)
    pqMLKEM1024,        ## Kyber-1024 (clés 1568B, ctxt 1568B)
    pqMLDSA44,          ## Dilithium-2 (signatures 2.4KB)
    pqMLDSA65,          ## Dilithium-3 (signatures 3.3KB)
    pqMLDSA87,          ## Dilithium-5 (signatures 4.6KB)
    pqSLHDSA128s,       ## SPHINCS+-128s (signatures 7.8KB)
    pqSLHDSA128f,       ## SPHINCS+-128f (signatures 17KB)
    pqHybridX25519MLKEM768  ## Hybride classique + PQC
```

**Pourquoi plusieurs algorithmes ?**  
Le NIST recommande la **diversification algorithmique** : si un algorithme est cassé (ex: une faille structurelle dans les réseaux euclidiens de Kyber), les données protégées par Dilithium (base sur les problèmes des modules de treillis) restent sûres.

#### Types de clés et signatures

```nim
type
  PQKeyPair* = object
    algorithm*: PQAlgorithm
    public_key*: seq[byte]
    secret_key*: seq[byte]
    created_at*: float

  PQSharedSecret* = object
    data*: array[32, byte]   ## 256 bits

  PQSignature* = object
    algorithm*: PQAlgorithm
    data*: seq[byte]
```

**État actuel :** Le fichier quantum_crypto.nim **définit** les types et constantes mais ne contient **pas encore** les implémentations réelles des opérations cryptographiques (encapsulation, décapsulation, signature, vérification). Les procédures `generateKeyPair`, `encapsulate`, `sign`, etc. sont des stubs ou des imports vers `liboqs`.

#### Constantes de taille

```nim
const
  MLKEM768_PUBLICKEYBYTES = 1184
  MLKEM768_SECRETKEYBYTES = 2400
  MLKEM768_CIPHERTEXTBYTES = 1088
  MLKEM768_SSBYTES = 32

  MLDSA65_PUBLICKEYBYTES = 1952
  MLDSA65_SECRETKEYBYTES = 4032
  MLDSA65_SIGBYTES = 3293

  SLHDSA128F_PUBLICKEYBYTES = 32
  SLHDSA128F_SECRETKEYBYTES = 64
  SLHDSA128F_SIGBYTES = 17088
```

**Observation :** Les signatures SPHINCS+ sont **énormes** (17KB). Sur une chaîne de messages dans un swarm, chaque message signé ajoute 17KB de overhead. Pour un swarm de milliers de messages/seconde, cela devient un goulot d'étranglement réseau.

#### Fournisseurs disponibles

```nim
type
  QuantumCryptoProvider* = enum
    qcpLibOQS         ## liboqs (Open Quantum Safe) — C wrapper
    qcpSodiumPQ       ## libsodium avec extensions PQ
    qcpNativeNim      ## Implémentation Nim pure (fallback)
    qcpHardware        ## Accélérateur matériel (T1, etc.)
```

**État actuel :** `qcpNativeNim` est le fallback mais ne contient pas encore d'implémentation complète (les algorithmes post-quantiques nécessitent de la FFT NTT et sont complexes à implémenter correctement en pur Nim).

### Idées d'amélioration (non implémentées)

- **Rotation automatique** : Changer la clé ML-KEM tous les 30 jours pour limiter la fenêtre d'exposition en cas de fuite.
- **Batch signatures** : Signer un lot de 100 messages en une seule signature Merkle pour réduire l'overhead.
- **Hardware acceleration** : Utiliser les instructions AVX2/AVX-512 pour accélérer les opérations de treillis (NTT).
- **Signature stateless avec XMSS** : Remplacer SPHINCS+ par XMSS (eXtended Merkle Signature Scheme) pour des signatures plus petites au prix d'un état à maintenir.



---

*Voir aussi : Chapitre 33 (Skills), Chapitre 34 (Tracing), Chapitre 35 (Sécurité), Chapitre 36 (Harness).*


---

## Chapitre 36 — Le Harness : architecture cognitive artificielle

> *Le Harness n'est pas un outil. C'est un cerveau artificiel — avec ses émotions, ses reflexes, et sa méta-cognition.*

Ce chapitre présente les **grands principes** du Harness, ses fonctions principales, son implémentation, la façon de le tester, et des pistes d'amélioration. Contrairement aux chapitres précédents, il n'est **pas exhaustif** sur chaque fonction — le Harness contient 37 modules et 6000+ lignes. L'objectif est de **faire comprendre** l'architecture et de donner les clés pour l'explorer.

## 31.1 — Qu'est-ce que le Harness ?

Le Harness est un **cycle cognitif artificiel** inspiré de la neurosciences computationnelle (Friston, 2010 — Active Inference ; Eliasmith, 2013 — Neural Engineering Framework). Il modélise la cognition comme un cycle continu :

```
Observation → Routing → État latent → Modulation → Sélection → Action → Apprentissage → Mémoire
```

Ce n'est pas un simple agent LLM. C'est un **méta-système** qui peut envelopper un agent LLM et lui ajouter :
- **Des émotions** (stress, fatigue, urgence via V1-V5)
- **Des reflexes** (hard stop automatique via M4)
- **Une mémoire épisodique** (qui/quoi/où/quand/valence via M6)
- **Une méta-cognition** (exploration/exploitation/repos via M7)
- **Des pointeurs sémantiques** (représentation vectorielle via M16)

## 31.2 — Le cycle cognitif M1-M7

### Vue d'ensemble

```
                    ┌─────────────────────────────────────────┐
                    │         CYCLE COGNITIF M1-M7             │
                    │                                         │
  o_t ──────────────▶ M1: Router ────▶ x_t (M2: État)        │
  (observation)     (filtrage)        (working memory)         │
                                          │                   │
                                          ▼                   │
                                     V* (V1-V5)                │
                                     (modulation)              │
                                          │                   │
                                          ▼                   │
                                    M3: Gate                  │
                                    (sélection)               │
                                          │                   │
                                          ▼                   │
                     ┌─── M4: Stop ──────▶ a_t (action)       │
                     │   (frein)            │                  │
                     │                      ▼                  │
                     │                M5: Learning            │
                     │                (prediction error)       │
                     │                      │                  │
                     │                      ▼                  │
                     │                M6: Épisodique           │
                     │                (mémoire)                │
                     │                      │                  │
                     │                      ▼                  │
                     │                M7: Méta-contrôle         │
                     │                (allocation)              │
                     │                      │                  │
                     └──────────────────────┘                  │
                    └─────────────────────────────────────────┘
```

### Chaque module en bref

| Module | Rôle | Principe | Analogue neuro |
|--------|------|---------|---------------|
| **M1** | Router | Filtre les observations par saillance | Thalamus (filtrage sensoriel) |
| **M2** | État latent | Intègre en working memory | Cortex préfrontal (intégration) |
| **M3** | Gate | Compétition entre politiques | Ganglions de la base (sélection) |
| **M4** | Stop | Frein d'urgence | Substance noire / STN (inhibition) |
| **M5** | Apprentissage | Prediction error, mise à jour | Dopamine (signal de récompense) |
| **M6** | Épisodique | Stockage who/what/where/when | Hippocampe (mémoire épisodique) |
| **M7** | Méta | Explore/exploit/rest | Cortex cingulaire antérieur |

## 31.3 — Les variables d'état V1-V5

Le coeur du Harness est un ensemble de **5 variables qui modulent tout le système** :

### V1 : Precision / Confidence / Uncertainty
```
V1_precision    : 0.0 (incertain) → 1.0 (certain)
V1_confidence   : Calibration métacognitive
V1_uncertainty  : Entropie estimée
```
**Effet** : Quand V1_precision est bas, le système est dans un régime "exploratoire" (cherche plus d'information). Quand il est haut, régime "exploitatoire" (utilise ce qu'il sait).

### V2 : Arousal / Vigilance
```
V2_arousal  : 0.0 (somnolent) → 1.0 (hypervigilant)
V2_vigilance : Sensibilité aux signaux
```
**Effet** : Arousal élevé → réponses rapides, attention étroite. Faible → réponses lentes, attention large.

### V3 : Cost / Effort / Fatigue
```
V3_effort_accumulated : Coût cumulé des actions
V3_fatigue_level      : 0.0 (frais) → 1.0 (épuisé)
V3_cost_perceived     : Coût subjectif actuel
```
**Effet** : Fatigue élevée → biais vers les actions peu coûteuses. Le système "se repose" naturellement.

### V4 : Stress / Threat
```
V4_stress_level    : 0.0 (détendu) → 1.0 (stressé)
V4_threat_imminent : bool (mode menace)
V4_allostatic_load : Charge cumulée
```
**Effet** : Menace imminente → M4 plus sensible (arrêts fréquents). Les politiques "risk-averse" sont favorisées.

### V5 : Urgency / Time Pressure
```
V5_urgency          : 0.0 (relax) → 1.0 (urgent)
V5_time_pressure    : Contrainte objective
V5_deadline_proximity : 0.0 (loin) → 1.0 (imminent)
```
**Effet** : Urgence haute → les politiques rapides sont favorisées. La profondeur de raisonnement diminue.

### Visualisation du régime

```
                        V1_high (certain)
                             │
           V3_low            │           V3_high
        (repos énergétique)  │      (économie d'effort)
                             │
    V2_low ◄──────────────  V1  ──────────────► V2_high
   (attention large)         │            (attention étroite)
                             │
           V4_low            │           V4_high
        (détendu/flexible)   │      (stressé/rigide)
                             │
                        V1_low (incertain)
```

## 31.4 — Le cycle en détail : executeCycle()

La fonction principale est `executeCycle()` dans l'orchestrateur. Elle exécute 7 phases dans l'ordre :

### Phase 1 : M1 Router
```nim
let weights = h.m1_router.computeRouting(obs, h.current_vars)
if not h.m1_router.shouldAdmit(weights, obs):
  return (Action(), true)  # Signal rejeté — pas assez saillant
```
**Principe** : Toute observation n'est pas digne d'attention. M1 calcule un poids de saillance. Si le poids est en dessous du seuil (modulé par V1_precision), l'observation est rejetée.

### Phase 2 : M2 State Update
```nim
h.m2_state.activate(inputVec, obs.salience, h.current_vars.v1_precision)
```
**Principe** : M2 maintient un **état latent** — un vecteur de dimension réduite (défaut: 64) qui représente le "contexte actif". C'est un système dynamique à attracteurs : l'état converge vers des configurations stables. L'implementation utilise un **reservoir computing** (type Echo State Network) : une matrice de poids aléatoires qui projette l'input dans un espace de plus haute dimension.

### Phase 3 : M3 Gate (Policy Selection)
```nim
h.m3_gate.setPolicies(available_policies)
let selected = h.m3_gate.selectPolicy(h.current_vars)
var action = h.m3_gate.getAction(selected, newJObject())
```
**Principe** : Plusieurs politiques candidates (Observer, Agir, Penser, Récupérer, Demander, etc.) sont en compétition. La sélection dépend des variables V1-V5 : en mode stressé, on privilégie les actions rapides ; en mode incertain, on privilégie l'observation.

### Phase 4 : M4 Hard Stop
```nim
let (should_stop, stop_level, stop_reason) = h.m4_stop.checkStop(obs, h.current_vars, action)
if should_stop:
  if stop_level == slCritical:
    return (action, false)  # HALT global
```
**Principe** : M4 est le **frein d'urgence**. Il vérifie 3 niveaux :
- `slWarning` : Ralentir, baisser l'arousal
- `slSoft` : Annuler l'action courante, remplacer par repos
- `slCritical` : Arrêt global du système

Les déclencheurs : stress extrême, fatigue > seuil, menace imminente, contradiction détectée.

### Phase 5 : M5 Learning
```nim
let pe = h.m5_learning.updateActionValue(stateIdInt, actionId, actualReward)
```
**Principe** : **Prediction Error** — la différence entre la récompense attendue et la récompense observée. C'est le signal d'apprentissage du système, analogue au signal dopaminergique. Si l'action produit mieux que prévu → PE positif → renforcement. Si moins bien → PE négatif → inhibition.

### Phase 6 : Création épisodique
```nim
let episode = EpisodicEntry(
  timestamp: now,
  o_t: obs, x_t: h.m2_state.latent, v_t: h.current_vars,
  pi_t: selected, a_t: action,
  who: "agent", what: $selected.ptype, where: "harness",
  when_field: now,
  valence: if action.stopped: -1.0 else: 0.5
)
```
**Principe** : Chaque cycle crée un "souvenir" complet — l'observation, l'état, les variables, la politique, l'action, et le binding relationnel (qui/quoi/où/quand/valence). Cet épisode sera la matière première de M6 (mémoire épisodique).

### Phase 7 : M7 Méta-contrôle
```nim
h.m7_meta.effort_spent += 1.0
if h.m5_learning.getActionValue(...) > 0.5:
  h.m7_meta.current_mode = "exploit"
else:
  h.m7_meta.current_mode = "explore"
if h.m7_meta.effort_spent > h.m7_meta.effort_budget * 0.8:
  h.m7_meta.current_mode = "rest"
```
**Principe** : Le méta-contrôle ajuste le régime global. Trois modes :
- `explore` : L'agent cherche de l'information, prend des risques
- `exploit` : L'agent utilise ce qu'il a appris, est conservateur
- `rest` : L'agent est fatigué, exécute le minimum

## 31.5 — Les types de données du Harness

### Observation (o_t)
```
{timestamp, obs_type, source, content, salience, raw_signal}
```
6 types : Perceptual, Event, Surprise, StopCue, Social, Interoceptive

### LatentState (x_t)
```
{activation[64], stability, integration_time, current_focus,
 active_bindings, activation_history[CircularBuffer]}
```
Le vecteur `activation` est la "representation interne" du contexte. `CircularBuffer` est un buffer fixe de 20 pas de temps — optimisation qui évite les allocations.

### Policy (π)
```
{ptype, name, description, expected_value, expected_cost,
 epistemic_value, probability, action_template}
```
8 types de politiques : Observe, Think, Act, Retrieve, Replay, Inquire, Rest, Stop

### Action (a_t)
```
{timestamp, policy_type, parameters, outcome, execution_time,
 stopped, stop_reason, prediction_error, actual_outcome}
```
5 outcomes : Pending, Executing, Success, Failure, Aborted

### EpisodicEntry (E_t)
```
{timestamp, episode_id, o_t, x_t, v_t, pi_t, a_t,
 who, what, where, when_field, valence,
 replay_count, last_replay, utility_for_planning}
```
C'est le "souvenir" complet — tout ce qui était actif au moment de l'action.

## 31.6 — Intégration Harness + Agent SDK

Le Harness et l'Agent SDK (agent.nim) sont deux couches complémentaires :

```
┌────────────────────────────────────────────┐
│              Application                    │
│                                             │
│    ┌─────────┐        ┌──────────┐          │
│    │  Agent   │        │ Harness  │          │
│    │  (SDK)   │        │ (M1-M7)  │          │
│    │ LLM+Outils│       │ V1-V5    │          │
│    └────┬─────┘        └────┬─────┘         │
│         │                   │                │
│    ┌────▼─────────────────────▼─────┐        │
│    │         Orchestrateur          │        │
│    │  harness.observe → executeCycle│        │
│    │  → V* modulation → M3 select   │        │
│    │  → agent.run (si policy=Act)    │        │
│    └────────────────────────────────┘        │
└────────────────────────────────────────────┘
```

**Stratégie d'intégration** :
1. Le Harness reçoit les observations (entrées utilisateur, événements système)
2. Le cycle M1-M7 décide *quoi faire* (observer, agir, penser, etc.)
3. Si la politique est `Act`, l'Agent SDK (LLM + outils) est appelé
4. Le résultat de l'agent retourne au Harness pour évaluation (M5) et stockage (M6)

## 31.7 — Tester le Harness

### Test basique : `when isMainModule`

Le fichier `orchestrator.nim` contient un test intégré qui simule 5 cycles :

```bash
cd src
nim r harness/orchestrator.nim
```

```
=== DeepAgentNim Harness ===
Initializing orchestrator...
✓ M1-M7 modules loaded

--- Running 5 cognitive cycles ---

Cycle 1:
  Observation: otPerceptual (salience: 0.3)
  Selected: ptAct (stopped: false)
  V1 precision: 0.5
  M2 stability: 0.0

Cycle 2:
  Observation: otEvent (salience: 0.45)
  ...
```

### Tests unitaires par module

```nim
import unittest
import nimagent/harness/[harness_types, m1_router, m4_stop]

suite "M1 Router":
  test "Low salience is rejected":
    var router = initRouterM1()
    let obs = initObservation(otPerceptual, "test", %*{"data": 0})
    obs.salience = 0.05  # Très basse saillance
    let vars = initStateVariables()
    vars.v1_precision = 0.5
    let weights = router.computeRouting(obs, vars)
    check not router.shouldAdmit(weights, obs)

  test "High salience is admitted":
    var router = initRouterM1()
    let obs = initObservation(otSurprise, "test", %*{"data": 1})
    obs.salience = 0.9
    let vars = initStateVariables()
    vars.v1_precision = 0.8
    let weights = router.computeRouting(obs, vars)
    check router.shouldAdmit(weights, obs)

suite "M4 Stop":
  test "Critical stress triggers halt":
    var stop = initStopM4()
    let vars = initStateVariables()
    vars.v4_stress_level = 0.99
    vars.v4_threat_imminent = true
    let obs = initObservation(otSurprise, "test", %*{})
    let action = initAction(ptAct, %*{})
    let (should_stop, level, reason) = stop.checkStop(obs, vars, action)
    check should_stop
    check level == slCritical

  test "Normal state does not trigger stop":
    var stop = initStopM4()
    let vars = initStateVariables()
    let obs = initObservation(otPerceptual, "test", %*{})
    let action = initAction(ptThink, %*{})
    let (should_stop, _, _) = stop.checkStop(obs, vars, action)
    check not should_stop
```

### Test de résilience : Stress test

```nim
proc runStressTest*(cycles: int = 1000) =
  ## Simule N cycles et vérifie que le système ne crash pas
  var harness = initHarnessOrchestrator()
  var stopCount = 0

  for i in 0..<cycles:
    var obs = initObservation(
      if i mod 3 == 0: otPerceptual else: otEvent,
      "sensor", %*{"i": i}
    )
    obs.salience = rand(1.0)

    # Simuler un stress progressif
    if i > cycles div 2:
      harness.current_vars.v4_stress_level = float(i) / float(cycles)

    let policies = @[
      initPolicy(ptObserve, "look"),
      initPolicy(ptAct, "do"),
      initPolicy(ptThink, "analyze")
    ]

    let (action, should_continue) = harness.executeCycle(obs, policies)
    if not should_continue:
      stopCount += 1
      # Redémarrer le cycle
      harness = initHarnessOrchestrator()

  echo "Stress test: ", cycles, " cycles, ", stopCount, " arrêts"

runStressTest(1000)
```

### Test de variable V1-V5 : Régimes cognitifs

```nim
proc testCognitiveRegimes() =
  var harness = initHarnessOrchestrator()

  # Régime exploratoire (incertain, détendu)
  harness.current_vars.v1_precision = 0.2
  harness.current_vars.v4_stress_level = 0.1
  harness.current_vars.v5_urgency = 0.1
  echo "Mode: ", harness.m7_meta.current_mode  # "explore"

  # Régime exploitatoire (certain, urgent)
  harness.current_vars.v1_precision = 0.9
  harness.current_vars.v4_stress_level = 0.3
  harness.current_vars.v5_urgency = 0.8
  # Après quelques cycles: mode → "exploit"

  # Régime repos (fatigué)
  harness.current_vars.v3_fatigue_level = 0.9
  harness.m7_meta.effort_spent = harness.m7_meta.effort_budget * 0.9
  # Après quelques cycles: mode → "rest"
```

## 31.8 — Améliorations proposées

1. **Couplage réel avec l'Agent SDK** : Actuellement, le Harness fonctionne en standalone. L'intégration la plus puissante serait de faire du Harness le "cerveau" et de l'Agent SDK le "corps" :

```nim
proc cognitiveAgentLoop*(harness: var HarnessOrchestrator, agent: Agent,
                         userInput: string): Future[string] {.async.} =
  ## 1. Convertir l'input en Observation
  let obs = initObservation(otEvent, "user", %*{"text": userInput})

  ## 2. Cycle Harness → décide quoi faire
  let policies = @[
    initPolicy(ptThink, "analyze"),
    initPolicy(ptAct, "respond"),
    initPolicy(ptInquire, "ask_user")
  ]
  let (action, _) = harness.executeCycle(obs, policies)

  ## 3. Exécuter via Agent SDK si policy=Act
  if action.policy_type == ptAct:
    return await agent.run(userInput)
  elif action.policy_type == ptInquire:
    return "Quelles informations supplémentaires pouvez-vous me donner ?"
  elif action.policy_type == ptThink:
    return "Je réfléchis..."  # Cycle interne sans réponse
```

2. **Variables V1-V5 dynamiques** : Actuellement les variables sont mises à jour manuellement. Ajouter des règles automatiques : V2_arousal décroît exponentiellement avec le temps, V3_fatigue augmente linéairement, V4_stress réagit aux surprises, etc.

3. **M2 avec réseaux récurrents réels** : Le M2 actuel est un reservoir computing basique. Implémenter un vrai réseau récurrent (LSTM ou GRU) pour que l'état latent capture les dépendances temporelles longues.

4. **M3 avec Thompson Sampling** : La sélection de politique actuelle est statique. Thompson Sampling (échantillonnage bayésien) produirait une exploration plus intelligente : les politiques incertaines sont explorées ; les politiques bien connues sont exploitées.

5. **M4 avec hiérarchie de freins** : Ajouter un niveau supplémentaire — `slMeditate` — entre soft et critical. Un état de "suspension délibérative" où l'agent prend du recul avant d'agir, sans pour autant s'arrêter complètement.

6. **M6 avec replay nocturne** : Implémenter un mode "sommeil" où le Harness rejoue les épisodes de la journée (M6 replay) pour consolider les apprentissages (M5 update renforcé), analogue au sommeil paradoxal.

7. **Visualisation en temps réel** : Construire un dashboard qui affiche V1-V5 comme des jauges, les épisodes comme une timeline, et la compétition M3 comme un graphique en barres.

8. **Sérialisation complète** : Le Harness ne persiste pas son état. Ajouter `saveState()`/`loadState()` pour reprendre un cycle cognitif après un redémarrage.

---

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne — Le Harness (`src/harness/harness_types.nim` et `src/harness/orchestrator.nim`)

#### Types d'état V1–V5 (`src/harness/harness_types.nim`, lignes 12–55)

```nim
type
  StateVariables* = object
    # V1: Precision / Confidence / Uncertainty
    v1_precision*: float     ## 0.0 = incertain, 1.0 = certain
    v1_confidence*: float    ## Calibration métacognitive
    v1_uncertainty*: float    ## Entropie ou variance estimée

    # V2: Arousal / Vigilance
    v2_arousal*: float       ## 0.0 = somnolent, 1.0 = hypervigilant
    v2_vigilance*: float      ## Sensibilité aux signaux

    # V3: Cost / Effort / Fatigue
    v3_effort_accumulated*: float    ## Coût cumulé
    v3_fatigue_level*: float          ## 0.0 = frais, 1.0 = épuisé
    v3_cost_perceived*: float         ## Coût subjectif actuel

    # V4: Stress / Threat Regime
    v4_stress_level*: float           ## 0.0 = détendu, 1.0 = stressé
    v4_threat_imminent*: bool         ## Mode menace activé
    v4_allostatic_load*: float        ## Charge allostatique cumulée

    # V5: Urgency / Time Pressure
    v5_urgency*: float                ## 0.0 = relax, 1.0 = urgent
    v5_time_pressure*: float          ## Contrainte temporelle objective
    v5_deadline_proximity*: float     ## 0.0 = loin, 1.0 = imminent
```

**Pourquoi ces 5 variables ?**  
Elles correspondent à la littérature neuroscientifique sur les systèmes régulateurs :
| Variable | Analogie biologique | Fonction dans l'agent |
|---|---|---|
| V1 | Cortex préfrontal | Estimation de la qualité de la prédiction |
| V2 | Système activateur réticulé | Niveau d'alerte |
| V3 | Anaérobie musculaire | Ressources cognitives consommées |
| V4 | Axe HPA (cortisol) | Réaction au stress et aux menaces |
| V5 | Horloge circadienne | Pression temporelle |

#### Le cycle cognitif (`src/harness/orchestrator.nim`, lignes 7–12)

```
o_t → [M1:Router] → x_t → [V*] → [M3:Gate] → a_t → [M4:Stop] → [M6:Memory]
                                       ↓
                                  [M5:Learning]
                                       ↓
                                  [M7:Meta]
```

**Description de chaque étape :**

1. **o_t (Observation)** : Signal sensoriel brut (`ObservationType` : perceptual, event, surprise, stop, social, interoceptive)
2. **M1 (Router)** : Choisit quel sous-modèle activer selon le type d'observation
3. **x_t (Latent State)** : Représentation interne de l'état courant
4. **V*** : Les variables d'état modulent l'activation des modules
5. **M3 (Gate)** : Sélectionne l'action parmi les politiques candidates
6. **a_t (Action)** : Action exécutée (ToolCall, message, etc.)
7. **M4 (Stop)** : Vérifie si l'action respecte les invariants de sécurité
8. **M5 (Learning)** : Met à jour les poids selon l'erreur de prédiction
9. **M6 (Memory)** : Stocke l'épisode dans la mémoire épisodique
10. **M7 (Meta)** : Ajuste le ratio exploration/exploitation et le budget d'effort

#### L'orchestrateur (`src/harness/orchestrator.nim`, lignes 49–82)

```nim
type
  HarnessOrchestrator* = object
    # Modules M1–M7
    m1_router*: RouterM1
    m2_state*: StateM2
    m3_gate*: PolicyGateM3
    m4_stop*: StopM4
    m5_learning*: LearningM5
    m7_meta*: MetaM7

    # État global
    current_vars*: StateVariables
    cycle_count*: int

    # Historique
    cycle_history*: seq[CognitiveCycle]

    # Configuration
    cycle_timeout*: float
    max_cycles*: int

    # Pré-allocation pour éviter les malloc par cycle
    m2_input_buffer*: seq[float]
    id_buffer*: array[64, char]    ## Buffer réutilisable pour formatter les IDs
```

**Optimisation clé : `id_buffer`**  
Au lieu d'allouer une nouvelle chaîne de caractères à chaque cycle pour les identifiants d'épisodes, l'orchestrateur réutilise un buffer pré-alloué de 64 caractères. Sur des centaines de milliers de cycles, cela évite des millions d'allocations mémoire.

### Idées d'amélioration (non implémentées)

- **M17 (World Model)** : Prédire l'état futur de l'environnement pour anticiper les conséquences des actions avant de les exécuter.
- **Parallel M1–M3** : Exécuter le routage, la représentation d'état et la sélection de porte en parallèle si les modules sont indépendants.
- **Neuromorphic simulation** : Exécuter le cycle cognitif sur un simulateur de spiking neural network (ex: NEST) au lieu d'un calcul numérique.
- **Curiosity module** : Ajouter une variable V6 (curiosity) qui modifie le ratio exploration/exploitation selon la surprise des observations.



---

*Voir aussi : Chapitre 34 (Tracing), Chapitre 38 (Dashboard), Chapitre 39 (Active Inference).*


---

## Chapitre 37 — SemanticPointers : penser en vecteurs

> *Le SemanticPointer n'est pas un embedding. C'est une algèbre de la pensée — où binder deux concepts crée un troisième, et où débind permet d'interroger la structure.*

Ce chapitre présente les **grands principes** des SemanticPointers, leurs fonctions principales, leur implémentation, les tests, et des améliorations. Comme pour le Harness, il n'est pas exhaustif sur chaque fonction — l'objectif est de **faire comprendre** cette architecture fascinante.

## 32.1 — Qu'est-ce qu'un SemanticPointer ?

Un SemanticPointer est un **vecteur de haute dimension** (512-2048) qui représente un concept, une relation, ou un épisode. Mais contrairement aux embeddings LLM qui sont opaques, les SemanticPointers sont **algébriques** : on peut les combiner, les interroger, les décoder.

```
Embedding (opaque):  "chat" → [0.12, -0.34, 0.56, ...]
                                    ↑ vous ne savez pas ce que chaque dimension signifie

SemanticPointer (structuré):  "chat" → WHO⊛chat_acteur + WHAT⊛manger + WHERE⊛cuisine
                                       ↑ chaque composant est queryable
```

L'intuition clé : **binder** deux vecteurs via convolution circulaire crée un nouveau vecteur qui *contient* les deux, et **unbind** permet de récupérer l'un ou l'autre.

### Analogie : le cerveau

Le cerveau n'utilise pas des symboles isolés. Il utilise des **représentations distribuées** où :
- Un concept n'est pas stocké dans un neurone, mais dans un *pattern* sur des milliers de neurones
- Deux concepts peuvent être combinés en un nouveau pattern (binding)
- La combinaison est réversible : on peut "demander" à un pattern quel rôle il contient

C'est exactement ce que font les **Holographic Reduced Representations** (HRR, Plate 1995) et la **Semantic Pointer Architecture** (SPA, Eliasmith 2013).

## 32.2 — Les trois opérations fondamentales

### 1. Binding : ⊛ (convolution circulaire)

```
AGENT ⊛ "John" → [vecteur_A]
```

La convolution circulaire **combine** deux vecteurs en un troisième, dissimilaire aux deux originaux, mais de même dimension. C'est l'analogue d'une multiplication :

```
      a = [a₁, a₂, ..., a_D]
      b = [b₁, b₂, ..., b_D]

(a ⊛ b)_i = Σⱼ aⱼ × b_{(i-j) mod D}
```

**Propriété** : a ⊛ b ≈ b ⊛ a (commutatif) — utile pour les relations bidirectionnelles.

### 2. Unbinding : ⊛ involution

```
(AGENT ⊛ "John") ⊛ AGENT⁺ ≈ "John"
```

L'involution AGENT⁺ est l'inverse approximatif. Appliquer le binding avec l'inverse *extrait* le vecteur lié. C'est l'analogue d'une division.

**Propriété** : L'unbinding est **approximatif** — le vecteur récupéré est bruité. On utilise la cleanup memory (recherche exhaustive dans la table de symboles) pour trouver le symbole le plus proche.

### 3. Superposition : + (addition normalisée)

```
WHO⊛John + WHAT⊛mange = "épisode"
```

La superposition **ajoute** plusieurs vecteurs en un seul. Tous les composants restent identifiables (car ils sont quasi-orthogonaux en haute dimension).

**Propriété** : La superposition est l'analogue d'une union. On peut interroger n'importe quel rôle dans le vecteur composé.

### Visualisation des trois opérations

```
BINDING (⊛)                              SUPERPOSITION (+)
─────────────────                         ───────────────
AGENT ──⊛──→ AGENT⊛John     WHO⊛John ──+──→ ÉPISODE
  │                    │      WHAT⊛mange ──┘       │
John ──⊛──→ (combine)──┘                              │
                                                       ▼
                              ┌─────────────────────────┐
                              │   query(épisode, WHO)   │
                              │   = épisode ⊛ WHO⁺      │
                              │   ≈ "John" (cleanup)    │
                              └─────────────────────────┘
```

## 32.3 — Les deux implémentations dans nimagent

nimagent contient **deux implémentations** des SemanticPointers :

### 1. SemanticPointer/ (module standalone)
Fichiers : `src/SemanticPointer/src/{types, layers, attention_motor}.nim`

Utilise **Arraymancer** (tenseurs GPU) pour les calculs. Fournit un moteur d'attention *reflex/cortical*.

### 2. harness/m16_semantic_pointers.nim (intégré au Harness)
Fichier : `src/harness/m16_semantic_pointers.nim`

Utilise **des séquences pures** (pas de tenseurs). Intégré directement avec le cycle M1-M7. Encode les épisodes M6 et les variables V1-V5.

### Comparaison

| Feature | SemanticPointer/ | M16 |
|---------|-----------------|-----|
| Maths | Arraymancer Tensor | seq[float] |
| GPU | Oui (si CUDA) | Non |
| Binding | Non implémenté | circularConvolve |
| Unbinding | Non | involution + unbind |
| Cleanup | Non | cleanup (recherche exhaustive) |
| Épisodes | Non | encodeEpisode |
| V1-V5 | Non | encodeStateVariables |
| Attention | Reflex/Cortical | Non |
| Performance | O(D²) sur GPU | O(D²) sur CPU |

L'implémentation **M16** est plus complète pour la manipulation sémantique. L'implémentation **SemanticPointer/** a le moteur d'attention réflexe/cortical unique.

## 32.4 — M16 en profondeur

### Types de base

```nim
SemanticVector* = object        # data: seq[float], dim: int, normalized: bool
SemanticStructure* = enum       # ssConcept, ssRelation, ssEpisode, ssRule, ssSequence, ssHierarchy
SemanticPointer* = object       # vector + ptype + depth + source
SymbolTable* = object           # symbols: Table[string, SemanticVector], dim: int
SemanticPointerM16* = object    # enabled + symbol_table + dim + last_episode + current_state
                                #   + context_stack + recent_bindings
FactorizationResult* = object   # success + candidates + best_match + confidence
```

### Fonctions principales

**Génération et calcul vectoriel :
- `generateRandomVector(dim)` — vecteur aléatoire N(0,1) normalisé
- `circularConvolve(a, b)` — binding ⊛
- `involution(v)` — inverse approximatif v⁺
- `unbind(bound, binder)` — unbinding = bound ⊛ binder⁺
- `superpose(vectors)` — addition normalisée
- `dot(a, b)` — similarité cosinus

**Table de symboles :
- `initSymbolTable(dim=512)` — crée la table
- `registerSymbol(table, name)` — ajoute un symbole aléatoire
- `getSymbol(table, name)` — récupère (ou vecteur aléatoire si absent)
- `getOrCreate(table, name)` — récupère ou crée

**Encodage structurel :
- `encodeRoleFiller(table, role, filler)` — ROLE ⊛ FILLER
- `encodeConcept(table, id, label, category)` — concept composite
- `encodeEpisode(m16, who, what, where, valence)` — WHO⊛who + WHAT⊛what + WHERE⊛where + VALENCE⊛val
- `encodeRule(table, condition, action)` — CONDITION⊛cond + ACTION⊛act
- `encodeSequence(table, items)` — POS0⊛item0 + POS1⊛item1 + ...

**Décodage (query) :
- `queryEpisode(episode, table, role)` — episode ⊛ ROLE⁺ → cleanup
- `findSimilarEpisodes(query, episodes, threshold)` — par similarité cosinus
- `decodeHierarchy(root, table, depth)` — extraction récursive CHILD/NEXT

**Intégration Harness :
- `encodeStateVariables(m16, vars)` — encode V1-V5 en pointeur
- `compareStates(s1, s2)` — similarité entre deux états cognitifs
- `predictNextState(m16, current, rule)` — prédiction par binding

**Constructeur :
- `initSemanticPointerM16(dim=512, enabled=true)` — initialise M16 avec symboles AGENT, ACTION, WHO, WHAT, WHERE, WHEN, VALENCE, etc.
- `getStats(m16)` — statistiques JSON

## 32.5 — Le moteur d'attention Reflex/Cortical

Le module `SemanticPointer/attention_motor.nim` implémente un modèle *à deux voies* du traitement de l'information :

```
                      ┌────────────────────┐
                      │   STIMULUS          │
                      │   (vecteur)         │
                      └────────┬───────────┘
                               │
                               ▼
                  ┌─────────────────────────┐
                  │  similarité = dot(      │
                  │    pointer, stimulus)   │
                  └────────┬───────────────┘
                           │
                    ┌──────┴──────┐
                    │             │
           similarity > 0.8    similarity ≤ 0.8
           (SEUIL REFLEXE)     (EN DESSOUS)
                    │             │
                    ▼             ▼
              ┌──────────┐  ┌──────────────┐
              │  REFLEXE  │  │   CORTICAL    │
              │ Capture!  │  │  Évolution   │
              │           │  │              │
              │ pointer = │  │ pointer =    │
              │  stimulus │  │  sigmoid(    │
              │           │  │   W×p+b     │
              │           │  │   +0.1×stim) │
              │ return    │  │              │
              │  true     │  │ return false │
              └──────────┘  └──────────────┘
```

### Principe dual
- **Reflexe** : Si le stimulus ressemble assez au pointeur courant (similarité > seuil), le système "capture" le stimulus — remplacement immédiat du pointeur. C'est rapide, réactif, analogue à un reflexe spinal.
- **Cortical** : Si le stimulus est nouveau, le système intègre lentement via la couche corticale (poids+bias → sigmoid → normalisation). Le pointeur évolue graduellement. C'est lent, adaptatif, analogue au cortex.

### Implémentation

```nim
proc processStimulus*(m: AttentionMotor, stimulus: Tensor[float32]): bool =
  let similarity = (m.pointer * stimulus.transpose()).sum()

  if similarity > m.reflexThreshold:
    m.pointer = stimulus.normalize()    # REFLEXE : capture immédiate
    return true
  else:
    m.pointer = m.cortex.processCortical(m.pointer, stimulus)  # CORTICAL : évolution lente
    return false
```

La couche corticale :

```nim
proc processCortical*(layer: CortexLayer, pointer, stimulus: Tensor[float32]): Tensor[float32] =
  let activation = (pointer * layer.weights + layer.bias).sigmoid()
  return (activation + (stimulus * 0.1f)).normalize()
```

**Interprétation** :
- `pointer * layer.weights` : projection du pointeur actuel dans l'espace des poids (réseau récurrent)
- `.sigmoid()` : fonction d'activation non-linéaire (bornée entre 0 et 1)
- `+ (stimulus * 0.1f)` : injection faible du stimulus (10% de contribution)
- `.normalize()` : maintient le vecteur sur l'hyper-sphère unitaire

## 32.6 — Un exemple complet : encoder et interroger un épisode

```nim
import nimagent/harness/m16_semantic_pointers

proc demoSemanticPointers() =
  ## Démonstration : encoder un épisode et l'interroger

  # 1. Initialiser M16
  var m16 = initSemanticPointerM16(dim = 512)

  # 2. Encoder un épisode
  let episode = m16.encodeEpisode(
    who = "Alice",
    what = "présentation_projet",
    where = "salle_conférence",
    valence = 0.8  # positif
  )
  echo "Épisode encodé : ", episode.ptype, " depth=", episode.depth
  echo "Source : ", episode.source

  # 3. Interroger : QUI ?
  let who_result = queryEpisode(episode, m16.symbol_table, "WHO")
  echo "Qui ? → ", who_result.best_match, " (confiance: ", who_result.confidence, ")"

  # 4. Interroger : QUOI ?
  let what_result = queryEpisode(episode, m16.symbol_table, "WHAT")
  echo "Quoi ? → ", what_result.best_match, " (confiance: ", what_result.confidence, ")"

  # 5. Interroger : OÙ ?
  let where_result = queryEpisode(episode, m16.symbol_table, "WHERE")
  echo "Où ? → ", where_result.best_match, " (confiance: ", where_result.confidence, ")"

  # 6. Encoder un second épisode
  let episode2 = m16.encodeEpisode(
    who = "Bob",
    what = "réunion_budget",
    where = "bureau_DG",
    valence = -0.3  # négatif
  )

  # 7. Trouver des épisodes similaires
  let query = m16.encodeEpisode(
    who = "Alice",
    what = "présentation_projet",
    where = "salle_conférence",
    valence = 0.7
  )
  let similar = findSimilarEpisodes(query, @[episode, episode2], threshold = 0.3)
  echo "Épisodes similaires : ", similar.len
  for ep in similar:
    echo "  → ", ep.source, " (sim=", $dot(query.vector, ep.vector), ")"

  # 8. Encoder l'état cognitif V1-V5
  var vars = initStateVariables()
  vars.v1_precision = 0.7
  vars.v2_arousal = 0.4
  vars.v3_fatigue_level = 0.2
  vars.v4_stress_level = 0.3
  vars.v5_urgency = 0.6

  let state_ptr = m16.encodeStateVariables(vars)
  echo "État encodé : ", state_ptr.source

  # 9. Comparer avec un autre état
  vars.v4_stress_level = 0.8
  vars.v2_arousal = 0.9
  let stressed_state = m16.encodeStateVariables(vars)
  echo "Similarité normal/stressé : ", compareStates(state_ptr, stressed_state)

  # 10. Statistiques
  echo m16.getStats()

demoSemanticPointers()
```

### Sortie attendue (approximative)

```
Épisode encodé : ssEpisode depth=2
Source : M6_episodic
Qui ? → Alice (confiance: 0.62)
Quoi ? → présentation_projet (confiance: 0.55)
Où ? → salle_conférence (confiance: 0.48)
Épisodes similaires : 1
  → M6_episodic (sim=0.95)
État encodé : V1V5_state
Similarité normal/stressé : 0.72
{"enabled": true, "dimension": 512, "symbols_registered": 14, ...}
```

**Note** : L'unbinding est approximatif — la confiance diminue avec la profondeur de binding. Un binding de profondeur 2 (episode = ROLE ⊛ filler ⊛ ROLE ⊛ filler superposé) perd plus d'information qu'un binding de profondeur 1.

## 32.7 — Exemple : le moteur d'attention

```nim
import nimagent/SemanticPointer/src/attention_motor

proc demoAttentionMotor() =
  let motor = newAttentionMotor(dim = 512)

  # Stimulus 1 : similaire au pointeur initial (aléatoire)
  # → Probablement cortical (évolution lente)
  let stim1 = randomTensor[float32]([1, 512], 1.0f).normalize()
  let isReflex1 = motor.processStimulus(stim1)
  echo "Stimulus 1 reflex? ", isReflex1  # probablement false

  # Stimulus 2 : identique au pointeur actuel
  # → réflexe assuré (similarité = 1.0)
  let stim2 = motor.pointer.clone()
  let isReflex2 = motor.processStimulus(stim2)
  echo "Stimulus 2 reflex? ", isReflex2  # true (similarité = 1.0 > 0.8)

  # Stimulus 3 : stim1 répéte plusieurs fois
  # → après plusieurs expositions, le pointeur a évolué vers stim1
  for i in 0..<20:
    discard motor.processStimulus(stim1)
  let isReflex3 = motor.processStimulus(stim1)
  echo "Stimulus 1 après 20 expositions? ", isReflex3  # probablement true maintenant

demoAttentionMotor()
```

**Interprétation** : Le moteur d'attention apprend *par exposition répétée*. Un stimulus novel est traité corticalement (lent). Après suffisamment d'expositions, le pointeur a convergé vers le stimulus, et les futures présentations déclenchent un réflexe (rapide). C'est analogue à l'apprentissage perceptuel.

## 32.8 — Tester les SemanticPointers

### Test unitaire M16

```nim
import unittest
import nimagent/harness/m16_semantic_pointers

suite "SemanticPointer M16":
  test "Binding/unbinding roundtrip":
    var table = initSymbolTable(512)
    table.registerSymbol("AGENT")
    table.registerSymbol("Alice")

    let bound = circularConvolve(table.getSymbol("AGENT"), table.getSymbol("Alice"))
    let unbound = unbind(bound, table.getSymbol("AGENT"))
    let result = cleanup(unbound, table)
    check result.best_match == "Alice"
    check result.confidence > 0.3

  test "Superposition preserves components":
    var table = initSymbolTable(512)
    table.registerSymbol("A")
    table.registerSymbol("B")
    table.registerSymbol("C")
    table.registerSymbol("ROLE1")
    table.registerSymbol("ROLE2")

    let r1 = encodeRoleFiller(table, "ROLE1", "A")
    let r2 = encodeRoleFiller(table, "ROLE2", "B")
    let combined = superpose(@[r1.vector, r2.vector])

    # ROLE1 et ROLE2 sont queryables
    let q1 = unbind(combined, table.getSymbol("ROLE1"))
    let c1 = cleanup(q1, table)
    check c1.best_match == "A"

  test "Random vectors are quasi-orthogonal":
    let v1 = generateRandomVector(512)
    let v2 = generateRandomVector(512)
    let sim = dot(v1, v2)
    check abs(sim) < 0.2  # quasi-orthogonal en D=512

  test "Episode encoding and query":
    var m16 = initSemanticPointerM16(512)
    let ep = m16.encodeEpisode("Alice", "manger", "cuisine", 0.5)
    let who_result = queryEpisode(ep, m16.symbol_table, "WHO")
    check who_result.success
    check who_result.best_match == "Alice"
```

### Test de performance M16

```nim
import times

proc benchmarkM16() =
  let dim = 512
  var m16 = initSemanticPointerM16(dim)
  let start = epochTime()

  # Encoder 1000 épisodes
  for i in 0..<1000:
    discard m16.encodeEpisode(
      "agent_" & $i,
      "action_" & $(i mod 20),
      "lieu_" & $(i mod 10),
      float(i mod 5) / 5.0
    )

  let encodeTime = epochTime() - start
  echo "1000 encodages: ", encodeTime.formatFloat(ffDecimal, 3), "s"

  # Interroger 100 fois
  let startQuery = epochTime()
  for i in 0..<100:
    discard queryEpisode(m16.last_episode, m16.symbol_table, "WHO")

  let queryTime = epochTime() - startQuery
  echo "100 queries: ", queryTime.formatFloat(ffDecimal, 3), "s"

benchmarkM16()
```

### Test du moteur d'attention

```nim
suite "AttentionMotor":
  test "Identical stimulus triggers reflex":
    let motor = newAttentionMotor(256)
    let stimulus = motor.pointer.clone()
    check motor.processStimulus(stimulus) == true

  test "Random stimulus is cortical":
    let motor = newAttentionMotor(256)
    let novel = randomTensor[float32]([1, 256], 1.0f).normalize()
    # First exposure: likely cortical (not guaranteed, but probable)
    let result = motor.processStimulus(novel)
    # After repeated exposure, should become reflex
    for i in 0..<50:
      discard motor.processStimulus(novel)
    check motor.processStimulus(novel) == true

  test "Threshold is respected":
    let motor = newAttentionMotor(256)
    motor.reflexThreshold = 0.99f  # Very high threshold
    let similar_stim = motor.pointer.clone() * 0.5f
    check motor.processStimulus(similar_stim) == false
```

## 32.9 — Intégration M16 + M6 + Agent SDK

Le pattern d'intégration le plus puissant combine les SemanticPointers avec la mémoire M6 et l'Agent SDK :

```nim
proc cognitiveAgentWithM16*(agent: Agent, m16: var SemanticPointerM16): Future[string] {.async.} =
  ## Agent cognitif utilisant M16 pour l'encodage sémantique

  # 1. L'agent reçoit une demande
  let userInput = "Alice a présenté le projet en réunion"

  # 2. Extraire les entités (simpliste — un vrai parser serait mieux)
  let who = "Alice"
  let what = "présentation_projet"
  let where = "réunion"
  let valence = 0.5

  # 3. Encoder en SemanticPointer M16
  let episode = m16.encodeEpisode(who, what, where, valence)

  # 4. Chercher des épisodes similaires dans la mémoire existante
  let similar = findSimilarEpisodes(episode, m16.context_stack, threshold = 0.4)

  # 5. Construire le contexte pour l'agent
  var contextAddition = ""
  if similar.len > 0:
    contextAddition = "\nSouvenirs similaires (" & $similar.len & ") :"
    for ep in similar:
      let who_q = queryEpisode(ep, m16.symbol_table, "WHO")
      let what_q = queryEpisode(ep, m16.symbol_table, "WHAT")
      contextAddition &= "\n- " & who_q.best_match & " a fait " & what_q.best_match

  # 6. Ajouter à la mémoire de l'agent
  agent.memory.addMessage(Message(role: System, content: contextAddition))

  # 7. Exécuter l'agent
  let response = await agent.run(userInput)

  # 8. Stocker l'épisode pour les futures requêtes
  m16.context_stack.add(episode)
  if m16.context_stack.len > 50:  # Limiter la taille
    m16.context_stack = m16.context_stack[^50..^1]

  return response
```

## 32.10 — Améliorations proposées

1. **Unification des deux implémentations** : Actuellement M16 (seq[float]) et SemanticPointer/ (Arraymancer) sont séparées. L'idéal serait un backend abstrait avec deux implémentations :

```nim
type
  VectorBackend* = enum vbSeq, vbTensor
  SemanticVectorConfig* = object
    backend*: VectorBackend
    dim*: int

proc newSemanticVector*(config: SemanticVectorConfig): SemanticVector =
  case config.backend
  of vbSeq: # seq[float] implementation (CPU, no deps)
  of vbTensor: # Arraymancer implementation (GPU, needs arraymancer)
```

Cela permettrait de basculer entre CPU et GPU sans changer le code métier.

2. **FFT pour la convolution circulaire** : La convolution circulaire est O(D²). En passant par la FFT (Fast Fourier Transform), on obtient O(D log D) — un speedup massif en haute dimension :

```nim
import numericalnim/fft

proc circularConvolveFFT*(a, b: SemanticVector): SemanticVector =
  ## Convolution via FFT : O(D log D) au lieu de O(D²)
  let fft_a = fft(a.data)
  let fft_b = fft(b.data)
  var result_data = newSeq[float](a.dim)
  for i in 0..<a.dim:
    result_data[i] = fft_a[i] * fft_b[i]
  result_data = ifft(result_data)
  # ... normalization
```

En D=2048, cela donne un speedup de ~100x.

3. **Cleanup Memory avec LSH** : Le cleanup actuel (recherche exhaustive dans la table de symboles) est O(N×D) où N est le nombre de symboles. Avec Locality-Sensitive Hashing (LSH), on peut réduire à O(log N × D) :

```nim
import nimble_lsh

type
  CleanupMemory* = object
    table: SymbolTable
    index: LSHIndex  # Index de hachage sensible à la localité

proc fastCleanup*(v: SemanticVector, mem: CleanupMemory): FactorizationResult =
  let candidates = mem.index.query(v.data, topK = 5)
  # Ne comparer que les 5 candidats les plus proches au lieu de tous les N
  for name in candidates:
    let sim = dot(v, mem.table.getSymbol(name))
    # ...
```

4. **Persistent Symbolic Memory** : La table de symboles est en mémoire uniquement. Ajouter la persistance :

```nim
proc saveSymbolTable*(table: SymbolTable, path: string) =
  var j = %*{"dim": table.dim, "symbols": %*{}}
  for name, vec in table.symbols:
    var arr = newJArray()
    for v in vec.data: arr.add(%v)
    j["symbols"][name] = arr
  writeFile(path, j.pretty())

proc loadSymbolTable*(path: string): SymbolTable =
  let data = parseFile(path)
  result = initSymbolTable(data["dim"].getInt())
  for name, arr in data["symbols"]:
    var vec = generateRandomVector(result.dim)  # placeholder
    for i, v in arr: vec.data[i] = v.getFloat()
    result.symbols[name] = vec
```

5. **Reflex Threshold Adaptatif** : Dans le moteur d'attention, le `reflexThreshold = 0.8` est fixe. Un threshold adaptatif permettrait de moduler la sensibilité : en régime exploratoire (V1_precision bas), baisser le threshold (capturer plus de stimuli) ; en régime exploitatoire (V1_precision haut), l'augmenter (filtrer plus strictement).

```nim
proc adaptiveThreshold*(vars: StateVariables): float32 =
  let base = 0.8f
  let v1_mod = (1.0f - vars.v1_precision.float32) * 0.2f  # 0.0 à 0.2
  result = base - v1_mod  # 0.6 (incertain) à 0.8 (certain)
```

6. **Binding non-commutatif** : La convolution circulaire est commutative (a ⊛ b = b ⊛ a), ce qui pose problème pour les relations asymétriques (AGENT ⊛ "mange" ≠ "mange" ⊛ AGENT). Implémenter une variante **permutation-based** qui casse la commutativité :

```nim
proc permutedConvolve*(a, b: SemanticVector, perm: seq[int]): SemanticVector =
  ## Convolution avec permutation : a ⊛ perm(b)
  ## Casse la commutativité : a ⊛ perm(b) ≠ b ⊛ perm(a)
  let b_permuted = permute(b, perm)
  result = circularConvolve(a, b_permuted)
```

7. **Integration directe avec les embeddings LLM** : Actuellement, les symboles sont aléatoires. On pourrait initialiser la table de symboles avec les embeddings du modèle LLM (via `provider.getEmbedding()`), créant un pont entre les représentations du modèle et les opérations de la SPA :

```nim
proc initSymbolTableFromLLM*(provider: LLMProvider, words: seq[string]): Future[SymbolTable] {.async.} =
  result = initSymbolTable()
  for word in words:
    let embedding = await provider.getEmbedding(word)
    # Normaliser à la dimension de la table
    var vec = SemanticVector(dim: result.dim, normalized: true)
    for i in 0..<min(embedding.len, result.dim):
      vec.data[i] = embedding[i]
    result.symbols[word] = vec
```

Cela créerait une **représentation hybride** : les symboles héritent de la sémantique du LLM, mais peuvent être bindés/unbindés via la SPA.

8. **Visualisation 2D (t-SNE/UMAP)** : Ajouter une projection 2D des SemanticPointers pour visualiser les relations conceptuelles en temps réel dans le dashboard.

---

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne — M16 Semantic Pointers (`src/harness/m16_semantic_pointers.nim`)

#### Pourquoi des pointeurs sémantiques ?

Le cerveau humain n'a pas de bases de données relationnelles. Il représente les concepts comme des **vecteurs dans un espace hyperdimensionnel** (≈10 000 dimensions pour le cortex préfrontal). Les relations entre concepts sont encodées par des opérations algébriques sur ces vecteurs.

Par exemple, "chat mange souris" est encodé comme : `Chat ⊗ Mange ⊗ Souris` (binding de 3 vecteurs). On peut ensuite faire : `(Chat ⊗ Mange ⊗ Souris) ⊛ Inv(Mange)` et obtenir approximativement `Chat ⊗ Souris` — comme un « mot à blanc » dans l'espace vectoriel.

#### Génération de vecteurs (`generateRandomVector`)

```nim
proc generateRandomVector*(dim: int): SemanticVector =
  result.dim = dim
  result.data = newSeq[float](dim)
  var sum_sq = 0.0

  for i in 0..<dim:
    let v = gauss(0.0, 1.0)   # Distribution normale N(0,1)
    result.data[i] = v
    sum_sq += v * v

  let norm = sqrt(sum_sq / dim.float)
  if norm > 0:
    for i in 0..<dim:
      result.data[i] /= norm
  result.normalized = true
```

**Pourquoi `N(0,1)` puis normalisation ?**  
Par le théorème central limite, la somme de D variables aléatoires indépendantes tend vers une gaussienne. En normalisant par `√D`, on garantit que le produit scalaire de deux vecteurs aléatoires indépendants est environ `1/D` (quasi-orthogonaux) — propriété essentielle pour que le binding ne crée pas de collisions.

#### Binding circulaire (circular convolution)

```nim
proc circularConvolve*(a, b: SemanticVector): SemanticVector =
  ## u_i = Σ_j a_j * b_{(i-j) mod D}
  result.dim = a.dim
  result.data = newSeq[float](a.dim)

  for i in 0..<a.dim:
    var sum = 0.0
    for j in 0..<a.dim:
      let idx = (i - j) mod a.dim
      sum += a.data[j] * b.data[idx]
    result.data[i] = sum / a.dim.float   # Normalisation par dim
```

**Propriété magique du binding :** `(A ⊗ B) ⊛ Inv(B) ≈ A`. On peut lier des concepts, les stocker comme un seul vecteur, puis les relire par débinding. C'est l'équivalent d'une **clé-valeur** dans un espace vectoriel.

#### Unbinding (involution + convolution)

```nim
proc involution*(v: SemanticVector): SemanticVector =
  ## w^+ = (w_1, w_D, w_{D-1}, ..., w_2)
  result.data[0] = v.data[0]
  for i in 1..<v.dim:
    result.data[i] = v.data[v.dim - i]
  result.normalized = v.normalized

proc unbind*(bound, binder: SemanticVector): SemanticVector =
  let inv = involution(binder)
  result = circularConvolve(bound, inv)
```

**Pourquoi `involution` et pas juste l'inverse ?**  
En algèbre de convolution circulaire, l'inverse exact est coûteux (O(D² log D) en FFT). L'involution est une approximation O(D) suffisante pour le « cleanup memory » (recherche par similarité).

#### Superposition (union)

```nim
proc superpose*(vectors: openArray[SemanticVector]): SemanticVector =
  for v in vectors:
    for i in 0..<dim:
      result.data[i] += v.data[i]
  # Normalisation
```

`Superpose([A, B, C])` donne un vecteur qui est « à la fois A, B et C ». Le cleanup memory peut ensuite extraire les composants individuels par similarité cosinus.

#### Intégration avec le harness

```nim
type
  SemanticPointerM16* = object
    enabled*: bool
    symbol_table*: SymbolTable
    dim*: int
    last_episode*: SemanticPointer      ## Dernier épisode encodé
    current_state*: SemanticPointer     ## État cognitif courant
    context_stack*: seq[SemanticPointer]  ## Pile contextuelle
```

Le module M16 reçoit les observations du cycle du harness, les encode en vecteurs, et maintient une **pile contextuelle** (context stack) qui représente la profondeur d'imbrication des tâches.

### Idées d'amélioration (non implémentées)

- **GPU SIMD** : Les opérations `circularConvolve` et `superpose` sont parfaitement parallélisables. Une version GPU (OpenCL/CUDA) accélérerait 100× le binding sur 2048 dimensions.
- **Compression dimensionnelle** : Réduire la dimension D (512 → 256) avec des techniques de sketching (Count-Min, Bloom filters vectoriels) pour les agents embarqués à mémoire limitée.
- **Binding par tranches (chunked)** : Découper les vecteurs en blocs de 64 éléments et utiliser AVX-512 pour les opérations vectorielles, réduisant le temps CPU de 5×.
- **Fuzzy factorization** : Au lieu de `cleanup` par recherche exhaustive dans la table de symboles, utiliser un index HNSW ou un réseau de neurones décodeur pour la factorisation en `O(log n)`.



---

*Voir aussi : Chapitre 36 (Harness), Chapitre 39 (Active Inference), Chapitre 40 (Swarm Patterns).*


---

# Chapter 38 – Dashboard and Real-Time Telemetry

## 🎓 Guide du débutant

Lorsque vous déployez un agent en production, vous ne pouvez pas simplement le lancer et espérer qu'il fonctionne. Vous devez **voir** ce qu'il fait en temps réel. Le dashboard nimagent répond à ce besoin.

### 33.1. Qu'est-ce qu'un dashboard d'agent ?

Imaginez le cockpit d'un avion : vitesses, altitudes, état des moteurs. Le dashboard d'agent est identique : il affiche les métriques vitales de votre agent en direct.

| Métrique | Description | Utilité |
|---|---|---|
| **Tokens/s** | Vitesse de génération du LLM | Diagnostique de latence |
| **Step count** | Nombre d'étapes ReAct | Détection de boucles infinies |
| **Tool calls** | Quels outils sont utilisés | Audit de sécurité |
| **Memory usage** | Taille du contexte | Prévention de dépassement |
| **Error rate** | Fréquence des erreurs | Qualité de service |

### 33.2. Architecture du dashboard

```
┌─────────────────────────────────────────────┐
│           Agent nimagent (Nim)              │
│  ┌─────────┐    ┌─────────┐   ┌────────┐ │
│  │  run()  │───▶│  trace  │──▶│ HTTP   │ │
│  │  chat() │    │  hooks  │   │ stream │ │
│  └─────────┘    └─────────┘   └────────┘ │
└─────────────────────────────────────────────┘
              │ WebSocket/SSE │
              ▼               ▼
┌─────────────────────────────────────────────┐
│           Dashboard (HTML/JS)                 │
│  ┌─────────┐ ┌─────────┐ ┌─────────────┐ │
│  │ Grafana │ │ Custom  │ │ Terminal    │ │
│  │ graphs  │ │ React   │ │ TUI         │ │
│  └─────────┘ └─────────┘ └─────────────┘ │
└─────────────────────────────────────────────┘
```

### 33.3. Implémentation minimale

```nim
import nimagent
import nimagent/network/dashboard

proc main() {.async.} =
  let provider = newOllamaProvider()
  let agent = newAgent("MonAgent", provider)
  
  # Activer le streaming de métriques
  agent.config.enableTracing = true
  
  # Lancer le dashboard web intégré
  let dashboard = newDashboard(port = 8080)
  await dashboard.start(agent)
  
  # L'agent est visible sur http://localhost:8080
  let reponse = await agent.run("Tâche complexe...")
  echo reponse

waitFor main()
```

### 33.4. Grafana Integration

Pour une visualisation professionnelle, exporter les métriques au format **Prometheus** :

```nim
proc exportPrometheus(agent: Agent): string =
  result = ""
  result.add "# HELP nethunter_tokens_total Total tokens generated\n"
  result.add "# TYPE nethunter_tokens_total counter\n"
  result.add "nethunter_tokens_total " & $agent.metrics.totalTokens & "\n"
  result.add "# HELP nethunter_steps_total Total ReAct steps\n"
  result.add "nethunter_steps_total " & $agent.metrics.totalSteps & "\n"
```

Puis configurez Grafana avec **Prometheus** comme source de données et créez un dashboard avec ces métriques.

---

## 💻 Référence API

### Types

| Type | Champs | Description |
|---|---|---|
| `Dashboard` | `port: int`, `agents: seq[Agent]` | Serveur web de monitoring |
| `Metrics` | `totalTokens`, `totalSteps`, `errors` | Métriques cumulatives |

### Procédures

```nim
proc newDashboard*(port: int = 8080): Dashboard
  ## Crée un nouveau dashboard web.

proc start*(dashboard: Dashboard; agent: Agent): Future[void] {.async.}
  ## Démarre le serveur web et connecte un agent.

proc exportPrometheus*(agent: Agent): string
  ## Exporte les métriques au format Prometheus.
```

---

## 🔬 Expert Corner — Deep Dive

### Implémentation interne — Dashboard HTTP (`src/network/dashboard.nim`)

#### Serveur léger pour monitoring (`src/network/dashboard.nim`, lignes 18–60)

```nim
when not defined(useChronos):
  import std/asynchttpserver

  type
    DashboardHandler = ref object
      statusFn: proc(): JsonNode {.gcsafe.}
      requestCount: int

  proc newDashboardHandler(statusFn: proc(): JsonNode {.gcsafe.}): DashboardHandler =
    DashboardHandler(statusFn: statusFn, requestCount: 0)

  proc handleRequest(ctx: DashboardHandler, req: Request) {.async.} =
    ctx.requestCount += 1
    case req.url.path:
    of "/", "/status":
      let status = ctx.statusFn()
      await req.respond(Http200, $status,
        newHttpHeaders([("Content-Type", "application/json")]))
    of "/health":
      await req.respond(Http200, """{"status":"ok"}""")  & "",
        newHttpHeaders([("Content-Type", "application/json")]))
    else:
      await req.respond(Http404, "Not found")
```

**Design : handler stateful avec contexte**  
Le `DashboardHandler` est un objet mutable (`ref object`) qui maintient le compteur `requestCount`. Le `statusFn` est un callback qui retourne dynamiquement le statut JSON de l'agent — chaque requête `/status` appelle la fonction pour avoir les données en temps réel.

#### Binding de port dynamique (lignes 62–76)

```nim
proc startDashboardServer*(statusProvider: proc(): JsonNode {.gcsafe.},
                             initialPort: int = 8080) {.async.} =
    let ctx = newDashboardHandler(statusProvider)
    var server = newAsyncHttpServer()

    proc handler(req: Request) {.async, gcsafe.} =
      await ctx.handleRequest(req)

    for attempt in 0..9:            # Essaie 10 ports consécutifs
      let port = initialPort + attempt
      try:
        server.listen(Port(port))
        echo "[DASHBOARD] Actif sur http://localhost:" & $port
        asyncCheck server.serve(Port(port), handler)
        return
      except:
        echo "[DASHBOARD] Port " & $port & " occupé..."
```

**Pourquoi un fallback de ports ?**  
En développement local, plusieurs agents peuvent être lancés simultanément. Si le port 8080 est occupé par le premier agent, le deuxième essaie 8081, etc. Cela évite les erreurs de binding qui arrêteraient l'agent.

#### Mode Chronos

```nim
else:  # defined(useChronos)
  proc startDashboardServer*(...) {.async.} =
    ## Placeholder pour Chronos
```

L'implémentation Chronos est un **placeholder** — le serveur ne démarre pas. C'est un gap à combler si vous utilisez Chronos (moteur async plus rapide). La raison technique : `asynchttpserver` est le serveur HTTP de `asyncdispatch`, incompatible avec `chronos`.

### Idées d'amélioration (non implémentées)

- **Endpoint Prometheus** : Ajouter `/metrics` qui exporte dans le format Prometheus (`nagent_steps_total`, `nagent_tokens_total`, etc.), directement scrapable par Grafana.
- **SSE temps réel** : Transformer `/status` en Server-Sent Events pour pousser les updates automatiquement au lieu d'attendre les requêtes GET.
- **Auth token** : Ajouter une vérification `Authorization: Bearer ...` sur tous les endpoints pour sécuriser le dashboard.
- **TLS auto-signé** : Générer un certificat auto-signé au démarrage pour du HTTPS local.


---

*Voir aussi : Chapitre 33 (Skills), Chapitre 34 (Tracing), Chapitre 36 (Harness).*


---

# Chapter 39 – Advanced Harness — Active Inference Deep Dive

## 🎓 Guide du débutant

L'**inférence active** (Active Inference / Free Energy Principle) est un cadre théorique de l'Intelligence Artificielle inspiré du cerveau humain. Pensez-y comme un robot qui **prédit** le monde, **compare** ses prédictions à la réalité, puis **agit** pour minimiser l'écart.

### 34.1. Analogie intuitive : le thermostat cognitif

Un thermostat classique mesure la température et corrige. Un thermostat cognitif **prédit** la température future, anticipe, et prévient le problème avant qu'il n'arrive.

Dans nimagent, le **harness** est ce thermostat cognitif. Ses 17 modules (M1–M17) surveillent en permanence l'état mental de l'agent et ajustent son comportement.

### 34.2. Le cycle cognitif simplifié

```
        ┌─────────────┐
        │  O_t        │  ← Observation (entrée utilisateur)
        └──────┬──────┘
               ▼
        ┌─────────────┐
        │  M1 Router  │  ← Quelle action prendre ?
        └──────┬──────┘
               ▼
        ┌─────────────┐
        │  x_t State  │  ← État caché (M2)
        └──────┬──────┘
               ▼
        ┌─────────────┐
        │  M3 Gate    │  ← Porte de décision (politique)
        └──────┬──────┘
               ▼
        ┌─────────────┐
        │  M4 Stop    │  ← Arrêt d'urgence (sécurité)
        └──────┬──────┘
               ▼
        ┌─────────────┐
        │  M5 Learn   │  ← Apprentissage (erreur de prédiction)
        └─────────────┘
```

### 34.3. Paramètres de configuration

```nim
type
  HarnessConfig* = object
    learningRate*: float       # Vitesse d'apprentissage (0.001 par défaut)
    temperature*: float          # Exploration vs exploitation (1.0 = neutre)
    complexityCost*: float     # Pénalité de complexité (régularisation)
    predictionHorizon*: int    # Combien de pas en avant prédire (5)
```

| Paramètre | Valeur basse | Valeur haute | Effet |
|---|---|---|---|
| `learningRate` | Lent à apprendre | Rapide, risque d'oubli | Vitesse d'adaptation |
| `temperature` | Conservateur, sûr | Créatif, risqué | Balance exploration |
| `complexityCost` | Agent complexe | Agent simple | Régularisation |
| `predictionHorizon` | Réactif | Proactif | Anticipation |

---

## 💻 Référence API

### Types fondamentaux du harness

```nim
type
  HiddenState* = object
    beliefs*: seq[float64]      # Distribution de croyances (probabiliste)
    uncertainty*: seq[float64]  # Incertitude associée (variance)
    precision*: float64          # Confiance globale (1/variance moyenne)

  Observation* = object
    sensory*: JsonNode         # Données sensorielles brutes
    context*: Message          # Contexte conversationnel
    timestamp*: DateTime

  ActionPolicy* = object
    actionId*: string
    expectedFreeEnergy*: float64  # FEE — énergie libre attendue
    probability*: float64
```

### Procédures du cycle

```nim
proc perceive*(m1: PrecisionRouter, obs: Observation): HiddenState
  ## M1 : Transforme une observation en état caché.

proc predict*(m2: StateDynamics, state: HiddenState, steps: int): seq[HiddenState]
  ## M2 : Prédit l'évolution future de l'état.

proc evaluatePolicies*(m3: PolicyGate, predictions: seq[HiddenState]): seq[ActionPolicy]
  ## M3 : Évalue quelles actions minimisent l'énergie libre.

proc act*(m3: PolicyGate, policy: ActionPolicy): ToolCall
  ## Exécute l'action choisie.

proc safetyCheck*(m4: HardStop, action: ToolCall): bool
  ## M4 : Vérifie si l'action est sûre (renvoie false = blocage).

proc learn*(m5: LearningValuation, expected: HiddenState, actual: Observation)
  ## M5 : Met à jour les croyances selon l'erreur de prédiction.
```

---

## 🔬 Expert Corner — Deep Dive

### Implémentation interne — Inférence active (`src/harness/orchestrator.nim`, `m1_router.nim`, `m2_state.nim`, `m3_gate.nim`)

#### M1 : Routeur de gain (`src/harness/m1_router.nim`, lignes 32–76)

```nim
proc computeRouting*(r: var RouterM1, obs: Observation, vars: StateVariables): RoutingWeights =
  let v1 = vars.v1_precision
  let v2 = vars.v2_arousal
  let v5 = vars.v5_urgency

  # Gain perceptuel : modulé par V1 mais boosté par urgence
  let baseGain = v1
  let urgencyBoost = v5 * 0.3          # Jusqu'à +30% si urgent
  let arousalMod = 0.8 + (v2 * 0.4)    # 0.8–1.2 selon éveil

  result.perceptual_gain = min(1.0, (baseGain + urgencyBoost) * arousalMod)

  # Pondération erreur de prédiction : V1 bas = on apprend davantage
  result.pe_weight = 1.0 - (v1 * 0.5)  # 0.5–1.0

  # Biais politiques : V1 haut = exploitation plutôt qu'exploration
  result.policy_bias = v1

  # Seuil décisionnel : urgent = décision rapide, fatigué = prudence
  let urgencyFactor = 1.0 - (v5 * 0.5)
  let fatigueFactor = 0.7 + (vars.v3_fatigue_level * 0.6)
  result.decision_threshold = 0.5 * urgencyFactor * fatigueFactor
```

**Modélisation multiplicative** :  
M1 est un contrôleur de **gain** qui modulerait la transmission de signaux. Formule clé : `decision_threshold = 0.5 × (1 - 0.5×urgence) × (0.7 + 0.6×fatigue)`.  
- `urgence = 1.0` → seuil = 0.25 (décision rapide, risque d'erreur)  
- `fatigue = 1.0` → seuil = 0.65 (prudence excessive)
- `urgence = 0, fatigue = 0` → seuil = 0.5 (normal)

#### M2 : Réservoir écho (`src/harness/m2_state.nim`, lignes 25–82)

```nim
type
  StateM2* = object
    latent*: LatentState
    reservoir_size*: int           ## Dimension (ex: 64)
    leak_rate*: float              ## Taux de fuite (0–1)
    spectral_radius*: float        ## Rayon spectral (stabilité)
    w_in*: seq[seq[float]]         ## Poids entrée
    w_res*: seq[seq[float]]       ## Poids récurrents
    internal_activation*: seq[float]

proc initStateM2*(dim: int = 64, leak: float = 0.3, spectral: float = 0.95): StateM2 =
  var wIn = newSeq[seq[float]](dim)
  var wRes = newSeq[seq[float]](dim)
  for i in 0..<dim:
    wIn[i] = newSeq[float](dim)
    wRes[i] = newSeq[float](dim)
    for j in 0..<dim:
      wIn[i][j] = rand(1.0) - 0.5
      wRes[i][j] = (rand(1.0) - 0.5) / sqrt(dim.float)

  # Normalisation spectrale approximative
  for i in 0..<dim:
    for j in 0..<dim:
      wRes[i][j] *= spectral / 0.5
```

**Pourquoi un réservoir écho (ESN) ?**  
L'ESN est un type de RNN (réseau récurrent) où seuls les poids de lecture (`w_out`) sont entraînés. Les poids internes (`w_in`, `w_res`) sont fixés aléatoires avec `spectral_radius < 1` pour garantir la stabilité (propriété du réservoir contractant). C'est une approximation de la dynamique cérébrale sans coût d'entraînement cher.

**La normalisation spectrale** garantit que la norme des valeurs propres de `w_res` est < 1.0. Sans cela, l'état interne exploserait (`x ← W·x` → boucle infinie).

#### M3 : Compétition de politiques (`src/harness/m3_gate.nim`, lignes 27–72)

```nim
type
  CompetitionMethod* = enum
    cmWinnerTakeAll,    ## Max value wins (Basal Ganglia-like)
    cmSoftmax,          ## Distribution de probabilité
    cmEpsilonGreedy     ## Exploration aléatoire

  GateState* = enum
    gsOpen, gsClosed, gsGated

  PolicyGateM3* = object
    policies*: seq[Policy]
    selected_policy*: Policy
    competition_method*: CompetitionMethod
    temperature*: float
    epsilon*: float
    write_enable*: GateState
    write_threshold*: float
    repetition_counter*: Table[string, int]

proc computeValues*(gate: var PolicyGateM3, v1, v3, v5: float) =
  for i in 0..<gate.policies.len:
    var p = gate.policies[i]
    # Valeur = base×V1_precision - fatigue_cost×V3 + urgency_boost×V5
    p.value = p.base_value * v1 -
              p.fatigue_cost * v3 +
              p.urgency_bonus * v5
```

**Analogie biologique** : `cmWinnerTakeAll` mime le ganglion basal : les politiques s'affrontent, une seule gagne. C'est **gourmand** (pas de distribution de probabilité) mais **rapide** et **inspectable** (on sait exactement pourquoi une politique a gagné).

### Idées d'amélioration (non implémentées)

1. **Apprentissage du réservoir** : Actuellement `w_in` et `w_res` sont figés. Entraîner `w_res` par gradient descent (RTRL, BPTT) pourrait améliorer la prédiction sur des séquences complexes.

2. **Attention neuronale dans M2** : Ajouter un mécanisme d'attention pour que le réservoir se focalise sur des dimensions spécifiques de l'observation — équivalent à un « zoom » cognitif.

3. **Curiosity engine** : Modifier M1 pour que `pe_weight` augmente quand l'erreur de prédiction est surprenante (bonus de curiosité), encourageant l'exploration.

4. **Méta-apprentissage du learning rate** : Le M5 pourrait ajuster dynamiquement son `adaptation_rate` selon la volatilité récente de l'environnement.

5. **Inférence active multi-agents** : Plusieurs agents partagent un `StateVariables` commun — la précision V1 d'un agent influence la routing des autres.


---

*Voir aussi : Chapitre 36 (Harness), Chapitre 37 (Semantic Pointers), Chapitre 40 (Swarm Patterns).*


---

# Chapter 40 – Swarm Patterns — From Theory to Production

## 🎓 Guide du débutant

Un **swarm** d'agents est comme une colonie de fourmis : chaque agent est simple, mais ensemble ils résolvent des problèmes complexes. Ce chapitre transforme les idées du chapitre 27 en **code exécutable**.

### 35.1. Pattern 1 : Pipeline séquentiel (file d'attente)

Le plus simple : les agents passent le résultat au suivant, comme une chaîne d'assemblage.

```nim
import nimagent
import nimagent/swarm/[bus, actor]

proc pipelineExample() {.async.} =
  let bus = newEventBus()
  
  # Agent 1 : Reçoit une requête, extrait les mots-clés
  let extractor = newSwarmActor("extractor", bus)
  extractor.onMessage = proc(msg: SwarmMessage) {.async.}:
    if msg.topic == "user.request":
      let keywords = extractKeywords(msg.payload)
      await bus.publish("keywords.ready", keywords)
  
  # Agent 2 : Fait une recherche avec les mots-clés
  let searcher = newSwarmActor("searcher", bus)
  searcher.onMessage = proc(msg: SwarmMessage) {.async.}:
    if msg.topic == "keywords.ready":
      let results = await searchDatabase(msg.payload)
      await bus.publish("search.results", results)
  
  # Agent 3 : Synthétise une réponse
  let synthesizer = newSwarmActor("synthesizer", bus)
  synthesizer.onMessage = proc(msg: SwarmMessage) {.async.}:
    if msg.topic == "search.results":
      let answer = await agentLLM.synthesize(msg.payload)
      await bus.publish("final.answer", answer)
  
  # Démarrer la chaîne
  await bus.publish("user.request", "Quel est le sens de la vie ?")
```

### 35.2. Pattern 2 : Vote majoritaire (redondance)

3 agents résolvent le même problème indépendamment. On prend la réponse la plus fréquente.

```nim
proc majorityVote(question: string): string {.async.} =
  let agents = @[
    newAgent("A", providerA),
    newAgent("B", providerB),
    newAgent("C", providerC),
  ]
  
  # Lancer en parallèle
  var answers: seq[Future[string]] = @[]
  for agent in agents:
    answers.add(agent.run(question))
  
  let results = await all(answers)
  return mostFrequent(results)  # Vote majoritaire
```

### 35.3. Pattern 3 : Débat dialectique

Agent 1 argumente **POUR**, Agent 2 argumente **CONTRE**, Agent 3 fait la synthèse.

```nim
proc dialecticalDebate(topic: string): string {.async.} =
  let thesis = await agentPro.run("Argumente POUR : " & topic)
  let antithesis = await agentCon.run("Argumente CONTRE : " & topic)
  let synthesis = await agentSynth.run(
    "Synthétise :\nPOUR: " & thesis & "\nCONTRE: " & antithesis
  )
  return synthesis
```

### 35.4. Pattern 4 : Marché d'agents (enchères)

Les agents **enchérissent** pour accomplir une tâche. Celui qui promet le meilleur ratio qualité/coût gagne.

```nim
type
  Bid* = object
    agentId*: string
    estimatedCost*: float    # Tokens estimés
    estimatedQuality*: float # Confiance en %
    bidScore*: float         # Quality / Cost

proc auction(task: string): Bid {.async.} =
  var bids: seq[Bid] = @[]
  for agent in agents:
    let bid = await agent.estimateTask(task)
    bids.add(bid)
  
  return bids.maxByIt(it.bidScore)  # Meilleur rapport Q/C
```

---

## 💻 Référence API

### Swarm en production

| Procédure | Signature | Usage |
|---|---|---|
| `newEventBus` | `(): EventBus` | Bus de messages central |
| `publish` | `(bus, topic, payload): Future[void]` | Envoi asynchrone |
| `subscribe` | `(bus, topic, handler): void` | Écoute de topic |
| `newSwarmActor` | `(name, bus): SwarmActor` | Wrapper agent pour swarm |
| `broadcast` | `(bus, topic, payload): void` | Envoie à tous |

---

## 🔬 Expert Corner — Deep Dive

### Implémentation des topologies dans `src/swarm/node.nim`

Le module `node.nim` ne fixe pas la topologie. Il fournit les briques : `neighbors`, `topologyRole`, `GossipMessage`. C'est au développeur d'instancier une topologie.

#### Exemple : Étoile

```nim
# hub.nim — Le nœud central
let hub = newSwarmNode(agent, bus)
hub.topologyRole = "leader"
hub.capabilities = @[NodeCapability(name: "orchestrate", confidence: 0.95)]

# worker.nim — Les nœuds périphériques
let worker = newSwarmNode(agent, bus)
worker.topologyRole = "worker"
worker.neighbors["hub"] = NeighborInfo(nodeId: "hub")
```

L'étoile se forme quand tous les workers ont "hub" comme seul voisin. Le hub, lui, doit connaître tous les workers (il reçoit leurs `gkDiscovery` et `gkNeighborList`).

#### Exemple : Gossip mesh

```nim
# Chaque nœud connaît 3–5 voisins aléatoires
for i in 0..<5:
  let neighborId = randomPeer(allNodeIds)
  node.neighbors[neighborId] = NeighborInfo(
    nodeId: neighborId,
    lastSeen: epochTime(),
    capabilities: @[]
  )
```

La topologie maille se forme sans configuration centralisée : chaque nœud se connecte à quelques pairs, et le gossip propage l'information.

#### Patterns actuellement supportés par le code

| Pattern | Support | Source |
|---|---|---|
| **Pipeline** (A → B → C) | ✅ Oui | `actor.nim` (chaine d'outbox→inbox) |
| **Étoile** | ⚠️ Partiel | `node.nim` (topologyRole + neighbors) |
| **Maille/Gossip** | ✅ Oui | `node.nim` (gkNeighborList) |
| **Hiérarchique** | ⚠️ Partiel | `topologyRole` = leader/worker/relay |
| **Map-reduce** | ❌ Non | Pas implémenté |
| **CRDT** | ❌ Non | Pas implémenté |
| **Consensus Raft** | ❌ Non | Pas implémenté |

### Idées d'amélioration (non implémentées)

1. **Auto-topologie** : Les nœuds commencent sans voisins et se connectent dynamiquement selon la latence mesurée (protocole « small-world » de Kleinberg).
2. **CRDTs** : Ajouter des types de données répliqués sans conflit (counters, sets, registers) pour que deux agents puissent modifier une variable simultanément sans perte de données.
3. **Consensus Raft/PBFT** : Pour les décisions critiques (ex: mise à jour globale), exiger un vote à 2/3 des nœuds actifs.
4. **Économie de tokens** : Chaque agent a un budget de tokens. Publier sur le bus coûte des tokens — cela empêche le spam et encourage l'efficacité.
5. **Swarm immunologique** : Des agents « sentinelles » qui surveillent le comportement des autres et isolent les agents suspects (anomalie détectée par M1/M4).
6. **Évolution de swarm** : Les agents peuvent se cloner, muter leurs paramètres (V1–V5), et « mourir » si leur fitness (taux de réussite des tâches) tombe sous un seuil.

---

*Ce chapitre fait le pont entre les concepts de swarm (ch. 27–32) et les patterns de production réels. Ce qui est en ⚠️ partiel existe dans le code mais nécessite une configuration manuelle du développeur.*

---

*Voir aussi : Chapitre 31 (SwarmNode), Chapitre 32 (Patterns), Chapitre 42 (Network).*


---

# Chapter 41 – Testing and Benchmarking Methodology

## 🎓 Guide du débutant

Créer un agent, c'est bien. **Tester** qu'il est fiable, c'est mieux. Ce chapitre donne une méthode systématique pour valider votre agent avant mise en production.

### 36.1. La pyramide des tests d'agent

```
         /\
        /  \     E2E Tests (scénarios complets)
       /____\      ~10 tests
      /      \   (5 min chacun)
     /        \   
    /__________\  Integration Tests (mémoire + outils)
   /            \   ~50 tests
  /______________\   (10 sec chacun)
 /                \
/__________________\ Unit Tests (messages, fonctions)
                      ~200 tests
                      (< 1 sec chacun)
```

### 36.2. Tests unitaires — Les fondations

```nim
# tests/test_messages.nim
import unittest
import nimagent/messages

suite "Messages":
  test "créer un message utilisateur":
    let msg = Message(role: User, content: "Bonjour")
    check msg.role == User
    check msg.content == "Bonjour"
    check msg.toolCalls.len == 0

  test "sérialisation JSON Message":
    let msg = Message(role: Assistant, content: "Réponse", toolCalls: @[
      ToolCall(id: "1", name: "calc", arguments: "{}")
    ])
    let json = msg.toJson()
    check json["role"].getStr == "assistant"
    check json["tool_calls"].len == 1

  test "désérialisation JSON Message":
    let raw = """{"role":"tool","content":"42","tool_call_id":"1"}"""
    let msg = Message.fromJson(parseJson(raw))
    check msg.role == Tool
    check msg.toolCallId == "1"
```

Compile et exécutez :
```bash
nim c -r tests/test_messages.nim
```

### 36.3. Tests d'intégration — L'agent en action

```nim
# tests/test_agent.nim
import nimagent
import nimagent/providers/ollama

suite "Agent ReAct":
  test "agent répond sans outils":
    let provider = newTestProvider(fixedAnswer = "Réponse directe")
    let agent = newAgent("test", provider)
    let result = waitFor agent.run("Question simple")
    check result == "Réponse directe"
    check provider.callCount == 1  # Un seul appel LLM

  test "agent utilise outil calculator":
    let provider = newTestProvider(expectedTool: "calculator")
    let agent = newAgent("test", provider)
    agent.tools.register(calculatorTool())
    let result = waitFor agent.run("Calcule 2+2")
    check result.contains("4")
    check provider.callCount == 2  # Question + résultat outil

  test "context compaction à 80%":
    let provider = newTestProvider(maxTokens: 100)
    let agent = newAgent("test", provider)
    # Injecter 90 tokens de contexte
    for i in 0 ..< 15:
      agent.memory.addMessage(Message(role: User, content: "x" & $i))
    let result = waitFor agent.run("Dernier")
    check agent.memory.messages.len < 15  # Context compacté
```

### 36.4. Tests end-to-end — Scénarios réels

```nim
# tests/test_e2e.nim
suite "Scénarios utilisateur":
  test "réservation de restaurant complète":
    let agent = createRestaurantAgent()
    let result = waitFor agent.run("Réserve une table pour 2 à 19h30")
    check result.contains("réservation confirmée")
    # Vérifier que tous les outils ont été appelés
    check agent.tools.callLog.contains("check_availability")
    check agent.tools.callLog.contains("make_reservation")
    check agent.tools.callLog.contains("send_confirmation")
```

---

## 💻 Référence API

### Outils de test

```nim
proc newTestProvider*(fixedAnswer: string = "",
                      expectedTool: string = "",
                      maxTokens: int = 0): TestProvider
  ## Crée un fournisseur mock pour les tests.

proc assertSteps*(agent: Agent, expected: int)
  ## Vérifie que l'agent a fait exactement N étapes.

proc assertToolsCalled*(agent: Agent, tools: seq[string])
  ## Vérifie que les outils attendus ont été appelés.

proc assertNoError*(agent: Agent)
  ## Vérifie que l'agent n'a pas levé d'exception.
```

---

## 🔬 Expert Corner — Deep Dive

### Tests réels dans le projet

Le dossier `tests/` contient des tests unitaires standard Nim. Il n'y a pas encore de framework de benchmark intégré.

#### Structure actuelle (`tests/`)

```
tests/
├── test_agent.nim        # Tests du cycle ReAct
├── test_tools.nim        # Tests du registre et de la macro llmTool
├── test_memory.nim       # Tests de basic_memory (save/load)
└── test_harness.nim      # Tests du harness (M1–M5)
```

#### Test unitaire basique

```nim
# tests/test_tools.nim
import unittest
import nimagent/tools/registry

suite "Tool Registry":
  test "register tool and retrieve schema":
    let registry = newToolRegistry()
    let tool = calculatorTool()
    registry.register(tool)
    let schema = registry.getToolsSchema()
    check schema.len > 0
    check schema[0]["function"]["name"].getStr() == "calculator"

  test "callTool with valid JSON arguments":
    let registry = newToolRegistry()
    registry.register(addTool())
    let result = waitFor registry.callTool("add", "{\"x\": 5, \"y\": 3}")
    check result == "8"
```

#### Tests de mémoire

```nim
# tests/test_memory.nim
suite "Memory persistence":
  test "save and load roundtrip":
    let mem = newMemoryHistory("system")
    mem.addMessage(Message(role: User, content: "Hello"))
    mem.saveToDisk("test_memory.json")

    let loaded = loadHistoryFromDisk("test_memory.json")
    check loaded.messages.len == 1
    check loaded.messages[0].content == "Hello"
    check loaded.systemPrompt == "system"
```

**Observation :** `loadHistoryFromDisk` ne vérifie pas la somme de contrôle du fichier. Si le fichier `test_memory.json` est corrompu entre `saveToDisk` et `loadHistoryFromDisk`, le parse JSON échouera silencieusement avec un `parseJson` error.

#### Tests du harness

```nim
# tests/test_harness.nim
suite "Harness M1–M3":
  test "M1 routing with high precision":
    let m1 = initRouterM1(baseline = 0.5)
    let vars = StateVariables(v1_precision: 0.9, v2_arousal: 0.3, v5_urgency: 0.0)
    let routing = computeRouting(m1, Observation(), vars)
    check routing.perceptual_gain > 0.8   ## V1=0.9 → gain élevé
    check routing.decision_threshold < 0.6  ## Pas d'urgence → seuil normal

  test "M3 winner-take-all selects highest value policy":
    let gate = initPolicyGateM3(compMethod = cmWinnerTakeAll)
    gate.setPolicies(@[
      Policy(name: "A", base_value: 0.2),
      Policy(name: "B", base_value: 0.8)
    ])
    gate.computeValues(v1 = 1.0, v3 = 0.0, v5 = 0.0)
    check gate.selected_policy.name == "B"
```

### Benchmark manuel

```bash
# Mesurer le temps d'un cycle ReAct
nim c -d:release -o:bin/bench tests/bench_agent.nim
./bin/bench --steps=100 --provider=ollama --model=llama3.2:3b
```

Il n'existe pas encore de benchmark automatisé. Le module `resilience/http_client.nim` pourrait être étendu pour capturer et exporter des métriques (latence, taux d'erreur, tokens/seconde).

### Idées d'amélioration (non implémentées)

1. **Benchmark automatisé** : Créer `tests/benchmark.nim` qui exécute 100 cycles ReAct et exporte un rapport JSON avec latence moyenne, P99, tokens/seconde.
2. **Regression tests** : Enregistrer les réponses attendues d'un agent sur un jeu de prompts fixe. Avant chaque release, vérifier que les réponses n'ont pas divergé (métrique de similarité cosinus).
3. **Chaos testing** : Simuler artificiellement des pannes (réseau down 5s, fournisseur qui retourne JSON invalide) pour vérifier la résilience.
4. **Mutation testing** : Outil qui supprime/modifie une ligne de code source et vérifie qu'au moins un test échoue — mesure la qualité de la suite de tests.
5. **Property-based testing** : Utiliser `quickcheck` ou `hypothesis` pour générer des entrées aléatoires et vérifier que `agent.run()` ne crashe jamais.


---

*Ce chapitre est le complément essentiel du chapitre 29 (Tracing) — ensemble ils forment la stack d'observabilité complète.*

---

*Voir aussi : Chapitre 34 (Tracing), Chapitre 39 (Active Inference), Chapitre 44 (Résilience).*


---

# Chapter 42 – Network Architecture — Server, Messaging, and Distributed Swarm

## 🎓 Guide du débutant

Jusqu'ici, vos agents tournaient sur une **seule machine**. Ce chapitre couvre ce qui existe actuellement dans nimagent pour la communication réseau, et les concepts pour aller plus loin.

### 42.1. Dashboard HTTP local (`src/network/dashboard.nim`)

Chaque agent du swarm peut exposer un **dashboard HTTP** pour le monitoring. Il répond sur `/status` et `/health`.

```nim
import nimagent/network/dashboard
import std/json

proc statusProvider(): JsonNode =
  return %*{
    "agent": "monAgent",
    "running": true,
    "memory_len": 42
  }

# Démarre sur le premier port libre entre 8080 et 8089
waitFor startDashboardServer(statusProvider, 8080)
```

**Test :**
```bash
curl http://localhost:8080/health
# → {"status":"ok"}

curl http://localhost:8080/status
# → {"agent":"monAgent","running":true,"memory_len":42}
```

### 42.2. Messagerie chiffrée entre agents (`src/network/messaging.nim`)

Deux agents sur des machines différentes peuvent s'envoyer des messages via **TCP chiffré** (AES-GCM via `EncryptionManager`).

**Agent récepteur (Machine A) :**
```nim
import nimagent/network/messaging
import nimagent/security/encryption

var enc = newEncryptionManager("ma-cle-secrete-32-caracteres!")

proc handleMessage(msg: SwarmMessage) {.async.} =
  echo "Reçu de " & msg.sender & ": " & $msg.payload

let server = waitFor startSwarmServer(9001, enc, handleMessage)
echo "Serveur swarm sur le port 9001"
```

**Agent émetteur (Machine B) :**
```nim
import nimagent/network/messaging

var enc = newEncryptionManager("ma-cle-secrete-32-caracteres!")

let msg = SwarmMessage(
  sender: "agent-paris",
  payload: %*{"command": "search", "query": "Nim lang"},
  timestamp: epochTime()
)

let ok = waitFor sendEncryptedMessage("192.168.1.10", 9001, msg, enc)
if ok:
  echo "Message envoyé avec succès"
else:
  echo "Échec de l'envoi"
```

**Protocole réel :**
1. Connexion TCP au port cible
2. Sérialisation JSON du message
3. Chiffrement AES-GCM
4. Envoi terminé par `\n`
5. Le récepteur déchiffre et appelle le handler

---

## 💻 Référence API

### Types réels

| Type | Module | Champs | Description |
|---|---|---|---|
| `AgentServer` | `network/server` | `host`, `port`, `running` | **Stub :** serveur HTTP (pas encore implémenté) |
| `SwarmMessage` | `network/messaging` | `sender`, `payload`, `timestamp` | Message TCP |
| `SwarmServer` | `network/messaging` | `socket`, `port`, `messagesReceived` | Serveur TCP chiffré |
| `DashboardHandler` | `network/dashboard` | `statusFn`, `requestCount` | Handler HTTP dashboard |

### Procédures réelles

```nim
# Dashboard
proc startDashboardServer*(statusProvider: proc(): JsonNode {.gcsafe.},
                           initialPort: int = 8080) {.async.}

# Messaging
proc startSwarmServer*(port: int, enc: var EncryptionManager,
                       handler: proc(msg: SwarmMessage): Future[void] {.async, gcsafe.})
                       : Future[SwarmServer] {.async.}

proc sendEncryptedMessage*(host: string, port: int, msg: SwarmMessage,
                           enc: var EncryptionManager): Future[bool] {.async.}
```

---

## 🔬 Expert Corner — Deep Dive

### Implémentation interne — Réseau (`src/network/messaging.nim` et `src/network/server.nim`)

#### Messaging chiffré TCP (`src/network/messaging.nim`, lignes 18–78)

```nim
type
  SwarmMessage* = object
    sender*: string
    payload*: JsonNode
    timestamp*: float

  SwarmServer* = ref object
    socket*: AsyncSocket
    port*: int
    messagesReceived*: int

proc startSwarmServer*(port: int, enc: var EncryptionManager,
                       handler: proc(msg: SwarmMessage): Future[void] {.async, gcsafe.})
                       : Future[SwarmServer] {.async.} =
  let server = newAsyncSocket()
  server.setSockOpt(OptReuseAddr, true)
  server.bindAddr(Port(port))
  server.listen()

  let swarmServer = SwarmServer(socket: server, port: port, messagesReceived: 0)

  proc serve() {.async.} =
    while true:
      let client = await server.accept()
      try:
        let data = await client.recvLine()
        if data.len > 0:
          let decrypted = enc.decrypt(data)
          if decrypted != "":
            let msgJson = parseJson(decrypted)
            let msg = SwarmMessage(
              sender: msgJson{"sender"}.getStr("unknown"),
              payload: msgJson{"payload"},
              timestamp: msgJson{"timestamp"}.getFloat(0.0)
            )
            swarmServer.messagesReceived += 1
            await handler(msg)
      except:
        discard
      client.close()

  asyncCheck serve()
  return swarmServer
```

**Architecture du serveur :**
1. **Socket TCP réutilisable** (`OptReuseAddr`) : permet de redémarrer sans attendre le TIME_WAIT.
2. **Accept par connexion** : Chaque client se connecte, envoie UNE ligne (terminée par `\n`), le serveur déchiffre, parse, appelle le handler, puis ferme la connexion.
3. **`recvLine`** : Attend un `\n`. Si le client ne termine pas par newline, le serveur bloque indéfiniment → risque DoS.

#### Envoi chiffré (`src/network/messaging.nim`, lignes 80–106)

```nim
proc sendEncryptedMessage*(host: string, port: int, msg: SwarmMessage,
                           enc: var EncryptionManager): Future[bool] {.async.} =
  try:
    let socket = newAsyncSocket()
    await socket.connect(host, Port(port))
    let data = $(%*{
      "sender": msg.sender,
      "payload": msg.payload,
      "timestamp": msg.timestamp
    })
    let encrypted = enc.encrypt(data)
    await socket.send(encrypted & "\n")
    socket.close()
    return true
  except:
    return false
```

**Détail important :** `socket.close()` est appelé immédiatement après l'envoi. Il n'y a **pas** d'attente de réponse. C'est du **fire-and-forget** : le sender ne sait pas si le receiver a traité le message.

#### Serveur HTTP (`src/network/server.nim`)

```nim
type
  AgentServer* = object
    host*: string
    port*: int
    running*: bool

proc initAgentServer*(host: string = "0.0.0.0", port: int = 8765): AgentServer =
  result.host = host
  result.port = port
  result.running = false

proc start*(server: var AgentServer) {.async.} =
  server.running = true
  ## Implémentation réelle avec routes API

proc stop*(server: var AgentServer) =
  server.running = false
```

**État actuel :** Le serveur HTTP est un **squelette**. Les routes API, le parsing des requêtes, et la gestion des WebSockets ne sont pas implémentés. C'est un module prévu mais incomplet.

### Idées d'amélioration (non implémentées)

- **Serveur HTTP complet** : Implémenter `start()` avec `asynchttpserver` pour gérer les routes `/chat`, `/status`, `/memory`, etc.
- **Binary protocol** : Remplacer JSON+TCP par MessagePack ou Protobuf pour réduire la taille des messages.
- **Persistent connections** : Maintenir les sockets ouverts au lieu de les fermer après chaque message.
- **mTLS** : Authentification mutuelle TLS pour empêcher un agent non autorisé de rejoindre le swarm.
- **Gossip protocol** : Pour les swarms >100 nœuds, abandonner le hub central. Chaque nœud communique avec 5–7 voisins.
- **Heartbeat et détection de panne** : Envoyer un ping toutes les 5 secondes. Si aucune réponse pendant 15s, marquer le nœud comme défaillant.

---

*Ce chapitre est le ciment entre les Parties VI (Swarm) et VII (Avancé). Il montre ce qui existe réellement en réseau, et les possibilités futures.*

---

*Voir aussi : Chapitre 28 (EventBus), Chapitre 31 (SwarmNode), Chapitre 40 (Swarm Patterns).*


---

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


---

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


---

# Chapter 45 – Action Validation : Sécurité anti-bypass

## 🎓 Guide du débutant

Quand un agent appelle un outil, comment être sûr que ce n'est pas une **attaque** ?

| Attaque | Comment ça marche | Exemple |
|---|---|---|
| **Path traversal** | Remonter dans l'arborescence pour accéder à `/etc/passwd` | `../../../etc/passwd` |
| **Command injection** | Injecter des commandes shell dans un paramètre | `; rm -rf /` |
| **Tool spoofing** | Usurper le nom d'un outil avec des caractères ressemblants | `wrıte_file` (avec `ı` au lieu de `i`) |

Le module `action_validator.nim` vérifie chaque action avant exécution.

### 45.1. Initialiser le validateur

```nim
import nimagent/harness/action_validator

let validator = initPathValidator()
```

Par défaut, `initPathValidator` interdit l'accès aux répertoires critiques (root, proc, sys, etc.).

### 45.2. Valider une action

```nim
type ToolAction = object
  name*: string
  parameters*: JsonNode

let action = ToolAction(
  name: "read_file",
  parameters: %*{"path": "/etc/passwd"}
)

let result = validateAction(validator, action)
if result.isBlocked:
  echo "Bloqué : ", result.reason
  echo "Confiance : ", result.confidence
```

Si `result.isBlocked == true`, l'action doit être **refusée**.

---

## 🔧 Guide du développeur

### Détecter une injection de commande

```nim
let injection = detectCommandInjection("ls; rm")
if injection.detected:
  echo "Injection détectée : ", injection.pattern
echo "Severite : ", injection.severity
```

| Sévérité | Motif | Explications |
|---|---|---|
| 10 | `` ` `` (backtick) | Substitution de commande directe |
| 10 | `$(` | Substitution de commande via `$` |
| 9 | `;` | Séparateur de commandes |
| 9 | `&&` | Opérateur ET logique (exécution conditionnelle) |
| 8 | `\|` | Pipe (chaîne de commandes) |
| 6 | `><` | Redirection de flux |

### Ajouter un pattern personnalisé

```nim
var customPatterns = InjectionPatterns

customPatterns.add(InjectionPattern(
  pattern: "wget",
  description: "download command",
  severity: 7
))
```

### Détecter le spoofing d'outil

```nim
let spoof = detectToolSpoofing("wrıte_file")  # 'ı' est un i sans point (latin small letter dotless i)
if spoof.spoofed:
  echo "Usurpation détectée : ", spoof.reason
```

Le spoofing fonctionne avec des caractères Unicode ressemblants :
- `ο` (omicron grec) au lieu de `o`
- `а` (a cyrillique) au lieu de `a`

---

## 🔬 Expert Corner

### Implémentation interne (`src/harness/action_validator.nim`)

#### Types et structures (lignes 1–52)

```nim
type
  ValidationResult* = object
    isValid*: bool
    isBlocked*: bool
    reason*: string
    category*: string
    confidence*: float

  PathValidator* = object
    forbiddenPaths*: seq[string]
    allowedPrefixes*: seq[string]
    dangerousPatterns*: seq[string]
    knownTools*: HashSet[string]
    recursiveScanDepth*: int
```

**7 catégories de défense** :
1. Direct forbidden path
2. Nested JSON path smuggling
3. Command injection
4. Encoded/obfuscated path
5. Tool spoofing
6. False positive prevention
7. Safety level enforcement

#### Détection de traversal (`containsPathTraversal`, ligne 112)

```nim
proc containsPathTraversal*(path: string): bool =
  ## Cherche "../" ou "..\\" même encodé
  let decoded = path.multiDecode()
  if decoded.contains("../") or decoded.contains("..\\"):
    return true
  if path.contains("%2e") or path.contains("."):
    # Double encodage
    let doubleDecoded = decoded.multiDecode()
    if doubleDecoded.contains(".."):
      return true
```

**Pourquoi `multiDecode()` ?** Les attaquants encodent plusieurs fois : `..` → `%252f%252f` (double URL-encode). Une seule décodage ne suffit pas.

#### Command injection (`detectCommandInjection`, ligne 130)

```nim
proc detectCommandInjection*(input: string): tuple[detected: bool, pattern: string, severity: int] =
  for p in InjectionPatterns:
    if input.contains(p.pattern):
      return (true, p.pattern, p.severity)
```

La liste des patterns est définie en `const` et inclut : `;`, `&&`, `||`, `|`, `` ` ``, `$`, `$(`, `${`, `><`, `>&`, `..`.

#### Usurpation d'outil (`detectToolSpoofing`, ligne 145)

```nim
proc detectToolSpoofing*(toolName: string): tuple[spoofed: bool, reason: string] =
  let normalized = toolName.toLower()
  # Vérifie les caractères non-ASCII ressemblants
  for c in normalized:
    let cp = ord(c)
    if cp > 127:
      # Caractère non-ASCII dans un nom d'outil
      return (true, "Non-ASCII character detected: " & $cp)
    # Toléré: seulement la conversion case-insensitive
  return (false, "")
```

**Limitation actuelle** : Le validateur ne vérifie que les caractères ASCII vs non-ASCII. Il ne détecte pas encore les homoglyphes ASCII (ex: `rn` se ressemblant à `m` avec certains fonts). En pratique, la majorité des attaques par spoofing utilisent des caractères Unicode.

#### Boucle de validation complète (`validateAction`, ligne 200)

```nim
proc validateAction*(validator: PathValidator, action: ToolAction): ValidationResult =
  # 1. Forbidden path
  # 2. Path traversal
  # 3. Command injection dans chaque paramètre string
  # 4. Tool spoofing
  # 5. Marqueur "dangerous" = true
```

### Idées d'amélioration (non implémentées)

1. **Intégration temps réel** : Connecter `validateAction` au macro `llmTool` pour que chaque outil déclaré soit automatiquement stocké dans `validator.knownTools`.
2. **Machine learning** : Entraîner un classifier sur un corpus d'actions valides/attaquées pour détecter les attaques par "few-shot" (ex: `/etc/passwd` avec des variations d'encoding jamais vues).
3. **Audit logging** : Enregistrer chaque refus dans un journal d'événements de sécurité pour analyse post-mortem.
4. **Quarantine mode** : Au lieu de bloquer, isoler l'action dans un environnement sandbox (chroot, container) et observer son comportement.
5. **Rate limiting** : Limiter le nombre d'actions par minute par agent pour empêcher les attaques par force brute.

---

*Voir aussi : Chapitre 26 (Permissions), Chapitre 35 (Sécurité), Chapitre 34 (Tracing).*

---

# Chapter 46 – Télémétrie M9 : Observation bas niveau

## 🎓 Guide du débutant

**Télémétrie** = envoyer des données de santé de l'agent à un serveur de monitoring.

| Niveau | Ce qui est envoyé | Usage |
|---|---|---|
| `tlMinimal` | Erreurs seulement | Production (faible bande passante) |
| `tlStandard` | Métriques M1–M7 + erreurs | Développement |
| `tlVerbose` | État complet en JSON | Débogage |

### 46.1. Pourquoi des sockets TCP bas niveau ?

Au lieu d'HTTP (lourd, avec headers), M9 utilise **TCP brut** avec un protocole binaire simple :

```
[version:1 octet] [type:1 octet] [taille:4 octets] [payload:N octets]
```

- **Compact** : pas de headers HTTP
- **Rapide** : pas de parsing d'en-têtes
- **Bidirectionnel** : le serveur peut envoyer des commandes en retour

### 46.2. Démarrage rapide

```nim
import nimagent/harness/m9_telemetry

let config = defaultServerConfig(
  agentId = "agent_prod_01",
  host = "127.0.0.1",
  port = 8766
)
let m9 = initM9Telemetry(config, tlStandard)
```

L'agent se connecte au serveur, envoie son identité, et commence à transmettre.

### 46.3. Commandes reçues du serveur

Le serveur distant peut contrôler l'agent :

| Commande | Effet |
|---|---|
| `pause` | Arrête temporairement les cycles |
| `resume` | Reprend les cycles |
| `shutdown` | Arrête l'agent proprement |
| `reconfigure` | Met à jour la configuration |

---

## 🔧 Guide du développeur

### Protocole binaire : encoder un packet

```nim
proc encodePacket(payload: string, payloadType: uint8 = 1): string
# Retourne: [version][type][size 4 bytes][payload]
```

```
Exemple avec payload = '{"type": "ping"}' :
┌─────────┬─────────┬─────────────────┬──────────────┐
│ version │  type   │  size (big-end.) │   payload    │
│    1    │   0     │  00 00 00 12     │ {"type":"ping"}│
└─────────┴─────────┴─────────────────┴──────────────┘
```

**Pourquoi big-endian ?** C'est la convention réseau (network byte order). Big-endian place l'octet le plus significatif en premier, ce qui permet à n'importe quel système de décoder correctement la taille sans ambiguïté.

### Déconnexion gracieuse

```nim
proc disconnect(m9: M9Telemetry) =
  if m9.socket != nil:
    try:
      m9.socket.close()
    except:
      discard
  m9.socket = nil
  m9.status = csDisconnected
```

La clause `try/except` est obligatoire car `socket.close()` peut lever une exception si la socket est déjà fermée ou corrompue.

### Heartbeat

```nim
if now - m9.lastPingTime > HEARTBEAT_INTERVAL:  # 5 secondes
  let ping = %*{"type": "ping", "timestamp": now}
  await m9.socket.send(encodePacket($ping, 0))
```

Si le serveur ne répond pas `pong` dans les 30 secondes, M9 considère la connexion morte et se reconnecte.

---

## 🔬 Expert Corner

### Implémentation interne (`src/harness/m9_telemetry.nim`)

#### Types principaux (lignes 12–56)

```nim
type
  TelemetryLevel* = enum
    tlMinimal,      ## Seulement throughput et erreurs
    tlStandard,     ## + métriques M1–M7
    tlVerbose       ## + état complet

  ServerConfig* = object
    host*: string
    port*: int
    agentId*: string
    useBinary*: bool
    reconnectDelayMs*: int

  ConnectionStatus* = enum
    csDisconnected, csConnecting, csConnected, csError

  TelemetryPacket* = object
    timestamp*: float
    cycleNum*: int
    agentId*: string
    payloadType*: uint8   ## 0=heartbeat, 1=cycle_metrics, 2=command_response
    jsonPayload*: string

  ServerCommand* = enum
    scNone, scPause, scResume, scReconfigure, scShutdown, scPing
```

**Architecture en deux threads** : M9 tourne en fond (via `async`). Une boucle `readLoop` lit les données en continu, et `maintainConnection` gère les heartbeats et reconnexions.

#### Encodage binaire (`encodePacket`, ligne 129)

```nim
proc encodePacket(payload: string, payloadType: uint8 = 1): string =
  let size = payload.len
  if size > MAX_PACKET_SIZE:  ## 65535
    return ""  ## Trop grand — on droppe

  result = newString(PACKET_HEADER_SIZE + size)  ## 5 + size
  result[0] = char(PROTOCOL_VERSION)  ## '1'
  result[1] = char(payloadType)
  ## Big-endian encoding de la taille
  result[2] = char((size shr 24) and 0xFF)
  result[3] = char((size shr 16) and 0xFF)
  result[4] = char((size shr 8) and 0xFF)
  result[5] = char(size and 0xFF)
  copyMem(addr result[6], unsafeAddr payload[0], size)
```

**Pourquoi `copyMem` au lieu d'affectation ?** `result[6..^1] = payload` créerait une copie intermédiaire. `copyMem` copie directement depuis `payload[0]` vers `result[6]` en mémoire. C'est plus rapide car c'est un `memcpy` système.

#### Handshake initial (`tryConnect`, ligne 155)

```nim
proc tryConnect(m9: M9Telemetry) {.async.} =
  if m9.status == csConnected or m9.status == csConnecting:
    return
  if epochTime() - m9.lastConnectAttempt < RECONNECT_DELAY:
    return  ## Évite le reconnection storm

  m9.status = csConnecting
  m9.lastConnectAttempt = epochTime()
  m9.reconnectAttempts += 1

  try:
    m9.socket = newAsyncSocket()
    await m9.socket.connect(m9.config.host, Port(m9.config.port))
    m9.status = csConnected
    m9.reconnectAttempts = 0
    echo "[M9] Connected to ", m9.config.host, ":", m9.config.port

    let handshake = %*{
      "type": "agent_hello",
      "agent_id": m9.config.agentId,
      "protocol_version": PROTOCOL_VERSION.int,
      "timestamp": epochTime(),
      "level": $m9.level
    }
    await m9.socket.send(encodePacket($handshake, 0))
  except:
    m9.status = csDisconnected
    if m9.reconnectAttempts >= m9.maxReconnectAttempts:
      m9.enabled = false  ## Abandon après 10 tentatives
```

**Anti reconnection storm** : La garde `epochTime() - lastConnectAttempt < RECONNECT_DELAY` empêche de boucler à 1000 tentatives/seconde quand le serveur est down. C'est le même mécanisme que le backoff dans `resilience/http_client.nim` mais en dur ici.

#### Boucle de lecture (`readLoop`, ligne 260)

```nim
proc readLoop(m9: M9Telemetry) {.async.} =
  while m9.enabled:
    if m9.status != csConnected or m9.socket == nil:
      await sleepAsync(100)
      continue

    try:
      let data = await m9.socket.recv(4096)
      if data.len == 0:
        m9.disconnect()  ## Déconnexion propre
        continue

      m9.readBuffer.add(data)
      ## Décoder les packets accumulés
      while m9.readBuffer.len >= PACKET_HEADER_SIZE:
        let header = decodeHeader(m9.readBuffer)
        if header.size < 0: break
        let packetEnd = PACKET_HEADER_SIZE + header.size
        if m9.readBuffer.len < packetEnd: break

        let payload = m9.readBuffer[PACKET_HEADER_SIZE .. packetEnd - 1]
        processReceivedPacket(m9, payload, header.ptype)
        m9.readBuffer = m9.readBuffer[packetEnd .. ^1]
    except:
      m9.disconnect()
```

**Buffering asynchrone** : Le buffer peut accumuler plusieurs packets entre deux itérations de la boucle. La boucle `while` interne décode tous les packets disponibles d'un coup. Sans cela, un `recv(4096)` qui reçoit 3 packets en même temps en traiterait qu'un seul, bloquant les deux suivants jusqu'au prochain `recv`.

### Idées d'amélioration (non implémentées)

1. **Protocol Buffers / Cap'n Proto** : Remplacer le protocole JSON binaire par un format binaire véritable (pas juste du JSON dans un header). Réduction de taille 50–70%.
2. **Compression** : Activer `zlib` sur le payload pour les gros états (`tlVerbose`).
3. **Chiffrement** : Ajouter un TLS-like pour les sockets TCP (même si le réseau est "trusted", un sniff réseau interne est possible).
4. **Batching** : Au lieu d'envoyer un packet par métrique, accumuler 10–50 métriques et les envoyer en un seul gros packet. Réduit le coût du header et améliore le throughput.
5. **Store-and-forward** : Si déconnecté, écrire les packets sur disque (fichier local) et les rejouer quand la connexion revient. Évite la perte de données pendant les pannes.

---

*Voir aussi : Chapitre 36 (Harness), Chapitre 38 (Dashboard), Chapitre 39 (Active Inference), Chapitre 44 (Résilience).*

---

# Chapter 47 – État du Monde M17 : Graphe de connaissances + RNN hybride

## 🎓 Guide du débutant

**M17** combine deux idées :
1. **Graphe de connaissances** : Stocker les faits du monde comme des entités reliées
2. **RNN/LSTM** : Prédire l'évolution temporelle des observations

### 47.1. Le graphe de connaissances

```
┌─────────────┐  "located_in"   ┌─────────────┐
│   Alice     │ ───────────────→│   Bureau    │
│  (Agent)    │   weight: 0.9   │ (Location)  │
└─────────────┘                 └─────────────┘
       │
       │ "holds"
       ▼
┌─────────────┐
│   Clé USB   │
│  (Object)   │
└─────────────┘
```

Chaque entité a :
- Un `id` unique
- Un type (`Agent`, `Object`, `Location`, `Event`, `Concept`, `Relation`)
- Des propriétés JSON
- Une certitude (`confidence : 0.0–1.0`)

### 47.2. Pourquoi un RNN ?

Un **RNN** (Recurrent Neural Network) mémorise le passé. Contrairement à un réseau feedforward qui traite chaque entrée indépendamment, un RNN a un **état caché** qui évolue :

```
Observation_t → [RNN] → Prédiction_t+1
                     ↑
                État caché_t
                     ↓
              Mémoire du passé
```

Un **LSTM** (Long Short-Term Memory) est un RNN amélioré qui évite l'oubli catastrophique (vanishing gradient).

### 47.3. Exemple rapide

```nim
import nimagent/harness/m17_world_state

let world = initM17WorldState(input_dim = 64, hidden_dim = 128)

# Encoder une observation
world.addEntity(initWorldEntity("bureau", etLocation, confidence = 0.95))
world.addEntity(initWorldEntity("alice", etAgent, confidence = 0.9))
world.addRelation(initWorldRelation("alice", "bureau", "located_in", weight = 0.9))

# Mettre à jour l'état hybride
world.updateHybrid(observation)

# Prédire l'état futur
let future = world.predictFuture(timeSteps = 3)
```

---

## 🔧 Guide du développeur

### Requête dans le graphe

```nim
let agents = world.queryEntities(QueryPattern(
  etype: optSome(etAgent),
  confidenceMin: 0.5
))
```

Retourne toutes les entités de type `etAgent` avec une confiance ≥ 0.5.

### Lire le contexte pour le LLM

```nim
let context = world.getWorldContextForLLM()
```

Génère une chaîne texte qui résume l'état du monde pour injection dans le prompt du LLM.

### Choisir RNN vs LSTM

| Caractéristique | RNN simple | LSTM |
|---|---|---|
| Mémoire | Courte (3–5 pas) | Longue (50–100 pas) |
| Complexité | Faible | Élevée |
| Coût | Bas | Élevé |
| Usage | Prédictions rapides | Mémoire long terme |

```nim
# RNN rapide
let rnn = initRNNCell(input_dim=64, hidden_dim=128)

# LSTM pour mémoire long terme
let lstm = initLSTMCell(input_dim=64, hidden_dim=128)
```

---

## 🔬 Expert Corner

### Implémentation interne (`src/harness/m17_world_state.nim`)

#### Types principaux (lignes 12–137)

```nim
type
  EntityType* = enum
    etObject, etAgent, etLocation, etConcept, etEvent, etRelation

  WorldEntity* = object
    id*: string
    etype*: EntityType
    properties*: Table[string, JsonNode]
    created_at*: float
    last_updated*: float
    confidence*: float

  WorldRelation* = object
    source*: string
    target*: string
    reltype*: string
    weight*: float
    properties*: Table[string, JsonNode]

  WorldGraph* = object
    entities*: Table[string, WorldEntity]
    relations*: seq[WorldRelation]
    entityIndex*: Table[EntityType, seq[string]]

  RNNCell* = object
    W_hh*: seq[seq[float]]  # Poids récurrents hidden→hidden
    W_xh*: seq[seq[float]]  # Poids entrée→hidden
    b_h*: seq[float]        # Biais hidden
    hidden_dim*: int
    input_dim*: int
```

**Architecture hybride** : `M17WorldState` contient à la fois un `WorldGraph` (structure explicite) et un `RNNState` + `LSTMState` (dynamics implicites).

#### Forward RNN (`stepRNN`, ligne 231)

```nim
proc stepRNN*(state: var RNNState, input: seq[float]) =
  var newHidden = newSeq[float](state.hidden.len)
  for i in 0..<state.hidden.len:
    var sum = state.cell.b_h[i]
    # Contribution de l'entrée
    for j in 0..<input.len:
      sum += input[j] * state.cell.W_xh[i][j]
    # Contribution de l'état caché précédent
    for j in 0..<state.hidden.len:
      sum += state.hidden[j] * state.cell.W_hh[i][j]
    newHidden[i] = tanh(sum)
  state.hidden = newHidden
  state.step += 1
```

**La fonction `tanh`** écrase les valeurs entre -1 et 1. Sans cette non-linéarité, le RNN serait équivalent à une simple multiplication matricielle (et donc peu expressif).

#### Forward LSTM (`stepLSTM`, ligne 253)

```nim
proc stepLSTM*(state: var LSTMState, cell: LSTMCell, input: seq[float]) =
  let h_prev = state.hidden
  let c_prev = state.cell_state

  # Forget gate : quelle mémoire garder ?
  var f_gate = newSeq[float](cell.hidden_dim)
  for i in 0..<cell.hidden_dim:
    var sum = cell.b_f[i]
    for j in 0..<input.len: sum += input[j] * cell.W_xf[i][j]
    for j in 0..<h_prev.len: sum += h_prev[j] * cell.W_hf[i][j]
    f_gate[i] = sigmoid(sum)

  # Input gate : quelle nouvelle info stocker ?
  var i_gate = newSeq[float](cell.hidden_dim)
  ...
```

**3 portes du LSTM** : Forget (f), Input (i), Output (o). C'est la porte `f_gate` qui empêche l'oubli catastrophique : si `f_gate ≈ 1`, la mémoire cellulaire `c_prev` traverse intacte.

#### Requête par pattern (`queryEntities`, ligne 307)

```nim
proc queryEntities*(world: WorldGraph, pattern: QueryPattern): seq[WorldEntity] =
  result = @[]
  let candidates =
    if pattern.etype.isSome: world.entityIndex[pattern.etype.get]
    else: toSeq(world.entities.keys)

  for id in candidates:
    let entity = world.entities[id]
    if pattern.confidenceMin.isSome:
      if entity.confidence < pattern.confidenceMin.get:
        continue
    if pattern.propertyFilter.isSome:
      let (k, v) = pattern.propertyFilter.get
      if not entity.properties.hasKey(k) or entity.properties[k] != v:
        continue
    result.add(entity)
```

**Index secondaire** : `entityIndex` regroupe les IDs par `EntityType`. Cela évite de scanner toutes les entités quand on cherche un type spécifique.

#### Mise à jour hybride (`updateHybrid`, ligne 393)

```nim
proc updateHybrid*(m17: var M17WorldState, obs: Observation) =
  # 1. Extraire les entités de l'observation
  let extracted = extractEntitiesFromObservation(obs)
  for entity in extracted:
    m17.graph.entities[entity.id] = entity

  # 2. Mettre à jour le RNN avec l'observation encodée
  let vec = encodeObservationToVector(obs, m17.rnn.cell.input_dim)
  stepRNN(m17.rnn_state, vec)
```

La mise à jour est hybride : le graphe stocke les faits explicites, le RNN encode la séquence temporelle implicite. Les deux représentations sont complémentaires.

### Idées d'amélioration (non implémentées)

1. **Attention mécanisme** : Pondérer les relations dans le graphe selon la pertinence pour la tâche actuelle (inspiration des transformers).
2. **Déduction logique** : Si `Alice` est `dans` `Bureau` et `Bureau` est `à` `Paris`, inférer que `Alice` est `à` `Paris` sans observation directe.
3. **Forgetting progressif** : Diminuer `confidence` avec le temps (exponential decay) pour simuler l'oubli des faits obsolètes.
4. **Graphe partagé multi-agents** : Plusieurs agents partagent un même `WorldGraph` via le swarm, créant une base de connaissances commune.
5. **RNN bidirectionnel** : Encoder les observations dans les deux sens (passé → futur et futur ← passé) pour capturer les causations dans les deux sens.

---

*Voir aussi : Chapitre 36 (Harness), Chapitre 37 (Semantic Pointers), Chapitre 39 (Active Inference).*

---

# Chapter 48 – Crypto Cognitif : Chiffrement adaptatif

## 🎓 Guide du débutant

Le **crypto cognitif** change de politique de chiffrement selon l'état mental de l'agent.

### 48.1. La menace quantique

Les ordinateurs quantiques pourraient casser RSA et ECC (les algorithmes actuels). Les algorithmes à **résistance quantique** comme **Kyber** (NIST standard) protègent contre cette menace.

| Type | Exemple | Résistance quantique |
|---|---|---|
| Traditionnel | RSA, ECC | ❌ Non (Shor's algorithm) |
| Hybride | Kyber + AES | ⚠️ Partielle |
| Post-quantique | Kyber pur | ✅ Oui |

### 48.2. Adatptation aux variables cognitives

Le module `cognitive_crypto.nim` ajuste la politique selon les variables V1–V5 du harness :

| Variable | Politique chiffrement | Pourquoi ? |
|---|---|---|
| **V3 (Fatigue)** | Rotation de clés plus fréquente | Agent fatigué → plus vulnérable |
| **V4 (Menace)** | Mode "Quantum Paranoid" | Menace élevée → double chiffrement |
| **V5 (Urgence)** | Priorise AES (rapide) | Urgent → vitesse > sécurité |

### 48.3. Exemple rapide

```nim
import nimagent/harness/cognitive_crypto

let engine = newCognitiveCryptoEngine()

# Session standard
let session = engine.createSession(peerId = "server_01", policy = cpHybrid)

# Vérifier si rotation nécessaire
if engine.shouldRotate(session):
  engine.rotateSession("server_01")

# Chiffrer avec adaptation cognitive
let encrypted = engine.encryptWithCognition(
  data = "Message secret",
  peerId = "server_01",
  stateVars = StateVariables(v3_fatigue_level: 0.2, v4_threat_level: 0.8, v5_urgency: 0.1)
)
```

Si V4 (menace) = 0.8, le moteur bascule automatiquement en mode `cpQuantumParanoid` (rotations fréquentes + double encapsulation).

---

## 🔧 Guide du développeur

### Récupérer le rapport crypto

```nim
let report = engine.getCryptoReport()
echo report["active_sessions"]
echo report["total_rotations"]
echo report["current_policy"]
```

### Enregistrer un événement crypto

```nim
engine.logCryptoEvent(
  event = ceRotation,
  session = session,
  reason = "Threat level exceeded 0.7"
)
```

Les événements crypto sont journalisés dans M6 (mémoire épisodique) pour audit post-mortem.

### Sélection de politique automatique

```nim
proc selectPolicy(engine: CognitiveCryptoEngine,
                  defaultPolicy: CryptoPolicy,
                  stateVars: StateVariables): CryptoPolicy
```

- Si V4 > 0.7 et V3 > 0.8 : `cpQuantumParanoid`
- Si V5 > 0.8 : `cpStandard` (AES-256 seul, rapide)
- Sinon : `defaultPolicy` (souvent `cpHybrid`)

---

## 🔬 Expert Corner

### Implémentation interne (`src/harness/cognitive_crypto.nim`)

#### Types et politiques (lignes 25–63)

```nim
type
  CryptoPolicy* = enum
    cpStandard,       ## AES-256-GCM seul (rapide)
    cpHybrid,         ## Kyber KEM + AES (recommandé)
    cpQuantumParanoid ## Rotations fréquentes, double encapsulation

  CryptoSession* = object
    sessionId*: string
    peerId*: string
    policy*: CryptoPolicy
    created_at*: float
    last_used*: float
    rotations*: int
    keyMaterial*: JsonNode  ## Données de clés (opaque)

  CognitiveCryptoEngine* = ref object
    sessions*: Table[string, CryptoSession]
    defaultPolicy*: CryptoPolicy
    rotationInterval*: float  ## Secondes entre rotations
    threatThreshold*: float   ## V4 > threshold → paranoid
    fatigueThreshold*: float  ## V3 > threshold → rotation
    urgencyThreshold*: float  ## V5 > threshold → standard
```

**Architecture cognitive** : Le moteur crypto est piloté par `updatePolicyFromState` qui lit les variables V1–V5 et choisit la politique optimale.

#### Sélection de politique (`selectPolicy`, ligne 93)

```nim
proc selectPolicy*(engine: CognitiveCryptoEngine,
                   defaultPolicy: CryptoPolicy,
                   stateVars: StateVariables): CryptoPolicy =
  if stateVars.v4_threat_level > engine.threatThreshold:
    if stateVars.v3_fatigue_level > engine.fatigueThreshold:
      return cpQuantumParanoid
    return cpHybrid

  if stateVars.v5_urgency > engine.urgencyThreshold:
    return cpStandard  # Vitesse avant sécurité

  return defaultPolicy
```

**Double seuil** : Le passage à `cpQuantumParanoid` nécessite à la fois `V4 > threshold` ET `V3 > fatigueThreshold`. Cela évite le switch trop fréquent entre modes. Un agent menacé mais alerte reste en `cpHybrid`.

#### Rotation de clés (`rotateSession`, ligne 186)

```nim
proc rotateSession*(engine: CognitiveCryptoEngine, peerId: string): bool =
  if not engine.sessions.hasKey(peerId):
    return false
  var session = engine.sessions[peerId]

  # Générer nouvelle clé
  let newKeyMaterial = generateNewKeyMaterial(session.policy)
  session.keyMaterial = newKeyMaterial
  session.rotations += 1
  session.last_used = epochTime()

  engine.logCryptoEvent(ceRotation, session,
    "Manual rotation triggered")
  return true
```

La rotation de clés est **forward secure** : compromettre une clé ne compromet pas les messages antérieurs (les clés sont indépendantes).

#### Chiffrement adaptatif (`encryptWithCognition`, ligne 205)

```nim
proc encryptWithCognition*(engine: CognitiveCryptoEngine,
                           data: string,
                           peerId: string,
                           stateVars: StateVariables): JsonNode =
  let policy = selectPolicy(engine, engine.defaultPolicy, stateVars)
  var session = engine.sessions[peerId]

  # Vérifier rotation
  if shouldRotate(engine, session):
    rotateSession(engine, peerId)
    session = engine.sessions[peerId]  ## Recharger après rotation

  # Dual-encrypt en mode paranoid
  if policy == cpQuantumParanoid:
    let inner = encryptAES(data, session.keyMaterial)
    let outer = encryptKyber(inner, session.keyMaterial)
    result = %*{
      "cipher": outer,
      "policy": "quantum_paranoid",
      "double_encrypted": true
    }
  elif policy == cpHybrid:
    let kem = encapsulateKyber(session.keyMaterial)
    let encrypted = encryptAES(data, kem.sharedSecret)
    result = %*{"cipher": encrypted, "policy": "hybrid"}
  else:
    ## cpStandard
    result = %*{"cipher": encryptAES(data, session.keyMaterial), "policy": "standard"}
```

**Double encapsulation** : En mode `cpQuantumParanoid`, le message est d'abord chiffré avec AES, puis l'enveloppe AES est chiffrée avec Kyber. Si Kyber est cassé un jour, l'attaquant ne récupère encore que du texte AES-chiffré.

### Idées d'amélioration (non implémentées)

1. **Hardware Security Module (HSM) integration** : Générer les clés Kyber dans un HSM physique au lieu de software-only.
2. **Zero-knowledge proofs** : Prouver qu'un message a été chiffré avec une certaine politique sans révéler le contenu — utile pour audit externe.
3. **Quantum key distribution (QKD)** : Intégrer un canal QKD physique pour distribuer les clés avec sécurité informationnelle (impossible à casser même avec un ordinateur quantique).
4. **Blockchain anchoring** : Hasher les clés publiques sur une blockchain pour empêcher les attaques man-in-the-middle par substitution de clés.
5. **Méta-apprentissage** : Utiliser M5 pour apprendre quelle politique est optimale pour chaque type de tâche (chat vs file access vs HTTP call).

---

*Voir aussi : Chapitre 35 (Sécurité Crypto), Chapitre 36 (Harness), Chapitre 37 (Semantic Pointers).*

---

# Chapter 49 – Télémétrie M14 : Surveillance du harness

## 🎓 Guide du débutant

**M14** est le "témoin" du harness. Il observe chaque cycle M1–M7 et envoie un rapport.

| Différence | M9 (Ch. 46) | M14 |
|---|---|---|
| Protocole | TCP binaire | UDP binaire |
| Fiabilité | Avec reconnexion | Fire-and-forget |
| Usage | Monitoring agent | Audit du harness |
| Objectif | Santé générale | Sécurité et conformité |

### 49.1. Pourquoi UDP ?

UDP est **plus rapide** que TCP car il n'établit pas de connexion. Si le serveur est down, le packet est simplement perdu — sans bloquer l'agent.

```
[Agent] ──UDP──→ [Serveur audit]
   │
   └── Si le serveur est injoignable → le packet est jeté, pas d'attente
```

### 49.2. Buffer circulaire

Quand le réseau est coupé (ou le serveur indisponible), les packets s'accumulent dans un **buffer circulaire** local :

```
┌───┬───┬───┬───┬───┬───┬───┬───┐
│ 1 │ 2 │ 3 │ 4 │ 5 │ 6 │ 7 │ 8 │  ← Buffer circulaire (capacité 10 000)
└───┴───┴───┴───┴───┴───┴───┴───┘
      ↑           ↑
    TAIL         HEAD
```

Quand le buffer est plein, le packet le plus ancien est écrasé. Le compteur `dropped` est incrémenté pour informer l'opérateur.

### 49.3. Niveaux d'alerte

| Niveau | Déclencheur |
|---|---|
| `alInfo` | Cycle normal |
| `alWatch` | Valeur anormale (V1 < 0.2) |
| `alWarning` | Fréquence de stops M4 élevée |
| `alCritical` | Erreurs répétées → arrêt recommandé |

---

## 🔧 Guide du développeur

### Initialiser M14

```nim
import nimagent/harness/m14_telemetry

let m14 = initTelemetryM14(
  enabled = true,
  serverHost = "audit.enterprise.com",
  serverPort = 9999,
  agentId = "agent_prod_42",
  bufferCapacity = 50000
)
```

### Émettre un événement

```nim
m14.emitEvent(teM4Stop, stateVars, alertLevel = alWarning)
```

### Vérifier les alertes comportementales

```nim
m14.checkBehavioralAlerts(cycleCount, stateVars)
```

Détecte automatiquement :
- **Alerte fatigue** : V3 reste > 0.8 sur 10 cycles consécutifs
- **Alerte précision** : V1 reste < 0.2 sur 5 cycles consécutifs
- **Alerte menace** : V4 dépasse 0.9

### Afficher les statistiques

```nim
echo getStats(m14)
```

---

## 🔬 Expert Corner

### Implémentation interne (`src/harness/m14_telemetry.nim`)

#### Types principaux (lignes 12–103)

```nim
type
  AlertLevel* = enum
    alInfo, alWatch, alWarning, alCritical

  TelemetryEvent* = enum
    teCycleStart, teM1Routing, teM2State, teM3Selection,
    teM4Stop, teM5Learning, teM7Meta, teVariableChange,
    teAlert, teCycleEnd

  TelemetryPacket* = object
    timestamp*: float
    cycle_id*: uint32
    event_type*: uint8
    alert_level*: uint8
    v1_precision*: uint16
    v2_arousal*: uint16
    v3_fatigue*: uint16
    v4_threat*: uint16
    v5_urgency*: uint16
    payload_type*: uint8
    payload_len*: uint8
    payload*: array[24, uint8]

  CircularBuffer* = object
    buffer*: seq[TelemetryPacket]
    capacity*: int
    head*: Atomic[int]
    tail*: Atomic[int]
    dropped*: Atomic[int]
    lock*: Lock
```

**Buffer atomique** : `head` et `tail` sont `Atomic[int]` pour permettre l'accès lock-free en lecture. Le `Lock` est utilisé seulement pour l'écriture, minimisant la contention.

#### Encodage compact (`floatToUint16`, ligne 149)

```nim
proc floatToUint16*(f: float): uint16 =
  ## Encode float 0.0–1.0 sur 16 bits
  let clamped = clamp(f, 0.0, 1.0)
  result = uint16(clamped * 65535.0)
```

**Pourquoi clamp ?** Si le float vient d'un calcule avec erreur numérique (ex: `0.0001 + 0.9999 = 1.00001`), le clamp reste dans les bornes [0,1] avant la conversion.

#### Buffer circulaire (`pushToBuffer`, ligne 202)

```nim
proc pushToBuffer*(buf: var CircularBuffer, packet: TelemetryPacket) =
  withLock buf.lock:
    let head = buf.head.load()
    let next = (head + 1) mod buf.capacity
    let tail = buf.tail.load()

    if next == tail:
      # Buffer plein : drop le plus ancien
      discard buf.dropped.fetchAdd(1)
      buf.tail.store((tail + 1) mod buf.capacity)

    buf.buffer[head] = packet
    buf.head.store(next)
```

**Lock scope minimal** : Le verrou est acquis seulement pendant l'opération atomique head/tail, pas pendant l'envoi réseau. Cela évite le blocage de l'agent si le réseau est lent.

#### Envoi UDP (`sendPacket`, ligne 217)

```nim
proc sendPacket*(m14: var TelemetryM14, packet: TelemetryPacket): bool =
  if m14.socket == nil:
    return false
  try:
    let encoded = encodePacketBinary(packet)
    m14.socket.sendTo(m14.config.host, m14.config.port, encoded)
    m14.packetsSent += 1
    return true
  except:
    m14.packetsDropped += 1
    return false
```

**Fire-and-forget** : `sendTo` est non-bloquant. Si le réseau est saturé, le système d'exploitation met le packet dans sa file d'attente UDP. Si la file est pleine, le packet est silencieusement perdu ( comportement UDP normal ).

#### Alertes comportementales (`checkBehavioralAlerts`, ligne 264)

```nim
proc checkBehavioralAlerts*(m14: var TelemetryM14,
                            cycleCount: int,
                            vars: StateVariables) =
  # Fatigue chronique
  if vars.v3_fatigue_level > 0.8:
    m14.fatigueCounter += 1
    if m14.fatigueCounter >= 10:
      m14.emitEvent(teAlert, vars, alCritical)
  else:
    m14.fatigueCounter = 0

  # Précision faible prolongée
  if vars.v1_precision < 0.2:
    m14.precisionCounter += 1
    if m14.precisionCounter >= 5:
      m14.emitEvent(teAlert, vars, alWarning)
  else:
    m14.precisionCounter = 0
```

**Hystérèse** : Un pic unique de V3 à 0.85 n'active pas l'alerte. Il faut 10 cycles consécutifs. C'est crucial : un bruit de mesure ne doit pas déclencher des alertes fausses.

### Idées d'amélioration (non implémentées)

1. **Compression différentielle** : Envoyer seulement les changements de V1–V5 par rapport au cycle précédent (deltas) au lieu de valeurs absolues. Réduit la taille de 70%.
2. **Stream processing** : Connecter M14 à un système type Kafka/Kinesis pour traquer les patterns dans le temps (fréquence des alertes, corrélation entre V1 et V4).
3. **Machine learning sur le serveur** : Entraîner un anomaly detector sur le stream M14 pour détecter les comportements jamais vus (zero-day anomalies).
4. **Rétention configurable** : Actuellement, le buffer circulaire est en RAM. Ajouter une option pour écrire sur disque ( SQLite / fichier journal ) quand le buffer est plein.
5. **Multi-destination** : Envoyer les packets à plusieurs serveurs d'audit simultanément pour redondance (configuration primaire + secondaire).

---

*Voir aussi : Chapitre 36 (Harness), Chapitre 46 (Télémétrie M9), Chapitre 34 (Tracing).*

---

# Chapter 50 – M8 Coordination Swarm : Consensus distribué

## 🎓 Guide du débutant

**M8** est le **diplomate** du harness. Il gère la communication entre agents et trouve des décisions acceptées par tous.

### 50.1. Pourquoi le consensus ?

Quand plusieurs agents travaillent ensemble, ils doivent s'accorder sur des règles communes :
- Quel outil utiliser ?
- Quelle politique suivre ?
- Qui fait quoi ?

Le **consensus distribué** permet aux agents de voter sur des propositions sans leader central.

### 50.2. Principe du vote majoritaire

```
Agent A propose : "Utiliser la stratégie explore"
  ↓
Agent B vote POUR
Agent C vote POUR
Agent D vote CONTRE
  ↓
Résultat : ACCEPTÉE (2/3 = 66% ≥ seuil de 66%)
```

Le seuil par défaut est **66%** : une proposition doit obtenir les deux tiers des voix pour être acceptée.

### 50.3. Types de messages

| Type | Usage | Broadcast ? |
|---|---|---|
| `mtProposal` | Proposer une nouvelle politique | ✅ Oui |
| `mtVote` | Voter sur une proposition | ❌ Point à point |
| `mtState` | Partager son état interne | ✅ Oui |
| `mtRequest` | Demander de l'aide | ❌ Point à point |
| `mtBroadcast` | Message à tous | ✅ Oui |
| `mtDirect` | Message privé | ❌ Point à point |

---

## 🔧 Guide du développeur

### Créer un coordonnateur

```nim
import nimagent/harness/m8_swarm

var swarm = initSwarmCoordinator("alpha_agent")
echo "Mon ID : ", swarm.agent_id
```

### Proposer une politique

```nim
let config = %*{"custom_param": 42, "strategy": "explore"}
let propId = swarm.proposePolicy("adaptive_search", ptObserve, config)
echo "Proposition lancée : ", propId
```

La proposition est automatiquement diffusée à tous les agents connus.

### Voter

```nim
swarm.voteOnProposal(propId, approve = true, voter = swarm.agent_id)
```

Le premier vote (du proposer) est automatiquement `POUR`. Les autres agents doivent voter explicitement.

### Récupérer les politiques acceptées

```nim
let accepted = swarm.getAcceptedPolicies()
for p in accepted:
  echo p.policy_name, " acceptée"
```

---

## 🔬 Expert Corner

### Implémentation interne (`src/harness/m8_swarm.nim`)

#### Types principaux (lignes 12–83)

```nim
type
  AgentId* = distinct string

  MessageType* = enum
    mtProposal, mtVote, mtState, mtRequest, mtBroadcast, mtDirect

  MessagePriority* = enum
    mpLow, mpNormal, mpHigh, mpCritical

  AgentMessage* = object
    id*: string
    sender*: AgentId
    recipients*: seq[AgentId]
    msg_type*: MessageType
    priority*: MessagePriority
    timestamp*: float
    ttl*: int                # Time-to-live (hops max)
    payload*: JsonNode
    signature*: string       # Simple hash

  AgentInfo* = object
    id*: AgentId
    name*: string
    capabilities*: seq[string]
    last_seen*: float
    trust_score*: float      # 0.0–1.0
    latency_ms*: float

  ConsensusState* = enum
    csIdle, csProposing, csVoting, csAccepted, csRejected

  PolicyProposal* = object
    proposal_id*: string
    proposer*: AgentId
    policy_name*: string
    policy_type*: PolicyType
    policy_config*: JsonNode
    votes_for*: int
    votes_against*: int
    voters*: HashSet[AgentId]
    state*: ConsensusState
    created_at*: float
    expires_at*: float
```

**Pourquoi `AgentId` est `distinct string` ?** Le type `distinct` empêche de mélanger accidentellement un `AgentId` avec une chaîne quelconque. Si une fonction attend `AgentId`, passer `string` donne une erreur de compilation. C'est une sécurité de type.

#### Initialisation (`initSwarmCoordinator`, ligne 96)

```nim
proc initSwarmCoordinator*(agentName: string): SwarmCoordinator =
  SwarmCoordinator(
    agent_id: initAgentId(agentName),  ## "alpha_agent_169988..."
    registry: AgentRegistry(
      agents: initTable[AgentId, AgentInfo](),
      groups: initTable[string, seq[AgentId]]()
    ),
    mailbox: @[],
    proposals: initTable[string, PolicyProposal](),
    default_ttl: 5,                  ## 5 hops max
    consensus_threshold: 0.66,       ## 66% pour consensus
    vote_timeout_sec: 30.0           ## 30s pour voter
  )
```

**TTL (Time-To-Live)** : Chaque message traverse au maximum 5 agents avant d'être jeté. Cela évite les boucles infinies dans un réseau maillé.

#### Proposer une politique (`proposePolicy`, ligne 133)

```nim
proc proposePolicy*(swarm: var SwarmCoordinator,
                    name: string,
                    ptype: PolicyType,
                    config: JsonNode): string =
  let proposalId = "prop_" & $epochTime().uint64
  var proposal = PolicyProposal(
    proposal_id: proposalId,
    proposer: swarm.agent_id,
    policy_name: name,
    policy_type: ptype,
    policy_config: config,
    votes_for: 1,              # Vote automatique du proposer
    votes_against: 0,
    voters: toHashSet([swarm.agent_id]),
    state: csVoting,
    created_at: epochTime(),
    expires_at: epochTime() + swarm.vote_timeout_sec
  )
  swarm.proposals[proposalId] = proposal

  # Broadcast la proposition
  let payload = %*{...}
  let msg = createMessage(swarm, mtProposal, payload)
  discard sendMessage(swarm, msg)
  proposalId
```

**Auto-vote** : Le créateur de la proposition vote automatiquement "pour". Cela évite le blocage quand un seul agent est présent (vote minimum = 1 ≥ 66% de 1).

#### Vote et consensus (`voteOnProposal`, ligne 170)

```nim
proc voteOnProposal*(swarm: var SwarmCoordinator,
                     proposalId: string,
                     approve: bool,
                     voter: AgentId): bool =
  if proposalId notin swarm.proposals:
    return false
  var proposal = swarm.proposals[proposalId]

  if voter in proposal.voters:    # Anti vote double
    return false

  proposal.voters.incl(voter)
  if approve:
    proposal.votes_for += 1
  else:
    proposal.votes_against += 1

  let total = proposal.voters.len
  let ratio_for = proposal.votes_for.float / total.float

  if ratio_for >= swarm.consensus_threshold:
    proposal.state = csAccepted
  elif (proposal.votes_against.float / total.float) > (1.0 - swarm.consensus_threshold):
    proposal.state = csRejected

  swarm.proposals[proposalId] = proposal
  true
```

**Double seuil** : Une proposition est acceptée si `ratio_for ≥ 0.66`, rejetée si `ratio_against > 0.34`. Entre les deux (ex: 50/50), elle reste `csVoting`.

#### Traitement des messages entrants (`processIncomingMessage`, ligne 216)

```nim
proc processIncomingMessage*(swarm: var SwarmCoordinator, msg: AgentMessage) =
  swarm.mailbox.add(msg)
  case msg.msg_type:
  of mtState:
    # Mettre à jour le registre si nouvel agent
    if msg.sender notin swarm.registry.agents:
      swarm.registry.agents[msg.sender] = AgentInfo(
        id: msg.sender,
        name: $msg.sender,
        last_seen: epochTime(),
        trust_score: 0.5        # Neutre par défaut
      )
  of mtProposal:
    echo "[M8] Received proposal from ", $msg.sender
    # Auto-vote coopératif à personnaliser
  else: discard
```

**Trust score par défaut = 0.5** : Un agent inconnu démarre avec une confiance neutre. C'est au système de l'utilisateur (ou M5) de la mettre à jour selon les interactions.

#### Nettoyage (`cleanupExpired`, ligne 260)

```nim
proc cleanupExpired*(swarm: var SwarmCoordinator) =
  var toRemove: seq[string]
  let now = epochTime()
  for id, prop in swarm.proposals:
    if prop.expires_at < now and prop.state == csVoting:
      toRemove.add(id)
  for id in toRemove:
    swarm.proposals.del(id)
```

**Garbage collection** : Les propositions en vote qui dépassent les 30 secondes sont supprimées. Cela évite la fuite mémoire si un agent propose sans jamais recevoir de votes.

### Idées d'amélioration (non implémentées)

1. **Transport réel** : Actuellement `sendMessage` est un stub (retourne toujours `true`). Implémenter avec le bus d'événements (Ch. 28) ou les sockets M9 (Ch. 46).
2. **Réputation pondérée** : Au lieu de `1 agent = 1 vote`, pondérer par `trust_score`. Un agent de confiance 0.9 compte pour 0.9 vote, un agent de confiance 0.1 pour 0.1.
3. **Preuve de travail** : Exiger un petit calcul CPU pour voter, empêchant les agents malveillants de créer des millions de faux votes (Sybil attack).
4. **Byzantine Fault Tolerance** : Adapter PBFT (Practical Byzantine Fault Tolerance) pour résister à un tiers d'agents malveillants.
5. **Économie interne** : Chaque proposition coûte des "crédits de swarm" à l'auteur, limitant le spam de propositions.

---

*Voir aussi : Chapitre 28 (EventBus), Chapitre 31 (SwarmNode), Chapitre 32 (Patterns), Chapitre 40 (Swarm Patterns).*

---

# Chapter 51 – M4/M5 : Arrêt d'urgence et apprentissage par renforcement

## 🎓 Guide du débutant

Quand un agent fait une erreur, il a besoin de **s'arrêter** et **d'apprendre**.

| Module | Rôle | Analogie biologique |
|---|---|---|
| **M4** | Arrêt d'urgence | Reflexe de retrait de la main du feu |
| **M5** | Apprentissage | Renforcement synaptique par surprise |

### 51.1. M4 : Le frein cognitif

M4 surveille en temps réel. Si une situation dangereuse est détectée, il arrête l'action en cours.

**Types de déclencheurs** :
- **Surprise** : L'observation ne correspond pas à ce qui était prédit
- **Violation de contrainte** : Une règle interne est enfreinte
- **Risque détecté** : La variable V4 (menace) dépasse le seuil
- **Interruption utilisateur** : Un humain demande d'arrêter
- **Budget dépassé** : Trop de tokens, de temps ou de mémoire consommés
- **Timeout** : L'action prend trop de temps

**Niveaux d'arrêt** :
- `slSoft` : Avertissement — l'agent peut continuer mais doit être prudent
- `slHard` : Arrêt de l'action en cours — l'agent doit réévaluer
- `slCritical` : Arrêt global — l'agent s'arrête complètement

### 51.2. M5 : Apprendre de ses erreurs

M5 utilise l'**erreur de prédiction** (Prediction Error, PE) pour ajuster les valeurs apprises.

```
Prédiction : "Si j'appelle l'outil X, le résultat sera Y"
Réalité    : "Le résultat est Z ≠ Y"
Erreur     : PE = Z - Y
Mise à jour : V(X) ← V(X) + 0.1 × PE
```

Si une action donne un résultat meilleur que prévu, sa valeur augmente. Si pire, elle diminue.

---

## 🔧 Guide du développeur

### Initialiser M4

```nim
import nimagent/harness/m4_stop

var stopModule = initStopM4(
  defaultLevel = slHard,
  surpriseThreshold = 0.95,
  riskThreshold = 0.9
)
```

### Vérifier si arrêt nécessaire

```nim
let (shouldStop, level, reason) = checkStop(
  stopModule, observation, stateVars, currentAction
)
if shouldStop:
  echo "ARRÊT : ", reason, " (niveau : ", level, ")"
```

### Initialiser M5

```nim
import nimagent/harness/m5_learning

var learner = initLearningM5(alpha = 0.1, gamma = 0.95)
```

- `alpha` (α) : Taux d'apprentissage. 0.1 = 10% de l'erreur est intégré.
- `gamma` (γ) : Facteur d'actualisation. 0.95 = valoriser les récompenses futures à 95%.

### Mettre à jour après une action

```nim
let pe = updateStateValue(learner, "state_42", actualReward = 10.0)
echo "Erreur de prédiction : ", pe
```

### Obtenir la valeur apprise

```nim
let value = getStateValue(learner, "state_42")
echo "Valeur de l'état : ", value
```

---

## 🔬 Expert Corner

### Implémentation interne (`src/harness/m4_stop.nim` et `src/harness/m5_learning.nim`)

#### Types M4 (lignes 12–40)

```nim
type
  StopTrigger* = enum
    stSurprise, stConstraintViolation, stRiskDetected,
    stUserInterrupt, stBudgetExceeded, stTimeOut

  StopLevel* = enum
    slSoft, slHard, slCritical

  StopEvent* = object
    trigger*: StopTrigger
    level*: StopLevel
    timestamp*: float
    reason*: string
    context*: JsonNode

  StopM4* = object
    enabled*: bool
    default_level*: StopLevel
    surprise_threshold*: float
    risk_threshold*: float
    last_stop*: StopEvent
    stop_count*: int
    stop_history*: seq[StopEvent]
    on_stop*: proc(event: StopEvent) {.closure.}
```

**Pourquoi `on_stop` est un `proc...{.closure.}` ?** Contrairement à un simple function pointer, une closure capture l'environnement lexical. Cela permet au callback d'accéder à des variables locales du créateur (ex: notifier un dashboard externe).

#### Logique d'arrêt (`checkStop`, ligne 58)

```nim
proc checkStop*(s: var StopM4, obs: Observation,
                vars: StateVariables, action: Action): (bool, StopLevel, string) =
  # 1. Surprise
  if obs.obs_type == otSurprise and obs.salience > s.surprise_threshold:
    let level = if vars.v4_threat_imminent: slCritical else: slHard
    return (true, level, "Surprise détectée: " & $obs.salience)

  # 2. Risque critique
  if vars.v4_threat_imminent or vars.v4_stress_level > s.risk_threshold:
    return (true, slHard, "Régime menace/stress critique")

  # 3. Action marquée dangereuse
  if action.parameters.hasKey("dangerous"):
    if action.parameters["dangerous"].getBool:
      return (true, slCritical, "Action marquée comme dangereuse")

  # 4. Fatigue critique
  if vars.v3_fatigue_level > 0.95:
    return (true, slSoft, "Fatigue critique - pause recommandée")

  return (false, slSoft, "")
```

**Priorité implicite** : L'ordre des vérifications définit la priorité. `slCritical` (étape 3) > `slHard` (étapes 1–2) > `slSoft` (étape 4).

#### Types M5 (lignes 12–44)

```nim
type
  Valence* = enum
    valPositive, valNegative, valNeutral

  ValueEntry* = object
    mean_value*: float
    variance*: float
    last_update*: float
    update_count*: int

  LearningM5* = object
    learning_rate*: float         # α
    discount_factor*: float        # γ
    eligibility_trace*: float     # λ pour TD(λ)
    state_values*: Table[string, ValueEntry]     # V(s)
    action_values*: Table[(int, string), ValueEntry]  # Q(s,a)
    pe_history*: seq[float]
    last_pe*: float
    experience_count*: int
```

**Pourquoi `action_values` utilise `(int, string)` comme clé ?** En Nim, les tuples sont hashables automatiquement. Utiliser `int` pour l'état et `string` pour l'action évite de concaténer en une chaîne unique (ex: `"42:tool_call"`), ce qui est plus rapide et plus type-safe.

#### Mise à jour TD (`updateStateValue`, ligne 69)

```nim
proc updateStateValue*(l: var LearningM5, stateId: string,
                       actualReward: float, nextStateValue: float = 0.0): float =
  var currentV = 0.0
  if l.state_values.hasKey(stateId):
    currentV = l.state_values[stateId].mean_value

  let td_target = actualReward + l.discount_factor * nextStateValue
  let td_error = td_target - currentV
  let newValue = currentV + l.learning_rate * td_error

  l.state_values[stateId] = ValueEntry(
    mean_value: newValue,
    variance: max(0.01, abs(td_error)),
    last_update: epochTime(),
    update_count: if l.state_values.hasKey(stateId):
                    l.state_values[stateId].update_count + 1
                  else: 1
  )
```

**Règle de mise à jour** : C'est l'algorithme **Temporal Difference (TD)**. La formule mathématique est :

```
V(s) ← V(s) + α [r + γ V(s') - V(s)]
```

- `α` : learning rate (0.1)
- `γ` : discount factor (0.95)
- `r + γV(s')` : retour estimé (reward immédiat + valeur future actualisée)
- `V(s)` : valeur actuelle

**Variance comme métrique d'incertitude** : `variance = max(0.01, abs(td_error))`. Si l'erreur de prédiction est grande, la variance est grande → l'agent est incertain sur cette valeur.

### Idées d'amélioration (non implémentées)

1. **M4—M5 pipeline** : Quand M4 déclenche un arrêt, M5 apprend automatiquement que l'état précédent mène à une pénalité forte (résultat de l'arrêt).
2. **Curriculum learning** : M5 commence avec des tâches simples et progresse vers des tâches complexes, comme un humain qui apprend.
3. **Replay buffer** : Stocker les transitions `(s, a, r, s')` dans un buffer et ré-entraîner périodiquement sur des mini-batchs aléatoires (technique DQN).
4. **Double-learning** : Utiliser deux tables de valeur indépendantes pour éviter le sur-optimisme (maximisation biaisée de Q-learning).
5. **Habituation** : Si un stimulus aversif est répété sans conséquence, M4 diminue progressivement son seuil de réponse (comme le réflexe de retrait qui s'habitue).

---

*Voir aussi : Chapitre 36 (Harness), Chapitre 39 (M1–M3), Chapitre 45 (Action Validation), Chapitre 49 (M14 Télémétrie).*

---

# Chapter 52 – Réseau Swarm : Routage mesh multi-agents

## 🎓 Guide du débutant

Le module `network/swarm.nim` gère la **communication directe** entre agents via TCP.

Contrairement au EventBus (Ch. 28) qui est local à un seul processus, le réseau swarm permet à des agents sur des **machines différentes** de communiquer.

### 52.1. Topologie hub-and-spoke

```
        ┌───────┐
        │  Hub  │ ← Centralise les messages
        └───┬───┘
            │
    ┌───────┼───────┐
    │       │       │
┌───▼───┐ ┌─▼───┐ ┌─▼───┐
│Agent A│ │Agent B│ │Agent C│
└───────┘ └───────┘ └───────┘
```

- Le **Hub** reçoit tous les messages et les retransmet aux destinataires
- Les agents se connectent au Hub
- Si un agent envoie un message à "all", le Hub le diffuse à tout le monde

### 52.2. Message swarm

```nim
type SwarmMessage = object
  id*: string
  sender*: string
  target*: string   # "all" = broadcast, ou nom d'un agent
  task*: string
  payload*: JsonNode
```

Chaque message a un ID unique, un expéditeur, un destinataire et un payload JSON.

### 52.3. Démarrage rapide

```nim
import nimagent/network/swarm

# Créer un Hub
let hub = newSwarmNode("hub_01", isHub = true)
hub.onMessage = proc(msg: SwarmMessage) {.async.}:
  echo "Hub a reçu : ", msg.task

# Créer un agent
let agent = newSwarmNode("agent_A", isHub = false)
agent.onMessage = proc(msg: SwarmMessage) {.async.}:
  echo "Agent A a reçu : ", msg.task
```

---

## 🔧 Guide du développeur

### Routage intelligent

Quand le Hub reçoit un message :

```nim
if node.isHub and msg.target != node.name:
  for c in node.clients:
    if c != client:  # Ne pas renvoyer à l'envoyeur
      asyncCheck c.send(msg.toJson())
```

Le Hub filtre l'envoyeur pour éviter les boucles infinies.

### Conversion JSON

```nim
proc toJson*(msg: SwarmMessage): string
proc fromJson*(line: string): SwarmMessage
```

Les messages sont sérialisés en JSON avec `\r\n` comme séparateur (protocole ligne).

### Démarrer un serveur Hub

```nim
await startSwarmNode(hub, host = "0.0.0.0", port = 9000)
```

Le Hub écoute sur `0.0.0.0:9000` et accepte les connexions entrantes.

### Se connecter en tant qu'agent

```nim
await connectToHub(agent, host = "hub.example.com", port = 9000)
```

L'agent ouvre une connexion TCP persistante vers le Hub.

---

## 🔬 Expert Corner

### Implémentation interne (`src/network/swarm.nim`)

#### Types principaux (lignes 20–35)

```nim
type
  SwarmMessage* = object
    id*: string
    sender*: string
    target*: string
    task*: string
    payload*: JsonNode

  SwarmCallback* = proc(msg: SwarmMessage): Future[void] {.closure, gcsafe.}

  SwarmNode* = ref object
    name*: string
    isHub*: bool
    host*: string
    port*: int
    hubHost*: string
    socket*: AsyncSocket
    clients*: seq[AsyncSocket]
    onMessage*: SwarmCallback
```

**Pourquoi `SwarmCallback` est marqué `{.gcsafe.}` ?** En Nim, les closures asynchrones capturant des variables globales doivent être thread-safe. Le marqueur `gcsafe` promet au compilateur que la closure n'accède pas à des données globales non protégées.

#### Routage (`processLine`, ligne 48)

```nim
proc processLine(node: SwarmNode, line: string, client: AsyncSocket = nil) {.async.} =
  let msg = fromJson(line)

  # Traiter si le message nous concerne
  if msg.target == node.name or msg.target == "all":
    if not node.onMessage.isNil:
      asyncCheck node.onMessage(msg)

  # Retransmettre si on est le Hub
  if node.isHub and msg.target != node.name:
    for c in node.clients:
      if c != client:
        asyncCheck c.send(msg.toJson())
```

**Anti-loop** : `if c != client` empêche le Hub de renvoyer un message à l'agent qui vient de l'envoyer. Sans cette garde, un broadcast créerait une boucle infinie.

#### Gestion des clients (`processClient`, ligne 71)

```nim
proc processClient(node: SwarmNode, client: AsyncSocket) {.async.} =
  while not client.isClosed:
    let line = await client.recvLine()
    if line.len == 0: break  # Déconnexion propre
    await node.processLine(line, client)
```

`recvLine()` lit jusqu'au `\r\n`. Si la socket se ferme, `recvLine()` retourne `""` (0 caractères) au lieu de lever une exception.

#### Démarrage serveur (`startSwarmNode`, ligne 80)

```nim
proc startSwarmNode*(node: SwarmNode, host: string, port: int) {.async.} =
  node.host = host
  node.port = port
  node.socket = newAsyncSocket()
  node.socket.setSockOpt(OptReuseAddr, true)
  node.socket.bindAddr(Port(port), host)
  node.socket.listen()

  while true:
    let client = await node.socket.accept()
    node.clients.add(client)
    asyncCheck processClient(node, client)
```

`OptReuseAddr` permet de redémarrer immédiatement le serveur après un crash sans attendre que le port soit libéré par le système d'exploitation (état TIME_WAIT).

#### Connexion client (`connectToHub`, ligne 100)

```nim
proc connectToHub*(node: SwarmNode, host: string, port: int) {.async.} =
  node.hubHost = host
  node.socket = newAsyncSocket()
  await node.socket.connect(host, Port(port))
  asyncCheck processClient(node, node.socket)
```

Le client réutilise `processClient` pour lire les messages du Hub. La socket est la même pour envoyer et recevoir (connexion full-duplex).

### Idées d'amélioration (non implémentées)

1. **Mesh décentralisé** : Au lieu d'un Hub centralisé, chaque agent se connecte à 3–5 voisins (small-world network). Les messages sont routés via propagation par rumeur (gossip) sans point unique de défaillance.
2. **Heartbeat et détection de panne** : Envoyer un ping toutes les 5 secondes. Si un agent ne répond pas dans les 15 secondes, le Hub le marque comme "down" et ne lui envoie plus de messages.
3. **Chiffrement de transport** : Chaque connexion TCP swarm utilise TLS (via `asyncnet` + `openssl`). Les certificats sont distribués via le module `kyber_crypto` (Ch. 48).
4. **Compression** : Les payloads JSON peuvent être compressés avec `zlib` quand la taille dépasse 1KB, réduisant la bande passante réseau de 60–80%.
5. **Priorité QoS** : Implémenter une file d'attente avec plusieurs niveaux de priorité (comme `MessagePriority` dans M8, Ch. 50) pour que les messages critiques (arrêt d'urgence) soient traités avant les mises à jour de statut.

---

*Voir aussi : Chapitre 28 (EventBus), Chapitre 31 (SwarmNode), Chapitre 40 (Swarm Patterns), Chapitre 42 (Network Architecture).*

---

# Chapter 53 – Kyber Crypto : Chiffrement post-quantique

## 🎓 Guide du débutant

**Kyber** est un algorithme de chiffrement résistant aux ordinateurs quantiques, standardisé par le NIST.

### Pourquoi la cryptographie post-quantique ?

Les ordinateurs quantiques pourraient casser :
- **RSA** (factorisation rapide via l'algorithme de Shor)
- **ECC** (logarithme discret rapide)

Mais pas les algorithmes basés sur les **réseaux euclidiens** comme Kyber.

### Architecture hybride

```
┌─────────────────┐      encapsulation      ┌─────────────────┐
│ Clé publique    │ ──────────────────────→ │ Ciphertext      │
│ Kyber           │                         │ + Secret partagé│
└─────────────────┘                         └─────────────────┘
         │                                           │
         │ décapsulation (avec clé secrète)        │
         └───────────────────────────────────────────┘
                           │
                           ▼
                    ┌──────────────┐
                    │ Secret 32B   │
                    │ partagé      │
                    └──────┬───────┘
                           │ SHA3-256
                           ▼
                    ┌──────────────┐
                    │ Clé AES-256  │
                    └──────┬───────┘
                           │
                           ▼
                    ┌──────────────┐
                    │ Chiffrement  │
                    │ AES-256-GCM  │
                    └──────────────┘
```

1. **Kyber** échange une clé (KEM)
2. **SHA3-256** dérive une clé AES
3. **AES-256-GCM** chiffre les données rapidement

### 53.1. Générer une paire de clés

```nim
import nimagent/harness/kyber_crypto

when defined(useKyber):
  let keypair = generateKyberKeypair()
  echo "Clé publique : ", exportPublicKey(keypair)
```

Sans le flag `useKyber`, le module est vide (compilation conditionnelle).

### 53.2. Encapsuler et décapsuler

```nim
# Alice encapsule avec la clé publique de Bob
let (ciphertext, sharedSecret) = encapsulate(keypair.publicKey)

# Bob décapsule avec sa clé secrète
let recovered = decapsulate(ciphertext, keypair.secretKey)
assert recovered.bytes == sharedSecret.bytes
```

### 53.3. Dériver une clé AES

```nim
let aesKey = deriveAESKey(sharedSecret)
# aesKey est un tableau de 32 octets, prêt pour AES-256-GCM
```

---

## 🔧 Guide du développeur

### Chiffrement hybride complet

```nim
proc hybridEncrypt*(publicKey: KyberPublicKey, plaintext: string): JsonNode =
  let (ct, secret) = encapsulate(publicKey)
  let aesKey = deriveAESKey(secret)

  # Chiffrer avec AES-256-GCM
  let (encrypted, nonce, tag) = aesGcmEncrypt(plaintext, aesKey)

  result = %*{
    "kyber_ciphertext": toHex(ct.data),
    "aes_nonce": toHex(nonce),
    "aes_ciphertext": toHex(encrypted),
    "aes_tag": toHex(tag)
  }
```

### Déchiffrement hybride

```nim
proc hybridDecrypt*(keypair: KyberKeyPair, envelope: JsonNode): string =
  let ct = fromHex(envelope["kyber_ciphertext"].getStr)
  let secret = decapsulate(KyberCiphertext(data: ct), keypair.secretKey)
  let aesKey = deriveAESKey(secret)

  let encrypted = fromHex(envelope["aes_ciphertext"].getStr)
  let nonce = fromHex(envelope["aes_nonce"].getStr)
  let tag = fromHex(envelope["aes_tag"].getStr)

  result = aesGcmDecrypt(encrypted, aesKey, nonce, tag)
```

**Pourquoi chiffrer l'enveloppe Kyber ?** Le ciphertext est public mais l'attaquant quantique doit le casser pour récupérer le secret. En hybride, même si Kyber est cassé, l'attaquant doit aussi casser AES.

---

## 🔬 Expert Corner

### Implémentation interne (`src/harness/kyber_crypto.nim`)

#### Compilation conditionnelle (lignes 1–15)

```nim
when defined(useKyber):
  import std/[strutils, base64, times]
  import nim_kyber
  import nimcrypto/[aes, gcm, hmac, sha2]
  ## ... tout le module
else:
  ## Mode sans Kyber (développement, tests)
  ## Si useKyber n'est pas défini, le module exporte des stubs vides
```

**Pourquoi `when defined` ?** `nim-kyber` et `nimcrypto` sont des dépendances lourdes. En développement, on compile sans ces dépendances pour des cycles de compilation plus rapides.

#### Types principaux (lignes 20–55)

```nim
type
  KyberKeyPair* = object
    publicKey*: KyberPublicKey
    secretKey*: KyberSecretKey
    generatedAt*: float

  KyberCiphertext* = object
    data*: seq[byte]  ## ~1088 bytes pour Kyber768

  KyberSharedSecret* = object
    bytes*: array[32, byte]

  PQEncryptionManager* = object
    keyPair*: KyberKeyPair
    aesKey*: array[32, byte]
    opsKeygen*: int        # Compteur : auditabilité
    opsEncapsulate*: int
    opsDecapsulate*: int
    opsEncrypt*: int
    opsDecrypt*: int
```

**Compteurs d'opérations** : Chaque opération KEM est comptabilisée. Cela permet d'auditer l'usage crypto : si `opsKeygen` augmente anormalement, cela peut indiquer une attaque par exhaustion de clés.

#### Encapsulation (`encapsulate`, ligne 96)

```nim
proc encapsulate*(publicKey: KyberPublicKey):
    tuple[ciphertext: KyberCiphertext, sharedSecret: KyberSharedSecret] =
  let (ct, ss) = kyberEncapsulate(publicKey)
  result.ciphertext = KyberCiphertext(data: ct.raw)
  result.sharedSecret = KyberSharedSecret(bytes: ss.raw)
```

**KEM vs ECIES** : Kyber est un KEM (Key Encapsulation Mechanism), pas un chiffrement direct. On ne chiffre pas avec la clé publique — on génère aléatoirement un secret, on l'encapsule dans un ciphertext, et on envoie le ciphertext.

#### Dérivation SHA3 (`deriveAESKey`, ligne 66)

```nim
proc deriveAESKey*(sharedSecret: KyberSharedSecret): array[32, byte] =
  var sha: Sha3_256
  sha.init()
  sha.update(sharedSecret.bytes)
  result = sha.finish()
```

**SHA3-256 vs SHA-256** : SHA3 utilise une construction sponge différente de SHA-2. L'utilisation de SHA3 ici est une précaution de defense-in-depth : si un jour une faiblesse est trouvée dans SHA-2, la dérivation de clé reste sécurisée.

#### Chiffrement AES-GCM (`aesGcmEncrypt`, ligne 150)

```nim
proc aesGcmEncrypt*(plaintext: string, key: array[32, byte]):
    tuple[ciphertext: seq[byte], nonce: array[12, byte], tag: array[16, byte]] =
  var aes: aes.AES256Context
  aes.init(key)

  var nonce: array[12, byte]
  for i in 0..<12:
    nonce[i] = byte(rand(256))  # Nonce aléatoire

  var tag: array[16, byte]
  result.ciphertext = gcmEncrypt(aes, nonce, plaintext.toBytes(), tag)
  result.nonce = nonce
  result.tag = tag
```

**Authentification** : GCM fournit à la fois le chiffrement et l'authentification (MAC). Le `tag` de 16 octets empêche les attaques par modification de ciphertext.

**Nonce aléatoire** : Un nonce de 96 bits (12 octets) permet 2^96 messages unique sans répétition de nonce. Avec des messages fréquents, la probabilité de collision négligeable.

### Idées d'amélioration (non implémentées)

1. **HQC/BIKE fallback** : Implémenter plusieurs algorithmes post-quantiques (HQC, BIKE) et sélectionner dynamiquement le plus rapide selon le profil de l'agent.
2. **Forward secrecy** : Générer un nouveau secret partagé pour chaque message (via ephemeral Kyber) plutôt que de réutiliser le même `sharedSecret`.
3. **Hardware acceleration** : Utiliser les instructions AES-NI du CPU pour accélérer le chiffrement symétrique de 10–100x.
4. **Side-channel resistance** : Implémenter des contre-mesures contre les attaques par canal auxiliaire (timing, power analysis) sur la décapsulation Kyber.
5. **Certificate transparency** : Publier les clés publiques Kyber sur un log public (inspiré de Certificate Transparency) pour détecter les clés malveillantes.

---

*Voir aussi : Chapitre 35 (Sécurité), Chapitre 48 (Crypto cognitif), Chapitre 42 (Network Architecture).*

---

# Chapter 54 – Implémentations de providers : Anthropic, Gemini, Llama.cpp, LM Studio, OpenAI

## 🎓 Guide du débutant

Chaque provider a une API légèrement différente. Ce chapitre montre le code réel pour les implémenter.

| Provider | Usage | Local/Cloud |
|---|---|---|
| **OpenAI** | GPT-3.5, GPT-4 | Cloud |
| **Anthropic** | Claude 3 | Cloud |
| **Gemini** | Google Gemini | Cloud |
| **llama.cpp** | Modèles locaux (Llama, Mistral, etc.) | Local |
| **LM Studio** | Interface graphique locale | Local |

### Différences clés

| Aspect | OpenAI/Anthropic | Gemini | llama.cpp/LM Studio |
|---|---|---|---|
| **System prompt** | Message `system` dans le tableau | Champ `systemInstruction` séparé | Message `system` |
| **Headers** | `Authorization: Bearer` | `x-goog-api-key` | Aucun (local) |
| **Endpoint** | `/v1/chat/completions` | `/v1beta/models/...:generateContent` | `/v1/chat/completions` |
| **JSON mode** | `response_format: {type: "json_object"}` | Non natif | Dépend du modèle |
| **Embeddings** | Oui | Oui (via endpoint séparé) | Non |

---

## 🔧 Guide du développeur

### Anthropic — Claude 3

```nim
type
  AnthropicProvider* = ref object of LLMProvider
    apiKey*: string
    model*: string

method generate*(provider: AnthropicProvider, messages: seq[Message],
    toolsSchema: JsonNode = nil, forceJson: bool = false): Future[Message] {.async.} =
  let client = newHttpCompatClient(@[
    ("x-api-key", provider.apiKey),
    ("anthropic-version", "2023-06-01")
  ])
```

**Spécificité Anthropic** : Le `system` prompt est concaténé dans une variable `systemPrompt` et envoyé dans le champ `system` du JSON, pas comme un message dans le tableau `messages`.

### Gemini — Google

```nim
method generate*(provider: GeminiProvider, messages: seq[Message],
    toolsSchema: JsonNode = nil, forceJson: bool = false): Future[Message] {.async.} =
  var systemInstruction: JsonNode = nil
  var contents = newJArray()

  for msg in messages:
    if msg.role == System:
      systemInstruction = %*{"role": "user", "parts": [{"text": msg.content}]}
    elif msg.role == User:
      contents.add(%*{"role": "user", "parts": [{"text": msg.content}]})
```

**Spécificité Gemini** : Le format `parts` avec `role: user`/`model`. Le champ `systemInstruction` est séparé du tableau `contents`.

### Llama.cpp — 100% offline

```nim
proc newLlamaCppProvider*(baseUrl: string = "http://localhost:8080"): LlamaCppProvider =
  LlamaCppProvider(baseUrl: baseUrl, model: "local-model")
```

Par défaut, `llama-server` écoute sur le port 8080.

### LM Studio — OpenAI-compatible

```nim
proc newLMStudioProvider*(baseUrl: string = "http://localhost:1234/v1"): LMStudioProvider =
  LMStudioProvider(baseUrl: baseUrl, model: "local-model")
```

LM Studio expose une API **100% compatible OpenAI** sur le port 1234.

---

## 🔬 Expert Corner

### Implémentations internes (`src/providers/`)

#### Anthropic (`src/providers/anthropic.nim`, lignes 12–50)

```nim
type
  AnthropicProvider* = ref object of LLMProvider
    apiKey*: string
    model*: string

proc newAnthropicProvider*(apiKey: string,
  model: string = "claude-3-haiku-20240307"): AnthropicProvider =
  AnthropicProvider(apiKey: apiKey, model: model)

method generate*(provider: AnthropicProvider, messages: seq[Message],
    toolsSchema: JsonNode = nil, forceJson: bool = false): Future[Message] {.async.} =
  let client = newHttpCompatClient(@[
    ("x-api-key", provider.apiKey),
    ("anthropic-version", "2023-06-01"),
    ("content-type", "application/json")
  ])

  var apiMessages = newJArray()
  var systemPrompt = ""
  for msg in messages:
    if msg.role == System:
      systemPrompt &= msg.content & "\n"
    else:
      apiMessages.add(%*{"role": $msg.role, "content": msg.content})

  var body = %*{
    "model": provider.model,
    "max_tokens": 4096,
    "system": systemPrompt,
    "messages": apiMessages
  }
```

**Pourquoi `systemPrompt` est concaténé ?** Anthropic accepte un seul champ `system` (string). Si l'utilisateur envoie plusieurs messages `System`, ils sont fusionnés avec des sauts de ligne.

#### Gemini (`src/providers/gemini.nim`, lignes 12–55)

```nim
type
  GeminiProvider* = ref object of LLMProvider
    apiKey*: string
    model*: string

method generate*(provider: GeminiProvider, messages: seq[Message],
    toolsSchema: JsonNode = nil, forceJson: bool = false): Future[Message] {.async.} =
  let client = newHttpCompatClient(@[("Content-Type", "application/json")])

  var contents = newJArray()
  var systemInstruction: JsonNode = nil

  for msg in messages:
    if msg.role == System:
      systemInstruction = %*{"role": "user", "parts": [{"text": msg.content}]}
    elif msg.role == User:
      contents.add(%*{"role": "user", "parts": [{"text": msg.content}]})
    elif msg.role == Assistant:
      contents.add(%*{"role": "model", "parts": [{"text": msg.content}]})

  let url = fmt"https://generativelanguage.googleapis.com/v1beta/models/{provider.model}:generateContent?key={provider.apiKey}"
```

**Pourquoi `Assistant → model` ?** L'API Gemini n'utilise pas `assistant` mais `model`. C'est une différence de terminologie qui doit être traduite.

#### Llama.cpp (`src/providers/llamacpp.nim`, lignes 12–40)

```nim
type
  LlamaCppProvider* = ref object of LLMProvider
    baseUrl*: string
    model*: string

proc newLlamaCppProvider*(baseUrl: string = "http://localhost:8080",
                          model: string = "local-model"): LlamaCppProvider =
  LlamaCppProvider(baseUrl: baseUrl, model: model)

method generate*(provider: LlamaCppProvider, messages: seq[Message],
    toolsSchema: JsonNode = nil, forceJson: bool = false): Future[Message] {.async.} =
  let client = newHttpCompatClient(newJsonHeaders())
  defer: client.close()

  var apiMessages = newJArray()
  for msg in messages:
    let roleStr = case msg.role:
      of System: "system"
      of User: "user"
      of Assistant: "assistant"
      of Tool: "tool"
    apiMessages.add(%*{"role": roleStr, "content": msg.content})

  let body = %*{
    "model": provider.model,
    "messages": apiMessages,
    "temperature": 0.7
  }

  let response = await client.post(provider.baseUrl & "/v1/chat/completions", $body)
```

**Pourquoi `defer: client.close()` ?** `defer` garantit que la socket est fermée même si une exception est levée pendant le `post`. Sans cela, chaque appel laisserait une socket ouverte, épuisant les descripteurs de fichiers.

#### OpenAI (`src/providers/openai_compatible.nim`, lignes 12–50)

```nim
type
  OpenAIProvider* = ref object of LLMProvider
    apiKey*: string
    model*: string
    baseUrl*: string

proc newOpenAIProvider*(apiKey: string, model = "gpt-3.5-turbo",
  baseUrl = "https://api.openai.com/v1"): OpenAIProvider =
  OpenAIProvider(apiKey: apiKey, model: model, baseUrl: baseUrl)

method generate*(provider: OpenAIProvider, messages: seq[Message],
    toolsSchema: JsonNode = nil, forceJson: bool = false): Future[Message] {.async.} =
  let client = newHttpCompatClient()
  defer: client.close()

  let headers = @[
    ("Content-Type", "application/json"),
    ("Authorization", "Bearer " & provider.apiKey)
  ]

  var apiMessages = newJArray()
  for msg in messages:
    apiMessages.add(%*{"role": $msg.role, "content": msg.content})

  var body = %*{
    "model": provider.model,
    "messages": apiMessages
  }

  if toolsSchema != nil and toolsSchema.len > 0:
    body["tools"] = toolsSchema
    body["tool_choice"] = "auto"

  if forceJson:
    body["response_format"] = %*{"type": "json_object"}

  let response = await client.post(provider.baseUrl & "/chat/completions", $body, headers)
```

**Pourquoi `tool_choice: auto` ?** Cela dit à OpenAI de décider automatiquement s'il faut appeler un outil ou répondre directement. `none` forcerait une réponse texte, `required` forcerait un appel d'outil.

#### LM Studio (`src/providers/lmstudio.nim`, lignes 12–40)

```nim
type
  LMStudioProvider* = ref object of LLMProvider
    baseUrl*: string
    model*: string

proc newLMStudioProvider*(baseUrl = "http://localhost:1234/v1",
                          model = "local-model"): LMStudioProvider =
  LMStudioProvider(baseUrl: baseUrl, model: model)

method generate*(provider: LMStudioProvider, messages: seq[Message],
    toolsSchema: JsonNode = nil, forceJson: bool = false): Future[Message] {.async.} =
  let client = newHttpCompatClient()
  let headers = @[("Content-Type", "application/json")]

  var apiMessages = newJArray()
  for msg in messages:
    let roleStr = case msg.role:
      of System: "system"
      of User: "user"
      of Assistant: "assistant"
      of Tool: "tool"
    apiMessages.add(%*{"role": roleStr, "content": msg.content})

  let body = %*{
    "model": provider.model,
    "messages": apiMessages,
    "temperature": 0.7,
    "stream": false
  }

  let response = await client.post(provider.baseUrl & "/chat/completions", $body, headers)
```

**Pourquoi `stream: false` ?** LM Studio supporte le streaming, mais l'implémentation actuelle utilise `await post()` qui lit la réponse complète. Le streaming nécessiterait une logique `chunk` par `chunk`.

### Idées d'amélioration (non implémentées)

1. **Provider fallback** : Si OpenAI échoue (rate limit), basculer automatiquement vers Anthropic puis Gemini, avec une configuration de chaîne de fallback.
2. **Streaming unifié** : Implémenter `generateStream()` pour tous les providers, retournant un `AsyncIterator[Chunk]`.
3. **Batching** : Envoyer plusieurs requêtes simultanées au même provider via `client.multiPost()`.
4. **Embeddings unifiés** : Créer `getEmbedding()` pour chaque provider supportant les embeddings, avec normalisation automatique (L2 norm).
5. **Cache de réponse** : Cacher les réponses des providers locaux (llama.cpp, LM Studio) pour éviter de relancer le modèle sur des prompts identiques.

---

*Voir aussi : Chapitre 13 (Providers), Chapitre 14 (Fournisseurs internes), Chapitre 44 (Résilience).*

---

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

---

# Chapter 56 – Harness Dashboard : Cockpit HTTP intégré

## 🎓 Guide du débutant

Le **Harness Dashboard** est un **cockpit web** embarqué dans l'agent. Il affiche en temps réel les variables cognitives V1–V5 dans un navigateur.

```
┌─────────────────────────────────────┐
│         🤿 Scaphandre Cockpit        │
├─────────────────────────────────────┤
│ V1 Précision   [███████░░░] 72.3%  │
│ V2 Éveil       [████████░░] 81.0%  │
│ V3 Fatigue     [███░░░░░░░] 31.2%  │
│ V4 Stress      [░░░░░░░░░░]  5.0%  │
├─────────────────────────────────────┤
│ Mode: EXPLORER   Cycles: 42/100   │
└─────────────────────────────────────┘
```

### 56.1. Pourquoi un dashboard intégré ?

- **Zero-config** : Pas besoin d'installer Grafana ou Prometheus
- **Lecture seule** : Aucun risque de modifier l'agent par erreur
- **Port auto-détecté** : Si le port 8080 est occupé, essaie 8081, 8082, etc.

### 56.2. Démarrage rapide

```nim
import nimagent/harness/orchestrator
import nimagent/harness/dashboard

let harness = initHarnessOrchestrator()
await startDashboardServer(harness, initialPort = 8080)
```

Ouvrez `http://localhost:8080` dans votre navigateur.

### 56.3. Mise à jour en temps réel

Le cockpit se rafraîchit automatiquement toutes les **2 secondes** (`setInterval(refresh, 2000)`). Les barres de progression sont animées avec une transition CSS de 0.5 seconde.

---

## 🔧 Guide du développeur

### Endpoints

| Endpoint | Format | Description |
|---|---|---|
| `/` | HTML | Interface graphique complète |
| `/api/status` | JSON | État brut du harness |

### Réponse JSON (`/api/status`)

```nim
%*{
  "variables": {
    "v1_precision": 0.723,
    "v2_arousal": 0.81,
    "v3_fatigue": 0.312,
    "v4_stress": 0.05,
    "v5_urgency": 0.0
  },
  "mode": "EXPLORER",
  "cycle_count": 42,
  "max_cycles": 100,
  "remaining_cycles": 58
}
```

### Ports successifs

```nim
for attempt in 0..9:
  try:
    server.listen(Port(port + attempt))
    asyncCheck server.serve(Port(port + attempt), handler)
    return
  except:
    echo "Port ", (port + attempt), " occupé, essai suivant..."
```

Si 8080 est occupé, le serveur essaie 8081, 8082, ... jusqu'à 8089. C'est utile quand plusieurs agents tournent sur la même machine.

---

## 🔬 Expert Corner

### Implémentation interne (`src/harness/dashboard.nim`)

#### HTML embarqué (lignes 12–75)

```nim
const DASHBOARD_HTML = """<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="utf-8">
  <title>Scaphandre Cockpit</title>
  <style>
    body {
      font-family: 'Segoe UI', sans-serif;
      background: linear-gradient(135deg, #0a0e17 0%, #1a1e2e 100%);
      color: #e0e0e0;
    }
    /* ... */
  </style>
</head>
<body>
  <div class="container">
    <h1>🤿 Scaphandre Cockpit</h1>
    <div class="card"><div id="vars"></div></div>
    <div class="card"><div class="meta" id="meta"></div></div>
  </div>
  <script>
    async function refresh() {
      const r = await fetch('/api/status');
      const d = await r.json();
      /* ... affichage des barres ... */
    }
    setInterval(refresh, 2000);
  </script>
</body>
</html>"""
```

**Pourquoi le HTML est dans une `const` ?** Cela évite de lire un fichier externe à l'exécution. Le dashboard est entièrement self-contained dans le binaire. Aucune dépendance sur un dossier `static`.

#### Détection de port (`startDashboardServer`, ligne 95)

```nim
proc startDashboardServer*(h: HarnessOrchestrator,
    initialPort: int = 8080) {.async.} =
  var port = initialPort
  for attempt in 0..9:
    try:
      server.listen(Port(port + attempt))
      echo "[COCKPIT] http://localhost:", $(port + attempt)
      asyncCheck server.serve(Port(port + attempt), handler)
      return
    except:
      echo "[COCKPIT] Port ", $(port + attempt), " occupé"
  echo "[COCKPIT] Impossible de démarrer (ports 8080-8089 occupés)"
```

**Zero-config** : L'opérateur n'a pas besoin de configurer un port. L'agent trouve automatiquement un port libre dans la plage 8080–8089.

#### Handler (lignes 77–93)

```nim
proc handler(req: Request) {.async.} =
  case req.url.path:
  of "/":
    await req.respond(Http200, DASHBOARD_HTML,
      newHttpHeaders([("Content-Type", "text/html; charset=utf-8")]))
  of "/api/status":
    let status = %*{
      "variables": {
        "v1_precision": h.current_vars.v1_precision,
        "v2_arousal": h.current_vars.v2_arousal,
        ...
      },
      "mode": h.m7_meta.current_mode,
      "cycle_count": h.cycle_count,
      "remaining_cycles": h.max_cycles - h.cycle_count
    }
    await req.respond(Http200, $status,
      newHttpHeaders([("Content-Type", "application/json")]))
  else:
    await req.respond(Http404, "Not found")
```

**Lecture seule** : Le handler n'a qu'une référence en lecture sur `h` (le `HarnessOrchestrator`). Aucun endpoint ne modifie l'état. C'est une garantie de sécurité : même si le port est exposé sur le réseau, un attaquant ne peut pas perturber l'agent.

### Idées d'amélioration (non implémentées)

1. **Graphiques temporels** : Ajouter un endpoint `/api/history` qui retourne les 100 dernières valeurs de V1–V5, et un graphique SVG généré côté client avec `<canvas>`.
2. **Alertes colorées** : Si V3 > 0.9, le fond de la barre fatigue devient rouge et clignote (`animation: pulse 1s infinite`).
3. **Contrôle à distance** : Ajouter un endpoint POST `/api/mode` qui autorise l'opérateur à changer le mode M7 (ex: passer de EXPLORER à CONSERVE) via le cockpit.
4. **Multi-agent** : Afficher les statuts de tous les agents swarm sur une même page, avec une topologie réseau en SVG.
5. **Export CSV** : Bouton "Télécharger" qui exporte l'historique des cycles au format CSV pour analyse dans Excel/R.

---

*Voir aussi : Chapitre 38 (Dashboard HTTP), Chapitre 36 (Harness), Chapitre 39 (Active Inference).*
---

*Voir aussi : Chapitre 36 (Harness), Chapitre 38 (Dashboard), Chapitre 57 (Sécurité).*


---

# Chapter 57 – Invariants de sécurité : Veto adaptatif

## 🎓 Guide du débutant

**SafetyInvariant** est le garde-fou du harness. Avant chaque action, il vérifie que l'agent est en état de fonctionner sainement.

### 57.1. Trois niveaux de sécurité

| Niveau | Comportement | Usage |
|---|---|---|
| `slPermissive` | Passe tout sauf actions marquées "dangerous" | Développement rapide |
| `slStandard` | Bloque si fatigue > 95% ou stress > 90% | Production normale |
| `slParanoid` | Bloque si fatigue > 80%, menace, ou précision < 30% | Production critique |

### 57.2. Comment ça marche ?

```nim
import nimagent/harness/safety_invariants

var safety = initSafetyInvariant(level = slStandard)
let action = Action(...)  # Action proposée par M3

let (isSafe, reason) = safety.validateAction(action, stateVars)
if not isSafe:
  echo "VETO : ", reason
  echo "Taux de veto : ", safety.total_vetoes, " / ", safety.total_checks
```

Si `isSafe == false`, l'action est **refusée** et l'agent doit choisir une autre politique.

### 57.3. Audit

Tout veto est enregistré dans l'historique :

```nim
for veto in safety.veto_history:
  echo veto.timestamp, " : ", veto.reason
```

---

## 🔧 Guide du développeur

### Veto rapide inline

```nim
if checkVeto(stateVars, action):
  echo "Veto rapide déclenché"
```

`checkVeto` est une fonction statique (pas d'objet `SafetyInvariant`) qui vérifie uniquement le seuil critique double :
- Stress > 0.95 ET précision < 0.3

### Récupérer les statistiques

```nim
let stats = safety.getAuditStats()
echo stats["veto_rate"]       # Pourcentage de veto
```

### Configurer les seuils

```nim
safety.max_fatigue = 0.9   # Baisser le seuil de fatigue
safety.max_stress = 0.85   # Baisser le seuil de stress
```

---

## 🔬 Expert Corner

### Implémentation interne (`src/harness/safety_invariants.nim`)

#### Types principaux (lignes 12–45)

```nim
type
  SafetyLevel* = enum
    slPermissive   ## Tout passe sauf "dangerous"
    slStandard     ## Vérifie fatigue, stress, budgets
    slParanoid     ## Bloque au moindre doute

  VetoRecord* = object
    timestamp*: float
    reason*: string
    policy_type*: PolicyType
    safety_level*: SafetyLevel

  SafetyInvariant* = object
    level*: SafetyLevel
    enabled*: bool
    total_checks*: int
    total_vetoes*: int
    veto_history*: seq[VetoRecord]
    max_fatigue*: float      # Seuil par défaut : 0.95
    max_stress*: float       # Seuil par défaut : 0.9
    max_consecutive_acts*: int
```

**Pourquoi un historique de 200 entrées ?** Au-delà de 200 vetos, les plus anciens sont supprimés (`delete(0)`). Cela évite la fuite mémoire tout en conservant un historique récent pour l'audit.

#### Veto (`veto`, ligne 51)

```nim
proc veto(si: var SafetyInvariant, reason: string,
          ptype: PolicyType): (bool, string) =
  si.total_vetoes += 1
  si.veto_history.add(VetoRecord(
    timestamp: epochTime(),
    reason: reason,
    policy_type: ptype,
    safety_level: si.level
  ))
  if si.veto_history.len > 200:
    si.veto_history.delete(0)
  return (false, reason)
```

**FIFO circulaire** : Les anciens vetos sont poussés hors du buffer. C'est un compromis entre mémoire et auditabilité.

#### Validation (`validateAction`, ligne 66)

```nim
proc validateAction*(si: var SafetyInvariant, action: Action,
                     vars: StateVariables): (bool, string) =
  si.total_checks += 1
  if not si.enabled: return (true, "")

  if action.parameters.hasKey("dangerous"):
    if action.parameters["dangerous"].getBool:
      return si.veto("Action marquée dangereuse", action.policy_type)

  case si.level:
  of slPermissive:
    return (true, "")
  of slStandard:
    if vars.v3_fatigue_level > si.max_fatigue:
      return si.veto("Fatigue critique: " & $vars.v3_fatigue_level,
          action.policy_type)
    if vars.v4_stress_level > si.max_stress:
      return si.veto("Stress critique: " & $vars.v4_stress_level,
          action.policy_type)
    return (true, "")
  of slParanoid:
    if vars.v3_fatigue_level > si.max_fatigue * 0.8:
      return si.veto("Fatigue élevée (paranoid)", action.policy_type)
    if vars.v4_threat_imminent:
      return si.veto("Menace imminente", action.policy_type)
    if vars.v1_precision < 0.3:
      return si.veto("Précision insuffisante", action.policy_type)
    return (true, "")
```

**Cascade de sévérité** :
- `slPermissive` : Le plus laxiste — seulement les actions explicites `dangerous: true` sont bloquées.
- `slStandard` : Seuils de fatigue/stress configurables.
- `slParanoid` : Seuils plus bas (fatigue > 0.8 au lieu de 0.95), et vérifie la menace V4 ainsi que la précision V1.

**Pourquoi vérifier `dangerous` en premier ?** C'est un marqueur explicite mis par l'outil lui-même (ex: un outil de suppression de fichiers). Même en mode permissif, on bloque les actions marquées dangereuses.

#### Veto rapide (`checkVeto`, ligne 103)

```nim
proc checkVeto*(vars: StateVariables, action: Action): bool =
  if vars.v4_stress_level > 0.95 and vars.v1_precision < 0.3:
    return true
  return false
```

Ce veto double est un "circuit breaker" cognitif : quand l'agent est à la fois très stressé et très peu précis, il est probablement en train de faire une erreur grave. Ce veto est statique (pas d'état) pour minimiser la latence.

#### Statistiques (`getAuditStats`, ligne 111)

```nim
proc getAuditStats*(si: SafetyInvariant): JsonNode =
  let vetoRate = if si.total_checks > 0:
    si.total_vetoes.float / si.total_checks.float else: 0.0
  %*{
    "enabled": si.enabled,
    "level": $si.level,
    "total_checks": si.total_checks,
    "total_vetoes": si.total_vetoes,
    "veto_rate": vetoRate,
    "recent_vetoes": si.veto_history.len
  }
```

**Métrique `veto_rate`** : Si le taux dépasse 20%, c'est un signal que l'agent est dans un environnement trop hostile ou que les seuils sont mal calibrés.

### Idées d'amélioration (non implémentées)

1. **Apprentissage des seuils** : Utiliser M5 pour apprendre dynamiquement le seuil optimal de fatigue pour chaque tâche (ex: un tâche complexe nécessite moins de fatigue qu'une tâche simple).
2. **Veto collaboratif** : Si plusieurs agents swarm votent pour bloquer une action, le veto est renforcé (démocratie de swarm).
3. **Veto avec alternatives** : Au lieu de juste dire "non", suggérer une politique alternative moins risquée (ex: "Action bloquée — essayer la politique SAFE_GROUND au lieu de EXPLORE").
4. **Audit externe** : Envoyer le taux de veto à un serveur d'audit (M14, Ch. 49) pour détecter les environnements hostiles à l'échelle de l'infrastructure.
5. **Veto temporel** : Bloquer une action si elle est la N-ième consécutive (`max_consecutive_acts`) — empêche les boucles infinies d'appels d'outils.

---

*Voir aussi : Chapitre 36 (Harness), Chapitre 45 (Action Validation), Chapitre 51 (M4/M5).*
---

*Voir aussi : Chapitre 36 (Harness), Chapitre 45 (Validation), Chapitre 51 (M4/M5).*


---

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

---

# Chapter 59 – Index des modules source

## 🎓 Guide du débutant

Ce chapitre est un **index de navigation** : il liste tous les fichiers source du projet `nimagent_lib` et renvoie vers le chapitre correspondant du manuel.

### Comment utiliser cet index ?

| Situation | Action |
|---|---|
| Vous trouvez un fichier `.nim` et voulez le comprendre | Cherchez le nom dans le tableau ci-dessous |
| Vous cherchez le code source d'un concept | Consultez le chapitre indiqué |
| Vous voulez savoir si un module est documenté | Vérifiez sa présence dans le tableau |

---

## 🔧 Index par répertoire

### `src/` — Racine

| Fichier | Description | Chapitre |
|---|---|---|
| `agent.nim` | Cycle ReAct, Agent, run(), initAgent() | **10** |
| `config.nim` | Clés API, AgentConfig | **9** |
| `messages.nim` | Message, ToolCall, Role | **8** |
| `nimagent.nim` | Point d'entrée, import principal | **6** |

### `src/core/` — Types fondamentaux

| Fichier | Description | Chapitre |
|---|---|---|
| `core/types.nim` | Types fondamentaux partagés | Couvert dans **8, 9** |
| `core/engine.nim` | Moteur d'exécution (stub) | Couvert dans **6** |

### `src/memory/` — Système de mémoires

| Fichier | Description | Chapitre |
|---|---|---|
| `memory/basic_memory.nim` | MemoryHistory, sliding window | **15** |
| `memory/vector.nim` | RAG, cosineSimilarity, InMemoryStore | **16** |
| `memory/episodic.nim` | Souvenirs autobiographiques | **17** |
| `memory/semantic.nim` | Graphe de concepts, spread activation | **18** |
| `memory/working.nim` | Focus attentionnel, 7±2 slots | **19** |
| `memory/procedural.nim` | Skill levels, Dreyfus | **20** |
| `memory/prospective.nim` | Intentions futures, déclencheurs | **21** |
| `memory/letta.nim` | Auto-édition via outils LLM | **22** |
| `memory/m6_memory.nim` | Orchestrateur de mémoires | **23** |

### `src/providers/` — Fournisseurs LLM

| Fichier | Description | Chapitre |
|---|---|---|
| `providers/base.nim` | LLMProvider abstrait, architecture polymorphe | **13, 14** |
| `providers/ollama.nim` | Fournisseur local Ollama | **13, 14** |
| `providers/openai_compatible.nim` | OpenAI, GPT-3.5/4 | **54** |
| `providers/anthropic.nim` | Claude 3 | **54** |
| `providers/gemini.nim` | Google Gemini | **54** |
| `providers/llamacpp.nim` | Serveur local llama.cpp | **54** |
| `providers/lmstudio.nim` | LM Studio, port 1234 | **54** |

### `src/tools/` — Outils et macros

| Fichier | Description | Chapitre |
|---|---|---|
| `tools/registry.nim` | ToolRegistry, callTool | **24** |
| `tools/macros.nim` | Macro llmTool, génération de schéma JSON | **25** |
| `tools/permissions.nim` | Modèle de sécurité par niveaux | **26** |
| `tools/builtin/calculator.nim` | Outil calculatrice | **27** |
| `tools/builtin/echo.nim` | Outil echo | **27** |
| `tools/builtin/time.nim` | Outil date/heure | **27** |
| `tools/builtin/workspace.nim` | Outil workspace | **27** |
| `tools/builtin.nim` | Import collectif des outils intégrés | **27** |

### `src/swarm/` — Système d'essaim

| Fichier | Description | Chapitre |
|---|---|---|
| `swarm/bus.nim` | EventBus pub/sub asynchrone | **28** |
| `swarm/actor.nim` | SwarmActor, wrapper Agent+Bus | **29** |
| `swarm/human_in_the_loop.nim` | Suspension pour validation humaine | **30** |
| `swarm/node.nim` | SwarmNode, gossip, heartbeat | **31, 32, 40** |

### `src/skills/` — Compétences

| Fichier | Description | Chapitre |
|---|---|---|
| `skills/skill_manager.nim` | Injection de compétences Markdown | **33** |

### `src/runtime/` — Cycle de vie et tracing

| Fichier | Description | Chapitre |
|---|---|---|
| `runtime/hooks.nim` | beforeInference, afterToolCall | **11** |
| `runtime/trace.nim` | traceInfo, événements structurés | **34** |
| `runtime/errors.nim` | AppError, catchAsync, ErrorKind | **34** |

### `src/security/` — Cryptographie

| Fichier | Description | Chapitre |
|---|---|---|
| `security/quantum_crypto.nim` | PQC, ML-KEM, ML-DSA, SPHINCS+ | **35** |

### `src/network/` — Réseau et distributed

| Fichier | Description | Chapitre |
|---|---|---|
| `network/dashboard.nim` | Dashboard HTTP, /status, /health | **38** |
| `network/messaging.nim` | TCP+JSON+AES, protocole swarm | **42** |
| `network/server.nim` | Serveur TCP chiffré | **42** |
| `network/swarm.nim` | Réseau mesh multi-agents | **52** |

### `src/validation/` — Validation

| Fichier | Description | Chapitre |
|---|---|---|
| `validation/json_schema.nim` | Validation JSON Schema des arguments | **43** |

### `src/resilience/` — Résilience

| Fichier | Description | Chapitre |
|---|---|---|
| `resilience/http_client.nim` | Retry, circuit breaker, dedup | **44** |

### `src/harness/` — Architecture cognitive M1–M17

| Fichier | Description | Chapitre |
|---|---|---|
| `harness/harness_types.nim` | Types fondamentaux du harness | **36** |
| `harness/orchestrator.nim` | CognitiveCycle, HarnessOrchestrator | **36** |
| `harness/m1_router.nim` | Routeur de précision M1 | **39** |
| `harness/m2_state.nim` | Réservoir écho M2 | **39** |
| `harness/m3_gate.nim` | Compétition de politiques M3 | **39** |
| `harness/m4_stop.nim` | Frein cognitif M4 | **51** |
| `harness/m5_learning.nim` | Apprentissage TD M5 | **51** |
| `harness/m8_swarm.nim` | Coordination swarm M8 | **50** |
| `harness/m9_telemetry.nim` | Télémétrie TCP M9 | **46** |
| `harness/m14_telemetry.nim` | Surveillance UDP M14 | **49** |
| `harness/m16_semantic_pointers.nim` | HRR, binding, superposition M16 | **37** |
| `harness/m17_world_state.nim` | Graphe de connaissances + RNN M17 | **47** |
| `harness/kyber_crypto.nim` | Chiffrement post-quantique | **53** |
| `harness/cognitive_crypto.nim` | Crypto adaptatif piloté par V1–V5 | **48** |
| `harness/action_validator.nim` | Validation anti-bypass | **45** |
| `harness/safety_invariants.nim` | Veto adaptatif | **57** |
| `harness/dashboard.nim` | Cockpit HTTP intégré | **56** |

### `src/utils/` — Utilitaires cross-cutting

| Fichier | Description | Chapitre |
|---|---|---|
| `utils/async_compat.nim` | Couche async (Chronos/asyncdispatch) | **58** |
| `utils/json_compat.nim` | Couche JSON (std/json/jsony) | **58** |
| `utils/error_handling.nim` | Gestion d'erreurs uniforme | **58** |
| `utils/logger.nim` | Logs et traces | **58** |
| `utils/http_compat.nim` | Couche HTTP (Chronos/asyncdispatch) | **55** |

---

## 🔬 Modules non documentés individuellement

Les fichiers suivants existent dans la base de code mais sont des **stubs**, **shims**, ou **modules très spécialisés** (< 40 lignes) qui n'ont pas de chapitre dédié. Ils sont couverts conceptuellement par les chapitres de leur module parent :

| Fichier | Module parent | Raison |
|---|---|---|
| `harness/m4_bypass_corpus.nim` | M4 (Ch. 51) | Corpus de tests M4 |
| `harness/m4_bypass_runner.nim` | M4 (Ch. 51) | Runner de tests M4 |
| `harness/dashboard_pro.nim` | Dashboard (Ch. 56) | Variante pro (stub) |
| `harness/episodic_memory.nim` | Mémoire (Ch. 17) | Interface épisodique |
| `harness/semantic_memory.nim` | Mémoire (Ch. 18) | Interface sémantique |
| `harness/policy_gate.nim` | M3 (Ch. 39) | Gate de politique abstraite |
| `harness/precision_router.nim` | M1 (Ch. 39) | Routeur de priorité |
| `harness/hard_stop.nim` | M4 (Ch. 51) | Stop dur |
| `harness/state_dynamics.nim` | M2 (Ch. 39) | Dynamique d'état |
| `harness/meta_control.nim` | M7 (Ch. 36) | Contrôle méta |
| `harness/learning_valuation.nim` | M5 (Ch. 51) | Évaluation apprentissage |
| `harness/runtime_conversation.nim` | Conversations | Gestion runtime (stub) |
| `harness/context_builder.nim` | M2 (Ch. 39) | Builder de contexte |
| `harness/contradiction_detector.nim` | M2 (Ch. 39) | Détection incohérences |
| `harness/internal_regulation.nim` | M4 (Ch. 51) | Régulation interne |
| `harness/task_model_store.nim` | Mémoire | Store de tâches |
| `harness/epistemic_policy.nim` | M7 (Ch. 36) | Politique épistémique |
| `harness/memory_binding_replay.nim` | Mémoire | Replay binding |
| `harness/preference_constraint_model.nim` | M7 (Ch. 36) | Contraintes préférences |
| `harness/uncertainty_estimator.nim` | M2 (Ch. 39) | Estimateur d'incertitude |
| `harness/encryption.nim` | Sécurité (Ch. 35) | Chiffrement interne |
| `harness/evaluation_harness.nim` | Evaluation | Évaluation (stub) |
| `Eve.nim` | Agent | Agent expérimental (stub, 34 lignes) |
| `llm/provider.nim` | Providers | Interface provider (stub, 5 lignes) |
| `utils/compat/server_compat.nim` | Compatibilité | Shim serveur (stub, 7 lignes) |
| `utils/compat/json_compat.nim` | Compatibilité | Alias de `utils/json_compat.nim` (stub, 5 lignes) |
| `utils/compat/async_compat.nim` | Compatibilité | Alias de `utils/async_compat.nim` (stub, 5 lignes) |
| `agentHELIA2.nim` | Agent | Fichier vide (0 ligne, placeholder) |

---

*Ce chapitre est le dernier de la Partie V et de ce manuel. Il sert de carte de navigation pour passer du code source aux explications détaillées.*

---

*Voir aussi : Chapitre 0 (Table des matières), Chapitre 6 (Introduction).*

---

# Chapter 60 – Glossaire technique

## 🎓 Guide du débutant

Ce glossaire définit les termes techniques utilisés dans les 59 chapitres du manuel. Si vous rencontrez un mot que vous ne comprenez pas, cherchez-le ici.

---

### A

**Action** — Dans le contexte du harness, une action est une décision concrète prise par l'agent (appeler un outil, répondre à l'utilisateur, etc.). Voir chapitre 36.

**Agent** — Programme autonome qui perçoit son environnement, prend des décisions et agit. Dans nimagent, un agent = un cycle ReAct + mémoire + outils. Voir chapitre 10.

**AgentConfig** — Objet de configuration contenant la clé API, le modèle, le fournisseur, et les paramètres de l'agent. Voir chapitre 9.

**AgentId** — Identifiant unique d'un agent dans un swarm. Type `distinct string` en Nim. Voir chapitre 50.

**AppError** — Type d'erreur unifié utilisé dans nimagent pour remplacer les exceptions génériques. Contient un `ErrorKind`, un message, et des métadonnées. Voir chapitre 34.

**ARC** — Automatic Reference Counting. Mode de gestion mémoire de Nim qui compte les références aux objets et les libère automatiquement. Alternative au garbage collector classique. Voir chapitre 1.

**Async/await** — Paradigme de programmation asynchrone où une fonction marquée `async` peut être interrompue à un point `await` pour laisser d'autres tâches s'exécuter. Voir chapitre 5.

**AsyncSocket** — Socket réseau asynchrone (non-bloquant) qui permet de faire du networking sans bloquer le thread principal. Voir chapitre 52.

**Attention** — Dans le contexte de la mémoire de travail (chapitre 19), la capacité à se concentrer sur un sous-ensemble d'informations pertinentes. Miller : 7±2 objets.

---

### B

**Backpropagation** — Algorithme d'apprentissage qui calcule le gradient de l'erreur par rapport aux poids d'un réseau de neurones, en propagant l'erreur depuis la sortie vers l'entrée. Voir chapitre 37.

**Base64** — Encodage binaire en texte utilisant 64 caractères ASCII. Permet de transmettre des données binaires (comme des clés) via des canaux texte. Voir chapitre 48.

**Biais** — Dans un réseau de neurones, valeur ajoutée à la somme pondérée des entrées. Le biais décale la fonction d'activation. Voir chapitre 37.

**Big-endian** — Convention d'encodage où l'octet le plus significatif est stocké en premier. Utilisé dans les protocoles réseau. Voir chapitre 46.

**Binding** — En HRR (Holistic Recording Representation), opération qui combine deux vecteurs en un nouveau vecteur liant les deux concepts. Voir chapitre 37.

**Buffer circulaire** — Structure de données où les éléments les plus anciens sont écrasés quand le buffer est plein. Utilisé en M14 pour stocker les packets télémétrie. Voir chapitre 49.

**Byzantine Fault Tolerance (BFT)** — Propriété d'un système distribué qui continue à fonctionner même si certains nœuds sont malveillants. Voir chapitre 50.

---

### C

**Callback** — Fonction passée en argument à une autre fonction, qui sera appelée à un moment ultérieur. Ex: `on_stop` dans M4. Voir chapitre 51.

**CatchableError** — Type d'erreur en Nim qui peut être attrapée avec `try/except`. Distinct de `Defect` (erreur de programmation non récupérable). Voir chapitre 5.

**Chronos** — Bibliothèque async Nim alternative à `asyncdispatch`. Utilise un modèle sans garbage collector, plus prévisible. Voir chapitre 55.

**Circular convolution** — Opération mathématique qui combine deux vecteurs dans l'espace de Fourier. Utilisée dans les HRR pour le binding. Voir chapitre 37.

**Circuit breaker** — Pattern de résilience qui coupe temporairement les appels à un service défaillant pour éviter de l'overloader. Voir chapitre 44.

**Cleanup** — En HRR, opération qui récupère le vecteur original à partir d'un vecteur bruité. Voir chapitre 37.

**Closure** — Fonction qui capture son environnement lexical. En Nim, marquée `{.closure.}`. Voir chapitre 51.

**Cognitive Cycle** — Cycle M1→M7 du harness : percevoir, router, encoder, stopper, apprendre, mémoire, méta-contrôle. Voir chapitre 36.

**Consensus** — Accord entre plusieurs agents sur une décision commune. En M8, atteint par vote majoritaire à 66%. Voir chapitre 50.

**Context window** — Nombre maximum de tokens qu'un LLM peut traiter en une seule requête. Ex: 4096 pour GPT-3.5, 128K pour GPT-4o. Voir chapitre 15.

**Cosine similarity** — Mesure de similarité entre deux vecteurs. `cos(θ) = (A·B) / (||A|| × ||B||)`. Utilisée en RAG. Voir chapitre 16.

**CRDT** — Conflict-free Replicated Data Type. Structure de données répliquée sans conflit. Non implémentée dans nimagent. Voir chapitre 40.

**CSC** — Consumer Software Customization. Code régional du firmware Samsung (ex: DBT = Allemagne, XEU = UK). Détermine les fonctionnalités disponibles. Voir contexte externe.

---

### D

**Dashboard** — Interface web de monitoring affichant l'état d'un agent en temps réel. Voir chapitre 38 et 56.

**Decay** — Décroissance de la mémoire de travail au fil du temps. Modèle d'Ebbinghaus : rétention = 100% × e^(-t/τ). Voir chapitre 19.

**Defer** — En Nim, `defer` garantit qu'une instruction est exécutée à la fin du bloc courant, même si une exception est levée. Voir chapitre 54.

**Deduplication** — Élimination des requêtes redondantes. Le module `resilience` déduplique les appels HTTP identiques en cours. Voir chapitre 44.

**Distinct type** — Type Nim qui hérite d'un type existant mais est incompatible à la compilation. Ex: `AgentId = distinct string`. Voir chapitre 50.

**Divergence KL** — `D_KL(P||Q) = Σ P(x) log(P(x)/Q(x))`. Mesure de la différence entre deux distributions de probabilité. Utilisée dans l'inférence active. Voir chapitre 39.

**Download Mode** — Mode Samsung (ODIN) pour flasher le firmware. Écran bleu avec avertissement. S'active avec Vol+Vol-+USB. Voir contexte externe.

**Dropout** — Technique de régularisation en deep learning où des neurones sont aléatoirement désactivés pendant l'entraînement. Voir chapitre 37.

**Dual-process theory** — Théorie cognitive distinguant le système 1 (rapide, intuitif) et le système 2 (lent, analytique). Voir chapitre 39.

---

### E

**Echo State Network (ESN)** — Type de réseau récurrent où seuls les poids de sortie sont entraînés. Utilisé en M2. Voir chapitre 39.

**Embedding** — Représentation vectorielle d'un texte dans un espace sémantique. Deux textes similaires ont des embeddings proches. Voir chapitre 16.

**Encapsulation** — En cryptographie post-quantique (Kyber), génération d'un secret partagé chiffré avec la clé publique du destinataire. Voir chapitre 53.

**Episodic memory** — Mémoire des événements vécus ("où, quand, quoi"). Voir chapitre 17.

**Epoch time** — Nombre de secondes écoulées depuis le 1er janvier 1970. Utilisé pour les timestamps. Voir chapitre 16.

**ErrorKind** — Enumération des types d'erreurs dans nimagent : `ekTimeout`, `ekNetwork`, `ekProvider`, etc. Voir chapitre 34.

**ESN** — Voir Echo State Network.

**EventBus** — Système de publication/abonnement asynchrone pour la communication inter-agents. Voir chapitre 28.

**Expert Corner** — Section avancée à la fin de chaque chapitre, contenant le code source réel et le design rationale. Voir chapitre 0.

---

### F

**Fast Fourier Transform (FFT)** — Algorithme efficace (O(n log n)) pour calculer la transformée de Fourier discrète. Voir chapitre 37.

**Feature vector** — Vecteur numérique représentant les caractéristiques d'une observation. Utilisé en M1 pour le routing. Voir chapitre 39.

**FIFO** — First In First Out. Structure où le premier élément entré est le premier sorti. Le buffer circulaire de M14 est FIFO. Voir chapitre 49.

**Forward secrecy** — Propriété cryptographique où la compromission d'une clé ne compromet pas les communications passées. Voir chapitre 53.

**Free energy** — Dans l'inférence active, quantité que l'agent minimise pour aligner ses croyances sur la réalité. F = E[log q(s) - log p(o,s)]. Voir chapitre 39.

**Function calling** — Capacité d'un LLM à générer des appels de fonctions structurés (nom + arguments JSON) au lieu de réponses texte libres. Voir chapitre 24.

**Future** — Type Nim représentant une valeur qui sera disponible plus tard (résultat d'une opération async). Voir chapitre 5.

---

### G

**Gain** — Dans M1, facteur multiplicatif qui modulerait la transmission d'un signal. Voir chapitre 39.

**Garbage Collector (GC)** — Système qui libère automatiquement la mémoire non utilisée. Nim permet de choisir entre GC classique, ARC, ou ORC. Voir chapitre 1.

**Gossip protocol** — Protocole de communication décentralisé où chaque nœud propage l'information à quelques voisins. Voir chapitre 31.

---

### H

**Harness** — Architecture cognitive artificielle M1–M17 qui contrôle le cycle de décision de l'agent. Voir chapitre 36.

**Heartbeat** — Message périodique (toutes les 5 secondes en M9) pour vérifier qu'un agent est encore en vie. Voir chapitre 46.

**Hierarchical Temporal Memory (HTM)** — Théorie de l'intelligence de Numenta basée sur le cortex. Voir chapitre 37.

**HRR** — Holistic Recording Representation. Modèle de mémoire vectorielle où les concepts sont des vecteurs et les relations sont des opérations vectorielles. Voir chapitre 37.

**HTTP compat** — Couche d'abstraction qui masque la différence entre Chronos et asyncdispatch pour les requêtes HTTP. Voir chapitre 55.

---

### I

**Idempotence** — Propriété d'une opération qui peut être appliquée plusieurs fois sans changer le résultat. Ex: `saveToDisk` en mode écrasement. Voir chapitre 16.

**Inference active** — Théorie du cerveau de Karl Friston : l'agent minimise l'énergie libre pour aligner ses croyances sur le monde. Voir chapitre 39.

**Involution** — En HRR, opération qui "délie" deux vecteurs liés. L'involution est son propre inverse. Voir chapitre 37.

---

### J

**Jitter** — Variation aléatoire ajoutée à un délai pour éviter la synchronisation de clients. Utilisé dans le retry exponentiel. Voir chapitre 44.

**JsonNode** — Type Nim représentant un nœud JSON (objet, tableau, string, number, bool, null). Voir chapitre 5.

**JSON Schema** — Spécification formelle de la structure d'un document JSON. Utilisé pour valider les arguments d'outils. Voir chapitre 43.

---

### K

**KEM** — Key Encapsulation Mechanism. Méthode post-quantique pour échanger une clé secrète. Kyber est un KEM. Voir chapitre 53.

**KNN** — K-Nearest Neighbors. Algorithme de classification qui trouve les k voisins les plus proches d'un point dans l'espace vectoriel. Voir chapitre 16.

**Knox** — Plateforme de sécurité Samsung. Le déverrouillage du bootloader déclenche le bit Knox (perte de garantie). Voir contexte externe.

**Kyber** — Algorithme post-quantique standardisé par le NIST pour l'échange de clés. Basé sur les réseaux euclidiens. Voir chapitre 53.

---

### L

**LSTM** — Long Short-Term Memory. Type de RNN avec des portes (forget, input, output) qui contrôlent le flux d'information. Utilisé en M17. Voir chapitre 47.

**Latent state** — État interne caché d'un modèle (M2) qui encode l'histoire des observations passées. Voir chapitre 39.

**Learning rate (α)** — Vitesse d'apprentissage en reinforcement learning. α = 0.1 signifie 10% de l'erreur est intégrée. Voir chapitre 51.

**llmTool** — Macro Nim qui génère automatiquement le schéma JSON d'un outil à partir de sa signature Nim. Voir chapitre 25.

---

### M

**M1–M17** — Modules du harness : M1 (Router), M2 (State), M3 (Gate), M4 (Stop), M5 (Learning), M6 (Memory), M7 (Meta), M8 (Swarm), M9 (Telemetry), M14 (Telemetry), M16 (Semantic Pointers), M17 (World State). Voir chapitre 36.

**Macro** — En Nim, code qui s'exécute à la compilation pour générer du code. `llmTool` est une macro. Voir chapitre 4.

**Message** — Objet fondamental de nimagent : `role` (System/User/Assistant/Tool), `content` (texte), et métadonnées. Voir chapitre 8.

**MessagePack** — Format de sérialisation binaire compact (comme JSON mais binaire). Non utilisé actuellement dans nimagent. Voir chapitre 40.

**Meta-control** — M7 : module qui décide quel mode cognitif adopter (explorer, exploiter, etc.). Voir chapitre 36.

**Miller's law** — Loi de Miller : la mémoire de travail humaine contient 7±2 objets. Voir chapitre 19.

---

### N

**Nim** — Langage de programmation compilé, typé statiquement, avec syntaxe Python-like et macros puissantes. Voir chapitres 1–5.

**NimAgent** — Bibliothèque Nim pour construire des agents LLM avec mémoire, outils, et swarm. Voir chapitre 6.

**Nonce** — Nombre utilisé une seule fois (Number used once). En AES-GCM, un nonce de 96 bits garantit l'unicité du chiffrement. Voir chapitre 53.

---

### O

**OEM Unlock** — Option dans les paramètres développeur qui permet de déverrouiller le bootloader. Voir contexte externe.

**Observation** — Entrée perçue par l'agent (texte, donnée sensorielle, résultat d'outil). Voir chapitre 36.

**ODIN** — Outil officiel Samsung pour flasher le firmware. Mode Download = écran bleu. Voir contexte externe.

**One UI** — Interface utilisateur Samsung basée sur Android. One UI 6 = Android 14. Voir contexte externe.

**OpenAI-compatible** — API qui suit le format de requête/réponse d'OpenAI. LM Studio et llama.cpp sont compatibles. Voir chapitre 54.

**ORC** — Oblivious Reference Counting. Mode GC Nim qui combine ARC avec un cycle collector. Voir chapitre 1.

---

### P

**Paranoid mode** — Niveau de sécurité `slParanoid` qui bloque les actions au moindre doute. Voir chapitre 57.

**Pattern** — Solution réutilisable à un problème récurrent. Les patterns d'essaim (pipeline, étoile, gossip) sont des patterns architecturaux. Voir chapitre 32.

**PE** — Prediction Error. Différence entre la prédiction et la réalité. M5 apprend de PE. Voir chapitre 51.

**Policy** — Stratégie de comportement (ex: "explorer", "exploiter", "sécuriser"). M3 choisit la politique à suivre. Voir chapitre 39.

**Post-quantique** — Cryptographie résistante aux attaques par ordinateur quantique. Kyber et Dilithium sont post-quantiques. Voir chapitre 53.

**Precision (V1)** — Variable cognitive du harness : confiance de l'agent dans ses perceptions. 0.0 = aveugle, 1.0 = parfait. Voir chapitre 36.

**Procedural memory** — Mémoire des savoir-faire et compétences (conduire, cuisiner). Voir chapitre 20.

**Prognostic coding** — Dans l'inférence active, génération de prédictions sur les conséquences sensorielles des actions. Voir chapitre 39.

**Prompt** — Texte donné au LLM pour générer une réponse. Le "system prompt" définit le rôle de l'agent. Voir chapitre 10.

---

### Q

**Q-learning** — Algorithme de reinforcement learning qui apprend la valeur Q(s,a) de chaque action dans chaque état. Voir chapitre 51.

**Quantum-safe** — Synonyme de post-quantique. Voir chapitre 53.

---

### R

**RAG** — Retrieval-Augmented Generation. Technique qui enrichit le prompt du LLM avec des documents pertinents récupérés d'une base vectorielle. Voir chapitre 16.

**ReAct** — Reason + Act. Pattern agent : l'agent raisonne (pense) puis agit (appelle un outil). Voir chapitre 10.

**Ref object** — En Nim, type référencé (pointeur) qui est alloué sur le tas. `Agent = ref object`. Voir chapitre 3.

**Rehearsal** — Technique de mémorisation qui consiste à répéter mentalement l'information pour la maintenir en mémoire de travail. Voir chapitre 19.

**Reinforcement learning (RL)** — Apprentissage par essai-erreur avec récompenses/pénalités. M5 utilise RL. Voir chapitre 51.

**Retry** — Nouvelle tentative après un échec. Le module `resilience` implémente le retry exponentiel. Voir chapitre 44.

**RNN** — Recurrent Neural Network. Réseau de neurones avec boucle de rétroaction (état caché). Utilisé en M17. Voir chapitre 47.

**Routing** — En M1, décision de quel module traiter l'observation en fonction de la précision. Voir chapitre 39.

---

### S

**Safety invariant** — Condition qui doit être vraie avant chaque action. Si fausse, l'action est bloquée (veto). Voir chapitre 57.

**Semantic memory** — Mémoire des concepts et faits généraux ("Paris est la capitale de la France"). Voir chapitre 18.

**Semantic pointer** — Vecteur dans un espace de grande dimension qui représente un concept. Utilisé en M16. Voir chapitre 37.

**Shim** — Couche de compatibilité minimale qui redirige vers un autre module. `utils/error_handling.nim` est un shim vers `runtime/errors.nim`. Voir chapitre 58.

**Sliding window** — Technique de gestion de la mémoire conversationnelle qui ne garde que les N messages les plus récents. Voir chapitre 15.

**Small-world network** — Réseau où la distance moyenne entre deux nœuds est faible malgré un faible degré de connexion. Voir chapitre 40.

**Softmax** — Fonction qui convertit un vecteur de scores en probabilités : `softmax(x_i) = e^{x_i} / Σ e^{x_j}`. Voir chapitre 39.

**Spectral radius** — Plus grande valeur propre (en module) d'une matrice. En ESN, doit être < 1 pour la stabilité. Voir chapitre 39.

**Spread activation** — Technique de recherche sémantique où l'activation se propage dans un graphe de concepts. Voir chapitre 18.

**StateVariables** — Objet contenant V1–V5 : précision, éveil, fatigue, menace, urgence. Voir chapitre 36.

**Superposition** — En HRR, addition de deux vecteurs pour représenter un concept composite. Voir chapitre 37.

**Swarm** — Ensemble d'agents autonomes qui collaborent via un bus d'événements. Voir chapitre 28.

---

### T

**Tanh** — Fonction d'activation hyperbolique : `tanh(x) = (e^x - e^{-x}) / (e^x + e^{-x})`. Écrase les valeurs entre -1 et 1. Voir chapitre 47.

**TD error** — Temporal Difference error : `δ = r + γV(s') - V(s)`. Utilisé par M5. Voir chapitre 51.

**Telemetry** — Collecte automatique de données de santé et de performance d'un agent. M9 et M14. Voir chapitres 46 et 49.

**Template** — En Nim, macro légère qui substitue du code à la compilation. Moins puissant qu'une macro mais plus rapide. Voir chapitre 4.

**Threshold** — Seuil de décision. En M3, une politique gagne si sa valeur dépasse le seuil. Voir chapitre 39.

**Time-to-live (TTL)** — Durée de vie d'un message. En M8, le TTL limite le nombre de hops (sauts) d'un message. Voir chapitre 50.

**Token** — Unité de texte pour un LLM (mot, sous-mot, ou caractère). 100 tokens ≈ 75 mots en anglais. Voir chapitre 15.

**ToolCall** — Objet représentant un appel d'outil : nom + arguments JSON. Voir chapitre 8.

**ToolRegistry** — Registre central qui stocke tous les outils disponibles et leurs schémas JSON. Voir chapitre 24.

**Topology** — Structure de connexion d'un réseau d'agents : étoile, maille, pipeline, etc. Voir chapitre 32.

**Trace** — Journal d'événements structurés de l'agent. Voir chapitre 34.

**Transformers** — Architecture de réseau de neurones utilisée par les LLM modernes. Basée sur l'attention multi-tête. Voir chapitre 37.

**Trust score** — Niveau de confiance entre deux agents dans un swarm. 0.5 = neutre. Voir chapitre 50.

---

### U

**UDP** — User Datagram Protocol. Protocole réseau rapide mais non fiable. Utilisé par M14. Voir chapitre 49.

**Unbinding** — En HRR, récupération d'un concept lié à partir d'un vecteur composé. Voir chapitre 37.

**Urgency (V5)** — Variable cognitive du harness : pression temporelle. Élevée = décision rapide, risque d'erreur. Voir chapitre 36.

---

### V

**V1–V5** — Variables cognitives du harness : V1 (Précision), V2 (Éveil/Arousal), V3 (Fatigue), V4 (Menace/Stress), V5 (Urgence). Voir chapitre 36.

**Valence** — Caractère positif/négatif d'une émotion ou récompense. `valPositive`, `valNegative`, `valNeutral`. Voir chapitre 51.

**Vector store** — Base de données de vecteurs pour la recherche sémantique. Voir chapitre 16.

**Veto** — Refus d'une action par le module de sécurité. Voir chapitre 57.

---

### W

**Winner-take-all** — Type de compétition où le candidat avec la valeur la plus haute gagne tout. Utilisé en M3. Voir chapitre 39.

**Working memory** — Mémoire de travail : stockage temporaire à court terme (7±2 items). Voir chapitre 19.

**World state** — Représentation interne de l'agent sur l'état du monde (entités, relations, prédiction). M17. Voir chapitre 47.

---

### X-Y-Z

**Zero-knowledge proof** — Preuve mathématique qu'une affirmation est vraie sans révéler la donnée sous-jacente. Idée future pour le crypto cognitif. Voir chapitre 48.

**Zero-trust** — Principe de sécurité où aucun agent n'est implicitement de confiance. Chaque message est vérifié. Voir chapitre 40.

---

*Ce glossaire est un point de départ. Pour approfondir chaque terme, consultez le chapitre référencé.*

---

*Voir aussi : Chapitre 0 (Table des matières), Chapitre 59 (Index des modules source).*

---

# Chapter 61 – Quick Reference Card

## 🎓 Guide du débutant

Ce chapitre est une **carte de référence rapide** : une page unique à consulter quand vous codez, sans lire les 60 chapitres.

---

## Types fondamentaux

```nim
type
  Message* = object
    role*: Role              ## System, User, Assistant, Tool
    content*: string
    tool_calls*: seq[ToolCall]
    metadata*: JsonNode

  Role* = enum
    System, User, Assistant, Tool

  ToolCall* = object
    id*: string
    name*: string
    arguments*: string       ## JSON string

  Agent* = ref object
    memory*: MemoryHistory
    provider*: LLMProvider
    tools*: ToolRegistry
    hooks*: RuntimeHooks
    config*: AgentConfig

  AgentConfig* = object
    apiKey*: string
    model*: string
    provider*: string
    max_context_tokens*: int
    auto_save*: bool
```

---

## Créer un agent

```nim
import nimagent

let agent = initAgent(
  provider = newOllamaProvider(model = "llama3.2:3b"),
  systemPrompt = "Tu es un assistant utile."
)
let response = await agent.run("Bonjour !")
echo response
```

---

## Déclarer un outil

```nim
import nimagent
import nimagent/tools/registry

proc calculator*(expression: string): string {.llmTool.} =
  ## Évalue une expression mathématique
  result = $eval(expression)

let registry = newToolRegistry()
registry.register(calculator)
```

---

## Mémoire

```nim
# Mémoire basique (sliding window)
let mem = newMemoryHistory("Tu es un assistant.")
mem.addMessage(Message(role: User, content: "Bonjour"))
mem.saveToDisk("session.json")

# RAG vectoriel
let store = newInMemoryStore()
store.add("doc1", "Contenu du document", embedding = @[0.1, 0.2, ...])
let similar = store.search("requête", topK = 3)
```

---

## Swarm

```nim
import nimagent/swarm/bus

let bus = newEventBus()

# Publier
await bus.publish(SwarmMessage(
  topic: "task.completed",
  sender: "agent_A",
  payload: %*{"result": "ok"}
))

# S'abonner
bus.subscribe("task.completed") do(msg: SwarmMessage):
  echo msg.sender, " a terminé"
```

---

## Providers

```nim
let p1 = newOllamaProvider(model = "llama3.2:3b")
let p2 = newOpenAIProvider(apiKey = key, model = "gpt-4o")
let p3 = newAnthropicProvider(apiKey = key, model = "claude-3-haiku")
let p4 = newGeminiProvider(apiKey = key, model = "gemini-1.5-flash")
let p5 = newLlamaCppProvider(baseUrl = "http://localhost:8080")
let p6 = newLMStudioProvider(baseUrl = "http://localhost:1234/v1")
```

---

## Harness (M1–M7)

```nim
import nimagent/harness/orchestrator

let h = initHarnessOrchestrator()

# Accéder aux variables
h.current_vars.v1_precision   # 0.0–1.0
h.current_vars.v3_fatigue_level
h.current_vars.v5_urgency

# Démarrer le dashboard
await startDashboardServer(h, 8080)
```

---

## Sécurité

```nim
import nimagent/harness/safety_invariants

var safety = initSafetyInvariant(level = slStandard)
let (ok, reason) = safety.validateAction(action, stateVars)
if not ok:
  echo "Bloqué : ", reason
```

---

## Résilience HTTP

```nim
import nimagent/resilience/http_client

let client = newResilientHttpClient(
  maxRetries = 3,
  baseDelayMs = 500,
  circuitThreshold = 5
)
let response = await client.resilientPost(url, body)
```

---

## Validation JSON Schema

```nim
import nimagent/validation/json_schema

let schema = %*{
  "type": "object",
  "properties": {"x": {"type": "integer"}, "y": {"type": "integer"}},
  "required": ["x", "y"]
}
let errors = validateJson(%*{"x": 5}, schema)
# errors = @["Missing required field: y"]
```

---

## Tableau des fichiers source par fonctionnalité

| Fonctionnalité | Fichier source | Chapitre |
|---|---|---|
| Agent ReAct | `src/agent.nim` | 10 |
| Messages | `src/messages.nim` | 8 |
| Config | `src/config.nim` | 9 |
| Ollama | `src/providers/ollama.nim` | 13 |
| OpenAI | `src/providers/openai_compatible.nim` | 54 |
| Registre outils | `src/tools/registry.nim` | 24 |
| Macro llmTool | `src/tools/macros.nim` | 25 |
| EventBus | `src/swarm/bus.nim` | 28 |
| SwarmActor | `src/swarm/actor.nim` | 29 |
| SwarmNode | `src/swarm/node.nim` | 31 |
| Mémoire basique | `src/memory/basic_memory.nim` | 15 |
| Mémoire vectorielle | `src/memory/vector.nim` | 16 |
| Mémoire épisodique | `src/memory/episodic.nim` | 17 |
| Mémoire sémantique | `src/memory/semantic.nim` | 18 |
| Mémoire de travail | `src/memory/working.nim` | 19 |
| Mémoire procédurale | `src/memory/procedural.nim` | 20 |
| Mémoire prospective | `src/memory/prospective.nim` | 21 |
| Letta | `src/memory/letta.nim` | 22 |
| M6 orchestrateur | `src/memory/m6_memory.nim` | 23 |
| Hooks | `src/runtime/hooks.nim` | 11 |
| Tracing | `src/runtime/trace.nim` | 34 |
| Erreurs | `src/runtime/errors.nim` | 34 |
| Security PQC | `src/security/quantum_crypto.nim` | 35 |
| Dashboard HTTP | `src/network/dashboard.nim` | 38 |
| Messaging TCP | `src/network/messaging.nim` | 42 |
| Harness types | `src/harness/harness_types.nim` | 36 |
| Orchestrateur | `src/harness/orchestrator.nim` | 36 |
| M1 Router | `src/harness/m1_router.nim` | 39 |
| M2 State | `src/harness/m2_state.nim` | 39 |
| M3 Gate | `src/harness/m3_gate.nim` | 39 |
| M4 Stop | `src/harness/m4_stop.nim` | 51 |
| M5 Learning | `src/harness/m5_learning.nim` | 51 |
| M8 Swarm | `src/harness/m8_swarm.nim` | 50 |
| M9 Telemetry | `src/harness/m9_telemetry.nim` | 46 |
| M14 Telemetry | `src/harness/m14_telemetry.nim` | 49 |
| M16 Semantic Pointers | `src/harness/m16_semantic_pointers.nim` | 37 |
| M17 World State | `src/harness/m17_world_state.nim` | 47 |
| Kyber Crypto | `src/harness/kyber_crypto.nim` | 53 |
| Cognitive Crypto | `src/harness/cognitive_crypto.nim` | 48 |
| Action Validator | `src/harness/action_validator.nim` | 45 |
| Safety Invariants | `src/harness/safety_invariants.nim` | 57 |
| Harness Dashboard | `src/harness/dashboard.nim` | 56 |
| Validation JSON | `src/validation/json_schema.nim` | 43 |
| Résilience HTTP | `src/resilience/http_client.nim` | 44 |
| HTTP Compat | `src/utils/http_compat.nim` | 55 |
| Async Compat | `src/utils/async_compat.nim` | 58 |
| JSON Compat | `src/utils/json_compat.nim` | 58 |

---

## Compilation

```bash
# Développement (asyncdispatch)
nim c -o:bin/agent src/main.nim

# Production (Chronos)
nim c -d:useChronos -o:bin/agent src/main.nim

# Avec JSON rapide
nim c -d:useJsony -o:bin/agent src/main.nim

# Tous les flags
nim c -d:useChronos -d:useJsony -d:release -o:bin/agent src/main.nim
```

---

*Imprimez ce chapitre et gardez-le à portée de main pendant le développement.*

---

*Voir aussi : Chapitre 59 (Index des modules), Chapitre 60 (Glossaire).*

---

# Chapter 62 – Démarrage en 5 minutes

## 🎓 Guide du débutant

Ce chapitre est un **tutoriel pas à pas**. Suivez-le de haut en bas pour avoir votre premier agent fonctionnel en 5 minutes.

> ⚠️ Prérequis : Nim installé (voir chapitre 1 si besoin).

---

## Étape 1 : Installer nimagent (30 secondes)

```bash
git clone https://github.com/votre-repo/nimagent_lib.git
cd nimagent_lib
nimble install
```

Ou ajoutez à votre `mon_projet.nimble` :

```nim
requires "nimagent >= 0.1.0"
```

Puis :

```bash
nimble install -y
```

---

## Étape 2 : Créer un agent minimal (1 minute)

Créez un fichier `agent.nim` :

```nim
import nimagent
import asyncdispatch

proc main() {.async.} =
  let agent = initAgent(
    provider = newOllamaProvider(model = "llama3.2:3b"),
    systemPrompt = "Tu es un assistant concis."
  )

  let response = await agent.run("Quelle est la capitale de la France ?")
  echo "Réponse : ", response

waitFor main()
```

Compilez et exécutez :

```bash
nim c -r agent.nim
```

**Résultat attendu** :

```
Réponse : La capitale de la France est Paris.
```

> 💡 Si Ollama n'est pas installé, remplacez `newOllamaProvider` par `newOpenAIProvider(apiKey = "sk-...", model = "gpt-3.5-turbo")`.

---

## Étape 3 : Ajouter un outil (1 minute)

Créez un fichier `tools.nim` :

```nim
import nimagent
import nimagent/tools/registry

proc weather*(city: string): string {.llmTool.} =
  ## Retourne la météo simulée d'une ville
  result = "Il fait beau à " & city & ", 22°C."
```

Modifiez `agent.nim` :

```nim
import nimagent
import asyncdispatch
import tools          ## Votre fichier d'outils

proc main() {.async.} =
  let registry = newToolRegistry()
  registry.register(weather)

  let agent = initAgent(
    provider = newOllamaProvider(model = "llama3.2:3b"),
    systemPrompt = "Tu as accès à un outil météo. Utilise-le quand on te demande la météo."
  )
  agent.tools = registry

  let response = await agent.run("Quel temps fait-il à Lyon ?")
  echo "Réponse : ", response

waitFor main()
```

**Résultat attendu** :

```
Réponse : Il fait beau à Lyon, 22°C.
```

Le LLM a :
1. Compris que la question nécessitait l'outil `weather`
2. Généré un appel d'outil : `{"name": "weather", "arguments": "{\"city\": \"Lyon\"}"}`
3. Reçu le résultat
4. Répondu en langage naturel

---

## Étape 4 : Ajouter la mémoire (1 minute)

```nim
let agent = initAgent(
  provider = newOllamaProvider(model = "llama3.2:3b"),
  systemPrompt = "Tu te souviens de tout."
)
agent.tools = registry

# Conversation 1
var _ = await agent.run("Je m'appelle Alice.")

# Conversation 2 — l'agent se souvient !
let response = await agent.run("Comment je m'appelle ?")
echo response  ## "Tu t'appelles Alice."
```

La `MemoryHistory` conserve automatiquement les messages entre les appels.

---

## Étape 5 : Sauvegarder et restaurer (30 secondes)

```nim
# Sauvegarder la session
agent.memory.saveToDisk("session.json")

# Plus tard, dans un autre programme
let loaded = loadHistoryFromDisk("session.json")
let newAgent = initAgent(provider = ...)
newAgent.memory = loaded
let response = await newAgent.run("De quoi on parlait ?")
```

---

## Récapitulatif — Code complet

```nim
import nimagent
import nimagent/tools/registry
import asyncdispatch

## === Outils ===
proc weather*(city: string): string {.llmTool.} =
  "Il fait beau à " & city & ", 22°C."

proc calculator*(expression: string): string {.llmTool.} =
  ## Évalue une expression mathématique simple
  result = $eval(expression)

## === Agent ===
proc main() {.async.} =
  let registry = newToolRegistry()
  registry.register(weather)
  registry.register(calculator)

  let agent = initAgent(
    provider = newOllamaProvider(model = "llama3.2:3b"),
    systemPrompt = "Tu es un assistant polyvalent."
  )
  agent.tools = registry

  let response = await agent.run(
    "Quel temps fait-il à Paris ? Et combien fait 15 * 23 ?"
  )
  echo response

  agent.memory.saveToDisk("session.json")

waitFor main()
```

Compilez avec :

```bash
nim c -r agent.nim
```

---

## Prochaines étapes

| Objectif | Où aller |
|---|---|
| Comprendre le cycle ReAct en profondeur | Chapitre 10 |
| Ajouter des outils personnalisés | Chapitre 24–27 |
| Connecter un autre LLM (OpenAI, Claude, Gemini) | Chapitre 13–14, 54 |
| Ajouter la mémoire vectorielle (RAG) | Chapitre 16 |
| Créer un swarm multi-agents | Chapitre 28–31 |
| Sécuriser l'agent | Chapitre 26, 34–35 |
| Monitoring en production | Chapitre 38, 44, 46 |

---

*Ce chapitre est le porte d'entrée du manuel. Les chapitres 1–5 couvrent les prérequis Nim. Les chapitres 6–61 plongent dans chaque aspect de la bibliothèque.*

---

*Voir aussi : Chapitre 1 (Introduction à Nim), Chapitre 6 (Introduction à nimagent), Chapitre 61 (Quick Reference Card).*

---

# Chapter 63 – Troubleshooting FAQ

## 🎓 Guide du débutant

Ce chapitre liste les problèmes les plus courants et leurs solutions.

---

## Compilation et build

### "Error: undeclared identifier: 'async'"

**Cause** : Vous utilisez `async` sans importer le module async.

**Solution** :

```nim
import nimagent/utils/async_compat  ## Pas juste std/asyncdispatch
```

La couche `async_compat` résout la différence entre Chronos et asyncdispatch.

---

### "Error: cannot open file: chronos"

**Cause** : Vous compilez avec `-d:useChronos` mais Chronos n'est pas installé.

**Solution** :

```bash
# Option 1 : Installer Chronos
nimble install chronos

# Option 2 : Compiler sans le flag
nim c -o:bin/agent src/main.nim  ## Pas -d:useChronos
```

---

### "Error: type mismatch: got 'string' for 'JsonNode'"

**Cause** : En mode `-d:useJsony`, `JsonNode` est redéfini comme `string`. Le code qui utilise `json["key"]` ne compile plus.

**Solution** : En mode jsony, utilisez les types Nim natifs et la sérialisation directe :

```nim
when defined(useJsony):
  let data = parseJson(rawString)  ## data est un string
  ## Utilisez jsony pour parser directement en type Nim
else:
  let json = parseJson(rawString)  ## JsonNode
  echo json["key"].getStr()
```

---

## Fournisseurs LLM

### "Connection refused" avec Ollama

**Cause** : Ollama ne tourne pas ou écoute sur un autre port.

**Solution** :

```bash
# Vérifier si Ollama tourne
curl http://localhost:11434/api/tags

# Si erreur, démarrer Ollama
ollama serve

# Vérifier que le modèle est installé
ollama pull llama3.2:3b
```

---

### "Model not found" avec Ollama

**Cause** : Le modèle spécifié n'est pas téléchargé.

**Solution** :

```bash
ollama list  ## Liste les modèles disponibles
ollama pull llama3.2:3b  ## Télécharge le modèle
```

---

### "Invalid API key" avec OpenAI

**Cause** : La clé API est manquante, invalide, ou a expiré.

**Solution** :

```nim
let key = getApiKey("openai")  ## Vérifie la variable d'environnement OPENAI_API_KEY
assert key.len > 0, "Clé API manquante"
```

Ou définissez la variable d'environnement :

```bash
export OPENAI_API_KEY="sk-..."
```

---

### "Timeout" sur les requêtes LLM

**Cause** : Le LLM met trop de temps à répondre (modèle lent, réseau saturé).

**Solution** : Utilisez le module `resilience` avec un timeout plus long :

```nim
let client = newResilientHttpClient(
  maxRetries = 3,
  baseDelayMs = 1000,  ## 1s entre tentatives
  timeoutMs = 30000     ## 30s au lieu de 10s par défaut
)
```

---

## Outils

### "My agent ignores tools"

**Cause** : Le `toolsSchema` n'est pas passé à `generate()`.

**Solution** :

```nim
let schema = registry.getToolsSchema()
let response = await provider.generate(messages, toolsSchema = schema)
## Pas : await provider.generate(messages)  ## Sans toolsSchema, le LLM ne voit pas les outils
```

---

### "Tool call fails with 'unknown tool'"

**Cause** : L'outil est enregistré dans le registre mais le nom ne correspond pas à celui généré par le LLM.

**Solution** : Vérifiez que le nom de l'outil dans `{.llmTool.}` correspond exactement :

```nim
proc myTool*(x: int): string {.llmTool.} =
  ## Le nom est "my_tool" (snake_case automatique)
  ...

## Le LLM générera : {"name": "my_tool"}
## Le registre doit avoir : registry.tools["my_tool"]
```

---

### "Tool returns nil"

**Cause** : La procédure de l'outil n'a pas de valeur de retour explicite.

**Solution** : Utilisez `result =` ou `return` :

```nim
proc add*(a, b: int): string {.llmTool.} =
  result = $(a + b)  ## Obligatoire
```

---

## Mémoire

### "Memory not persisting between runs"

**Cause** : `saveToDisk` n'est pas appelé, ou le fichier n'est pas rechargé.

**Solution** :

```nim
# À la fin de la session
agent.memory.saveToDisk("session.json")

# Au démarrage suivant
let loaded = loadHistoryFromDisk("session.json")
agent.memory = loaded
```

---

### "Agent forgets after 10 messages"

**Cause** : Le sliding window de `MemoryHistory` est limité (par défaut 4000 tokens).

**Solution** : Augmentez `max_context_tokens` :

```nim
let agent = initAgent(
  provider = ...,
  systemPrompt = ...,
  max_context_tokens = 8000  ## Au lieu de 4000
)
```

Ou utilisez `compactContext` pour résumer les anciens messages.

---

## Swarm

### "Swarm messages not received"

**Cause** : Le topic de publication ne correspond pas au topic d'abonnement.

**Solution** : Vérifiez l'exactitude des noms de topics :

```nim
await bus.publish(SwarmMessage(topic: "task.done", ...))

bus.subscribe("task.done") do(msg: SwarmMessage):  ## Doit matcher exactement
  echo "Reçu !"
```

---

### "EventBus crashes with nil pointer"

**Cause** : Un subscriber a été supprimé mais le bus essaie encore de lui envoyer un message.

**Solution** : Vérifiez que les subscribers ne sont pas `nil` avant d'appeler :

```nim
proc publish*(bus: EventBus, msg: SwarmMessage) {.async.} =
  for sub in bus.subscribers.getOrDefault(msg.topic):
    if sub.handler != nil:  ## Vérification nil
      await sub.handler(msg)
```

---

## Harness

### "Dashboard not accessible on port 8080"

**Cause** : Le port est occupé par un autre service.

**Solution** : Le dashboard essaie automatiquement les ports 8080–8089. Vérifiez quels ports sont libres :

```bash
lsof -i :8080  ## Linux/macOS
netstat -an | findstr 8080  ## Windows
```

Ou démarrez le dashboard sur un port spécifique :

```nim
await startDashboardServer(harness, initialPort = 9090)
```

---

### "M4 stop triggers too often"

**Cause** : Les seuils de fatigue/stress sont trop bas pour votre cas d'usage.

**Solution** : Ajustez les seuils du SafetyInvariant :

```nim
safety.max_fatigue = 0.99   ## Au lieu de 0.95
safety.max_stress = 0.95    ## Au lieu de 0.9
```

---

### "Harness cycle_count stays at 0"

**Cause** : Le harness n'est pas intégré au cycle ReAct de l'agent.

**Solution** : Connectez le harness au hook `beforeInference` :

```nim
agent.hooks.beforeInference = proc(agent: Agent, messages: seq[Message]) {.async.} =
  harness.cycle_count += 1
  harness.updateVars(agent.memory.getLastMessages())
```

---

## Sécurité

### "Action validator blocks everything"

**Cause** : Le niveau `slParanoid` est trop restrictif.

**Solution** : Baissez le niveau :

```nim
var safety = initSafetyInvariant(level = slStandard)
## Pas slParanoid sauf si vous êtes en environnement hostile
```

---

### "Cannot validate JSON schema"

**Cause** : Le schéma JSON de l'outil est invalide ou incomplet.

**Solution** : Vérifiez que tous les champs `required` sont présents dans les arguments :

```nim
let schema = %*{
  "type": "object",
  "properties": {
    "x": {"type": "integer"},
    "y": {"type": "integer"}
  },
  "required": ["x", "y"]  ## Si le LLM omet 'y', validation échoue
}
```

---

## Performance

### "Agent is slow"

**Cause** : Le LLM est lent, ou le contexte est trop long.

**Solutions** :

1. **Raccourcir le contexte** : `agent.compactContext()`
2. **Utiliser un modèle plus rapide** : `llama3.2:3b` au lieu de `llama3.3:70b`
3. **Activer le streaming** : Si le provider le supporte
4. **Vérifier les timeouts** : `resilience/http_client.nim`

---

### "High memory usage"

**Cause** : Les embeddings vectoriels ou l'historique des messages consomment de la RAM.

**Solutions** :

1. **Limiter la taille du vector store** : `store.pruneOld(threshold = 1000)`
2. **Sauvegarder régulièrement** : `memory.saveToDisk()` puis `memory.clear()`
3. **Utiliser des embeddings plus petits** : 384-d au lieu de 1536-d

---

## Cross-cutting

### "Build fails on Windows"

**Cause** : Certaines dépendances POSIX ne sont pas disponibles sur Windows.

**Solution** : Vérifiez les blocks `when defined(posix)` :

```nim
when defined(posix):
  import std/posix
## Ce code est ignoré sur Windows
```

Compilez avec le flag Windows :

```bash
nim c -d:windows -o:bin/agent.exe src/main.nim
```

---

### "Build fails on macOS with Chronos"

**Cause** : Chronos utilise des appels système spécifiques à Linux.

**Solution** : Utilisez asyncdispatch sur macOS :

```bash
nim c -o:bin/agent src/main.nim  ## Pas -d:useChronos sur macOS
```

---

*Ce FAQ est alimenté par les retours de la communauté. Si vous rencontrez un problème non listé ici, consultez les chapitres spécialisés correspondants.*

---

*Voir aussi : Chapitre 62 (Démarrage en 5 minutes), Chapitre 61 (Quick Reference Card), Chapitre 34 (Tracing/erreurs).*

---

# Chapter 64 – Vue d'ensemble architecturale

## 🎓 Guide du débutant

Ce chapitre montre **comment tout s'assemble** : l'agent, la mémoire, les outils, le swarm, et le harness.

---

## Diagramme architectural

```
┌─────────────────────────────────────────────────────────────┐
│                         UTILISATEUR                          │
│                    (prompt, feedback)                          │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                         AGENT (ch. 10)                       │
│  ┌─────────────┐  ┌──────────────┐  ┌──────────────────┐  │
│  │  Memory     │  │   Provider   │  │   ToolRegistry   │  │
│  │  (ch. 15–23)│  │  (ch. 13–14) │  │   (ch. 24–27)    │  │
│  └─────────────┘  └──────────────┘  └──────────────────┘  │
│  ┌─────────────┐  ┌──────────────┐  ┌──────────────────┐  │
│  │  Runtime    │  │   Config     │  │   Hooks          │  │
│  │  (ch. 34)   │  │   (ch. 9)    │  │   (ch. 11)       │  │
│  └─────────────┘  └──────────────┘  └──────────────────┘  │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                         HARNESS (ch. 36)                     │
│  ┌──────────────────────────────────────────────────────┐  │
│  │  M1 Router → M2 State → M3 Gate → M4 Stop → M5 RL  │  │
│  │         ↓              ↓           ↓                  │  │
│  │      V1–V5        Latent State  Policy winner    TD   │  │
│  └──────────────────────────────────────────────────────┘  │
│  ┌─────────────┐  ┌──────────────┐  ┌──────────────────┐  │
│  │  M6 Memory  │  │  M7 Meta     │  │  M8–M17          │  │
│  │  (ch. 23)   │  │  (ch. 36)    │  │  (ch. 37–57)     │  │
│  └─────────────┘  └──────────────┘  └──────────────────┘  │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                         SWARM (ch. 28–32)                    │
│  ┌─────────────┐  ┌──────────────┐  ┌──────────────────┐  │
│  │  EventBus   │  │  SwarmActor  │  │  SwarmNode       │  │
│  │  (ch. 28)   │  │  (ch. 29)    │  │  (ch. 31)        │  │
│  └─────────────┘  └──────────────┘  └──────────────────┘  │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                         RÉSEAU (ch. 38, 42, 52)              │
│  ┌─────────────┐  ┌──────────────┐  ┌──────────────────┐  │
│  │  Dashboard  │  │  Messaging   │  │  Server TCP      │  │
│  │  HTTP       │  │  TCP+JSON+AES│  │  (ch. 42)        │  │
│  └─────────────┘  └──────────────┘  └──────────────────┘  │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                    SÉCURITÉ & RÉSILIENCE                      │
│  ┌─────────────┐  ┌──────────────┐  ┌──────────────────┐  │
│  │  Quantum    │  │  Validation  │  │  Résilience HTTP │  │
│  │  Crypto     │  │  JSON Schema │  │  (ch. 44)        │  │
│  │  (ch. 35)   │  │  (ch. 43)    │  │                  │  │
│  └─────────────┘  └──────────────┘  └──────────────────┘  │
│  ┌─────────────┐  ┌──────────────┐  ┌──────────────────┐  │
│  │  Kyber      │  │  Cognitive  │  │  Safety          │  │
│  │  (ch. 53)   │  │  Crypto     │  │  Invariants      │  │
│  │             │  │  (ch. 48)   │  │  (ch. 57)        │  │
│  └─────────────┘  └──────────────┘  └──────────────────┘  │
└─────────────────────────────────────────────────────────────┘
```

---

## Flux de données

### Cycle ReAct standard (sans harness)

```
Utilisateur → Agent.run(prompt)
              → Memory.addMessage(User, prompt)
              → Provider.generate(messages, toolsSchema)
                → LLM décide : réponse directe OU tool call
              → Si tool call :
                → ToolRegistry.callTool(name, args)
                → Résultat → Memory.addMessage(Tool, result)
                → Retour à Provider.generate()
              → Réponse finale → Memory.addMessage(Assistant, response)
              → Return response
```

### Cycle avec harness

```
Utilisateur → Agent.run(prompt)
              → M1 : Router analyse l'observation
              → M2 : State encode l'observation dans latent state
              → M3 : Gate choisit la politique (explorer/exploiter)
              → M4 : Stop vérifie les invariants de sécurité
              → M5 : RL met à jour les valeurs après PE
              → M6 : MemoryManager récupère le contexte pertinent
              → M7 : Meta choisit le mode cognitif
              → Provider.generate(messages, toolsSchema)
              → Si tool call : M4 re-vérifie, M5 apprend
              → Réponse finale
```

### Communication swarm

```
Agent A ──publish──→ EventBus ──broadcast──→ Agent B (subscribed)
                                              Agent C (subscribed)
                                              Agent D (not subscribed → ignore)

SwarmNode A ──gossip──→ SwarmNode B ──gossip──→ SwarmNode C
     ↑_________________________________________________|
```

---

## Couches et responsabilités

| Couche | Modules | Responsabilité |
|---|---|---|
| **Interface** | Agent, Dashboard, HITL | Interagir avec l'utilisateur |
| **Cognition** | Harness M1–M17 | Décider, apprendre, contrôler |
| **Mémoire** | MemoryHistory, Vector, Episodic, Semantic, Working, Procedural, Prospective, Letta, M6 | Stocker et récupérer |
| **Action** | ToolRegistry, llmTool, Permissions, Builtin | Exécuter des outils |
| **Perception** | Providers (Ollama, OpenAI, Claude, Gemini, llama.cpp, LM Studio) | Communiquer avec les LLM |
| **Communication** | EventBus, Actor, Node, Network (TCP, Messaging, Server) | Coordination multi-agents |
| **Sécurité** | Quantum Crypto, Kyber, Validation, Résilience, Safety Invariants, Action Validator | Protéger et auditer |
| **Infrastructure** | Async Compat, JSON Compat, HTTP Compat, Error Handling, Logger, Trace | Faire fonctionner tout le reste |

---

## Décisions architecturales clés

### 1. Typage statique

Tout est typé à la compilation. Un `Message` est un `Message`, pas un dictionnaire vague. Cela attrape les erreurs avant l'exécution.

### 2. Async/await natif

Tous les appels I/O (LLM, DB, réseau) sont async. L'agent ne bloque jamais le thread.

### 3. Mémoire modulaire

Chaque type de mémoire est indépendant. Vous pouvez utiliser `MemoryHistory` seul, ou ajouter `InMemoryStore` pour le RAG, ou activer toute la pile M6.

### 4. Harness optionnel

Le harness M1–M17 est une couche cognitive avancée. Un agent basique fonctionne sans harness. L'activation est progressive.

### 5. Swarm décentralisé

Pas de master central. Chaque agent est autonome. Le EventBus est pub/sub, pas client/serveur.

### 6. Compatibilité progressive

Les couches `async_compat`, `json_compat`, et `http_compat` permettent de migrer d'un backend à l'autre sans modifier le code métier.

---

## Anti-patterns à éviter

| Anti-pattern | Pourquoi c'est mauvais | Solution |
|---|---|---|
| Créer un `Agent` sans `ToolRegistry` | L'agent ne pourra jamais utiliser d'outils | Toujours associer un registry |
| Ignorer `toolsSchema` | Le LLM ne sait pas que des outils existent | Passer `toolsSchema` à `generate()` |
| Modifier `MemoryHistory` directement | Risque de désynchronisation | Utiliser `addMessage()` |
| Négliger M4 (Safety) | Actions dangereuses non bloquées | Activer `slStandard` minimum |
| Oublier `saveToDisk` | Perte de mémoire entre sessions | Appeler à la fin de chaque session |
| Hardcoder la clé API | Risque de fuite | Utiliser `getApiKey()` |
| Bypasser le harness | Perte des avantages cognitifs | Connecter via hooks |

---

## Évolution future

Ce manuel couvre l'état actuel de la bibliothèque (63 chapitres, 93 fichiers source). Les sections "Idées d'amélioration" dans chaque chapitre listent les évolutions possibles. Les axes principaux sont :

1. **Apprentissage automatique** : M5 avec vraie backpropagation, M16 avec entraînement sur corpus
2. **Swarm autonome** : Auto-topologie, consensus BFT, économie de tokens
3. **Multi-modal** : Vision, audio, via les providers
4. **Edge deployment** : Compilation WASM, modèles quantifiés
5. **Sécurité renforcée** : HSM, QKD, blockchain anchoring

---

*Ce chapitre est la synthèse architecturale du manuel. Pour comprendre chaque composant en profondeur, consultez les chapitres spécialisés référencés ci-dessus.*

---

*Voir aussi : Chapitre 59 (Index des modules), Chapitre 61 (Quick Reference Card), Chapitre 62 (Démarrage en 5 minutes).*

---

# Chapter 65 – Migration depuis Python et LangChain

## 🎓 Guide du débutant

Vous venez de Python/LangChain et voulez passer à Nim/nimagent ? Ce chapitre compare les deux écosystèmes.

---

## Comparaison rapide

| Aspect | Python + LangChain | Nim + nimagent |
|---|---|---|
| **Langage** | Interprété, dynamique | Compilé, statiquement typé |
| **Vitesse** | Lente (GIL) | Rapide (binaire natif) |
| **Async** | `asyncio` + GIL | `asyncdispatch` / Chronos (pas de GIL) |
| **Typage** | Duck typing | Statique avec inférence |
| **Mémoire** | GC non déterministe | ARC / ORC déterministe |
| **Déploiement** | Docker + Python + pip | Binaire unique, 0 dépendance |
| **Macros** | Limitées (décorateurs) | Puissantes (`llmTool`) |
| **Taille binaire** | ~200MB+ (interpréteur + libs) | ~5–20MB |
| **Temps de démarrage** | 1–3 secondes | 10–50 ms |

---

## Concepts équivalents

### Agent

**LangChain (Python)** :

```python
from langchain.agents import AgentExecutor, create_react_agent
from langchain_openai import ChatOpenAI
from langchain.tools import Tool

llm = ChatOpenAI(model="gpt-4")
tools = [Tool(name="calculator", func=eval, description="...")]
agent = create_react_agent(llm, tools, prompt)
executor = AgentExecutor(agent=agent, tools=tools)
result = executor.invoke({"input": "2+2"})
```

**nimagent (Nim)** :

```nim
import nimagent

let agent = initAgent(
  provider = newOpenAIProvider(apiKey = key, model = "gpt-4"),
  systemPrompt = "Tu es un assistant."
)
let registry = newToolRegistry()
registry.register(calculator)
agent.tools = registry
let result = await agent.run("2+2")
```

**Différence** : En Nim, l'agent est un objet typé (`ref object`), pas un dictionnaire. Le compilateur vérifie que `agent.tools` est bien un `ToolRegistry`.

---

### Mémoire (Conversation)

**LangChain** :

```python
from langchain.memory import ConversationBufferMemory

memory = ConversationBufferMemory()
memory.chat_memory.add_user_message("Bonjour")
memory.chat_memory.add_ai_message("Salut !")
```

**nimagent** :

```nim
let mem = newMemoryHistory("Tu es un assistant.")
mem.addMessage(Message(role: User, content: "Bonjour"))
mem.addMessage(Message(role: Assistant, content: "Salut !"))
```

**Différence** : `MemoryHistory` est la mémoire de base. Pour le RAG, utilisez `InMemoryStore` (chapitre 16).

---

### Outils

**LangChain** :

```python
from langchain.tools import tool

@tool
def calculator(expression: str) -> str:
    """Évalue une expression mathématique."""
    return str(eval(expression))
```

**nimagent** :

```nim
proc calculator*(expression: string): string {.llmTool.} =
  ## Évalue une expression mathématique
  result = $eval(expression)
```

**Différence** : La macro `llmTool` génère automatiquement le schéma JSON à la compilation. Pas besoin de maintenir un docstring séparé.

---

### Embeddings / RAG

**LangChain** :

```python
from langchain.vectorstores import Chroma
from langchain.embeddings import OpenAIEmbeddings

embeddings = OpenAIEmbeddings()
db = Chroma.from_documents(docs, embeddings)
results = db.similarity_search("requête", k=3)
```

**nimagent** :

```nim
let store = newInMemoryStore()
store.add("doc1", "Contenu", embedding = @[0.1, 0.2, ...])
let results = store.search("requête", topK = 3)
```

**Différence** : `InMemoryStore` est intégré (pas besoin de ChromaDB externe). Pour la production, remplacez par un backend persistant.

---

### Chains (chaînes de traitement)

**LangChain** :

```python
from langchain.chains import LLMChain, SimpleSequentialChain

chain = SimpleSequentialChain(chains=[chain1, chain2, chain3])
result = chain.run("input")
```

**nimagent** :

```nim
# Pas de concept "chain" explicite. Utilisez le swarm :
let bus = newEventBus()
let agent1 = newSwarmActor("extractor", bus)
let agent2 = newSwarmActor("analyzer", bus)
# Agent1 publie → Agent2 reçoit et traite
```

**Différence** : nimagent n'a pas de concept de "chain" figée. La coordination se fait via le swarm (pub/sub) ou via la mémoire partagée.

---

### Streaming

**LangChain** :

```python
for chunk in llm.stream("Bonjour"):
    print(chunk.content, end="")
```

**nimagent** :

```nim
# Streaming pas encore implémenté natif
# Workaround : diviser la requête en segments
```

**Différence** : Le streaming n'est pas encore supporté dans nimagent. C'est une limitation documentée.

---

## Pièges courants pour les développeurs Python

### 1. Indentation vs `end`

**Python** :

```python
if x > 0:
    print("positif")
```

**Nim** :

```nim
if x > 0:
  echo "positif"
# Pas de `end` pour if, mais nécessaire pour proc/types
```

### 2. Liste vs seq

**Python** :

```python
my_list = [1, 2, 3]
my_list.append(4)
```

**Nim** :

```nim
var mySeq = @[1, 2, 3]
mySeq.add(4)  # Pas "append", c'est "add"
```

### 3. Dictionnaire vs Table

**Python** :

```python
my_dict = {"key": "value"}
print(my_dict["key"])
```

**Nim** :

```nim
import std/tables
var myTable = {"key": "value"}.toTable
echo myTable["key"]
# Ou : myTable.getOrDefault("key", "default")
```

### 4. Exceptions

**Python** :

```python
try:
    risky()
except Exception as e:
    print(e)
```

**Nim** :

```nim
try:
  risky()
except CatchableError as e:
  echo e.msg
```

### 5. Async/await

**Python** :

```python
import asyncio

async def main():
    result = await fetch()

asyncio.run(main())
```

**Nim** :

```nim
proc main() {.async.} =
  let result = await fetch()

waitFor main()
```

**Attention** : En Nim, `waitFor` bloque jusqu'à la fin. `asyncCheck` pour le fire-and-forget.

---

## Équivalents des bibliothèques Python

| Python | Nim (nimagent) |
|---|---|
| `langchain.agents` | `nimagent` (Agent, ReAct) |
| `langchain.tools` | `nimagent/tools/registry` |
| `langchain.memory` | `nimagent/memory/*` |
| `langchain.vectorstores` | `nimagent/memory/vector` |
| `langchain.llms.OpenAI` | `nimagent/providers/openai_compatible` |
| `langchain.chains` | Swarm + mémoire partagée |
| `langchain.callbacks` | `nimagent/runtime/hooks` |
| `langchain.prompts` | `systemPrompt` + `MemoryHistory` |
| `openai` | `nimagent/providers/openai_compatible` |

---

## Avantages de la migration

1. **Performance** : 10–100× plus rapide selon les benchmarks
2. **Déploiement** : Un seul binaire, pas d'environnement Python à gérer
3. **Sûreté** : Le compilateur attrape les erreurs de type avant l'exécution
4. **Taille** : Binaire final ~5–20MB vs ~200MB+ avec Python
5. **Mémoire** : ARC déterministe, pas de GC aléatoire
6. **Macros** : `llmTool` génère le schéma JSON automatiquement

---

## Inconvénients de la migration

1. **Écosystème** : Moins de bibliothèques tierces que Python
2. **Streaming** : Pas encore supporté nativement
3. **Debugging** : Moins d'outils de debugging que Python
4. **Courbe d'apprentissage** : Syntaxe Nim différente (mais proche de Python)
5. **Embeddings** : Pas de modèles d'embedding intégrés (dépendance externe)

---

*Ce chapitre est un pont entre deux écosystèmes. Pour apprendre Nim de zéro, commencez par les chapitres 1–5.*

---

*Voir aussi : Chapitre 1 (Introduction à Nim), Chapitre 6 (Introduction à nimagent), Chapitre 62 (Démarrage en 5 minutes).*

---

# Chapter 66 – Déploiement et production

## 🎓 Guide du débutant

Votre agent fonctionne en local. Comment le mettre en production ?

---

## Compilation optimisée

### Flags de compilation recommandés

```bash
# Développement (compilation rapide)
nim c -o:bin/agent src/main.nim

# Production (optimisations activées)
nim c -d:release -d:danger -o:bin/agent src/main.nim
```

| Flag | Effet |
|---|---|
| `-d:release` | Optimisations du compilateur, pas de vérifications runtime |
| `-d:danger` | Supprime toutes les vérifications de sécurité (bounds checks, nil checks) — utilisez avec précaution |
| `-d:useChronos` | Utilise Chronos au lieu d'asyncdispatch |
| `-d:useJsony` | Utilise jsony au lieu de std/json |

> ⚠️ `-d:danger` accélère mais supprime les vérifications de sécurité. Testez d'abord avec `-d:release` seul.

---

## Docker

### Dockerfile minimal

```dockerfile
FROM nimlang/nim:2.0.0-alpine AS builder

WORKDIR /app
COPY . .
RUN nimble install -y
RUN nim c -d:release -o:bin/agent src/main.nim

FROM alpine:latest
RUN apk add --no-cache libssl3
COPY --from=builder /app/bin/agent /usr/local/bin/agent
EXPOSE 8080
CMD ["agent"]
```

Construire et exécuter :

```bash
docker build -t nimagent .
docker run -p 8080:8080 -e OPENAI_API_KEY=$OPENAI_API_KEY nimagent
```

---

## systemd

### Service systemd

```ini
# /etc/systemd/system/nimagent.service
[Unit]
Description=NimAgent LLM Agent
After=network.target

[Service]
Type=simple
User=nimagent
Group=nimagent
WorkingDirectory=/opt/nimagent
ExecStart=/opt/nimagent/bin/agent
Restart=always
RestartSec=5
Environment=OPENAI_API_KEY=sk-...
Environment=OLLAMA_HOST=http://localhost:11434

[Install]
WantedBy=multi-user.target
```

Activer :

```bash
sudo systemctl enable nimagent
sudo systemctl start nimagent
sudo journalctl -u nimagent -f
```

---

## Variables d'environnement

### Configuration recommandée

| Variable | Description | Exemple |
|---|---|---|
| `OPENAI_API_KEY` | Clé API OpenAI | `sk-...` |
| `ANTHROPIC_API_KEY` | Clé API Anthropic | `sk-ant-...` |
| `GEMINI_API_KEY` | Clé API Google | `...` |
| `OLLAMA_HOST` | URL du serveur Ollama | `http://localhost:11434` |
| `AGENT_MODEL` | Modèle par défaut | `llama3.2:3b` |
| `AGENT_SYSTEM_PROMPT` | Prompt système | `Tu es un assistant.` |
| `DASHBOARD_PORT` | Port du dashboard | `8080` |
| `LOG_LEVEL` | Niveau de log | `INFO` |

---

## Health checks

### Endpoint de santé

```nim
# Ajoutez à votre agent
proc healthCheck(req: Request) {.async.} =
  let status = %*{
    "status": "ok",
    "agent": "running",
    "provider": $agent.provider.model,
    "memory_size": agent.memory.messages.len,
    "uptime": epochTime() - startTime
  }
  await req.respond(Http200, $status)
```

### Docker HEALTHCHECK

```dockerfile
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD curl -f http://localhost:8080/health || exit 1
```

---

## Monitoring

### Logs structurés

```nim
import nimagent/runtime/trace

traceInfo("Cycle completed", severity = Info, metadata = %*{
  "cycle_id": cycleId,
  "latency_ms": latency,
  "tokens_used": tokens
})
```

### Métriques Prometheus

```nim
# Exportez les métriques sur /metrics
proc metricsHandler(req: Request) {.async.} =
  let output = """
# HELP agent_cycles_total Nombre total de cycles
# TYPE agent_cycles_total counter
agent_cycles_total {cycle_count}

# HELP agent_memory_size Nombre de messages en mémoire
# TYPE agent_memory_size gauge
agent_memory_size {agent.memory.messages.len}
"""
  await req.respond(Http200, output)
```

---

## Sécurité en production

### Checklist

- [ ] Clés API dans des variables d'environnement (pas dans le code)
- [ ] Dashboard protégé par authentification
- [ ] HTTPS activé (reverse proxy nginx/traefik)
- [ ] Rate limiting sur les endpoints
- [ ] Logs d'audit activés (M14)
- [ ] SafetyInvariant en mode `slStandard` minimum
- [ ] ActionValidator activé
- [ ] Fichiers sensibles interdits (M4)

### Reverse proxy nginx

```nginx
server {
    listen 443 ssl;
    server_name agent.example.com;

    ssl_certificate /etc/letsencrypt/live/agent.example.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/agent.example.com/privkey.pem;

    location / {
        proxy_pass http://localhost:8080;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
}
```

---

## Backup et persistance

### Sauvegarde automatique

```nim
# Sauvegarder la mémoire toutes les 5 minutes
proc autoSave(agent: Agent) {.async.} =
  while true:
    await sleepAsync(300_000)  # 5 minutes
    agent.memory.saveToDisk("backup.json")
    echo "[SAVE] Mémoire sauvegardée"
```

### Rotation des backups

```bash
#!/bin/bash
# backup.sh
BACKUP_DIR="/var/backups/nimagent"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
cp session.json "$BACKUP_DIR/session_$TIMESTAMP.json"
# Garder seulement les 10 derniers backups
ls -t "$BACKUP_DIR"/session_*.json | tail -n +11 | xargs rm -f
```

---

## Scaling

### Multi-instance

Pour scaler horizontalement, utilisez le swarm :

```nim
# Instance A
let agentA = newSwarmActor("agent_1", bus)

# Instance B (même bus)
let agentB = newSwarmActor("agent_2", bus)

# Les deux agents partagent le EventBus et coordonnent via messages
```

### Load balancing

```nginx
upstream nimagent_cluster {
    least_conn;
    server localhost:8080;
    server localhost:8081;
    server localhost:8082;
}

server {
    location / {
        proxy_pass http://nimagent_cluster;
    }
}
```

---

*Ce chapitre couvre le cycle de vie de l'agent après le développement : compilation, conteneurisation, service systemd, monitoring, sécurité, backup et scaling.*

---

*Voir aussi : Chapitre 38 (Dashboard), Chapitre 44 (Résilience), Chapitre 46 (Télémétrie), Chapitre 49 (M14).*

---

# Chapter 67 – Guide de test

## 🎓 Guide du débutant

Comment tester un agent ? Ce chapitre couvre les stratégies de test pour les applications basées sur nimagent.

---

## Tests unitaires

### Tester un outil

```nim
import unittest
import nimagent/tools/registry

suite "Calculator tool":
  test "add two numbers":
    let result = calculator("5 + 3")
    check result == "8"

  test "division by zero":
    expect ValueError:
      discard calculator("5 / 0")
```

Compilez avec :

```bash
nim c -r tests/test_calculator.nim
```

---

### Tester le registre

```nim
suite "Tool Registry":
  test "register and retrieve schema":
    let registry = newToolRegistry()
    registry.register(calculator)
    let schema = registry.getToolsSchema()
    check schema.len > 0
    check schema[0]["function"]["name"].getStr() == "calculator"
```

---

## Tests d'intégration

### Tester l'agent complet

```nim
import unittest
import nimagent
import asyncdispatch

suite "Agent integration":
  test "agent responds to simple prompt":
    let agent = initAgent(
      provider = newOllamaProvider(model = "llama3.2:3b"),
      systemPrompt = "Tu es un assistant concis."
    )
    let response = waitFor agent.run("Quelle est la capitale de la France ?")
    check "Paris" in response
```

> ⚠️ Les tests d'intégration appellent un vrai LLM. Ils sont lents et coûteux. Exécutez-les séparément.

---

## Tests avec mock

### Mocker le provider

```nim
type
  MockProvider = ref object of LLMProvider
    expectedResponse: string

method generate*(p: MockProvider, messages: seq[Message],
    toolsSchema: JsonNode = nil, forceJson: bool = false): Future[Message] {.async.} =
  result = Message(role: Assistant, content: p.expectedResponse)

suite "Agent with mock":
  test "agent uses tool when prompted":
    let mock = MockProvider(expectedResponse: "weather_tool_call")
    let agent = initAgent(provider = mock)
    let registry = newToolRegistry()
    registry.register(weather)
    agent.tools = registry

    let response = waitFor agent.run("Quel temps fait-il ?")
    check "tool" in response  ## L'agent a tenté d'appeler un outil
```

---

## Tests de mémoire

### Tester la persistance

```nim
suite "Memory persistence":
  test "save and load roundtrip":
    let mem = newMemoryHistory("system")
    mem.addMessage(Message(role: User, content: "Hello"))
    mem.saveToDisk("test_memory.json")

    let loaded = loadHistoryFromDisk("test_memory.json")
    check loaded.messages.len == 1
    check loaded.messages[0].content == "Hello"

  teardown:
    removeFile("test_memory.json")
```

---

## Tests de swarm

### Tester le bus d'événements

```nim
suite "EventBus":
  test "publish and subscribe":
    let bus = newEventBus()
    var received = false

    bus.subscribe("test.topic") do(msg: SwarmMessage):
      received = true

    waitFor bus.publish(SwarmMessage(topic: "test.topic", payload = %*{}))
    check received == true
```

---

## Tests du harness

### Tester les invariants de sécurité

```nim
suite "Safety invariants":
  test "blocks dangerous action":
    var safety = initSafetyInvariant(level = slStandard)
    let action = Action(
      parameters: %*{"dangerous": true}
    )
    let (ok, reason) = safety.validateAction(action, StateVariables())
    check ok == false
    check "dangerous" in reason
```

---

## Tests de charge

### Mesurer la latence

```nim
import std/[times, stats]

suite "Performance":
  test "agent responds within 5 seconds":
    let agent = initAgent(provider = newOllamaProvider())
    let t0 = epochTime()
    discard waitFor agent.run("Test")
    let t1 = epochTime()
    check (t1 - t0) < 5.0
```

---

## CI/CD

### GitHub Actions

```yaml
# .github/workflows/test.yml
name: Tests

on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - name: Setup Nim
        uses: jiro4989/setup-nim-action@v1
        with:
          nim-version: '2.0.0'
      - name: Install dependencies
        run: nimble install -y
      - name: Run unit tests
        run: nim c -r tests/test_*.nim
      - name: Run integration tests
        run: nim c -r tests/integration/test_*.nim
        env:
          OLLAMA_MODEL: llama3.2:3b
```

---

## Bonnes pratiques

1. **Séparez unitaires et intégration** : Les tests unitaires sont rapides. Les tests d'intégration appellent des LLM réels.
2. **Utilisez des mocks** : Ne dépensez pas de tokens API dans les tests unitaires.
3. **Testez la mémoire** : Vérifiez que `saveToDisk` / `loadHistoryFromDisk` préservent les données.
4. **Testez les erreurs** : Vérifiez que l'agent gère les timeouts, les réponses invalides, et les outils manquants.
5. **Testez le harness** : Vérifiez que M4 bloque bien les actions dangereuses.
6. **Couverture** : Visez 80%+ de couverture sur le code métier (outils, hooks, logique métier).

---

*Ce chapitre couvre le cycle de test complet : unitaires, intégration, mocks, mémoire, swarm, harness, performance, et CI/CD.*

---

*Voir aussi : Chapitre 41 (Testing et benchmarking), Chapitre 34 (Tracing/erreurs), Chapitre 66 (Déploiement).*

---

# Chapter 68 – Feuille de route et directions futures

## 🎓 Guide du débutant

Ce chapitre synthétise les **idées d'amélioration** mentionnées dans les 67 chapitres précédents et propose une feuille de route pour le développement futur de nimagent.

---

## Axes stratégiques

### 1. Apprentissage automatique

| Idée | Source | Priorité | Complexité |
|---|---|---|---|
| Backpropagation dans M16 | Ch. 37 | Haute | Élevée |
| Entraînement HRR sur corpus | Ch. 37 | Haute | Élevée |
| Meta-learning du learning rate (M5) | Ch. 39, 51 | Moyenne | Moyenne |
| Curriculum learning (M5) | Ch. 51 | Moyenne | Moyenne |
| Replay buffer DQN (M5) | Ch. 51 | Moyenne | Moyenne |
| Double-learning Q-learning | Ch. 51 | Basse | Moyenne |
| Habituation M4 | Ch. 51 | Basse | Faible |
| Adaptive timeout (résilience) | Ch. 44 | Moyenne | Faible |
| Apprentissage des seuils safety | Ch. 57 | Moyenne | Moyenne |

**Pilote** : M5 et M16 sont les modules les plus matures pour l'apprentissage. M5 utilise déjà TD-learning ; l'ajout de backpropagation dans M16 transformerait les Semantic Pointers en un véritable modèle neuronal.

---

### 2. Swarm autonome

| Idée | Source | Priorité | Complexité |
|---|---|---|---|
| Auto-topologie (small-world) | Ch. 32, 40 | Haute | Élevée |
| Heartbeat et détection de panne | Ch. 52 | Haute | Moyenne |
| PBFT consensus | Ch. 50 | Moyenne | Élevée |
| Réputation pondérée | Ch. 50 | Moyenne | Moyenne |
| Économie de tokens | Ch. 40, 50 | Basse | Moyenne |
| Swarm immunologique | Ch. 40 | Basse | Élevée |
| Évolution de swarm | Ch. 40 | Basse | Élevée |
| Fédération cross-organisation | Ch. 40 | Basse | Élevée |
| Multi-destination M14 | Ch. 49 | Basse | Faible |

**Pilote** : L'auto-topologie et le heartbeat sont les fondations d'un swarm robuste. Sans eux, le swarm reste un prototype.

---

### 3. Multi-modal et perception

| Idée | Source | Priorité | Complexité |
|---|---|---|---|
| Vision (images) via providers | Ch. 13, 54 | Haute | Moyenne |
| Audio (speech-to-text) | Ch. 54 | Moyenne | Élevée |
| Capteurs physiques (IoT) | Ch. 39 | Basse | Élevée |
| Embodied active inference | Ch. 39 | Basse | Élevée |

**Pilote** : Les providers OpenAI et Gemini supportent déjà la vision. Il suffit d'étendre le type `Message` pour inclure des images (base64) et de modifier les providers pour les encoder.

---

### 4. Sécurité et cryptographie

| Idée | Source | Priorité | Complexité |
|---|---|---|---|
| HSM integration (Kyber) | Ch. 48, 53 | Moyenne | Élevée |
| Zero-knowledge proofs | Ch. 48 | Basse | Très élevée |
| QKD physique | Ch. 48 | Basse | Très élevée |
| Blockchain anchoring | Ch. 48 | Basse | Élevée |
| Side-channel resistance | Ch. 53 | Basse | Très élevée |
| TLS pour swarm TCP | Ch. 52 | Haute | Moyenne |
| Hardware AES-NI | Ch. 53 | Moyenne | Faible |
| Veto collaboratif (swarm) | Ch. 57 | Basse | Moyenne |

**Pilote** : Le TLS pour le swarm TCP est critique pour la sécurité en production. C'est un ajout relativement simple (OpenSSL via `asyncnet`).

---

### 5. Performance et scaling

| Idée | Source | Priorité | Complexité |
|---|---|---|---|
| Streaming unifié | Ch. 54, 55 | Haute | Moyenne |
| Batching de requêtes | Ch. 54 | Moyenne | Moyenne |
| Connection pooling | Ch. 55 | Moyenne | Moyenne |
| Cache de réponse (local) | Ch. 54 | Moyenne | Faible |
| Compression protobuf | Ch. 46, 49 | Basse | Moyenne |
| WASM compilation | Ch. 66 | Basse | Élevée |
| Modèles quantifiés | Ch. 66 | Basse | Moyenne |
| Metrics compat layer | Ch. 58 | Basse | Faible |

**Pilote** : Le streaming est la fonctionnalité la plus demandée. Les LLM modernes supportent le streaming ; nimagent doit l'implémenter via `AsyncIterator`.

---

### 6. Observabilité

| Idée | Source | Priorité | Complexité |
|---|---|---|---|
| Graphiques temporels dashboard | Ch. 56 | Moyenne | Moyenne |
| Alertes colorées dashboard | Ch. 56 | Basse | Faible |
| Export CSV historique | Ch. 56 | Basse | Faible |
| Stream processing M14 | Ch. 49 | Basse | Élevée |
| Machine learning sur M14 | Ch. 49 | Basse | Élevée |
| Store-and-forward M9 | Ch. 46 | Basse | Moyenne |
| Multi-destination M14 | Ch. 49 | Basse | Faible |

**Pilote** : Les graphiques temporels du dashboard sont visuellement impactants et relativement simples à implémenter (SVG côté client + endpoint `/api/history`).

---

### 7. Ergonomie développeur

| Idée | Source | Priorité | Complexité |
|---|---|---|---|
| Streaming unifié | Ch. 54 | Haute | Moyenne |
| AsyncToolRegistration | Ch. 24 | Basse | Moyenne |
| MCP (Memory Control Protocol) | Ch. 22 | Basse | Élevée |
| Middleware HTTP | Ch. 55 | Basse | Moyenne |
| File compat abstrait | Ch. 58 | Basse | Moyenne |

**Pilote** : Le streaming unifié apparaît dans plusieurs axes — c'est le consensus émergent.

---

## Feuille de route proposée

### Phase 1 — Fondations (3 mois)
- [ ] Streaming unifié pour tous les providers
- [ ] Heartbeat et détection de panne swarm
- [ ] TLS pour les connexions swarm TCP
- [ ] Graphiques temporels dashboard

### Phase 2 — Cognition (6 mois)
- [ ] Backpropagation dans M16 (Semantic Pointers)
- [ ] Auto-topologie small-world swarm
- [ ] Vision multi-modale (images via providers)
- [ ] HSM integration pour Kyber

### Phase 3 — Maturation (12 mois)
- [ ] Entraînement HRR sur corpus
- [ ] PBFT consensus swarm
- [ ] QKD / ZKP exploration
- [ ] WASM compilation edge

---

## Comment contribuer

Les idées marquées "Basse" priorité sont des **contributions ouvertes** idéales pour les nouveaux contributeurs. Celles marquées "Haute" priorité sont pilotées par les mainteneurs.

Pour proposer une fonctionnalité :
1. Ouvrez une issue décrivant l'idée
2. Référencez le chapitre correspondant de ce manuel
3. Discutez de l'approche avec les mainteneurs
4. Soumettez une pull request

---

*Ce chapitre synthétise les 68 chapitres précédents en une feuille de route actionnable. Chaque idée est tracée jusqu'à son chapitre d'origine pour le contexte technique.*

---

*Voir aussi : Chapitre 59 (Index des modules), Chapitre 64 (Vue architecturale), Chapitre 67 (Guide de test).*

---

