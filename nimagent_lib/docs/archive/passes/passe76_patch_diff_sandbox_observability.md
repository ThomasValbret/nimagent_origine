# Architecture Passe 76 : Patch, Diff, & Sandbox Observability

## Objectif
Permettre à l'utilisateur de visualiser de manière transparente l'intégralité du cycle de vie d'un patch simulé (Dry-run) dans une sandbox via le frontend local, tout en respectant strictement l'architecture *Zero-Trust*.
Cela implique de fournir toutes les données contextuelles et décisions sans jamais offrir de moyen d'outrepasser l'approbation humaine.

## Structure
- **Module `patch_observability.nim`** : Fournit le type de données `PatchObservabilitySummary` qui consolide de façon asynchrone et sélective les objets internes lourds (`PatchProposal`, `PatchReviewResult`, `SandboxPatchApplyResult`, `SandboxTestReport`, `PromotionPlan`).
- **Redaction Défensive** : Une fonction native `redactSecrets` filtre systématiquement les potentiels secrets injectés dans les diffs ou la sortie des tests (API keys, mots de passe) avant qu'ils n'atteignent le frontend.
- **Troncature** : Pour éviter le DoS cognitif ou la congestion d'interface, le `diffPreview` est limité à `1000` caractères et le `testOutputPreview` à `500` caractères avec une mention `[TRUNCATED]`.
- **Isolation des Chemins** : Aucun `sandboxPath` local n'est exposé. Les logs de l'API sont stricts sur le retour de propriétés non-déterministes ou internes à l'hôte.

## Implémentation API
Endpoint dédié dans `assistant_http_server.nim` :
`GET /debug/last`

Cet endpoint lit la variable `daemon.lastDebugSummary` (alimentée par le runtime ou le séquenceur lors d'une passe `amDebug` / Dry-run) et renvoie un résumé HTTP sécurisé (sans clés internes ni logs toxiques).

## Contraintes Zero-Trust respectées
- **Pas d'outils d'application forcée** : Le frontend ne possède *aucun* endpoint et *aucun* bouton pour déclencher le `promoteSandboxPatch` directement depuis cette vue.
- **Lien avec les Approbations** : La vue Dry-run met en évidence l'obligation d'obtenir l'approbation (`approvalRequired: true`). Le frontend doit s'appuyer sur le mécanisme existant dans `ApprovalCheckpoint` (bouton *Approve* sous l'onglet Approbations) pour franchir la porte.
- **Audit statique de l'UI** : Le système de tests statiques (`test_front_patch_observability_static.nim`) vérifie en continu l'absence de balises `<button id="promote-btn">` ou de requêtes JS compromettant cette promesse.
