# Legacy and Experimental Modules

Ce document recense et classifie les répertoires et fichiers ambigus détectés dans l'arborescence du projet `nimagent_lib`. Ces modules ne font pas partie de la façade publique stable mais sont préservés temporairement pour des raisons d'historique et de prototypage.

## 1. `src/cognitive_harness/`
- **Rôle supposé** : Implémentation du cycle cognitif M1-M8 autonome pour le raisonnement des agents (modèle ReAct étendu, consensus et fatigue).
- **Statut** : `experimental`
- **Inclus dans la documentation publique** : Non
- **Inclus dans le package Nimble** : Oui (car certains composants y font indirectement référence)
- **Risque pour la lisibilité** : Moyen (ajoute de la complexité sur l'architecture standard de l'assistant)
- **Recommandation** : Stabiliser l'intégration avec le runtime de l'assistant ou extraire dans un paquet d'extension dédié.

## 2. `src/companion/`
- **Rôle supposé** : Implémentation d'un agent compagnon interactif en arrière-plan.
- **Statut** : `experimental`
- **Inclus dans la documentation publique** : Non
- **Inclus dans le package Nimble** : Oui
- **Risque pour la lisibilité** : Faible (module isolé)
- **Recommandation** : Fusionner avec les comportements swarms standards ou passer en legacy dans une prochaine version si inutilisé.

## 3. `src/web/site/semantic-pointer/`
- **Rôle supposé** : Interface web d'administration, mindmap de tokens et visualisateur de mémoire sémantique.
- **Statut** : `subproject` / `needs review`
- **Inclus dans la documentation publique** : Non
- **Inclus dans le package Nimble** : Non
- **Risque pour la lisibilité** : Élevé (mélange code Nim serveur et assets web HTML/JS volumineux au milieu des sources)
- **Recommandation** : Extraire dans un sous-dépôt ou dans un dossier séparé `web/` à la racine, hors de `src/`.

## 4. `src/workspace/`
- **Rôle supposé** : Rapports de revue de code historiques, poèmes et brouillons de développement.
- **Statut** : `legacy` / `needs review`
- **Inclus dans la documentation publique** : Non
- **Inclus dans le package Nimble** : Non
- **Risque pour la lisibilité** : Élevé (contamine les sources avec des documents d'ingénierie et des fichiers texte bruts)
- **Recommandation** : Déplacer ou supprimer définitivement dans une future passe d'hygiène après confirmation que ces fichiers ne servent d'exemples dans aucun test actif.
