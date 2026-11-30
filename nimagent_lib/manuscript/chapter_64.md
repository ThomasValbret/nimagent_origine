# Chapter 64 – Vue d'ensemble architecturale

## 🎓 Guide du débutant

Ce chapitre montre **comment tout s'assemble** : l'agent, la mémoire, les outils, le swarm, et le harness.

---

## Diagramme architectural

```
┌─────────────────────────────────────────────────────────────┐
│                         UTILISATEUR                          │
│                    (prompt, feedback)                          │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                         AGENT (ch. 10)                       │
│  ┌─────────────┐  ┌──────────────┐  ┌──────────────────┐  │
│  │  Memory     │  │   Provider   │  │   ToolRegistry   │  │
│  │  (ch. 15–23)│  │  (ch. 13–14) │  │   (ch. 24–27)    │  │
│  └─────────────┘  └──────────────┘  └──────────────────┘  │
│  ┌─────────────┐  ┌──────────────┐  ┌──────────────────┐  │
│  │  Runtime    │  │   Config     │  │   Hooks          │  │
│  │  (ch. 34)   │  │   (ch. 9)    │  │   (ch. 11)       │  │
│  └─────────────┘  └──────────────┘  └──────────────────┘  │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                         HARNESS (ch. 36)                     │
│  ┌──────────────────────────────────────────────────────┐  │
│  │  M1 Router → M2 State → M3 Gate → M4 Stop → M5 RL  │  │
│  │         ↓              ↓           ↓                  │  │
│  │      V1–V5        Latent State  Policy winner    TD   │  │
│  └──────────────────────────────────────────────────────┘  │
│  ┌─────────────┐  ┌──────────────┐  ┌──────────────────┐  │
│  │  M6 Memory  │  │  M7 Meta     │  │  M8–M17          │  │
│  │  (ch. 23)   │  │  (ch. 36)    │  │  (ch. 37–57)     │  │
│  └─────────────┘  └──────────────┘  └──────────────────┘  │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                         SWARM (ch. 28–32)                    │
│  ┌─────────────┐  ┌──────────────┐  ┌──────────────────┐  │
│  │  EventBus   │  │  SwarmActor  │  │  SwarmNode       │  │
│  │  (ch. 28)   │  │  (ch. 29)    │  │  (ch. 31)        │  │
│  └─────────────┘  └──────────────┘  └──────────────────┘  │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                         RÉSEAU (ch. 38, 42, 52)              │
│  ┌─────────────┐  ┌──────────────┐  ┌──────────────────┐  │
│  │  Dashboard  │  │  Messaging   │  │  Server TCP      │  │
│  │  HTTP       │  │  TCP+JSON+AES│  │  (ch. 42)        │  │
│  └─────────────┘  └──────────────┘  └──────────────────┘  │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                    SÉCURITÉ & RÉSILIENCE                      │
│  ┌─────────────┐  ┌──────────────┐  ┌──────────────────┐  │
│  │  Quantum    │  │  Validation  │  │  Résilience HTTP │  │
│  │  Crypto     │  │  JSON Schema │  │  (ch. 44)        │  │
│  │  (ch. 35)   │  │  (ch. 43)    │  │                  │  │
│  └─────────────┘  └──────────────┘  └──────────────────┘  │
│  ┌─────────────┐  ┌──────────────┐  ┌──────────────────┐  │
│  │  Kyber      │  │  Cognitive  │  │  Safety          │  │
│  │  (ch. 53)   │  │  Crypto     │  │  Invariants      │  │
│  │             │  │  (ch. 48)   │  │  (ch. 57)        │  │
│  └─────────────┘  └──────────────┘  └──────────────────┘  │
└─────────────────────────────────────────────────────────────┘
```

---

## Flux de données

### Cycle ReAct standard (sans harness)

```
Utilisateur → Agent.run(prompt)
              → Memory.addMessage(User, prompt)
              → Provider.generate(messages, toolsSchema)
                → LLM décide : réponse directe OU tool call
              → Si tool call :
                → ToolRegistry.callTool(name, args)
                → Résultat → Memory.addMessage(Tool, result)
                → Retour à Provider.generate()
              → Réponse finale → Memory.addMessage(Assistant, response)
              → Return response
```

### Cycle avec harness

```
Utilisateur → Agent.run(prompt)
              → M1 : Router analyse l'observation
              → M2 : State encode l'observation dans latent state
              → M3 : Gate choisit la politique (explorer/exploiter)
              → M4 : Stop vérifie les invariants de sécurité
              → M5 : RL met à jour les valeurs après PE
              → M6 : MemoryManager récupère le contexte pertinent
              → M7 : Meta choisit le mode cognitif
              → Provider.generate(messages, toolsSchema)
              → Si tool call : M4 re-vérifie, M5 apprend
              → Réponse finale
```

