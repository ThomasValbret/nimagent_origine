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
