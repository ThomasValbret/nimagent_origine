# Passe 49 : Local Control Layer

La Passe 49 dote le démon de l'assistant d'une couche de configuration robuste et étend les commandes CLI pour faciliter son administration en local. L'objectif est de rendre le REPL pleinement utilisable au quotidien avant d'envisager une quelconque interface réseau ou Web.

## Gestion de Configuration (`AssistantLocalConfig`)

L'objet `AssistantLocalConfig` centralise désormais l'ensemble des paramètres d'exécution locaux de l'agent.
Il permet de dissocier les éléments d'environnement des éléments cryptographiques :

- **Sécurité d'abord** : L'API Key n'est **jamais** stockée en clair dans la configuration ni dans le fichier JSON. On stocke uniquement le nom de la variable d'environnement (`apiKeyEnvVar = "NIMAGENT_API_KEY"`).
- **Flexibilité** : Les chemins d'accès (mémoire, workspace, audits) et les fournisseurs (provider, model) sont paramétrables en ligne de commande ou via le fichier `config/assistant.example.json`.
- **Garde-fous** : Les fonctionnalités risquées (`enablePromotion`, `enablePatchPipeline`) sont explicitement modélisables, mais désactivées par défaut.

## Nouvelles Commandes CLI Administratives

L'interface REPL a été enrichie :

- `/status` : Affiche l'état de santé du système (Turn count, records mémoire, état du pipeline de promotion).
- `/config` : Affiche la configuration active en appliquant un masque de censure (`[REDACTED]`) sur la détection de la clé API.
- `/provider [name]` : Affiche ou modifie à la volée le fournisseur LLM courant.
- `/model [name]` : Affiche ou modifie à la volée le modèle d'inférence.
- `/memory search <query>` : Permet de requêter spécifiquement la mémoire de long terme. La sortie est plafonnée à un nombre maximum de résultats et les secrets sont toujours filtrés.
- `/export-audit` : Extrait un rapport consolidé de la dernière exécution (bouchon pour l'export sécurisé).
- `/workspace last` : Dresse un résumé du dernier contexte de travail généré par l'agent.
- `/doctor` : Exécute une batterie de vérifications (sanity checks) sur les chemins d'accès, la présence de la variable d'environnement contenant la clé, et l'état des verrous de sécurité.

## Critères Validés via les Tests

La suite `test_assistant_cli_advanced.nim` s'assure du bon fonctionnement de ce Control Layer :
1. Les changements de configuration via les slash commands sont effectifs immédiatement.
2. Le leak de la variable API Key est physiquement empêché lors des affichages `/config`.
3. `/memory search` ne permet jamais d'outrepasser les restrictions sur le secret, même face à un dump massif.
4. Les droits de promotion (application des patchs sur disque) restent bloqués nativement à l'instanciation de la configuration.
