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
