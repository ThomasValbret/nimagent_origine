# PUBLIC_API_CANDIDATES — Candidats de l'API Publique & Liste des Points Durs

Ce document répertorie les symboles (types, procédures) de NimAgent identifiés comme candidats officiels à la future surface d'API publique stable, ainsi qu'une analyse des points de friction majeurs ("points durs") identifiés lors de la Passe 111 à résoudre dans la Passe 112.

---

## Candidats à l'API Publique Stable

Les modules et procédures suivants ont démontré leur stabilité lors du développement des exemples de code :

### 1. Initialisation de l'Agent & Chat (src/nimagent)
- `newAgent(name: string, provider: LLMProvider, autoSave = false, memoryFile = ""): Agent`
- `chat(agent: Agent, prompt: string): Future[string]`

### 2. Workspace (src/assistant/project_workspace)
- `initProjectWorkspace(sessionId: string, rootPath: string): ProjectWorkspace`
- `ProjectWorkspace` (types et champs : `id`, `sessionId`, `rootPath`, `files`)
- `ProjectWorkspacePolicy` (validation de chemin : `isPathInsideProject`, `isProjectFileAllowed`)

### 3. RAG Index (src/assistant/project_rag_index)
- `buildRagIndex(workspace: ProjectWorkspace): ProjectRagIndex`
- `searchRagIndex(index: var ProjectRagIndex, workspace: ProjectWorkspace, query: string): seq[ProjectRagSearchResult]`
- `ProjectRagSearchResult` (champs : `relativePath`, `score`, `preview`, `stale`, `nonCanonical`)

### 4. Sandbox correctifs (src/contextual_safety_runtime/patch/)
- `initSandbox(workspacePath: string, id: string = ""): PatchSandbox`
- `applyPatchToSandbox(proposal: PatchProposal, review: PatchReviewResult, sandbox: PatchSandbox): SandboxPatchApplyResult`
- `destroySandbox(sandbox: var PatchSandbox)`
- `PatchHunk`, `PatchProposal`

---

## Analyse des Points Durs (Rugosités à simplifier en Passe 112)

Le fait d'avoir dû corriger plusieurs exemples au cours des passes précédentes et d'avoir documenté les contrats réels montre que plusieurs composants ont des interfaces trop rugueuses pour être exposées en l'état à des développeurs tiers.

Voici la liste des chantiers de simplification planifiés pour la **Passe 112** :

### Point Dur A : Initialisation vs Scan du Workspace
- **Rugosité** : `initProjectWorkspace` initialise l'objet à l'état `pwsNeedsScan` mais ne déclenche pas le scan physique des fichiers. Le développeur doit appeler une routine interne de scan pour remplir `workspace.files`.
- **Simplification proposée (Passe 112)** : Créer une fonction de façade simple `attachProjectWorkspace(sessionId, rootPath): ProjectWorkspace` qui effectue le scan de manière transparente et synchrone (ou asynchrone).

### Point Dur B : Couplage de `AssistantExecutionDeps`
- **Rugosité** : Pour générer un rapport d'architecture (`generateArchitectureReport`) ou exécuter des tâches en arrière-plan, il faut passer un objet `AssistantExecutionDeps` volumineux, contenant de nombreux champs optionnels internes au démon.
- **Simplification proposée (Passe 112)** : Remplacer cet objet par un ensemble de paramètres nommés plus simples (ex: `provider: LLMProvider`, `rootPath: string`).

### Point Dur C : Effet de bord dans la recherche RAG
- **Rugosité** : La procédure `searchRagIndex` prend l'index RAG en paramètre modifiable (`var index`) pour mettre à jour en interne l'état d'obsolescence (`stale`) des fichiers. C'est un effet de bord inattendu pour une simple fonction de recherche.
- **Simplification proposée (Passe 112)** : Rendre `searchRagIndex` pure (`const index` ou sans modification sur l'index) et déléguer la mise à jour à une méthode séparée `refreshRagIndex`.

### Point Dur D : Incohérences des Types de Hashes
- **Rugosité** : Le type `ContentHash` (contenant un objet `value: string`) est utilisé dans la sandbox et la promotion de correctifs, tandis que `ProjectFileRef` dans le workspace utilise une simple `string` pour `contentHash`.
- **Simplification proposée (Passe 112)** : Unifier l'utilisation du type `ContentHash` sur l'ensemble de la base de code pour éviter les conversions et transtypages manuels.

### Point Dur E : Gestion manuelle du cycle de vie de la Sandbox
- **Rugosité** : Le développeur doit manuellement penser à appeler `destroySandbox(sandbox)` dans un bloc `try ... finally` pour éviter de laisser traîner des fichiers temporaires dans `/tmp`.
- **Simplification proposée (Passe 112)** : Implémenter un modèle structuré `withSandbox(workspacePath) do (sandbox): ...` qui gère automatiquement la destruction en cas d'erreur ou d'interruption.
