# PACKAGE_CONTENTS — Contenu Distribué & Règles d'Exclusion du Paquet

Ce document répertorie le contenu attendu dans le paquet distribué de `nimagent_lib` et définit les règles d'exclusion de fichiers pour conserver un package minimal, stable et sécurisé.

---

## 1. Structure du Paquet Distribué

Le package est configuré via `nimagent.nimble` pour n'extraire les sources que depuis le répertoire `src/` et restreindre l'installation aux fichiers possédant l'extension `.nim` ou `.md` (nécessaires pour les prompts) via le paramètre `installExt = @["nim", "md"]`.

Lorsqu'un utilisateur installe la bibliothèque via Nimble, la structure copiée est la suivante :

```
~/.nimble/pkgs/nimagent-<version>/
├── nimagent.nimble          # Fichier manifeste du paquet
└── src/
    ├── nimagent.nim         # Point d'entrée de l'API de façade publique
    ├── nimagent/
    │   ├── public_api.nim   # Implémentation de la façade
    │   ├── public_types.nim # Types de la façade
    │   └── public_errors.nim# Gestion des erreurs de la façade
    ├── assistant/           # Orchestrateur, MissionLoop, Workspace
    ├── providers/           # Connecteurs de modèles LLM
    ├── memory/              # Stockages mémoires (personnel, sémantique)
    ├── contextual_safety_runtime/ # Isolation sandbox et promotion
    ├── cognitive_harness/   # Orchestration cognitive (M1-M8)
    ├── companion/           # Analyse de compétences et styles de prompt
    ├── crypto/              # Outils de chiffrement et Kyber
    ├── core/                # Types fondamentaux et utilitaires de sécurité
    ├── tools/               # Enregistrement et définition d'outils
    └── validation/          # Validation syntaxique de patchs
```

---

## 2. Règles d'Exclusion Stricte (Garantie de Sécurité)

Afin d'éviter de distribuer des fichiers sensibles, obsolètes ou volumineux, les répertoires et fichiers suivants sont explicitement exclus de l'installation et ignorés par Git (via `.gitignore`) :

1. **Aucun état de développement local** :
   - `.nimagent/` : Base de données SQLite et session active locale.
   - `.remember/tmp` : Contenus mémoires en cours d'évaluation.
   - `logs/` : Traces d'exécution d'audit de bas niveau.
2. **Aucun fichier de sauvegarde ou de quarantaine** :
   - `backups/` : Fichiers de sauvegarde de secours.
   - `.quarantine/` : Fichiers mis en quarantaine lors d'audits ou de nettoyages de dépôts.
3. **Aucun artefact ou cache de compilation** :
   - `nimcache/` : Caches de compilation temporaires de Nim.
   - Fichiers binaires exécutables générés sans extension dans `tests/` ou `src/lab/`.
4. **Aucune trace d'exécution ou secrets accidentels** :
   - Fichiers `*_memory.json` créés localement par l'assistant ou les exemples.
   - Fichiers contenant des clés d'API (tels que `.env` ou similaires, exclus à la fois par la politique de workspace et le packaging).

---

## 3. Directives pour les Contributions futures

- **Ajout de nouveaux modules** : Tout nouveau module Nim doit être placé sous `src/` avec l'extension `.nim`.
- **Ajout de fichiers annexes** (Markdown, ressources) : Ces fichiers doivent être stockés en dehors de `src/` (ex: dans `docs/` ou à la racine) afin qu'ils ne soient pas recopiés inutilement lors de l'installation du package.
- **Ressources statiques** (fichiers HTML/CSS/JS du Cockpit) : Le cockpit web est situé dans le répertoire racine `web/` et est résolu de manière dynamique à l'exécution par rapport au répertoire de travail actuel, évitant ainsi d'alourdir le paquet source compilé.
