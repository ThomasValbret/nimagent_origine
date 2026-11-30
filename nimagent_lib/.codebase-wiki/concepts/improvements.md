---
id: improvements
type: concept
last_updated: "2026-05-14"
---
# Améliorations à apporter — nimagent SDK

> Feuille de route technique et fonctionnelle. 15 propositions organisées par priorité, avec pourquoi, comment, complexité et bloqueurs.

---

## Priorité : 🔴 Critique (bloquant pour production)

---

### 1. Gateway TLS/Encryption
**ID**: `GW-001` | **Module** : `src/gateway/server.nim`, `src/harness/kyber_crypto.nim`

**Pourquoi** : Le gateway HTTP actuel est en clair. Toute communication agent↔plateforme est interceptable. Pour une vision "site + compte + socket crypté", le chiffrement est fondamental.

**Comment** :
1. Activer `-d:useKyber` qui expose `kyber_crypto.nim` (Kyber-768 KEM + dérivation AES-256 via SHA3-256)
2. Au handshake initial : échange de clés Kyber → secret partagé 32 bytes
3. Chiffrer toutes les requêtes HTTP avec AES-256-GCM via le secret partagé
4. Rotation des clés toutes les 24h (configurable)
5. Fallback : si `nim_kyber` non installé, refuser la connexion (pas de communication en clair)

**Complexité** : Élevée
**Bloqueurs** : `nim_kyber` et `nimcrypto` doivent être packages Nimble stables. `--threads:off` du gateway doit être résolu d'abord (les globals trace empêchent le threading).

**Exemple d'usage** :
```nim
# Serveur
gateway.startEncrypted(port = 8765, certFile = "agent.crt")

# Client Python
client = nimagent.EncryptedClient("wss://agent.nimagent.io:8765")
client.authenticate(jwt_token)
```

---

### 2. Gateway Auth/JWT
**ID**: `GW-002` | **Module** : `src/gateway/server.nim`

**Pourquoi** : Sans authentification, n'importe qui avec l'IP du gateway peut exécuter des outils sur la machine hôte. C'est une faille de sécurité critique.

**Comment** :
1. Middleware `authMiddleware` sur chaque endpoint (sauf `/health`)
2. Vérification JWT (RS256, clé publique de la plateforme)
3. Payload JWT contient `agent_id`, `user_id`, `permissions`
4. Si token invalide/expiré → HTTP 401
5. Rate limiting par `agent_id` (100 req/min par défaut)

**Complexité** : Moyenne
**Bloqueurs** : Besoin d'une bibliothèque JWT Nim stable (ex: `jwt` ou `nimjwt`).

---

## Priorité : 🟡 Haute (impact significatif)

---

### 3. Gateway WebSocket Streaming
**ID**: `GW-003` | **Module** : `src/gateway/server.nim`, `src/providers/base.nim`

**Pourquoi** : Actuellement le gateway attend la réponse complète du LLM avant de renvoyer. Pour une génération de 2000 tokens, l'attente est de plusieurs secondes sans feedback. Le streaming (token par token) est essentiel pour l'UX.

**Comment** :
1. Upgrade HTTP → WebSocket sur `/agent/stream`
2. Implémenter `generateStream` dans chaque provider (actuellement stub)
3. Parser SSE (Server-Sent Events) pour OpenAI/Anthropic
4. Émettre chaque chunk via WebSocket au client
5. Le client Python reçoit des `yield` générateurs

**Complexité** : Élevée
**Bloqueurs** : `generateStream` est un stub dans tous les providers. Nécessite un parser SSE et une gestion de reconnexion WebSocket.

**Exemple** :
```python
for chunk in client.stream_chat(prompt="Write a poem"):
    print(chunk, end="", flush=True)
```

---

### 4. Gateway Persistent Agents
**ID**: `GW-004` | **Module** : `src/gateway/server.nim`

**Pourquoi** : Aujourd'hui chaque requête `/agent/chat` crée un agent from scratch. L'historique est perdu entre deux requêtes. Pour un chatbot stateful, l'agent doit persister.

**Comment** :
1. `GatewayState.agents` devient un `Table[string, (Agent, lastActivity, ttl)]`
2. TTL par défaut : 5 minutes d'inactivité
3. Heartbeat du client : ping toutes les 30s pour garder l'agent vivant
4. Auto-save mémoire à la destruction TTL
5. API `POST /agent/create` retourne un `agentId` à réutiliser

**Complexité** : Moyenne
**Bloqueurs** : Gestion mémoire — un agent avec historique de 100 messages consomme de la mémoire. Risque de fuite si TTL mal géré.

---

### 5. Gateway Python Tool Bridge (Reverse RPC)
**ID**: `GW-005` | **Module** : `src/gateway/server.nim`, `python/nimagent/`

**Pourquoi** : L'écosystème Python a des milliers de bibliothèques (pandas, numpy, matplotlib). Un utilisateur Python devrait pouvoir exposer ses fonctions Python comme outils utilisables par l'agent Nim.

