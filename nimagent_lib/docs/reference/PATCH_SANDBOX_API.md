# PATCH_SANDBOX_API — Référence de l'API Patch & Sandbox

> **Source** : `src/contextual_safety_runtime/patch/` (modules `patch_sandbox.nim`, `patch_types.nim`, `sandbox_patch_apply.nim`, `promotion_plan.nim`)
> **Exemple** : `examples/ex06_debug_dryrun_sandbox.nim`
> **Contrat** : Isolation stricte des modifications de code avant promotion.

---

## Vue d'ensemble

L'API de Sandbox permet d'appliquer des correctifs de code (patches) proposés par un agent autonome dans un espace de travail temporaire, isolé du code source réel. Cela permet de compiler et de tester les modifications sans impacter le dépôt. 

> **Invariant crucial** : L'application d'un correctif en Sandbox ne constitue **pas** une promotion sur le dépôt réel. La promotion exige la validation d'un `PromotionPlan` (via `ApprovalCheckpoint` et `FinalPromotionGate`).

---

## Types

### `PatchHunk`
Représente une modification unitaire (un bloc) sur un fichier cible.
```nim
type PatchHunk* = object
  targetPath*: string       ## Chemin relatif du fichier cible (jamais absolu)
  oldStart*: int            ## Ligne de début (1-indexée) dans le fichier original
  oldEnd*: int              ## Ligne de fin dans le fichier original
  oldContent*: string       ## Contenu exact attendu avant application
  newContent*: string       ## Nouveau contenu à insérer
  evidenceViewIds*: seq[string]
  reason*: string
```

### `PatchProposal`
Regroupe plusieurs hunks formant une proposition de modification cohérente.
```nim
type PatchProposal* = object
  id*: string
  targetPaths*: seq[string]
  baseHashes*: Table[string, ContentHash]
  hunks*: seq[PatchHunk]
  rationale*: string
```

### `PatchReviewDecision` & `PatchReviewResult`
La décision de revue qualifie la viabilité d'un patch.
```nim
type
  PatchReviewDecision* = enum
    prdAcceptForProposal,
    prdNeedsRaw,
    prdNeedsTests,
    prdNeedsHumanApproval,
    prdReject

  PatchReviewResult* = object
    decision*: PatchReviewDecision
    checks*: seq[PatchReviewCheck]
    validation*: PatchValidationResult
    testPlan*: ExpectedTestPlan
    warnings*: seq[string]
```

### `PatchSandbox`
Représente l'état du répertoire de Sandbox copié temporairement.
```nim
type PatchSandbox* = object
  workspacePath*: string    ## Chemin du workspace de référence (absolu)
  sandboxPath*: string      ## Chemin temporaire isolé (sous /tmp)
  id*: string               ## Identifiant unique généré
  active*: bool             ## true si la Sandbox n'est pas encore détruite
```

### `PromotionPlan`
Le plan de promotion valide l'intégrité avant d'écrire sur le dépôt réel.
```nim
type
  PromotionDecision* = enum
    pdReady,
    pdNeedsTests,
    pdNeedsApproval,
    pdRejected,
    pdWorkspaceChanged,
    pdSandboxInvalid

  PromotionPlan* = object
    decision*: PromotionDecision
    files*: seq[FilePromotionEntry]
    testsPassed*: bool
    requiresHumanApproval*: bool
    warnings*: seq[string]
    reason*: string
```

---

## Procédures

### `initSandbox`
Copie l'intégralité du répertoire de travail (hors répertoires exclus comme `.git` ou cache) vers un répertoire temporaire et retourne l'objet Sandbox associé.
```nim
proc initSandbox*(workspacePath: string, id: string = ""): PatchSandbox
```

### `applyPatchToSandbox`
Applique les hunks de la proposition dans les fichiers correspondants de la Sandbox.
```nim
proc applyPatchToSandbox*(
  proposal: PatchProposal,
  review: PatchReviewResult,
  sandbox: PatchSandbox
): SandboxPatchApplyResult
```
*Exceptions levées* :
- Si `review.decision` n'est pas `prdAcceptForProposal`.
- Si `targetPath` est absolu ou s'échappe de la Sandbox (tentative de traversal).
- Si le contenu existant ne correspond pas à `oldContent`.

### `destroySandbox`
Supprime récursivement le dossier temporaire de Sandbox de la machine.
```nim
proc destroySandbox*(sandbox: var PatchSandbox)
```

---

## Invariants & Sécurité

1. **Aucun effet de bord** : L'I/O de modification de fichier est strictement bornée à `sandbox.sandboxPath`. Tout accès en dehors lève une erreur de sécurité.
2. **Double Signature** : `applyPatchToSandbox` exige que le patch ait reçu une décision formelle `prdAcceptForProposal`.

---

## APIs rugueuses identifiées — Passe 112

- `destroySandbox` doit être appelé manuellement. Une macro ou structure `withSandbox(path, pb) do (sandbox): ...` garantirait la suppression automatique en cas d'exception.
- `applyPatchToSandbox` lève de nombreuses exceptions standard (`ValueError`). Un type de retour d'erreur structuré serait plus propre pour l'interfaçage.
