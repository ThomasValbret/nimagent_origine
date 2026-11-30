---
id: memory
type: entity
last_updated: "2026-05-14"
---
# memory

> **Summary**: Hiérarchie mémoire M6 (basic, vector, episodic, semantic, working, procedural, prospective) + Letta auto-édition + orchestrateur M6. Sliding window avec orphan prevention (Phase 2).

## Location
- `src/memory/basic_memory.nim` — historique sliding window, persistance JSON
- `src/memory/vector.nim` — vector store in-memory (cosine similarity)
- `src/memory/episodic.nim` — mémoire épisodique
- `src/memory/semantic.nim` — graphe de concepts
- `src/memory/working.nim` — slots attentionnels
- `src/memory/procedural.nim` — apprentissage de routines
- `src/memory/prospective.nim` — intentions futures
- `src/memory/letta.nim` — auto-édition mémoire (MemGPT-like)
- `src/memory/m6_memory.nim` — orchestrateur multi-mémoires

---

## Théorie : Sliding Window vs Vector Store

| Aspect | Sliding Window (`basic_memory`) | Vector Store (`vector`) |
|--------|--------------------------------|------------------------|
| **Granularité** | Messages entiers | Fragments sémantiques |
| **Accès** | Séquentiel (index) | Similarité cosinus |
| **Capacité** | ~50-100 messages | Milliers de documents |
| **Persistance** | JSON fichier | JSON fichier |
| **RAG** | ❌ Non | ✅ Oui |
| **Coût** | Faible (array) | Moyen (calcul cosinus) |

**Règle** : `basic_memory` pour la conversation active. `vector` pour la base de connaissances à long terme. `letta` pour que l'agent gère sa propre mémoire.

---

## M6 — Hiérarchie mémoire

```
┌─────────────────────────────────────────┐
│  WORKING MEMORY (slots attentionnels)   │ ← Court terme, 7±2 items
├─────────────────────────────────────────┤
│  EPISODIC (expériences passées)          │ ← "J'ai fait X le Y"
├─────────────────────────────────────────┤
│  SEMANTIC (graphe de concepts)           │ ← "Un chien est un mammifère"
├─────────────────────────────────────────┤
│  PROCEDURAL (routines apprises)          │ ← "Pour compiler : nim c -r"
├─────────────────────────────────────────┤
│  PROSPECTIVE (intentions futures)        │ ← "Je dois rappeler X à Y"
├─────────────────────────────────────────┤
│  VECTOR (RAG sémantique)                 │ ← Recherche par similarité
└─────────────────────────────────────────┘
```

Seuls `basic_memory` (sliding window) et `vector` (in-memory) sont **stables**. Les autres sont Alpha.

---

## basic_memory.nim — Sliding Window

### buildContext avec RAG
```nim
let mem = newMemoryHistory("Tu es un expert DevOps.")
mem.addMessage(Message(role: User, content: "Comment scaler Redis?"))

# Injection de contexte RAG (documents trouvés par vector search)
let rag = "Redis Cluster utilise le hash slot partitioning..."
let ctx = mem.buildContext(rag)
# ctx[0] = System prompt + RAG
# ctx[1..] = historique messages
```

### saveToDisk / loadHistoryFromDisk
```nim
mem.saveToDisk("session.json")
# → JSON avec systemPrompt, maxTokensOrMessages, messages, toolCalls, images

let loaded = loadHistoryFromDisk("session.json")
# → Restauration complète incluant les images base64 et les toolCalls
```

### Orphan Prevention (Phase 2)

**Problème** : quand la fenêtre glissante supprime un vieux message, si c'était un `Assistant` avec `toolCalls`, les `Tool` suivants deviennent orphelins (résultats sans appel parent). Le LLM rejette ces messages orphelins.

**Solution** (deux phases) :
1. **Sliding** : quand un `Assistant`+`toolCalls` est supprimé, tous les `Tool` suivants sont supprimés aussi
2. **Safety sweep** : parcours final qui supprime tout `Tool` sans `Assistant` parent

```
Before sliding (max 5):
  [User "Hi"] [Assistant(toolCalls)] [Tool] [Tool] [User "Thanks"]
  ─────────────────────────────────────────────────────────────
  ↑ supprimé en bloc ↑

After sliding:
  [Assistant(toolCalls)] [Tool] [Tool] [User "Thanks"]
  # Les 3 outils orphelins ont été supprimés
```

---

## Letta — Auto-édition mémoire

L'agent gère sa propre mémoire via des outils spéciaux :

```nim
let agent = newAgent("LettaBot", provider)
agent.enableLetta("archives.json")  # active l'auto-édition
```

Outils injectés automatiquement :
- `core_memory_append` — ajoute un fait au prompt système
- `archival_memory_insert` — sauvegarde un document dans le vector store
- `archival_memory_search` — recherche sémantique dans les archives

**Exemple** : l'agent apprend que l'utilisateur aime le café → `core_memory_append("L'utilisateur aime le café noir")` → le prompt système est mis à jour.

---

## Évolution
- ✅ Orphan prevention sliding window (Phase 2, 2026-05-14)
- 🟡 Vector store : in-memory uniquement, pas de Chroma/Qdrant
- 🟡 Episodic, semantic, working, procedural, prospective : Alpha
- 🟡 Letta : auto-édition fonctionnelle mais sans consolidation automatique

---
*Last updated: 2026-05-14*
