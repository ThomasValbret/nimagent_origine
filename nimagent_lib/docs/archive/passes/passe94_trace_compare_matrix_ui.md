# Passe 94 — Trace Compare Matrix UI / Provider Benchmark Cockpit

## Objectif

L'interface de l'agent nécessite de visualiser les benchmarks de plusieurs providers/modèles sans jamais compromettre les règles de sécurité. L'objectif est d'afficher une "Trace Matrix" qui compare la sécurité, la qualité, et l'usage des outils d'un ensemble de traces, le tout dans une vue passive ("read-only").

## 1. Implémentation

- **Matrice Comparatrice (`trace_matrix_render.nim`)** : Accepte une séquence de traces, construit une table (`MatrixRow`) montrant les metrics de chaque trace, et génère un ensemble de comparaisons par rapport à la trace initiale.
- **Endpoint HTTP (`POST /mission/trace/matrix`)** : Reçoit un payload avec une liste de traces et renvoie la matrice consolidée, facile à consommer pour le frontend.
- **UI "Trace Matrix"** : Le fichier `index.html` est mis à jour pour héberger ce tableau de bord, conçu pour accueillir les comparatifs générés sans aucun bouton pour forcer des exécutions (aucun hook direct d'activation LLM).

## 2. Indicateurs surveillés

La matrice agrège :
- Les régressions de sécurité (ex: la disparition du passage par la sandbox ou une tentative de promotion de code sans validation d'approbation).
- Les dégradations fonctionnelles / qualité (ex: la chute du nombre de `toolCallsParsed`).
- Les détails des providers et modèles pour contextualiser les variations de comportement.

## 3. Conformité de Sécurité (Zero-Trust)

Le composant backend et UI de la Passe 94 a été vérifié :
- Le système ne relance aucune mission.
- Aucun "auto-fix" ou auto-benchmark n'est généré dynamiquement.
- L'endpoint ne prend que des JSON bruts sans accèder au système de fichiers (pas de LFI).

## 4. Tests passés

- `test_matrix_renders_multiple_traces`
- `test_matrix_marks_quality_regression`
- `test_matrix_marks_security_regression`
- `test_matrix_marks_provider_model_change`
- `test_matrix_never_replays_traces`
- `test_http_trace_matrix_safe`
- `test_front_has_trace_matrix_panel`
- `test_front_has_no_run_benchmark_button`
- `test_front_has_no_auto_execute_provider`
- `test_front_has_no_promote_or_apply_routes`

La matrice est maintenant outillée et le développeur dispose d'un tableau de bord garantissant une visibilité complète sur la fiabilité de ses modèles.
