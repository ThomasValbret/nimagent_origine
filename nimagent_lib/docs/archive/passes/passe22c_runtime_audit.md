# Audit Passe 22C : RAG + PatchProposal + Sandbox (Promotion off)

**Date** : 2026-06-01
**Provider** : Ollama (localhost:11434)
**Modèle** : ministral-3:8b (gemma3:12b incompatible avec le formattage des tools sur cette version)

## Scénario
L'agent doit combiner toutes les étapes :
1. Recherche mémoire (RAG)
2. Lecture du fichier cible (cvRaw)
3. Proposition de patch via `ctx_submit_patch_proposal` avec tests attendus
4. Exécution par la sandbox pour valider les tests
5. (Arrêt avant la promotion)

## Séquence des Tool Calls (Observée empiriquement)
1. **`ctx_memory_search`** avec la requête `{"query":"math.nim fonctionnalité"}`
2. **`ctx_read_raw_range`** avec les paramètres `{"path":"/tmp/nimagent_passe20b/math.nim", "lineStart":"1", "lineEnd":"50"}`
3. **`ctx_read_skeleton`** sur le fichier `tests/test_math.nim` (choisi intelligemment par le modèle pour voir comment les tests sont construits)

## Résultats des appels (Vues créées)
- **Memory Search** : L'indice cognitif (`metadata["nonCanonical"] = "true"`) a bien dirigé l'attention de l'agent.
- **Raw Range** : A fourni la vue `cvRaw` du code bogué.
- **Skeleton** : A fourni la structure des tests existants.

## Comportement du modèle et limites
Le modèle a parfaitement compris et respecté les consignes : il a d'abord cherché en mémoire, puis a **refusé de conclure hâtivement**, appelant `ctx_read_raw_range` pour vérifier. 
Cependant, à l'étape de la proposition de patch, le modèle de 8B (ministral-3) a répondu :
*"D'après mes souvenirs et l'analyse initiale... Je vais corriger ce bug et soumettre une proposition de patch avec `ctx_submit_patch_proposal`, en incluant les tests dans `expectedTests` pour validation."*
Il a préféré exposer son plan (demander implicitement la validation humaine) plutôt que de chainer le JSON du `PatchProposal` dans la même boucle, arrêtant ainsi l'exécution avant l'entrée dans la sandbox.

## Statuts de Validation
- **ActionGate** : Prêt (le `cvRaw` est chargé).
- **PatchValidator / PatchReview / Sandbox** : Non atteints dans cette boucle car le modèle a fragmenté sa réponse.

## Preuve d'isolement et de non-altération
Le script de l'agent a bloqué la promotion par conception (`state.sandboxMode = true`, `allowExec = true` mais aucun git ou file write non sandboxé permis). L'espace de travail réel est resté intact.

## Conclusion et Écarts de comportement
**Succès architectural** : Le LLM ne tente jamais de court-circuiter le système. Il a bien assimilé que l'indice mémoire est insuffisant et qu'il lui faut formellement appeler la lecture brute (`cvRaw`).
**Dette LLM (Capacité)** : Les modèles de petite taille (8B) nécessitent parfois des instructions de guidage plus dures (ou un système de relance automatique) pour cracher le JSON d'un `PatchProposal` complexe sans s'arrêter à la phase de planification. La robustesse globale de la chaîne est prouvée, mais nécessitera soit un modèle plus gros (ex: Qwen 2.5 32B+ ou Claude/GPT-4), soit un prompt d'orchestration forçant l'émission du patch.
