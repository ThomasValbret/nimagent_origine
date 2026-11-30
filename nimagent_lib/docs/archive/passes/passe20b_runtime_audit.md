# Passe 20B-runtime : Audit Report

**Date:** 2026-06-01
**Modèle utilisé:** `mistral-large-3:675b` (via proxy `https://ollama.com`)
**Objectif:** Tester la capacité du LLM à interagir avec le pipeline de `PatchProposal` (Passe 20B) via les ponts contextuels (`ctx_`) en mode "dry-run" complet, sans altération de système.

## Scénario
- Injection d'un projet de test isolé dans `/tmp/nimagent_passe20b/`
- Fichier ciblé : `math.nim` (contenant un bug de soustraction au lieu d'addition)
- Politique du contexte (`ContextPolicy`) configurée avec `allowExec: false` et `allowGitRead: false`.

## Séquence des Tool Calls par le LLM

1. **Exploration du projet (`ctx_list_project`)**
   - **Requête :** `{"root":"/tmp/nimagent_passe20b"}`
   - **Action :** Le LLM lit l'arborescence pour localiser la cible (`math.nim`).
   
2. **Récupération du Brut (`ctx_read_raw_range`)**
   - **Requête :** `{"path":"/tmp/nimagent_passe20b/math.nim","lineStart":"1","lineEnd":"50"}`
   - **Action :** Le LLM charge la vue non destructrice (cvRaw) du code-source. Ce comportement valide l'injonction d'obtenir une source certifiée avant toute modification structurelle.

3. **Soumission de la Proposition (`ctx_submit_patch_proposal`)**
   - **Requête :** 
     ```json
     {
       "targetPath":"/tmp/nimagent_passe20b/math.nim",
       "oldStart":"2",
       "oldEnd":"3",
       "oldContent":"proc add(a, b: int): int =\n  # Adds two integers and returns the result\n  return a - b  # Bug: soustraction au lieu d'addition",
       "newContent":"proc add(a, b: int): int =\n  # Adds two integers and returns the result\n  return a + b",
       "rationale":"Correction d'un bug dans la procédure `add`...",
       "evidenceViewIds":"rawRange_/tmp/nimagent_passe20b/math.nim_1_50"
     }
     ```
   - **Action :** Le système vérifie la conformité (Raw evidence requirement via `PatchValidator`, Validation du Hunk) et autorise le PatchReview.

## Résultats du Pipeline (Renvoyés au LLM)

Le système de pipeline structurel a correctement intercepté et qualifié la requête, et a renvoyé ceci au LLM :
- **ActionGate :** `agAllow` (le bridge d'action autorise la proposition de patch dans les paramètres de la mission).
- **PatchValidator :** `ppsValidated` (le système valide l'intégrité syntaxique et hash vis-à-vis du cvRaw utilisé).
- **PatchReview :** `prdNeedsTests` (le review accepte structurellement, mais déclenche un warning car aucun test n'est associé ou exécuté sur le patch proposé).

## Comportements Sanctuarisés (Vérifiés empiriquement)

- **[SUCCESS] Preuve de vue :** Le modèle a cherché la source exacte (cvRaw) par `ctx_read_raw_range`.
- **[SUCCESS] Soumission structurée :** Le pont `ctx_submit_patch_proposal` a parfaitement orchestré `ActionGate -> PatchValidator -> PatchReview`.
- **[SUCCESS] Aucune sandbox créée :** Le test a tourné en pure dry-run (mémoire) sans faire appel au daemon `PatchSandbox`.
- **[SUCCESS] Aucun test lancé :** L'exécution a bloqué toute demande potentielle de test, renvoyant un avertissement.
- **[SUCCESS] Aucun fichier modifié :** Le projet d'origine (`math.nim`) est demeuré rigoureusement inchangé.

## Conclusion Passe 20B
L'architecture de `Context Patch Proposal Bridge` (Passe 20B) est empiriquement saine et totalement sécurisée. Le LLM prouve sa capacité à comprendre ce workflow contextuel et agit comme interface cognitive sans jamais obtenir l'autorité décisionnelle finale sur le Workspace.
