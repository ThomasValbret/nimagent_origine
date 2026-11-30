# API Overview

Pour la très grande majorité des cas d'usage, il est fortement recommandé d'utiliser l'**API de façade publique** (`import nimagent`) décrite dans le guide [Public API](PUBLIC_API.md). Elle offre une interface stable, typée, et sécurisée par construction, empêchant toute fuite accidentelle de privilèges internes.

Pour les besoins avancés ou le développement de contributions, le SDK `nimagent_lib` reste découpé en domaines internes spécifiques :

- **`assistant`** : L'orchestrateur principal gérant la `MissionLoop`, la planification strategique et les rapports.
- **`contextual_safety_runtime`** : Contrôle la `ContextView`, les bacs à sable (sandbox), et la validation finale des patchs de code.
- **`memory`** : Mémoire sémantique, épisodique et de travail avec persistence locale JSON chiffrable.
- **`providers`** : Abstractions d'accès aux modèles locaux (Ollama, LMStudio) et distants (OpenAI, Gemini, Anthropic).
- **`tools/builtin`** : Outils natifs exposés à l'assistant, protégés par des grilles d'autorisations.
- **`swarm`** : Protocoles de consensus et de routage sémantique pour sous-agents multi-profils.

Pour plus de détails :
- Consultez le guide [Public API](PUBLIC_API.md) pour la surface de développement standard.
- Reportez-vous au dossier [docs/reference/](reference/) pour des documentations détaillées par composant.
- Si vous utilisez les anciennes API internes, lisez le [Migration Guide](MIGRATING_FROM_INTERNAL_API.md).
- Pour l'exploration des signatures et codes internes, consultez les docstrings Nim dans `src/`.
