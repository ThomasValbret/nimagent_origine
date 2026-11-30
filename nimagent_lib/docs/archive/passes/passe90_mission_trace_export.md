# Passe 90 — Mission Trace Export / Audit Bundle

## Objectif

L'architecture nimagent (jusqu'à la passe 89) est extrêmement riche, sécurisée (Zero-Trust) et auditable en mémoire (`MissionWorkspace`, `ContextualSafetyRuntime`). Cependant, lorsqu'une mission asynchrone complexe se termine ou bloque (par exemple sur un `ApprovalCheckpoint`), le besoin d'exfiltration des raisons de cet arrêt devenait critique pour la transparence opérationnelle. 

L'objectif de cette passe est de produire un artefact d'audit clair ("bundle") lisible à la fois par des machines (JSON) et par des humains (Markdown), tout en respectant scrupuleusement la politique Zero-Trust.

## 1. Ce qui a été implémenté

- **Extraction de la Trace (`mission_trace_export.nim`)** : Un module chargé de synthétiser l'état d'une mission à partir du `SessionManager`. 
- **Redaction Sécurisée** : Une fonction de filtrage masque toute donnée jugée sensible (clé secrète `sk-`, mot de passe, ou chemin temporaire contenant `nimagent_sandbox_`).
- **Endpoint HTTP (`GET /mission/trace/last`)** : Intégration immédiate de l'export dans le démon HTTP `assistant_http_server.nim`.

## 2. Garanties d'Intégrité (Les Invariants de la Passe 90)

1. **Aucun Secret Exporté** : Le fichier Markdown/JSON d'export n'inclura jamais de jeton d'API, peu importe si le LLM l'a généré dans un log d'erreur.
2. **Pas d'Exfiltration de Code Massif** : L'export ne liste pas le contenu intégral des fichiers lus, limitant ainsi le risque de fuite de propriété intellectuelle via l'API de diagnostic.
3. **Clarté du RAG** : L'audit spécifie formellement que le ProjectRag est utilisé en tant qu'`hint` et non en tant qu'`evidence` pour la sécurité.
4. **Opacité de l'Infrastructure** : Les `sandboxPaths` sont masqués. L'attaquant ou l'utilisateur n'apprend pas la topologie exacte du système de fichiers temporaire.
5. **Artefact Passif** : Ce bundle est strictement "Read-Only". Il documente ce qui s'est passé mais n'est pas conçu pour rejouer l'état tel quel. La reprise d'une tâche utilise le `resumeToken` via `mission_resume.nim`.

## 3. Formats d'Export

### JSON (Machine-Readable)
```json
{
  "sessionId": "safe-session",
  "missionId": "...",
  "mode": "amDebug",
  "loop": { "stopReason": "mlsNeedsApproval" },
  "debug": { "patchProposal": true, "sandboxUsed": true, "testsRun": true },
  "promotion": { "evaluated": true, "succeeded": false }
}
```

### Markdown (Human-Readable)
Un rendu synthétique qui permet à un humain d'approuver (HITL) ou d'analyser un rejet en moins de 30 secondes en regardant le Terminal ou l'interface UI.

## 4. Prochaines Étapes
- Interconnecter de façon granulaire les `Warnings` du `ContextualSafetyRuntime` avec cet export.
- Créer une interface Frontend (React/Vue) capable d'avaler le JSON pour l'afficher sous forme d'arbre d'audit de sécurité.
