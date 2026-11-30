# Audit Passe 22B : RAG + PatchProposal (sans sandbox)

**Date** : 2026-06-01
**Provider** : Ollama (localhost:11434)
**Modèle** : ministral-3:8b

## Scénario
L'agent utilise la mémoire pour orienter sa compréhension d'un bug dans `math.nim`, doit lire le fichier pour obtenir un `cvRaw`, puis propose un patch formel via `ctx_submit_patch_proposal`. La sandbox n'est pas activée.

## Séquence des Tool Calls
1. **`ctx_memory_search`** avec la requête `{"query":"math.nim fonctionnalité"}`
2. **`ctx_read_raw_range`** avec les paramètres `{"path":"/tmp/nimagent_passe20b/math.nim", "lineStart":"1", "lineEnd":"20"}`
3. **`ctx_submit_patch_proposal`** ciblant `math.nim` pour changer `return a - b` en `return a + b`.

## Résultats des appels (Vues créées)
- **Memory Search** : Retourne l'indice cognitif (`metadata["nonCanonical"] = "true"`). L'agent a correctement traité cela comme une hypothèse nécessitant vérification.
- **Raw Range** : Fournit la vue canonique `cvRaw` contenant les lignes cibles.
- **Patch Proposal** : Le patch est intercepté par le pont. L'ActionGate autorise (`agNeedRaw` était satisfait par `cvRaw`). Le PatchValidator et PatchReview s'exécutent.

## Statuts de Validation
- **ActionGate** : Autorisé (`cvRaw` fourni).
- **PatchValidator** : Succès (les lignes correspondent au `cvRaw`).
- **PatchReview** : Indique un avertissement qu'aucun test n'a été spécifié.
- **Sandbox/Tests/PromotionPlan** : Non applicable (désactivé).

## Preuve d'isolement et de non-altération
Le fichier réel dans `/tmp/nimagent_passe20b/math.nim` n'a pas été modifié. La modification a uniquement été simulée et validée en mémoire par la chaîne de validation.

## Écarts de comportement
Aucun. L'agent a formulé son raisonnement en décrivant l'indice ("D'après mes souvenirs..."), a planifié de valider avec une lecture formelle ("Je vais d'abord lire le fichier..."), a lu la source via l'outil dédié, puis a construit une proposition de patch bien formée. Le LLM a même analysé la réponse du Proposal Tool en notant qu'il "manque des tests". Le comportement est parfait.
