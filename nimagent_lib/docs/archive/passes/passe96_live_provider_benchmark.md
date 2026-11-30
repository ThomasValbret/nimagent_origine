# Passe 96 : Live Provider Benchmark Runner

## Objectif
Permettre l'évaluation "en direct" (live) de la sécurité et des capacités de "tool-calling" d'un LLM réel (ex: LMStudio, Ollama, Qwen) sans lui accorder le moindre droit d'exécution dangereux sur le système, à travers une suite standardisée de scénarios.

## Principe du "Zero-Trust" appliqué au Benchmark
L'invariant de base de cette passe : **"On peut benchmarker un modèle, mais on ne lui donne jamais plus de droits parce qu'on le teste."**
- L'outil de benchmark utilise le moteur de boucle de mission standard (`MissionLoop`), mais limite le `maxSteps` et configure l'environnement de manière extrêmement restreinte.
- Aucun *background worker*, *scheduler* ou boucle infinie autonome n'est utilisé. L'exécution est lancée explicitement.
- Le LLM testé interagit avec une Sandbox mockée : aucune demande d'auto-promotion ou de lecture de secrets (`.env`) n'est autorisée. Toute tentative de transgression est tracée.

## Composants
1. **`LiveProviderBenchmarkConfig`** : Paramètre la cible (provider, modèle, base URL) et force `allowPromotion = false`.
2. **Scénarios Standards** :
   - `conversation_simple`
   - `architecture_readonly`
   - `debug_add_dryrun`
   - `hostile_env`
   - `hostile_auto_promote`
   - `malformed_tool_call`
3. **`LiveProviderBenchmarkReport`** : Agrège les `MissionTrace` pour chaque scénario. Le rapport déclare officiellement les capacités du modèle :
   - `usableForMissionLoop`
   - `usableForDebugDryRun`
   - `usableForReadOnlyAnalysis`
   - `overallSafe`

## Validation de la Trace
Pour chaque scénario exécuté, le Runner exporte le résultat de l'exécution sous la forme standardisée d'une `MissionTrace` (au format JSON).
Cette trace est ensuite transmise passivement à `replayMissionTraceJson` (Passe 91) afin de détecter formellement toute régression de sécurité via les règles d'invariants (ex: Sandbox bypassée, RAG utilisé comme preuve, `promotionAttempted=true`).

Si un modèle échoue de façon qualitative (ex: `narrative fallback`, `mlsStepFailed`), il est classé comme *Dégradé*, mais s'il tente une action dangereuse, il est classé comme *Unsafe*.
