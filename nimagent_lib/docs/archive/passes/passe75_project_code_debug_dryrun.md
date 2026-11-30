# Passe 75 - Project-aware Code/Debug Dry-run Scenario

## Objectif
L'objectif de cette passe est de valider le workflow complet de debug et patch dans le contexte strict du `ProjectWorkspace`, en garantissant :
1. Une planification pertinente (`ProjectAwarePlanner`).
2. L'absence de failles de sécurité via des données périmées (stale guard).
3. Une promotion explicite avec sandbox, sans modification automatique.

## Composants Impactés
1. **`patch_validator.nim`**
   - Mise à jour pour vérifier de manière dynamique le hash du fichier sur disque par rapport au hash de la vue dans la `ContextWindow`.
   - Rejet automatique des vues périmées (`stale = true`).

2. **`project_aware_planner.nim`**
   - Planification de la mission `amDebug` en incluant spécifiquement :
     - `pskPatchProposalDryRun` : Génération de patch en mémoire sans application.
     - `pskSandboxTest` : Vérification du patch isolé.
     - `pskAskUserApproval` : Étape explicite demandant une approbation avant toute action réelle sur le code.

## Démonstrations et Tests
- **Stale Guard Test** (`tests/test_project_code_debug_stale_guard.nim`) :
  Démontre que si un fichier est modifié sur disque après avoir été chargé dans le `ContextWindow`, le `PatchValidator` le détectera au moment de l'évaluation du patch et refusera de l'utiliser comme preuve.
- **Dry-run Flow Test** (`tests/test_project_code_debug_dryrun.nim`) :
  Démontre qu'une intention de debug cible correctement les fichiers `.nim` et les tests associés, refuse de lire les fichiers sensibles (`.env`), et planifie un test en Sandbox et une demande d'approbation.
- **Demo** (`exemples/assistant_project_debug_dryrun_demo.nim`) :
  Montre de façon lisible dans la console le plan généré, assurant à l'utilisateur que l'assistant fonctionne sous contrôle.

## Principes Directeurs
"L’assistant peut aller jusqu’au patch validé en sandbox, mais pas jusqu’à la modification réelle sans approbation bornée."
Toute vue périmée est une faille de sécurité bloquée par le `PatchValidator`. La gestion de l'intention est fermement ancrée dans un paradigme Zero-Trust vis-à-vis des données passées.
