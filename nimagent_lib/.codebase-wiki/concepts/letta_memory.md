---
id: letta_memory
type: concept
last_updated: "2026-05-13"
---
# Letta (Auto-édition mémoire)

> Architecture MemGPT-like. L'agent gère lui-même sa mémoire via des outils spéciaux, plutôt que via un système externe.

## Architecture à 3 niveaux
| Niveau | Module Nim | Rôle | Capacité |
|--------|-----------|------|----------|
| Core | `memory/letta.nim` (core) | Prompt système + historique récent (~4K tokens) | Éditable par l'agent |
| Archival | `memory/vector.nim` + Letta | Mémoire vectorielle long terme | Recherche sémantique |
| LLM | `memory/letta.nim` (llm) | Synthèse statistique de la mémoire | Récapitulatif succinct |

## Outils d'auto-édition
`enableLetta(agent)` injecte 4 outils dans le `ToolRegistry`:
- `core_memory_append` — ajoute du texte au prompt système
- `core_memory_replace` — remplace une sous-chaîne du prompt système
- `archival_memory_insert` — stocke un document dans le vector store
- `archival_memory_search` — recherche sémantique dans l'archival

## Logique
1. L'agent perçoit un besoin de mémoriser (`"Je dois me souvenir que l'utilisateur aime le café"`)
2. Le LLM appelle `archival_memory_insert(content="User likes coffee")`
3. L'agent peut ensuite chercher: `archival_memory_search(query="user preferences")`
4. Le résultat est injecté dans le contexte via `getRAGContext()` avant l'inférence

## Compatibilité
- `enableLetta()` remplace `agent.memory` par un `LettaMemory` tout en conservant l'historique existant
- Fonctionne avec `enableSwarm` et `enableHarness` (ordre d'activation à respecter)

## Limites
- L'auto-édition dépend entièrement du LLM: il doit reconnaître qu'il a besoin de mémoriser
- Pas de stratégie de compaction du core (risque de dépasser la fenêtre de contexte)
- Le vector store est uniquement InMemory (pas de persistance cross-redémarrage pour l'archival)

*Concept page créée.*
