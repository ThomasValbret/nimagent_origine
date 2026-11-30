# Passe 79 — Promotion Safety Final Gate

## Objectif

Centraliser la décision finale de promotion d'un patch dry-run vers le système de fichiers réel.
Le processus d'approbation (`ApprovalToken`) ne doit pas être suffisant seul pour appliquer un patch. Il doit impérativement s'accompagner d'un état technique (preuves, tests, sandbox, politique de workspace) parfaitement aligné au moment de l'exécution (Final Promotion Gate).

## Contraintes de Sécurité Implémentées

### 1. FinalPromotionGate
Le composant `evaluateFinalPromotion` (dans `final_promotion_gate.nim`) est l'unique porte d'entrée pour la promotion. Il évalue l'ensemble des conditions suivantes :
- `ApprovalToken` fourni, valide (non expiré, non consommé) et ciblant la bonne action (`promotePatch`).
- `PatchReview` a validé le patch original (`prdAcceptForProposal` ou `prdNeedsHumanApproval`).
- `SandboxPatchApply` indique que le patch s'applique proprement au dry-run (`spasApplied`).
- `SandboxTests` indique que les tests ont réussi (`stsPassed` ou ignoré consciemment `stsSkipped`).
- `PromotionPlan` est prêt.
- Le Hash du workspace n'a pas été altéré depuis le dry-run (`workspaceMatchesBase == true` pour chaque fichier).
- La politique du projet `ProjectWorkspacePolicy` n'a pas été modifiée et le fichier n'est pas interdit entre-temps (`isProjectFileAllowed`).

### 2. Typage et Raison
Si une seule condition échoue, la porte retourne une décision de rejet (`FinalPromotionDecisionKind`), par exemple :
- `fpdDenyExpiredApproval`
- `fpdDenyWorkspaceChanged`
- `fpdDenyProjectBoundary`

Aucune écriture disque ou I/O n'est déclenchée si la porte refuse la promotion.

### 3. API HTTP Sécurisée (`/promotion/finalize`)
L'API HTTP `POST /promotion/finalize` ne prend plus de payload de patch ou de `targetPath` depuis le frontend.
Le payload se limite à :
```json
{
  "missionId": "...",
  "approvalTokenId": "..."
}
```
L'état complet (`PatchProposal`, `PromotionPlan`, etc.) est stocké dans le backend (via `PendingPromotionContext` dans le démon de la session). Le client ne fait que soumettre le jeton d'approbation. Le backend vérifie l'intégrité globale et déclenche la copie (via `promoteSandboxPatch`).

### 4. Tests
- `tests/test_final_promotion_gate.nim` : Tests unitaires purs sur la porte de décision finale avec différents tokens et altérations de PromotionPlan.
- `tests/test_project_promotion_safety.nim` : Simulation du comportement end-to-end de la promotion incluant la consommation de token.
- `tests/test_http_promotion_safety.nim` : Vérification que l'endpoint HTTP renvoie les bons statuts selon l'état du backend, consomme bien le token si succès et bloque toute désynchronisation.

## Statut
- **Complété** : Porte de validation backend centralisée, aucun payload patch direct via HTTP, audit intégré.
- **Conformité** : Garantit qu'un jeton approuvé ne peut pas forcer un patch sur un espace compromis.
