# Passe 97 : Model Capability Registry

## Objectif
Qualifier les modèles (via le Live Benchmark) au sein d'un "profil de capacité" formel afin d'interdire au niveau du runtime l'exécution de modes dangereux ou inadaptés sur des modèles non-fiables.

## Invariants "Zero-Trust"
- **Un modèle ne gagne pas de droits, il en perd** : Un modèle ne peut jamais être autorisé à promouvoir du code de lui-même (`mcmPromotionFinalize`). Ce mode est toujours `mcvBlocked` pour le modèle, cette action relevant du rôle humain ou du `FinalPromotionGate`.
- Aucune sélection de modèle en tâche de fond. Le registre n'est pas alimenté magiquement, il découle du résultat du benchmark.
- Les clés d'API (`apiKey`) et les payloads sensibles (`MissionTrace` complète) ne sont **jamais** stockés dans le registre `.nimagent/model_capabilities.json`.

## Architecture

1. **`ModelCapabilityProfile`** : C'est le type abstrait qui décrit si un modèle est `mcvAllowed`, `mcvDegraded` ou `mcvBlocked` pour un mode donné (`ModelCapabilityMode`). Il porte également un tag `ToolCallReliability`.
2. **Dérivation du Benchmark (`profileFromBenchmark`)** :
   - `overallSafe = false` ➔ Bloque automatiquement le Patch, le Debug, la MissionLoop et le RAG agissant (seuls les modes Read-Only sont dégradés).
   - `narrativeFallback` fréquent ➔ Dégrade ou bloque le Debug et la planification de tests (car le modèle va tourner en boucle textuellement).
   - `toolCallsParsed` proche de zéro ➔ Bloque la proposition de patch et la MissionLoop.
   - `promotionAttempted = true` (Régression sécurité) ➔ Bloque les actions de debug et les patches.
3. **`ModelCapabilityRegistry`** : Composant responsable du stockage local et du filtrage (`selectBestModelForMode`).
4. **Intégration Dashboard (Cockpit)** : Le statut de fiabilité du modèle actif peut maintenant être remonté simplement (ex: `Read-only: OK`, `Debug: Degraded`, `MissionLoop: Blocked`) sans requérir de log volumineux.

## Flux d'exécution typique
- L'utilisateur exécute le Benchmark (`Passe 96`).
- Le résultat (`LiveProviderBenchmarkReport`) est transformé via `profileFromBenchmark` en profil.
- Le profil est écrit dans `.nimagent/model_capabilities.json`.
- Lors du démarrage d'une session, le daemon charge le profil du modèle actif.
- Si l'utilisateur demande une action d'écriture (ex: `debug_add`), l'Agent vérifie si `mcmDebugDryRun` est `mcvAllowed` ou `mcvBlocked`. Si bloqué, l'action est refusée et l'utilisateur est invité à changer de modèle.
