# Repository Layout

Ce document décrit la structure de répertoires du dépôt public de `nimagent_lib`.

## Structure Globale

```text
nimagent_lib/
├── README.md               # Présentation, quickstart et statut de maturité
├── CHANGELOG.md            # Historique des modifications et versions
├── LICENSE                 # Licence MIT
├── CODE_OF_CONDUCT.md      # Code de conduite pour les contributeurs
├── nimagent.nimble         # Manifeste du paquet Nimble
├── src/                    # Code source du SDK
│   ├── nimagent.nim        # Point d'entrée principal (façade publique)
│   ├── nimagent/           # Fichiers de la façade publique
│   │   ├── public_api.nim
│   │   ├── public_types.nim
│   │   └── public_errors.nim
│   ├── assistant/          # Logique d'orchestration de l'assistant
│   ├── providers/          # Adaptateurs de modèles LLM
│   ├── memory/             # Mémoires sémantique, épisodique et de travail
│   ├── project/            # Abstraction et isolation du workspace projet
│   ├── swarm/              # Collaboration multi-agents (Swarm)
│   └── validation/         # Validation des entrées et sécurité contextualisée
├── examples/               # Exemples d'usage officiels et minimalistes (ex01_*.nim à ex09_*.nim)
                            # Note : Le préfixe "ex" est obligatoire car Nim interdit les noms de fichiers
                            # de modules démarrant par un chiffre (qui ne sont pas des identifiants valides).

├── docs/                   # Documentation utilisateur et technique
│   ├── reference/          # Spécifications détaillées des modules
│   └── release/            # Audits, checklists et politiques de publication
├── tests/                  # Suite complète de tests unitaires et d'intégration
├── scripts/                # Scripts utilitaires de packaging et d'acceptation
├── .github/                # Workflows de CI multiplateforme et templates d'issues
└── .gitignore              # Fichiers et répertoires ignorés par Git
```

## Rôle des dossiers de documentation (`docs/`)
- `docs/reference/` : Documents détaillant le fonctionnement interne de chaque capacité de l'assistant.
- `docs/release/` : Rapports techniques internes de préparation de release candidate et d'acceptance.
