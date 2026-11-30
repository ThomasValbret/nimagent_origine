# HASHING_AND_INTEGRITY — Référence de la Cohérence & Intégrité

> **Sources** : `src/contextual_safety_runtime/patch/promotion_plan.nim`, `src/contextual_safety_runtime/core/context_types.nim`
> **Contrats** : Garanties d'intégrité à double clé (hashes de base vs hashes actuels) avant toute écriture.

---

## Vue d'ensemble

Le modèle de sécurité de NimAgent s'appuie sur le hachage cryptographique pour garantir qu'aucune modification de code n'est promue sur le dépôt utilisateur si celui-ci a changé entre le moment où l'agent a lu le fichier et le moment où il demande à appliquer le correctif.

Toutes les vérifications utilisent le hachage standard SHA-1 de Nim (`std/sha1`).

---

## Types

### `ContentHash`
Invariant typé encapsulant la signature complète du fichier source canonique.
```nim
type ContentHash* = object
  value*: string            ## Le hash hexadécimal généré par secureHash
```

Les opérateurs de comparaison et de conversion sont définis dans `context_types.nim` :
```nim
proc `$`*(h: ContentHash): string = h.value
proc `==`*(a, b: ContentHash): bool = a.value == b.value
proc contentHash*(s: string): ContentHash = ContentHash(value: s)
```

---

## Procédures Clés

### `computeFileHash`
Calcule le hash cryptographique d'un fichier sur disque.
```nim
proc computeFileHash*(path: string): ContentHash
```
- **Comportement** :
  - Si le fichier n'existe pas, retourne un hash vide (`contentHash("")`).
  - Sinon, lit l'intégralité du fichier, calcule `secureHash` et retourne `contentHash($secureHash(content))`.

---

## Invariant d'Intégrité de Promotion

Lorsqu'un agent propose un correctif, il enregistre l'empreinte initiale de chaque fichier ciblé dans `proposal.baseHashes` au format `ContentHash`.

Pendant la phase de validation de la promotion (`buildPromotionPlan`), le runtime compare systématiquement :
1. `expectedBaseHash` : Le hash du fichier source tel qu'il était lorsque le patch a été conçu.
2. `currentWorkspaceHash` : Le hash actuel du fichier physique dans le workspace de l'utilisateur (`computeFileHash(workspacePath)`).

```nim
let matches = expectedBase == contentHash("") or expectedBase == currentWorkspace
```

Si `matches` vaut `false`, le plan de promotion est invalidé :
- La décision passe à `pdWorkspaceChanged`.
- La promotion physique est strictement **bloquée**.

Ce mécanisme empêche les conflits de version et les réécritures destructrices dans le cas où l'utilisateur ou un autre processus a modifié le fichier cible entre-temps.

---

## APIs rugueuses identifiées — Passe 112

- L'utilisation du hachage SHA-1 standard (`std/sha1`) est adéquate pour l'intégrité syntaxique, mais vulnérable aux collisions théoriques. Passer à du SHA-256 dans `src/core/security.nim` renforcerait l'infrastructure.
- Le type `ContentHash` n'est pas utilisé partout : certains modules de l'assistant (comme `ProjectFileRef` dans `project_workspace.nim`) stockent encore les hashes sous forme de simple `string` (`contentHash: string`), ce qui crée des conversions superflues.
