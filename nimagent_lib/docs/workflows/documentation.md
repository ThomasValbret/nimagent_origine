# Workflow : Documentation Globale (`/documentation`)

Ce workflow régit la création et la mise à jour générale de la documentation du projet (en français). Il centralise et coordonne la mise à jour systématique de `ARCHITECTURE.md` et `lab_notebook.md`, ainsi que la gestion des autres documents du dépôt.

## Champ d'Action

- **Mises à jour obligatoires** :
  - `docs/ARCHITECTURE.md` (ou `ARCHITECTURE.md` à la racine) et `lab_notebook.md` doivent être systématiquement mis à jour après chaque modification ou rédaction de documentation.
  
- **Création et mise à jour de documents spécifiques** :
  - Si des fichiers dans les répertoires `specs/`, `reference/`, `guide/` ou `architecture/` doivent être créés ou mis à jour et qu'ils **n'ont pas été gérés par leurs workflows dédiés** (`/specs`, `/reference`, `/guide`, `/architecture`), le workflow `/documentation` prend en charge leur création ou leur mise à jour.
  - **Exclusion stricte** : Ce workflow ne doit **pas** prendre en charge la création de documents de planification (`planning/`) ni de publication (`release/`).

## Étapes de Réalisation

1. **Audit de l'état de la documentation** :
   - Parcourir les répertoires de documentation (`docs/specs/`, `docs/reference/`, `docs/guide/`, `docs/architecture/`).
   - Identifier les documents manquants ou obsolètes par rapport aux dernières modifications du code.

2. **Création ou Mise à jour des documents cibles** :
   - Rédiger les documents nécessaires dans leurs répertoires respectifs, en appliquant les règles de style de chaque catégorie.
   - Maintenir le modèle d'isolation de sécurité et les invariants du projet.

3. **Mise à jour d'ARCHITECTURE.md** :
   - Mettre à jour le schéma Mermaid et la description des composants pour refléter l'état actuel de la base de code.

4. **Mise à jour du Lab Notebook** :
   - Ajouter une note concise résumant les modifications apportées dans `lab_notebook.md` (en français).
