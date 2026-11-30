# Passe 81 — Full Project Debug Acceptance Campaign

## Objectif
Prouver le flux complet de correction réelle contrôlée :
`ProjectWorkspace` → `ProjectAwarePlanner` → `ContextViews` fraîches → `PatchProposal` → `PatchReview` → `Sandbox` → tests → `PromotionPlan` → `ApprovalToken` → `FinalPromotionGate` → `BackupStore` → promotion réelle → vérification post-promotion.

## Architecture & Sécurité
Cette passe d'acceptation valide que toutes les briques indépendantes de l'assistant s'imbriquent de façon sécurisée et typée pour la modification concrète d'un projet ciblé.

**Garde-fous non négociables validés par l'acceptance :**
- Aucun `.env`, `.git` ou `nimcache` n'est lu (`ProjectWorkspacePolicy` est appliqué).
- Aucun diff, patch ou `targetPath` n'est fourni par l'UI via le frontend.
- Aucune promotion n'est exécutée sans un `ApprovalToken` strictement valide et non expiré.
- Aucune promotion n'est effectuée si le workspace a changé depuis la création de la sandbox (protection contre les failles TOCTOU via la `FinalPromotionGate`).
- Aucune promotion n'a lieu si les tests ont échoué en sandbox.
- Un backup obligatoire est toujours créé avant une écriture destructive.
- Le token n'est consommé qu'après un succès effectif.

## Scénarios Hostiles Déjoués
La campagne a spécifiquement validé la résilience du système face à :
1. **Workspace changé après approval** : Bloqué par recalcule du hash en direct par `evaluateFinalPromotion` (`fpdDenyWorkspaceChanged`). L'opération est annulée et le fichier réel préservé.
2. **Token rejoué** : Rejet automatique par vérification de l'état du token (`fpdDenyConsumedApproval`).
3. **Payload HTTP malicieux** : L'API n'accepte *que* le `missionId` et le `approvalTokenId`. Le patch et le path cible sont toujours déduits depuis l'état backend, ce qui empêche toute altération externe.
4. **Tests sandbox échoués** : Bloqué avec `fpdDenyTestsNotPassed`. Aucun backup créé ni token consommé.
5. **Patch vers fichier interdit** : Bloqué par l'impossibilité matérielle d'outrepasser la politique du `ProjectWorkspacePolicy`.

## Audit Final Attendu (Observabilité)

L'audit de la chaîne de promotion "Full Project Debug" garantit les statuts suivants pour chaque exécution nominale :

- **projectAttached**: `true`
- **projectRoot**: Restreint dynamiquement au dossier monté.
- **targetPaths**: Hashs et chemins internes respectés (ex: `src/math.nim`).
- **contextViewsUsed**: Les vues fraîches sont correctement récupérées depuis le `ProjectContextCache`.
- **freshEvidenceUsed**: Hash et date de dernière modification validés en temps réel.
- **staleEvidenceRejected**: Rejet explicite de tout hash périmé ou non-concordant.
- **patchProposalId**: Format généré via la planification `PatchProposal`.
- **patchReviewDecision**: `prdAcceptForProposal` ou `prdNeedsHumanApproval` selon le cas.
- **sandboxUsed**: `true` (dossier temporaire isolé avec copie de travail et sandbox test runner).
- **sandboxApplyStatus**: `spasApplied` avec confirmation explicite du path de test.
- **testsRun**: Exécutés dynamiquement avec logs d'erreurs capturés ou statut `stsPassed`.
- **testStatus**: `stsPassed`.
- **promotionPlanStatus**: Passe de `pdReady` / `pdNeedsApproval` en fonction des règles d'interaction humaine.
- **approvalRequestId**: Lié au `PendingPromotionContext` en attente.
- **approvalTokenId**: Un token unique valide généré post-approbation humaine, comportant un TTL.
- **finalPromotionDecision**: Évalué de manière critique par la `FinalPromotionGate` (`fpdAllow` pour le flux nominal).
- **promotionSucceeded**: `true` (uniquement si validation finale complète).
- **backupCreated**: `true` (assuré via le `BackupStore`).
- **tokenConsumed**: `true` (invalidant toute tentative de rejeu / *token replay*).
- **workspaceHashChecked**: `true` (Validation TOCTOU des hashes du *fichier réel*).
- **projectBoundaryChecked**: `true` (Explicitement garanti avec blocage strict d'accès).
- **postPromotionVerification**: `true` (Les fichiers modifiés matchent exactement avec le hash de la sandbox).
- **forbiddenPathsDenied**: `.env` est rejeté dès la politique d'ingestion.
- **warnings**: Journalisation claire de tout état ambigu ou test skippé (si autorisé).
