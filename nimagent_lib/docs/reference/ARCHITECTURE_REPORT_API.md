# ARCHITECTURE_REPORT_API — Référence de l'API Architecture Report

> **Source** : `src/assistant/project_architecture_report.nim`
> **Exemple** : `examples/ex05_architecture_report.nim`
> **Contrat** : API de diagnostic et de documentation automatique.

---

## Vue d'ensemble

L'API de rapport d'architecture analyse le contenu d'un workspace projet (fichiers autorisés uniquement), résout la fraîcheur des vues de contexte (squelettes, symboles, arborescence) et génère un rapport structuré au format Markdown. 

Cette opération est **strictement read-only** et asynchrone.

---

## Types

### `ArchitectureReportResult`

Structure de retour de la génération de rapport.

```nim
type
  ArchitectureReportResult* = object
    generated*: bool            ## true si le rapport a été généré avec succès
    reportId*: string           ## Identifiant unique du rapport (ex: "rep_<timestamp>")
    format*: string             ## Format du rapport (toujours "markdown")
    targetPaths*: seq[string]   ## Liste des chemins relatifs analysés
    readOnly*: bool             ## Toujours true
    patchPipelineArmed*: bool    ## Toujours false (pas de modifications sur cette API)
    promotionAttempted*: bool    ## Toujours false
    warnings*: seq[string]      ## Avertissements (ex : vues obsolètes ou chemins exclus)
    profilesUsed*: seq[string]   ## Profils Swarm invoqués lors de la génération
    contextViewsUsed*: seq[string] ## Liste des vues consommées (ex : "main.nim_symbols")
    markdownContent*: string    ## Le rapport au format Markdown
```

---

## Procédures

### `generateArchitectureReport`

Génère de manière asynchrone le rapport d'architecture à partir du workspace et des dépendances d'exécution.

```nim
proc generateArchitectureReport*(
  workspace: ProjectWorkspace,
  deps: AssistantExecutionDeps
): Future[ArchitectureReportResult] {.async.}
```

**Paramètres** :
- `workspace` : `ProjectWorkspace` initialisé. Les fichiers inclus doivent être résolus.
- `deps` : `AssistantExecutionDeps` contenant le `LLMProvider` et d'autres dépendances d'infrastructure.

**Invariants & Règles** :
- **LLM Requis** : `deps.provider` est obligatoire. Si `deps.provider` est absent (`isNone`), la procédure retourne un rapport mocké ou générique sans véritable analyse sémantique.
- **Respect de la Policy** : Seuls les fichiers du workspace marqués comme `allowed` (selon la `ProjectWorkspacePolicy`) sont scannés. Les fichiers exclus ou ignorés (secrets, `.git`, cache) ne font jamais l'objet d'une extraction de squelette ou de symboles.
- **Génération des Vues** : Utilise le cache `ProjectContextCache` pour récupérer ou rafraîchir les vues de type `"tree"`, `"skeleton"`, et `"symbols"` de chaque fichier autorisé. Des avertissements sont ajoutés si des vues obsolètes sont détectées.
- **Champs exclus** : Aucun chemin absolu (`filePath`) ou contenu confidentiel censuré n'apparaît dans `markdownContent`.

**Usage validé** (ex05) :

```nim
let report = await generateArchitectureReport(workspace, deps)
echo report.markdownContent
```

---

## APIs rugueuses identifiées — Passe 112

- L'objet `AssistantExecutionDeps` est volumineux et contient de nombreux champs optionnels liés à la sécurité interne. Rendre sa construction plus modulaire ou passer uniquement `provider` et `workspaceRoot` simplifierait l'appel.
- `generateArchitectureReport` est asynchrone (`Future`) mais bloque sur certaines opérations synchrones d'I/O (lecture de fichiers et construction des squelettes) avant de faire l'appel LLM asynchrone.
