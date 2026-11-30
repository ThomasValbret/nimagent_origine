# Nimble Package Layout

Ce document décrit l'organisation physique du paquet `nimagent` tel qu'il est installé par l'outil de gestion de paquets Nimble.

## Spécification Nimble (`nimagent.nimble`)

Le manifest du paquet définit les règles d'installation suivantes :
- `srcDir = "src"` : Spécifie que tous les fichiers sources du framework résident sous `src/`.
- `installExt = @["nim", "md"]` : Autorise l'inclusion des fichiers source `.nim` et des prompts de Swarm et d'assistants rédigés sous format Markdown `.md` (ex : `src/assistant/prompts/coder.md`).
- `requires` : Spécifie les dépendances strictes du paquet :
  - `nim >= 2.0.0`
  - `db_connector >= 0.1.0`
  - `nimcrypto >= 0.7.3`
  - `nim_kyber >= 1.1.0`
  - `checksums >= 0.1.0`

## Structure installée du paquet

Lors de l'installation du paquet via Nimble (qui aplatit le contenu de `srcDir`), les fichiers sont déployés dans le répertoire système de cache global de Nimble (ex: `~/.nimble/pkgs2/nimagent-0.1.0-.../`) selon la structure suivante :

```text
nimagent-0.1.0/
├── nimagent.nim              # Point d'entrée principal
├── nimagent/                 # Répertoire de façade publique
│   ├── public_api.nim
│   ├── public_types.nim
│   └── public_errors.nim
├── assistant/                # Logique interne de l'assistant (avec prompts .md)
├── providers/                # Adaptateurs de modèles
├── memory/                   # Gestion de mémoire
├── swarm/                    # Collaboration de swarms
└── validation/               # Validation de sécurité
```

*Note* : Les fichiers de développement exclus (`lab_notebook.md`, `task.md`, `walkthrough.md`) ainsi que les répertoires exclus de publication (`backups/`, `.quarantine/`, `release-bundle/`) ne sont pas copiés lors de l'installation.

## Contraintes de nommage de modules Nim
Tous les fichiers Nim compilés ou importés comme modules doivent avoir des noms constituant des identifiants Nim valides. En conséquence, les fichiers de la bibliothèque et des exemples (`examples/ex01_chat_basic.nim` etc.) doivent obligatoirement commencer par une lettre (ex : le préfixe `ex`), car Nim interdit d'importer ou de compiler des modules dont le nom de fichier débute par un chiffre.

