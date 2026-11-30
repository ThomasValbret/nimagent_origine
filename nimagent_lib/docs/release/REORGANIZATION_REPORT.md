# Reorganization Report

Ce document fait le bilan de la réorganisation du dépôt effectuée lors de la Passe 115A pour la Release Candidate publique `v0.1.0-beta.1`.

## 1. Structure publique clarifiée
L'arborescence racine a été épurée et rationalisée afin que les nouveaux arrivants identifient immédiatement le point d'entrée, les exemples et la documentation :
- **Entrée & Façade** : `src/nimagent.nim` et `src/nimagent/` exposent proprement la façade publique stable.
- **Documentation** : Centralisée sous `docs/` avec une distinction nette entre documentation utilisateur (`docs/*.md`), spécification des modules (`docs/reference/`) et rapports de release (`docs/release/`).
- **Exemples** : Maintenus sous `examples/ex01_chat_basic.nim` à `ex09_provider_benchmark.nim` afin de respecter la contrainte syntaxique stricte de Nim sur les identifiants de modules valides (interdiction de démarrer un fichier importé par un chiffre).

## 2. Classification des dossiers ambigus
Les dossiers ambigus ont été formellement audités et documentés dans `docs/release/LEGACY_AND_EXPERIMENTAL_MODULES.md` :
- `src/cognitive_harness/` (Statut: `experimental`)
- `src/companion/` (Statut: `experimental`)
- `src/web/site/semantic-pointer/` (Statut: `subproject` / `needs review`)
- `src/workspace/` (Statut: `legacy` / `needs review`)

## 3. Posture de Sécurité et Invariants
- **Git et Packaging** : Les fichiers temporaires (`release-bundle/`, `.quarantine/`, `backups/`, `.nimagent/`, `.remember/`) sont rigoureusement exclus par `.gitignore` et par le script de packaging.
- **Censure OffensiveNode** : Tous les documents de documentation publique ont été audités afin de s'assurer qu'aucune mention du projet privé `OffensiveNode` ou de ses technologies associées (`nimred`, `redcore`, `redworkers`, `implant`, `offensive runtime`, `red team workers`) n'est présente dans la documentation publique standard. Seule une mention générale et impersonnelle est tolérée dans le cadre de la Roadmap et de la Sécurité.

## 4. Tests d'organisation implémentés
Cinq suites de tests automatisées valident désormais en continu l'intégrité de la structure :
1. `tests/test_repository_layout.nim` (Vérifie la présence des fichiers requis et l'absence d'artefacts interdits suivis par Git).
2. `tests/test_no_public_doc_links_to_private_artifacts.nim` (Vérifie qu'aucun document public ne lie des fichiers de travail internes ou ne mentionne `OffensiveNode`).
3. `tests/test_nimble_package_layout.nim` (Vérifie le manifest Nimble et la présence des prompts de rôle).
4. `tests/test_examples_public_import_only.nim` (Garantit qu'aucun exemple public ne dépend d'un import interne de `src/`).
5. `tests/test_legacy_modules_are_documented.nim` (Valide le suivi des répertoires expérimentaux/legacy).
