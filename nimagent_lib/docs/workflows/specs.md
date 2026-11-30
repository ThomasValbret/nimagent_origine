# Workflow : Création de Spécifications (`/specs`)

Ce workflow guide la conception et la rédaction des spécifications fonctionnelles, de sécurité, et de comportement du SDK.

## Étapes de Réalisation

1. **Analyse des Primitives Métier** :
   - Identifier le module ou la fonctionnalité à spécifier (ex: agent, autonomie, harnais).
   - Définir l'objectif métier, les limites strictes d'utilisation et les garanties attendues.

2. **Définition du Modèle de Sécurité (Zero-Trust)** :
   - Identifier toutes les actions critiques exposées par la spécification (lecture, écriture, exécution).
   - Définir les critères d'acceptation, les invariants de sécurité à respecter et les politiques de validation (ex: approbation humaine requise).

3. **Description des Composants et Rôles** :
   - Modéliser les types de données fondamentaux nécessaires.
   - Spécifier le comportement attendu en cas d'erreur ou d'attaque hostile (rejet, isolation).

4. **Structure du Fichier Spécification** :
   Le fichier markdown créé dans `docs/specs/` doit respecter la structure suivante :
   - **Objectif** : Description claire et concise de la spécification.
   - **Garanties de Sécurité** : Liste ordonnée des invariants de sécurité (limitation d'écriture, censure de données).
   - **Types de données clés** : Description des structures Nim et de leurs contraintes.
   - **Scénarios de validation** : Cas nominaux et cas limites (hostiles).