### Communication swarm

```
Agent A ──publish──→ EventBus ──broadcast──→ Agent B (subscribed)
                                              Agent C (subscribed)
                                              Agent D (not subscribed → ignore)

SwarmNode A ──gossip──→ SwarmNode B ──gossip──→ SwarmNode C
     ↑_________________________________________________|
```

---

## Couches et responsabilités

| Couche | Modules | Responsabilité |
|---|---|---|
| **Interface** | Agent, Dashboard, HITL | Interagir avec l'utilisateur |
| **Cognition** | Harness M1–M17 | Décider, apprendre, contrôler |
| **Mémoire** | MemoryHistory, Vector, Episodic, Semantic, Working, Procedural, Prospective, Letta, M6 | Stocker et récupérer |
| **Action** | ToolRegistry, llmTool, Permissions, Builtin | Exécuter des outils |
| **Perception** | Providers (Ollama, OpenAI, Claude, Gemini, llama.cpp, LM Studio) | Communiquer avec les LLM |
| **Communication** | EventBus, Actor, Node, Network (TCP, Messaging, Server) | Coordination multi-agents |
| **Sécurité** | Quantum Crypto, Kyber, Validation, Résilience, Safety Invariants, Action Validator | Protéger et auditer |
| **Infrastructure** | Async Compat, JSON Compat, HTTP Compat, Error Handling, Logger, Trace | Faire fonctionner tout le reste |

---

## Décisions architecturales clés

### 1. Typage statique

Tout est typé à la compilation. Un `Message` est un `Message`, pas un dictionnaire vague. Cela attrape les erreurs avant l'exécution.

### 2. Async/await natif

Tous les appels I/O (LLM, DB, réseau) sont async. L'agent ne bloque jamais le thread.

### 3. Mémoire modulaire

Chaque type de mémoire est indépendant. Vous pouvez utiliser `MemoryHistory` seul, ou ajouter `InMemoryStore` pour le RAG, ou activer toute la pile M6.

### 4. Harness optionnel

Le harness M1–M17 est une couche cognitive avancée. Un agent basique fonctionne sans harness. L'activation est progressive.

### 5. Swarm décentralisé

Pas de master central. Chaque agent est autonome. Le EventBus est pub/sub, pas client/serveur.

### 6. Compatibilité progressive

Les couches `async_compat`, `json_compat`, et `http_compat` permettent de migrer d'un backend à l'autre sans modifier le code métier.

---

## Anti-patterns à éviter

| Anti-pattern | Pourquoi c'est mauvais | Solution |
|---|---|---|
| Créer un `Agent` sans `ToolRegistry` | L'agent ne pourra jamais utiliser d'outils | Toujours associer un registry |
| Ignorer `toolsSchema` | Le LLM ne sait pas que des outils existent | Passer `toolsSchema` à `generate()` |
| Modifier `MemoryHistory` directement | Risque de désynchronisation | Utiliser `addMessage()` |
| Négliger M4 (Safety) | Actions dangereuses non bloquées | Activer `slStandard` minimum |
| Oublier `saveToDisk` | Perte de mémoire entre sessions | Appeler à la fin de chaque session |
| Hardcoder la clé API | Risque de fuite | Utiliser `getApiKey()` |
| Bypasser le harness | Perte des avantages cognitifs | Connecter via hooks |

---

## Évolution future

Ce manuel couvre l'état actuel de la bibliothèque (63 chapitres, 93 fichiers source). Les sections "Idées d'amélioration" dans chaque chapitre listent les évolutions possibles. Les axes principaux sont :

1. **Apprentissage automatique** : M5 avec vraie backpropagation, M16 avec entraînement sur corpus
2. **Swarm autonome** : Auto-topologie, consensus BFT, économie de tokens
3. **Multi-modal** : Vision, audio, via les providers
4. **Edge deployment** : Compilation WASM, modèles quantifiés
5. **Sécurité renforcée** : HSM, QKD, blockchain anchoring

---

*Ce chapitre est la synthèse architecturale du manuel. Pour comprendre chaque composant en profondeur, consultez les chapitres spécialisés référencés ci-dessus.*

---

*Voir aussi : Chapitre 59 (Index des modules), Chapitre 61 (Quick Reference Card), Chapitre 62 (Démarrage en 5 minutes).*