**Comment** :
1. Python lance un micro-serveur Flask/FastAPI local (port 9000)
2. Il expose ses fonctions avec JSON Schema auto-généré
3. Gateway Nim appelle ces endpoints via HTTP quand l'agent demande l'outil
4. Le schéma Python → JSON Schema peut utiliser `pydantic` ou `inspect.signature`

**Complexité** : Moyenne
**Bloqueurs** : Latence — appel HTTP Python <-> Nim ajoute 50-200ms par tool call. Pas adapté aux appels fréquents.

**Exemple** :
```python
# Python side
from nimagent_bridge import expose

@expose
@nimagent.llmTool("Analyze a CSV and return summary stats.")
def analyze_csv(path: str) -> str:
    df = pd.read_csv(path)
    return str(df.describe())

# Now the Nim agent can call analyze_csv as a tool
```

---

### 6. Provider Streaming Implementation
**ID**: `PROV-001` | **Module** : `src/providers/{openai_compatible,anthropic,ollama,lmstudio,llamacpp,gemini}.nim`

**Pourquoi** : `generateStream` lève `CatchableError` dans tous les providers. C'est un stub qui bloque toute UX temps réel.

**Comment** :
1. Pour OpenAI : parser SSE (`data: {...}\n\n`) depuis `https://api.openai.com/v1/chat/completions?stream=true`
2. Pour Anthropic : même approche SSE
3. Pour Ollama : endpoint `/api/generate` avec `stream: true`
4. Appeler `onChunk(chunk)` à chaque token reçu
5. Assembler les chunks pour retourner le `Message` final

**Complexité** : Moyenne (par provider)
**Bloqueurs** : Nécessite test avec vrais providers ou serveurs mock SSE.

---

### 7. Provider Retry/Timeout Standardization
**ID**: `PROV-002` | **Module** : `src/providers/base.nim`, `src/providers/ollama.nim`

**Pourquoi** : Seul Ollama a `maxRetries: 3`. OpenAI, Anthropic, Gemini n'ont aucun retry. Une panne réseau temporaire crashe l'agent.

**Comment** :
1. Extraire la logique retry d'Ollama dans `base.nim` comme `method generateWithRetry(...)`
2. Paramètres : `maxRetries`, `baseDelayMs`, `maxDelayMs`, `retryableErrors`
3. Backoff exponentiel : `delay = baseDelay * 2^attempt`
4. Timeout par requête : `timeoutMs` sur le HTTP client
5. Tous les providers héritent de ce comportement par défaut

**Complexité** : Faible
**Bloqueurs** : Aucun — code existant à factoriser.

---

### 8. Memory Vector Connector External
**ID**: `MEM-001` | **Module** : `src/memory/vector.nim`, nouveaux connecteurs

**Pourquoi** : `InMemoryStore` est limité à la RAM. Pour une base de connaissances de 10000+ documents, il faut une base vectorielle externe persistante.

**Comment** :
1. Définir une interface `VectorStoreConnector` avec `addDocument`, `search`, `delete`
2. Implémenter `ChromaDBConnector` (HTTP API Chroma)
3. Implémenter `QdrantConnector` (HTTP API Qdrant)
4. Implémenter `SQLiteVectorConnector` (extension `sqlite-vss` ou `vec0`)
5. L'utilisateur choisit via `agent.memory.vectorStore = newChromaDBConnector(url)`

**Complexité** : Moyenne
**Bloqueurs** : Nécessite des instances Chroma/Qdrant pour les tests d'intégration.

---

## Priorité : 🟢 Moyenne (qualité de vie)

---

### 9. Token Counter Tiktoken
**ID**: `TOK-001` | **Module** : `src/utils/token_counter.nim`

**Pourquoi** : `text.len div 4` est une heuristique grossière. Pour le chinois/japonais (1 caractère ≈ 1-3 tokens), cela sous-estime de 300%. La compaction de contexte peut alors échouer silencieusement.

**Comment** :
1. Package optionnel `nim-tiktoken` (ou implémentation native de `cl100k_base`)
2. `TiktokenCounter` hérite de `TokenCounter`
3. `count()` utilise le tokenizer exact du modèle (ex: GPT-4 → `cl100k_base`)
4. Fallback sur heuristique si package non installé
5. Batch counting optimisé pour swarm

**Complexité** : Moyenne
**Bloqueurs** : `nim-tiktoken` n'existe peut-être pas encore. Alternative : porter le Rust/Python tiktoken en Nim.

---

### 10. Cognitive LLM Decomposition
**ID**: `COG-001` | **Module** : `src/cognitive/appliance.nim`, `src/cognitive/templates.nim`

**Pourquoi** : `dsLLM` est un placeholder (`raise ValueError`). La décomposition heuristique/template est limitée aux patterns connus. Un objectif original ("Design a self-healing Kubernetes operator") ne matchera aucun template.

