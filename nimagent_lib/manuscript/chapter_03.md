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
