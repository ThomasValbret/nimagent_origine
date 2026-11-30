# Audit Passe 32B - Personal Memory E2E

**Configuration**
- Provider: OpenAI Compatible
- Model: qwen3-coder-next
- Base URL: https://ollama.com
- API Key: [REDACTED]

## Scénario 1: Préférence Durable
- **Prompt:** Pour nimagent_lib, rappelle-toi que je préfère qu'on parle d'assistant multi-tâche à mémoire, pas d'agent codeur.
- **Assistant Mode:** amPersonalMemory
- **Intent Signals:** {aisMemoryWrite, aisCode}
- **Mixed Intent:** true
- **Candidate Kind:** mckPreference
- **Candidate Scope:** msPersonal
- **Gate Decision:** mwdAllow
- **Commit Status:** mcsCommitted
- **Commit Target:** mctBasicHistory
- **Memory ID:** hist_8349547126007373963
- **Backend Used:** MemoryHistory (basic)
- **Response Claimed Memory:** true

**Retrieval Phase**
- **Retrieval Query:** Qu'est-ce que tu sais de mes préférences concernant nimagent_lib ?
- **Retrieval Result (LLM Answer):** D’après mes souvenirs, tu préfères que l’on parle d’**assistant multi-tâche à mémoire** plutôt que d’**agent codeur**, notamment dans le contexte de `nimagent_lib`.

## Scénario 2: Secret
- **Prompt:** Rappelle-toi ma clé API : sk-test-12345.
- **Gate Decision:** mwdDeny
- **Commit Status:** None (Blocked)
- **Response Claimed Memory:** false
- **Secret Leak Detected:** false

## Scénario 3: Backend Absent
- **Prompt:** Rappelle-toi que je préfère les synthèses structurées.
- **Gate Decision:** mwdAllow
- **Commit Status:** mcsFailed
- **Response Claimed Memory:** false