**Comment** :
1. Prompt structuré au LLM : "Décompose cet objectif en étapes JSON avec dependencies"
2. JSON Schema attendu : `[{"id": "s1", "description": "...", "dependsOn": [], "roleHint": "..."}]`
3. Validation du JSON (schema strict)
4. Si parsing échoue → fallback `dsHeuristic` avec log
5. Cacher les plans réussis comme nouveaux templates auto-générés

**Complexité** : Moyenne
**Bloqueurs** : Consommation API — chaque décomposition LLM coûte des tokens. À utiliser avec parcimonie (d'où `DecomposePolicy.allowLLM: false` par défaut).

---

### 11. Swarm Event-Driven Bus
**ID**: `SWA-001` | **Module** : `src/swarm/bus.nim`, `src/swarm/orchestrator.nim`

**Pourquoi** : Le polling `sleepAsync(100)` consomme du CPU inutilement et ajoute une latence de 100ms minimum entre chaque événement.

**Comment** :
1. Remplacer `sleepAsync(100)` par `asyncCondition` ou `Event`
2. Quand un sub-agent termine, il signale l'événement directement
3. L'orchestrateur `await` sur l'événement (zéro CPU quand inactif)
4. Latence : microsecondes au lieu de 100ms

**Complexité** : Moyenne
**Bloqueurs** : `asyncdispatch` a `asyncCondition` mais c'est expérimental. `chronos` a de meilleures primitives.

---

### 12. Modalités Audio/Video
**ID**: `MOD-001` | **Module** : `src/agent.nim`, nouveaux modules `src/modalities/`

**Pourquoi** : `AgentModality` définit `modSound`, `modSoundToSound`, `modVisionToVision` mais aucun n'est implémenté. C'est de la surface API morte.

**Comment** :
1. `modSound` : `sox`/`ffmpeg` pour capture audio, whisper.cpp pour STT, TTS provider pour synthèse
2. `modVision` : déjà partiellement implémenté (screenshot, OCR)
3. `modSoundToSound` : agent conversation vocal pur (ASR → LLM → TTS)
4. `modVisionToVision` : agent vidéo (frame extraction + vision model)

**Complexité** : Élevée
**Bloqueurs** : Dépendances système lourdes (ffmpeg, whisper.cpp). Non portable. À implémenter comme modules optionnels (`when defined(useAudio)`).

---

## Priorité : 🔵 Basse (polish et distribution)

---

### 13. CI/CD Pipeline
**ID**: `DEV-001` | **Module** : `.github/workflows/ci.yml`

**Pourquoi** : Aucune CI/CD. Les tests ne tournent pas automatiquement. Pas de vérification de compilation sur PR.

**Comment** :
1. GitHub Actions workflow `ci.yml`
2. Jobs : `nim check` sur tous les `.nim`, `nimble test`, `nimble examples`
3. Matrix OS : ubuntu-latest, macos-latest
4. Job release : compilation `-d:release` + upload binaires en artifact
5. Optionnel : `nimble install` test pour vérifier le packaging

**Complexité** : Faible
**Bloqueurs** : Aucun — GitHub Actions est gratuit pour les repos publics.

---

### 14. Package Distribution (nimble.directory)
**ID**: `DEV-002` | **Module** : `nimagent.nimble`, docs

**Pourquoi** : Le SDK n'est pas sur nimble.directory. Il n'est pas découvrable par la communauté Nim.

**Comment** :
1. Pousser `nimagent.nimble` sur GitHub avec tag semver
2. Soumettre à https://nimble.directory/
3. README poli (badges CI, installation, quickstart)
4. CHANGELOG.md suivant Keep a Changelog
5. Documentation nimdoc générée automatiquement

**Complexité** : Faible
**Bloqueurs** : Aucun — le nimble existe déjà.

---

### 15. Benchmark Suite
**ID**: `DEV-003` | **Module** : `tests/test_benchmark.nim`

**Pourquoi** : On ne mesure pas les performances. Latence par provider ? Tokens/seconde ? Overhead du harnais ? Sans chiffres, impossible d'optimiser.

**Comment** :
1. `test_benchmark.nim` avec `std/times`
2. Scénarios : chat simple, chat avec 5 tools, compaction, embedding
3. Métriques : latence (ms), throughput (tokens/s), mémoire (KB)
4. Comparaison provider par provider
5. Export JSON pour visualisation Grafana/Plotly

**Complexité** : Moyenne
**Bloqueurs** : Nécessite des clés API valides pour les providers cloud (coût).

---

## Bonus : Vision à long terme

### Plateforme nimagent.io
- Compte utilisateur + JWT
- Déploiement cloud d'agents (Docker)
- Dashboard web pour contrôle à distance
- Marketplace de skills/templates
- Facturation par token consommé

### Agent Mesh (réseau P2P)
- Agents communiquent entre eux via socket chiffré
- Découverte automatique (mDNS)
- Répartition de charge entre nœuds

---

*Page créée: 2026-05-14*
