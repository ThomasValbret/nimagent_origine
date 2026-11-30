# Workflow : Rédaction de Guides Utilisateur (`/guide`)

Ce workflow définit la méthode pour concevoir des tutoriels pratiques, des guides de compilation et des manuels d'utilisation pour les développeurs utilisant le SDK.

## Étapes de Réalisation

1. **Détermination du Public Cible et du Contexte** :
   - Déterminer si le guide est destiné à la compilation (ex: `COMPILATION.md`), au démarrage rapide, ou à une intégration spécifique (ex: `Ollama`).

2. **Rédaction Étape par Étape** :
   - Détailler précisément les prérequis système (compilateur, dépendances, configuration de variables d'environnement).
   - Fournir des instructions pas-à-pas claires, sans ellipses ni placeholders non explicités.

3. **Exemples Pratiques et Dépannage** :
   - Inclure des exemples de code minimaux compilables et fonctionnels.
   - Lister les erreurs fréquentes rencontrées lors de cette phase et les solutions pour les résoudre.

4. **Structure du Fichier Guide** :
   Le fichier markdown dans `docs/guide/` doit respecter la structure suivante :
   - **Prérequis** : Ce qui doit être installé ou configuré en amont.
   - **Instructions pas-à-pas** : Les commandes et configurations ordonnées.
   - **Exemple minimal** : Bloc de code Nim ou commande type.
   - **Résolution des problèmes (Troubleshooting)** : Erreurs connues et corrections.
