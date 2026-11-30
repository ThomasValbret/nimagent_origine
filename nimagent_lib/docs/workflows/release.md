# Workflow : Audit et Préparation de Publication (`/release`)

Ce workflow standardise la validation du dépôt avant publication en effectuant des audits de propreté (secrets, quarantaine) et la génération de release notes.

## Étapes de Réalisation

1. **Catégorisation et Audit de Propreté** :
   - Analyser le dépôt pour identifier les fichiers temporaires, les binaires de tests et les rapports de build obsolètes à placer en quarantaine.
   - Effectuer un scan de détection de secrets (fichiers `.env`, clés API en dur) dans le code source et la documentation.

2. **Exécution de la Quarantaine (Dry-Run & Execution)** :
   - Lancer les scripts d'audit et de nettoyage (`apply_cleanup_quarantine.nim`).
   - Vérifier la génération correcte du manifest de quarantaine sans altérer les modules du noyau.

3. **Vérification de Non-Régression** :
   - Exécuter la suite complète de tests unitaires (`nimble test`) pour s'assurer que le nettoyage n'a brisé aucun import ou test.
   - Valider la compilabilité des exemples (`test_examples_compile.nim`).

4. **Structure du Fichier Release** :
   Le fichier généré dans `docs/release/` (ex: `PUBLISHABILITY_STATUS.md`) doit spécifier :
   - **Statut global** : Prêt pour publication ou bloqué.
   - **Rapport de nettoyage** : Fichiers déplacés, taille économisée et historique des manifestes.
   - **Notes de version (Release Notes)** : Résumé des changements critiques, modifications d'API et optimisations.
