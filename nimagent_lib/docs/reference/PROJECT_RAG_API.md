# PROJECT_RAG_API — Référence de l'API RAG (Retrieval-Augmented Generation)

> **Source** : `src/assistant/project_rag_index.nim`
> **Exemple** : `examples/ex04_project_rag_search.nim`
> **Contrat** : API stable documentée à partir des exemples compilants.

---

## Avertissement de sémantique fondamental

> **RAG = hint. RAG ≠ preuve.**

Tous les résultats RAG portent `nonCanonical: true` de façon invariante. Le RAG est un outil heuristique de navigation, pas une source de vérité sur l'état du code. Une recherche RAG ne remplace pas la lecture directe d'un fichier source.

---

## Types

### `ProjectRagChunkKind`

```nim
type ProjectRagChunkKind* = enum
  prcDoc,           ## Fichier de documentation
  prcCodeSkeleton,  ## Squelette de code (.nim hors tests)
  prcSymbol,        ## Symbole extrait
  prcComment,       ## Commentaire
  prcTest,          ## Fichier de test
  prcUnknown        ## Type non déterminé
```

### `ProjectRagChunk`

Unité interne d'indexation. **Non exposée directement dans les résultats de recherche.**

```nim
type ProjectRagChunk* = object
  id*: string
  projectId*: string
  relativePath*: string     ## Chemin relatif à la racine du projet
  kind*: ProjectRagChunkKind
  contentPreview*: string   ## Extrait des 10 premières lignes du fichier
  sourceHash*: string       ## Timestamp mtime au moment de l'indexation
  lineStart*: int           ## Ligne de début (1-indexé)
  lineEnd*: int             ## Ligne de fin
  nonCanonical*: bool       ## Toujours true
  stale*: bool              ## true si le fichier a changé depuis l'indexation
```

### `ProjectRagSearchResult`

Objet retourné par `searchRagIndex`. **Champs réels à utiliser dans le code.**

```nim
type ProjectRagSearchResult* = object
  chunkId*: string              ## Identifiant interne du chunk
  relativePath*: string         ## ← Chemin relatif à rootPath. JAMAIS filePath.
  score*: float                 ## Score de correspondance (0.0–1.0)
  kind*: ProjectRagChunkKind
  preview*: string              ## ← Extrait textuel. JAMAIS snippet.
  stale*: bool                  ## true si le fichier source a changé
  nonCanonical*: bool           ## Toujours true
```

> **Attention** : les champs s'appellent `relativePath` et `preview`. `filePath` et `snippet` n'existent pas sur `ProjectRagSearchResult`.

### `ProjectRagIndex`

```nim
type ProjectRagIndex* = object
  projectId*: string
  chunks*: seq[ProjectRagChunk]
  builtAt*: float           ## Epoch timestamp de construction
  status*: string           ## "idle" | "building" | "ready"
```

---

## Procédures

### `buildRagIndex`

```nim
proc buildRagIndex*(workspace: ProjectWorkspace): ProjectRagIndex
```

**Paramètres** :
- `workspace` : workspace initialisé par `initProjectWorkspace`. Les fichiers doivent être présents dans `workspace.files`.

**Comportement** :
- Filtre les fichiers via `isIndexable` (exclut `.env`, `.key`, `.pem`, `.db`, `.git`, `nimcache`, `build`, `dist`, `archives`).
- Indexe les 10 premières lignes de chaque fichier éligible comme `contentPreview`.
- Tous les chunks sont créés avec `nonCanonical: true`.
- Retourne un index avec `status = "ready"` à la fin.

**Usage confirmé** (ex04) :

```nim
var ragStore = buildRagIndex(workspace)
```

> `buildRagIndex` est synchrone. Pour les grands projets, l'opération peut être longue.

### `searchRagIndex`

```nim
proc searchRagIndex*(index: var ProjectRagIndex, workspace: ProjectWorkspace, query: string): seq[ProjectRagSearchResult]
```

**Paramètres** :
- `index` : **var** — la fraîcheur des chunks est mise à jour pendant la recherche.
- `workspace` : utilisé pour vérifier la fraîcheur des fichiers (`workspace.rootPath`).
- `query` : requête textuelle libre. Tokenisée par espace, correspondance sur les mots > 2 caractères.

**Comportement** :
- Met à jour `chunk.stale` pour chaque chunk via comparaison du mtime courant vs `sourceHash`.
- Retourne les résultats dont au moins un mot de la requête correspond au `relativePath` ou au `contentPreview`.
- Le `score` est toujours `0.8` (heuristique fixe, non sémantique).

**Usage confirmé** (ex04) :

```nim
let results = searchRagIndex(ragStore, workspace, "Swarm orchestration")
for res in results:
  echo res.relativePath   # ← correct
  echo res.preview        # ← correct
  # res.filePath          # ← n'existe pas
  # res.snippet           # ← n'existe pas
```

### `initProjectRagIndex`

```nim
proc initProjectRagIndex*(projectId: string): ProjectRagIndex
```

Crée un index vide (status: "idle"). Utilisé en interne par `buildRagIndex`. Rarement appelé directement.

### `isIndexable`

```nim
proc isIndexable*(policy: ProjectWorkspacePolicy, relativePath: string): bool
```

Filtre de pré-indexation. Retourne `false` si le chemin pointe vers un secret (`.env`, `.key`, `.pem`), une base de données (`.db`, `.sqlite`) ou un dossier système (`.git`, `nimcache`, `build`, `dist`, `archives`).

---

## Invariants

| Invariant | Valeur |
|-----------|--------|
| `nonCanonical` sur tout résultat | `true` (invariant permanent) |
| RAG est | un **hint de navigation**, pas une preuve |
| Champ de chemin dans le résultat | `relativePath` |
| Champ d'extrait dans le résultat | `preview` |
| Score heuristique | `0.8` (valeur fixe, non pondérée sémantiquement) |
| `stale` | mis à jour à chaque appel à `searchRagIndex` |
| Contenu indexé | 10 premières lignes maximum |

---

## APIs rugueuses identifiées — Passe 112

- `index` est passé en `var` à `searchRagIndex` pour mettre à jour la fraîcheur : effet de bord non documenté.
- Le `score` fixe à `0.8` donne l'impression d'une mesure sémantique fiable : nommer ce champ `matchRank: int` ou `heuristicScore` serait plus honnête.
- La construction d'un index vide (`initProjectRagIndex`) est distincte de la construction réelle (`buildRagIndex`) : la terminologie est confuse.
