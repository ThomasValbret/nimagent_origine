---
id: nimagent
type: entity
last_updated: "2026-05-14"
---
# nimagent

> **Summary**: Façade SDK — point d'entrée unique important et ré-exportant tous les modules.

## Location
`src/nimagent.nim`

## Exports complets
**Core**: `nimagent/messages`, `nimagent/config`, `nimagent/agent`, `nimagent/core/security`
**Providers**: `nimagent/providers/{base, anthropic, gemini, llamacpp, lmstudio, ollama, openai_compatible}`
**Memory**: `nimagent/memory/basic_memory`
**Tools**: `nimagent/tools/{registry, macros, permissions, builtin}`
**Runtime**: `nimagent/runtime/{errors, hooks, trace}`
**Skills**: `nimagent/skills/skill_manager`
**Validation**: `nimagent/validation/json_schema`
**Utils**: `nimagent/utils/{async_compat, json_compat, http_compat}`

## Construction d'agents — Patterns SDK

### 1. Agent chat minimal
```nim
import nimagent
let provider = newOllamaProvider()
let agent = newAgent("Eve", provider)
waitFor agent.chat("Bonjour")
```

### 2. Agent automation navigateur
```nim
let agent = newAgent("Vision", provider)
agent.addModality(modVision)
agent.tools.register(takeScreenshotTool())
```

### 3. Agent non reconfigurable (frozen)
```nim
var cfg = defaultConfig()
cfg.allowedRuntimeConfigs = {}
let agent = newAgent("Frozen", provider, config = cfg)
nim c -d:release agent.nim
```

### 4. Deep agent reconfigurable
```nim
agent.allowedRuntimeConfigs = {cfgSecurity, cfgModel, cfgProvider, cfgVision, cfgHeartbeat}
```
Accepte JSON dynamique:
```json
{"securityLevel": "secCognitif", "model": "gpt-4o", "provider": {"baseUrl":"...", "model":"llama3"}}
```

## Compilation
`nim c src/nimagent.nim` — librairie.

## Évolution
- 2026-05-14 — `AgentConfig` : suppression du champ `model` (niveau provider uniquement), ajout de `compactThreshold: float` (défaut 0.8) et `keepCount: int` (défaut 12)
- 2026-05-14 — Suppression du dossier `src_svg/` (duplication complète de `src/`) et des artefacts `.ipynb_checkpoints/`

---
*Last updated: 2026-05-14*
