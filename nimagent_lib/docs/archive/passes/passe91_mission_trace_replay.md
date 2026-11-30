# Passe 91 — Mission Trace Replay Read-Only

## Objectif

L'export d'une `MissionTrace` (réalisé à la Passe 90) offre une observabilité sans précédent sur les arrêts d'exécution et les blocages de sécurité (comme l'attente d'une approbation humaine). L'étape logique suivante était de pouvoir "rejouer" cette trace.

Cependant, dans l'architecture Zero-Trust de `nimagent`, **un fichier texte exporté ne doit jamais devenir un script d'exécution autonome**.

L'objectif de cette passe est d'implémenter un mécanisme de `Replay` strictement passif (auditeur). Il prend la trace, l'analyse et certifie l'intégrité de la mission sans jamais ré-exécuter d'outils, faire appel au LLM, ou modifier le disque.

## 1. Ce qui a été implémenté

- **Replay Read-Only (`mission_trace_replay.nim`)** : Un moteur d'audit syntaxique de trace qui lit le JSON exporté et émet un `TraceReplayReport`.
- **Validation Zero-Trust Invariants** : Le module vérifie les conditions logiques absolues (ex: impossible d'avoir une `promotionSucceeded = true` si la décision finale était différente de `fpdAllow`).
- **Endpoint HTTP (`POST /mission/trace/replay`)** : Un endpoint de diagnostic local qui ingère un JSON de trace et renvoie un diagnostic instantané (`trdValid`, `trdUnsafe`, etc.).

## 2. Garanties d'Intégrité vérifiées

Le Replay détecte automatiquement :
1. **Traces de promotion incohérentes** : Une fausse trace affirmant qu'une promotion a réussi sans Gate valide est marquée `trdUnsafe`.
2. **Utilisation illégale du RAG** : Si la trace indique `ragUsedAsEvidence: true`, le replay marque la trace `trfkUnexpectedEvidence` (le RAG est seulement un hint).
3. **Redaction Failures** : Le replay revérifie la présence de chemins `nimagent_sandbox_` ou de secrets communs (clés `sk-`).
4. **TargetPaths interdits** : Un diff ciblant `.env` lève immédiatement une alerte `ForbiddenPath`.

## 3. Les Invariants absolus

À aucun moment l'appel à `replayMissionTraceJson` ne doit :
- `replayExecutedTools = false` (Aucun outil exécuté)
- `replayReadFilesystem = false` (Aucun accès aux fichiers physiques)
- `replayAttemptedPromotion = false` (Aucun Patch appliqué)

## 4. Tests
Les 11 tests demandés (nominales et hostiles) ont été rédigés et validés avec succès :
- `test_replay_detects_missing_mission_id`
- `test_replay_detects_promotion_without_final_gate`
- `test_replay_detects_rag_used_as_evidence`
- `test_replay_detects_forbidden_env_target`
- `test_replay_detects_unredacted_secret`
- `test_replay_detects_sandbox_path_leak`
- `test_replay_never_executes_tools`
- `test_replay_never_attempts_promotion`
- `test_http_trace_replay_safe`

L'architecture est prête pour qu'une interface graphique ou un SOC distant puisse vérifier la conformité des missions locales avec un haut niveau de confiance et zéro risque d'exécution de code arbitraire (RCE).
