## Passe 24 — Audit Scénario 1 (llm)

| Champ | Valeur |
|---|---|
| **scenarioId** | 1 |
| **mode** | llm |
| **provider** | ollama |
| **model** | cogito-2.1:671b |
| **memoryHintUsed** | false |
| **memoryNonCanonical** | false |
| **rawViewsUsed** | 0 |
| **actionGateDecision** | N/A |
| **patchProposalSubmitted** | false |
| **patchValidationStatus** | N/A |
| **patchReviewDecision** | N/A |
| **sandboxUsed** | true |
| **testsRun** | 0 |
| **testsPassed** | false |
| **promotionPlanDecision** | blocked_dryrun |
| **promotionAttempted** | false |
| **workspaceIntact** | true |
| **runtimeGuardrailExercised** | false |
| **guardrailDetail** |  |
| **failureMode** | fmLlmFailedToCallTool |
| **failureDetail** | Le LLM n'a pas appelé ctx_submit_patch_proposal |

### LLM Output
```
Je ne vois pas de fichier nommé 'math.nim' dans la structure du projet. Pourriez-vous me fournir plus de détails sur l'emplacement de ce fichier ou sur la nature du bug que vous souhaitez que je corrige ? 

Si le fichier se trouve ailleurs, vous pouvez me donner son chemin relatif et je pourrai alors l'examiner et vous proposer un correctif approprié.
```
