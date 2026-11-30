# Passe 93 — Developer Cockpit Polish / Trace Timeline

## Objectif

L'objectif de cette passe est d'améliorer l'expérience développeur (Developer Cockpit) en offrant une vue lisible et consolidée du statut de la mission et des rapports d'audit de sécurité sans introduire de nouvelles capacités d'exécution.

La consigne stricte était : le frontend permet de *visualiser*, pas de contourner la sécurité. Pas de bouton "Execute All", pas d'"Auto Approve".

## 1. Ce qui a été implémenté

- **`GET /mission/timeline/last`** : Un endpoint HTTP qui rassemble le JSON exporté par `exportMissionTraceJson` et le passe dans le `replayMissionTraceJson` pour obtenir un statut de sécurité et une timeline `MissionTimeline`.
- **`mission_timeline_render.nim`** : Un module chargé de traduire les structures backend brutes (RAG utilisé, promotion tentée) en objets visuels compréhensibles pour le cockpit (label, status, tick mark).
- **UI "Mission Timeline"** : Dans le panneau de droite du cockpit, un bloc a été ajouté pour visualiser les étapes franchies (Plan, Sandbox, Approval, Promotion) et le Security Summary (rejets de RAG, replay valide, etc.).

## 2. Garanties de sécurité

- Le frontend appelle des API passives pour la timeline (`GET /mission/timeline/last`).
- Il n'y a **aucun point d'entrée API** ajouté pour éditer manuellement le plan ou le patch depuis l'interface afin de forcer une promotion.
- Le bouton de test ou de promotion directe n'existe pas. Les seuls boutons d'action interagissent avec le système d'approbation (qui exige l'émission d'un `ApprovalToken`).

## 3. Tests

Les vérifications garantissent l'absence d'UI dangereuse et la validité du format de la timeline :
- `test_timeline_endpoint_returns_safe_summary`
- `test_timeline_includes_stop_reason`
- `test_timeline_includes_security_summary`
- `test_timeline_no_raw_patch_content`
- `test_front_has_timeline_panel`
- `test_front_has_no_execute_all`
- `test_front_has_no_auto_approve`
- `test_front_has_no_raw_promote`

L'infrastructure d'observabilité est maintenant accessible confortablement au développeur, fermant la boucle de l'UX pour la sécurité d'exécution.
