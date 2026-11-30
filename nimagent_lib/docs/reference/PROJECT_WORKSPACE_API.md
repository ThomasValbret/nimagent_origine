# PROJECT_WORKSPACE_API — Référence de l'API ProjectWorkspace

> **Source** : `src/assistant/project_workspace.nim`, `src/assistant/project_workspace_policy.nim`
> **Exemple** : `examples/ex03_project_attach_readonly.nim`
> **Contrat** : API stable documentée à partir des exemples ex01-ex09 compilants.

---

## Vue d'ensemble

`ProjectWorkspace` représente un espace de travail projet borné, attaché à une session. Il est **read-only par défaut** : aucune opération de modification de fichier n'est disponible sur cet objet. Il centralise la liste des fichiers scannés, les chemins ignorés et un cache de contexte.

---

## Types

### `ProjectFileKind`

```nim
type ProjectFileKind* = enum
  pfkCode,      ## Fichier de code source
  pfkDoc,       ## Documentation
  pfkConfig,    ## Configuration
  pfkTest,      ## Test
  pfkBuild,     ## Build artifact
  pfkUnknown    ## Type non déterminé
```

### `ProjectFileRef`

Représente un fichier individuel dans le workspace.

```nim
type ProjectFileRef* = object
  relativePath*: string     ## ← Toujours relatif à rootPath. JAMAIS filePath.
  kind*: ProjectFileKind
  sizeBytes*: int
  contentHash*: string      ## Hash SHA-1 du contenu au moment du scan
  allowed*: bool            ## false si exclu par la policy
  ignoredReason*: string    ## Raison d'exclusion si !allowed
```

> **Invariant** : `relativePath` est le seul champ de chemin exposé. `filePath` n'existe pas sur `ProjectFileRef`.

### `ProjectWorkspaceStatus`

```nim
type ProjectWorkspaceStatus* = enum
  pwsReady,       ## Workspace scanné et opérationnel
  pwsInvalid,     ## Chemin invalide
  pwsDenied,      ## Accès refusé
  pwsTooLarge,    ## Dépassement de taille
  pwsNeedsScan    ## Non encore scanné (état initial)
```

### `ProjectWorkspace`

```nim
type ProjectWorkspace* = object
  id*: string               ## Identifiant unique généré : "pw_<unix_timestamp>"
  sessionId*: string        ## ← Obligatoire. Lié à la session courante.
  rootPath*: string         ## Chemin absolu borné à la racine du projet
  status*: ProjectWorkspaceStatus
  files*: seq[ProjectFileRef]
  ignoredPaths*: seq[string]
  warnings*: seq[string]
  createdAt*: string
  updatedAt*: string
  contextCache*: ProjectContextCache
```

---

## Procédures

### `initProjectWorkspace`

```nim
proc initProjectWorkspace*(sessionId: string, rootPath: string): ProjectWorkspace
```

**Paramètres** :
- `sessionId` : **obligatoire**. Identifiant de session transmis tel quel dans `workspace.sessionId`. Ne peut pas être vide de façon significative (aucune validation implicite).
- `rootPath` : chemin absolu ou relatif vers la racine du projet. Sera stocké tel quel dans `workspace.rootPath`. Borné par `ProjectWorkspacePolicy`.

**Comportement** :
- Retourne un `ProjectWorkspace` avec `status = pwsNeedsScan`.
- `files` et `ignoredPaths` sont initialement vides : le scan n'est pas effectué dans `initProjectWorkspace`.
- L'`id` est généré automatiquement : `"pw_" & $getTime().toUnix()`.

**Usage confirmé** (ex03, ex04, ex05) :

```nim
let workspace = initProjectWorkspace("demo_session", getCurrentDir())
```

> **Attention** : le scan réel des fichiers n'est pas déclenché par `initProjectWorkspace`. Si `workspace.files` est nécessaire, une passe de scan doit être exécutée séparément.

---

## `ProjectWorkspacePolicy`

> **Source** : `src/assistant/project_workspace_policy.nim`

La policy est construite directement à partir d'un workspace existant :

```nim
let policy = ProjectWorkspacePolicy(workspace: workspace)
```

Il n'existe pas de constructeur dédié `initPolicy(...)`.

### Types de décision

```nim
type ProjectPathDecisionKind* = enum
  ppdAllow,
  ppdDenyOutsideRoot,
  ppdDenyIgnored,
  ppdDenyUnknownFile,
  ppdDenyForbiddenPath

type ProjectPathDecision* = object
  kind*: ProjectPathDecisionKind
  reason*: string
```

### Procédures de validation

```nim
## Vérifie qu'un chemin est à l'intérieur de la racine du projet
proc isPathInsideProject*(policy: ProjectWorkspacePolicy, path: string): bool

## Vérifie qu'un fichier est listé dans workspace.files et marqué allowed
proc isProjectFileAllowed*(policy: ProjectWorkspacePolicy, path: string): bool

## Retourne une décision structurée sur l'accès à un chemin
proc validateProjectToolPath*(policy: ProjectWorkspacePolicy, path: string): ProjectPathDecision
```

---

## Invariants

| Invariant | Valeur |
|-----------|--------|
| Champ de chemin exposé dans `ProjectFileRef` | `relativePath` (jamais `filePath`) |
| État initial après `initProjectWorkspace` | `pwsNeedsScan` |
| Scan déclenché par | passe séparée post-init |
| Policy par défaut | read-only |
| Escape de la racine | rejeté par `isPathInsideProject` |

---

## APIs rugueuses identifiées — Passe 112

- `initProjectWorkspace` ne scanne pas les fichiers : le nom suggère une initialisation complète. Une façade `attachProject(sessionId, rootPath)` qui scan immédiatement serait plus naturelle.
- La construction de `ProjectWorkspacePolicy` par `ProjectWorkspacePolicy(workspace: workspace)` est un object literal, pas un constructeur nommé — difficile à documenter et à étendre.
- `contentHash` dans `ProjectFileRef` est un `string` (pas un `ContentHash`) : inconsistance avec le type `ContentHash` utilisé dans `promotion_plan.nim`.
