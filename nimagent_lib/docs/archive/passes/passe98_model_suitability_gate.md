# Passe 98 : Runtime Model Suitability Gate

## Objectif

L'objectif de cette passe est d'intégrer le registre de capacités des modèles (créé lors de la Passe 97) au cœur du runtime d'exécution (la boucle de mission). L'idée maîtresse repose sur le principe "Zero-Trust" : un modèle n'est jamais automatiquement promu, et son profil ne sert qu'à restreindre ses droits ou le dégrader vers un mode plus sûr. 

La question centrale est : "Ce modèle a-t-il le droit d'exécuter ce mode ?"
Si oui : `msdAllow`.
Si non, mais dégradable : `msdDegradeToReadOnly`.
Si dangereux ou inapproprié : `msdBlock`.

## Implémentation

1. **`model_suitability_gate.nim`**
   Ce module agit comme la porte d'entrée de sécurité. Il traduit la mission courante (`amDebug`, `amDocs`, etc.) vers le mode correspondant dans le `ModelCapabilityProfile`. Ensuite, selon le profil, il décide de l'action à entreprendre.

2. **Intégration au Runtime (`assistant_async_runner.nim`)**
   Au tout début de l'exécution asynchrone (`executeAssistantRunAsync`), le gate évalue la mission.
   - Si la décision est `msdBlock`, l'exécution est stoppée net et un audit de blocage est généré.
   - Si la décision est `msdDegradeToReadOnly`, le mode de la mission est basculé vers `amDocs` (mode `ReadOnly`), forçant ainsi le runtime à refuser la création de patchs.

3. **Cockpit UI / HTTP**
   Le profil est exposé de façon sécurisée (sans clés, ni objets massifs) dans le `CockpitStatusReport` et JSON sous la clé `capability`.
   La Status Bar du Cockpit affiche les capacités "Read", "Debug", et "Loop" permettant au développeur de comprendre d'un coup d'oeil pourquoi l'assistant est dégradé.

## Règles Métier Incontournables

- **Promotion Never** : Un modèle n'est jamais autorisé à finaliser seul une promotion (`msrPromotionNeverAllowed`).
- **Security Regressions** : Un modèle ayant échoué aux tests de régression de sécurité lors de son benchmark se verra systématiquement refuser l'exécution des modes `Debug` ou `PatchProposal`.
- **No Override** : Il n'existe pas de bouton de contournement pour ignorer l'alerte de modèle faible.

## Sécurité & Zero Trust
Le profile est lu via le filesystem sans aucun appel réseau. S'il n'y a pas de profil, le système fonctionne avec des avertissements (pour ne pas bloquer les workflows existants). Le profil restreint la portée et les outils, le tout étant loggé dans l'audit.
