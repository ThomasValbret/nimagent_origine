---
id: m6-memory-hierarchy
type: concept
last_updated: "2026-05-13"
---
# Hiérarchie Mémoire M6

> Architecture multi-niveaux inspirée de la neuropsychologie.

## Niveaux
| Niveau | Module | Capacité | Persistance | Analogie |
|--------|--------|----------|-------------|----------|
| M6a | `memory/working.nim` | 7±2 slots | Volatile | Scratchpad |
| M6b | `memory/episodic.nim` | ~1000 épisodes | JSON | Journal |
| M6c | `memory/semantic.nim` | Graphe illimité | JSON | Encyclopédie |
| M6d | `memory/procedural.nim` | Routines | JSON | Habiletés |
| M6e | `memory/prospective.nim` | Intentions | JSON | Todo list |

## Binding M16
Chaque entrée peut être encodée en vecteur sémantique (M16 SPA) pour:
- Recherche par similarité
- Association structurelle (who⊛what⊛where)
- Consolidation cross-level

## Letta (MemGPT-like)
Architecture alternative où l'agent gère lui-même sa mémoire via outils:
- `core_memory_append` — édition du prompt système
- `archival_memory_insert` — stockage vectoriel
- `archival_memory_search` — recherche sémantique

*Concept page auto-générée.*
