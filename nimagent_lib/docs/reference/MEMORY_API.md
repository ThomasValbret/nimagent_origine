# MEMORY_API — Référence de l'API Mémoire

> **Source** : `src/memory/personal_memory_store.nim`, `src/memory/memory_candidate.nim`
> **Exemple** : `examples/ex02_personal_memory.nim`
> **Contrat** : Gestion de la mémoire persistante locale et filtrage de sensibilité.

---

## Vue d'ensemble

L'API `Memory` permet de structurer et de persister les connaissances apprises par l'agent au cours de ses interactions (les préférences de l'utilisateur, les faits de projet ou les choix techniques). 

Pour des raisons de sécurité, cette mémoire est filtrée par une barrière de sensibilité (`MemoryWriteGate`) qui bloque systématiquement la persistance d'informations identifiées comme des secrets (mots de passe, clés d'API).

---

## Types

### `MemoryCandidateKind`
Catégorie sémantique de l'information à mémoriser.
```nim
type MemoryCandidateKind* = enum
  mckPreference,
  mckHabit,
  mckProjectFact,
  mckTechnicalDecision,
  mckEpisodic,
  mckUserInstruction,
  mckSensitive,
  mckSecret,        ## Secrets (clés d'API, tokens) — BLOQUÉ en persistance
  mckUnknown
```

### `MemoryScope`
Portée d'accessibilité de la mémoire.
```nim
type MemoryScope* = enum
  msSession,        ## Valable uniquement pour la session en cours
  msPersonal,       ## Préférence personnelle de l'utilisateur
  msProject,        ## Propre au dépôt ou projet
  msTechnical,      ## Choix technique réutilisable
  msFamilyOrShared,
  msGlobal
```

### `MemoryCandidate`
Représentation intermédiaire d'un fait candidat à la persistance.
```nim
type MemoryCandidate* = object
  kind*: MemoryCandidateKind
  scope*: MemoryScope
  content*: string
  sourcePrompt*: string
  confidence*: float
  sensitivity*: int
  expiryHint*: string
  rationale*: string
  tags*: seq[string]
```

### `PersonalMemoryRecord`
Structure stockée physiquement sur disque dans le fichier de mémoire de l'agent.
```nim
type PersonalMemoryRecord* = object
  id*: string
  kind*: MemoryCandidateKind
  scope*: MemoryScope
  content*: string
  sourcePrompt*: string
  confidence*: float
  createdAt*: DateTime
  updatedAt*: DateTime
  tags*: seq[string]
  sensitive*: bool
```

---

## Procédures

### `loadPersonalMemoryStore`
Charge le magasin de mémoire à partir d'un fichier JSON local. Si le fichier n'existe pas, retourne un magasin vide.
```nim
proc loadPersonalMemoryStore*(path: string): PersonalMemoryStore
```

### `addPersonalMemory`
Ajoute un enregistrement au magasin et déclenche immédiatement sa persistance sur disque.
```nim
proc addPersonalMemory*(store: PersonalMemoryStore, record: PersonalMemoryRecord): string
```
*Exceptions* : Lève une `ValueError` si `record.kind` vaut `mckSecret`. La persistance de secrets est strictement interdite.

### `searchPersonalMemory`
Recherche par mots-clés les enregistrements correspondants à la requête, filtrés facultativement par portée.
```nim
proc searchPersonalMemory*(
  store: PersonalMemoryStore, 
  query: string, 
  scope: Option[MemoryScope] = none(MemoryScope), 
  maxResults = 5
): seq[PersonalMemoryRecord]
```

---

## Invariants de Sécurité

1. **Aucun Secret Persistant** : L'API interdit formellement d'enregistrer des secrets (`mckSecret`).
2. **Encapsulation par Agent** : Par défaut, lors de la création d'un agent avec `newAgent(name, provider, autoSave = true)`, le fichier de mémoire persisté est lié au nom de l'agent (`<Name>_memory.json`).

---

## APIs rugueuses identifiées — Passe 112

- La recherche dans `searchPersonalMemory` est une recherche de sous-chaînes de caractères basique. Une recherche par distance de Levenshtein ou par plongements vectoriels (embeddings) avec fallback propre serait plus robuste.
- La gestion des dates utilise `DateTime` de la bibliothèque standard, qui lève des exceptions silencieusement ignorées en cas d'erreur de parsing dans le JSON.
- `PersonalMemoryRecord` et `MemoryCandidate` possèdent des structures redondantes mais non unifiées (ce qui complique le passage de l'un à l'autre dans le code de l'agent).
