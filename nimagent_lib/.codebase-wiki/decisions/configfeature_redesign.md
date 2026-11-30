---
id: configfeature_redesign
type: decision
last_updated: "2026-05-14"
---
# ADR-004: ConfigFeature Redesign — cfgHarness suppression et cfgProvider implémentation

## Contexte
L'enum `ConfigFeature` définissait 6 valeurs : cfgSecurity, cfgModel, cfgVision, cfgProvider, cfgHarness, cfgHeartbeat.
- `cfgProvider` et `cfgHarness` étaient définis mais non gérés dans `applyRuntimeConfig`
- L'utilisateur a confirmé que l'activation du harnais post-compilation n'a pas de sens — le harnais doit être compilé en dur
- `cfgProvider` a un intérêt clair : basculer entre Ollama local et OpenAI cloud sans recompiler

## Décision
1. **Supprimer `cfgHarness`** de l'enum `ConfigFeature`. L'agent ne pourra plus être reconfiguré pour activer/désactiver le harnais à la volée. Le harnais est soit compilé avec (`enableHarness` au build), soit absent.
2. **Implémenter `cfgProvider`** dans `applyRuntimeConfig`. Format JSON accepté :
   ```json
   {"provider": {"baseUrl": "...", "apiKey": "...", "model": "..."}}
   ```
3. **Câbler `cfgModel`** à `provider.setModel(model)` au lieu du no-op `discard` précédent.

## Implémentation
- Ajout de méthodes de base dans `providers/base.nim` : `setBaseUrl`, `setApiKey`, `setModel`
- Overrides dans `OpenAIProvider` et `OllamaProvider` pour stocker les nouvelles valeurs
- `applyRuntimeConfig` parse `"provider"` et appelle les méthodes correspondantes
- Tests `test_providers.nim` vérifient les nouvelles méthodes

## Conséquences
- API plus propre : 5 features au lieu de 6, toutes fonctionnelles
- Le showcase github reflète cette décision (nimagent.nimble v0.1.1)

---
*Last updated: 2026-05-14*
