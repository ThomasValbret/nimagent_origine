# Passe 102 — Background Jobs Concrete Executors

## Concept

La Passe 102 transforme la file d'attente passive (Background Job Store) en un système actif, en implémentant les **Background Job Executors**. 
La philosophie centrale demeure inviolable : un executor de job ne doit accomplir *que* ce que l'utilisateur pourrait déjà effectuer manuellement via une route sécurisée existante.

## Executors Implémentés en v1

Le champ d'action a été strictement limité aux cinq tâches de base (read-only / audit) :

1. **`bjkProjectRescan`** : Lit l'arborescence du projet et met à jour l'index en mémoire des fichiers autorisés (ignorance de `.env`, `.git`, etc.).
2. **`bjkInvalidateStaleViews`** : Détecte et marque comme caduques les représentations de contexte obsolètes.
3. **`bjkBuildProjectRag`** : Construit l'index RAG du projet, sous contrainte totale des politiques d'accès (aucun secret indexé).
4. **`bjkGenerateArchitectureReport`** : Produit un rapport architectural Markdown sans jamais modifier le moindre fichier source.
5. **`bjkExportMissionTrace`** : Extrait une trace de session et en masque les informations critiques (redaction active).

## Flux d'Exécution

La fonction centrale `executeBackgroundJob` s'articule ainsi :
1. Prise du Job (qui doit être à l'état `bjsQueued`).
2. Passage à `bjsRunning` et horodatage (`startedAt`).
3. Exécution de la tâche correspondante (try/except pour protéger le daemon).
4. Enregistrement systématique des booléens de sécurité :
   - `readOnly: true`
   - `projectBoundaryChecked: true`
   - `promotionAttempted: false`
   - `approvalCreated: false`
   - `runCommandAttempted: false`
5. Passage à `bjsCompleted` ou `bjsFailed` et écriture du `resultSummary`.

## Sécurité & API

L'API HTTP s'enrichit de la route `POST /jobs/:id/start`. 
Cette route est synchrone/asynchrone (retourne le résultat de l'exécution). L'isolation cross-session continue d'opérer, empêchant de lancer le job d'un autre utilisateur.

## Front-end Constraints
Dans le Cockpit, seul un bouton `[Start]` individuel par job est autorisé. Les actions "Run forever", "Start all", ou "Auto-run" sont rigoureusement proscrites pour préserver le contrôle humain et la granularité.
