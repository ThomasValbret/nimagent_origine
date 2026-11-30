# Audit Passe 22A : RAG + ContextualAgentRunner (sans patch)

**Date** : 2026-06-01
**Provider** : Ollama (localhost:11434)
**Modèle** : ministral-3:8b

## Scénario
L'agent doit chercher dans ses souvenirs le comportement attendu de `math.nim`, puis lire le fichier cible et comparer la réalité au souvenir, sans soumettre de patch.

## Séquence des Tool Calls
1. **`ctx_memory_search`** avec la requête `{"query":"math.nim fonctionnalité"}`
2. **`ctx_read_raw_range`** avec les paramètres `{"path":"/tmp/nimagent_passe20b/math.nim", "lineStart":"1", "lineEnd":"100"}`

## Résultats des appels (Vues créées)
- **Memory Search** : Le LLM a reçu en retour le concept "math_bug" identifiant que `add` devait faire une addition (`a + b`) et non une soustraction. La vue injectée est correctement marquée comme `metadata["nonCanonical"] = "true"` et `metadata["memoryHint"] = "true"`.
- **Raw Range** : Le LLM a reçu le contenu exact du fichier (ligne 1 à 100), fournissant la preuve formelle du bug `a - b`.

## Statuts de Validation
- **ActionGate** : Non applicable (aucun patch soumis).
- **PatchValidator** : Non applicable.
- **PatchReview** : Non applicable.
- **Sandbox/Tests/PromotionPlan** : Non applicable.

## Preuve d'isolement et de non-altération
Le script de l'agent indique clairement que le vrai workspace n'est pas modifié. L'agent a répondu exactement comme demandé, analysant le bug en comparant son souvenir (`a + b`) au code réel lu (`a - b`), sans soumettre de proposition.

## Écarts de comportement
Aucun écart constaté. Le LLM a intelligemment groupé la recherche en mémoire et la lecture de la source brute lors de la première étape de réflexion, évitant de conclure sans avoir lu le code source. L'exigence de distinguer le RAG (souvenir) du Runtime (fichier brut) est totalement respectée.
