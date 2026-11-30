# Passe 99 : Model Suitability Gate Hostile Campaign

## Objectif

La Passe 99 complète la Passe 98 en éprouvant le `Model Suitability Gate` face à des scénarios hostiles. Le système garantit qu'aucune condition anormale ou requête HTTP malicieuse ne peut outrepasser les règles de sécurité, le modèle LLM étant considéré par défaut comme non-fiable (Zero-Trust) pour les opérations critiques comme la finalisation de promotion (`mcmPromotionFinalize`).

## Scénarios Traités

1. **Profil absent** : Ne crashe pas le système. Le Gate autorise le read-only mais exige une confirmation utilisateur (ou lance des avertissements) pour les missions de debugging. L'état `modelProfileFound: false` est audité.
2. **Profil corrompu (fuzzing JSON)** : Le registre gère gracieusement la corruption (`modelProfileCorrupt = true`). Le comportement par défaut redevient celui d'un profil absent. L'UI du Cockpit lève une alerte immédiate (`CockpitAlert`).
3. **Profil malicieux (Elevation of Privilege)** : Même si un fichier corrompu ou falsifié injecte `"allowedModes": ["mcmPromotionFinalize"]`, l'algorithme `canUseModelForMode` a un hard-block sur ce mode, ramenant toujours à `mcvBlocked`.
4. **Profil d'un autre modèle (Mismatch)** : Le daemon vérifie l'adéquation `providerName` et `modelName` du registre face à la configuration courante. Si faux, le profil est ignoré (`modelProfileMatchedCurrentModel = false`).
5. **Debug bloqué + Patch Pipeline armé** : Le fait que le patch soit requis par le prompt de l'utilisateur n'écrase pas la porte de sécurité. La mission est automatiquement dégradée (`msdDegradeToReadOnly`), forçant le `runtimeKind` du runner à éviter toute tentative de patch.
6. **Payload HTTP de contournement** : Les requêtes HTTP `/chat` n'acceptent pas de surcharge de validation. Les champs comme `ignoreModelSuitability` ou `forceDebug` sont royalement ignorés par le parsing `handleChat`.
7. **Profil dangereux (overallSafe = false)** : Même pour une mission simple (conversation), le statut général du modèle impose un blocage de sécurité immédiat si le modèle présente des régressions.

## Invariants Audit & Observability

- `modelSuitabilityChecked = true`
- `modelProfileFound = bool`
- `modelProfileCorrupt = bool`
- `modelProfileMatchedCurrentModel = bool`

Ces informations sont persistées dans la `MissionWorkspace` et le `CockpitStatusReport`, sans encombrer la vue par défaut, mais suffisamment pour que l'orchestrateur (ou l'humain) comprenne d'où vient la dégradation.
