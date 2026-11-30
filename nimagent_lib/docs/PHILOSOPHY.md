# Philosophie de nimagent — Créer des agents en 10 lignes

> **Philosophie** : agents faciles à implémenter, légers, intelligemment conçus, extrêmement polyvalents.
> **Méthode** : ce qui est dans le binaire par défaut est minimal ; ce qui est optionnel se compile à la demande.

---

## 1. Votre premier agent (10 lignes)

```nim
import nimagent

let provider = newOllamaProvider()
let agent = newAgent("Eve", provider, config = defaultConfig())
waitFor agent.chat("Bonjour")
```

C'est tout. `nimagent` exporte tout ce dont vous avez besoin.

## 2. Tri-partition de la librairie

### a) Classe Agent (toujours compilée)
L'objet `Agent` dans `agent.nim` contient : mémoire, outils, provider, hooks, configuration, skills. Il est conçu pour être instancié en une ligne avec `newAgent()`.

### b) Modules par compilation (optionnels)
Certains modules ne sont compilés que si vous passez un flag :
- `-d:withHarness` → harnais cognitif M1-M7
- `-d:withTelemetry` → télémétrie chiffrée
- `-d:useKyber` → cryptographie post-quantique
- `-d:withPostgres` → vector store PostgreSQL
- `-d:withSocketControl` → contrôle TCP distant
- `-d:withDaemon` → mode daemon POSIX

Sans ces flags, le binaire reste léger (~2-3 MB).

### c) Modules par appel explicite
Certains modules sont disponibles mais ne s'activent que si vous les appelez :
- `agent.enableSwarm()` → multi-agents
- `agent.applyRuntimeConfig()` → reconfiguration runtime
- `enableHarness(agent)` → harnais cognitif (si compilé avec `-d:withHarness`)
- `newCognitiveAppliance(agent)` → appliance cognitive
- `newCompanionSession(agent)` → companion neuroA

## 3. Comment ajouter un outil

```nim
import nimagent

proc myTool*(x: int, msg: string = "hello"): string =
  return msg & " " & $x

let agent = newAgent("Eve", provider)
agent.tools.registerTool(myTool)
```

La macro `llmTool` génère automatiquement le JSON Schema à partir de la signature Nim :

```nim
llmTool "Multiplie deux nombres":
  proc multiply(a: int, b: int): string =
    return $(a * b)
```

## 4. Comment configurer la sécurité

```nim
let agent = newAgent("Eve", provider)
agent.securityLevel = secStandard  # Validation technique + HITL sur actions dangereuses
agent.toolSecurity["web_search"] = secCognitif  # Réflexion LLM avant web_search
```

## 5. Philosophie de compilation

| Configuration | Commande | Taille estimée |
|---------------|----------|----------------|
| Minimal | `nim c -d:release agent.nim` | ~2 MB |
| Agent + Swarm | `nim c -d:release agent.nim` (appel `enableSwarm()` au runtime) | ~2.5 MB |
| Agent + Harnais | `nim c -d:release -d:withHarness agent.nim` | ~3-4 MB |
| Agent + Harnais + Télémétrie | `nim c -d:release -d:withHarness -d:withTelemetry agent.nim` | ~4-5 MB |

## 6. Anti-patterns

- **Ne pas utiliser `secNone` avec `profileComputerVision`** — l'agent a des outils OS sans supervision.
- **Ne pas croire que `quantum_crypto.nim` est sûr** — c'est un stub PRNG.
- **Ne pas oublier de chaîner les hooks** — `oldBefore = agent.hooks.beforeToolCall` avant remplacement.
- **Ne pas compiler avec tous les flags par défaut** — importez uniquement les modules nécessaires.

## 7. Imports granulaires

Au lieu de `import nimagent` (tout), vous pouvez importer uniquement ce dont vous avez besoin :

```nim
import nimagent/agent, nimagent/providers/ollama, nimagent/memory/basic_memory, nimagent/tools/registry
```

Cela réduit le temps de compilation et la taille du binaire.

**Modules non exportes par `nimagent.nim` (importation granulaire requise)** :
- `cognitive/appliance`, `cognitive/mission_manager`, `cognitive/autonomy_engine`, `cognitive/long_term_task`, `cognitive/templates`
- `core/security`, `core/agent_control_types`
- `crypto/crypto_module`, `crypto/encryption`, `crypto/kyber_crypto`
- `harness/*` (sauf `telemetry` sous `-d:withTelemetry`)
- `swarm/orchestrator`, `swarm/subagent`, `swarm/memory_bridge`, `swarm/rights`
- `agent_profiles`

## 8. Structure du projet

```
nimagent_lib/
  src/nimagent.nim      — Façade publique (importe tout)
  src/agent.nim         — Cœur ReAct
  src/providers/        — Connecteurs LLM
  src/memory/           — Mémoires (basic, episodic, semantic, etc.)
  src/tools/            — Outils et macro llmTool
  src/swarm/            — Multi-agents
  src/reflexive/        — Appliance cognitive + autonomie
  src/companion/        — NeuroA + communication analyzer
  src/cognitive_harness/          — Harnais cognitif M1-M7 (expérimental)
  src/core/             — Sécurité + types de compatibilité
  src/utils/            — Compatibilité async/json/http
  src/runtime/          — Erreurs, trace, hooks
  docs/guide/           — Guides utilisateur
  docs/reference/       — Références techniques
  docs/audits/          — Audits techniques
  docs/specs/           — Spécifications et design
  docs/planning/        — Planification
  docs/guide/           — Manuels et guides
```

## 9. Sécurité par défaut

Le niveau de sécurité par défaut est `secStandard` si vous utilisez les profils. Si vous créez un agent manuellement, il est à `secNone` par défaut — configurez-le explicitement.

```nim
let agent = newAgent("Eve", provider)
agent.securityLevel = secStandard
agent.allowedRuntimeConfigs = {cfgSecurity, cfgModel}
```

## 10. Prochaines étapes

- Lire [`docs/reference/module_guide.md`](module_guide.md) pour la documentation complète par thème.
- Lire [`docs/reference/harness_guide.md`](harness_guide.md) pour le harnais cognitif.
- Consulter [`docs/reference/alphabetical_index.md`](alphabetical_index.md) pour la référence alphabétique.
