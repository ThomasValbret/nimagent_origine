# Workflow : Création de la Référence API (`/reference`)

Ce workflow permet d'extraire et de documenter systématiquement l'API publique, les modules de base, les signatures et les types de données de la bibliothèque.

## Étapes de Réalisation

1. **Scan Syntaxique du Code Source** :
   - Parcourir les fichiers d'implémentation dans `src/`.
   - Extraire toutes les procédures publiques (`proc*`, `template*`, `macro*`) et les structures de types (`type*`).

2. **Extraction des Docstrings et Signatures** :
   - Récupérer les commentaires Nim (`##`) associés à chaque routine.
   - Relever les types d'entrée, les valeurs par défaut et les types de retour de chaque signature.

3. **Classification par Module** :
   - Organiser la référence selon les domaines logiques (assistant, safety runtime, memory, providers, tools, swarm).
   - Ajouter des exemples d'appels minimaux et documenter les exceptions potentielles.

4. **Structure du Fichier Référence** :
   Le fichier markdown créé dans `docs/reference/` doit contenir :
   - **Vue d'ensemble du module** : Rôle et importations.
   - **Types publics** : Structs, objects et enums documentés.
   - **Procédures et fonctions** : Liste exhaustive des signatures avec explication textuelle de chaque paramètre.
