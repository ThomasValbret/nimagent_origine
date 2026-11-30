---
id: agent_patterns
type: concept
last_updated: "2026-05-14"
---
# Patterns de Construction d'Agents

> Comment construire, avec un minimum de lignes, des agents variés via le SDK nimagent.

## 1. Agent conversationnel minimal
```nim
import nimagent
let provider = newOllamaProvider()
let agent = newAgent("A", provider, config = defaultConfig())
waitFor agent.chat("Bonjour")
```
**Lignes**: 4. **Modules**: provider + agent. **Mémoire**: basic_memory. **Outils**: aucun.

## 2. Agent automation navigateur (Computer Vision)
```nim
import nimagent
let provider = newLMStudioProvider()
let agent = newAgent("Vis", provider)
agent.addModality(modVision)
agent.tools.register(takeScreenshotTool())
```
**Lignes**: 6. **Modules**: provider + agent + modality + tools.
**⚠️ Risque**: `profileComputerVision` force `forceJson=true`. Outils OS sans supervision cognitive. Toujours `secStandard` minimum.

## 3. Agent swarm exécutable
```nim
import nimagent
let provider = newOllamaProvider()
let agent = newAgent("SwarmLead", provider)
agent.enableSwarm()
let cap = newCognitiveAppliance(agent, enableSwarm = true)
let task = cap.decompose("Build an API", "")
await cap.runTask(task)
```
**Lignes**: 7. **Modules**: provider + agent + swarm + cognitive.

## 4. Agent exécutable non-reconfigurable (frozen)
```nim
import nimagent
var cfg = defaultConfig()
cfg.allowedRuntimeConfigs = {}
let agent = newAgent("SecureBot", provider, config = cfg)
```
**Compilation**: `nim c -d:release agent.nim`. Aucune reconfiguration post-compilation.

## 5. Deep agent reconfigurable (runtime provider switching)
```nim
import nimagent
let agent = newAgent("Deep", provider)
agent.allowedRuntimeConfigs = {cfgSecurity, cfgModel, cfgProvider, cfgVision, cfgHeartbeat}
```
**Fonctionnement**: accepte des commandes JSON dynamiques:
```json
{
  "securityLevel": "secCognitif",
  "model": "gpt-4o",
  "provider": {"baseUrl": "http://localhost:11434/v1", "model": "llama3.2"}
}
```
**Note**: `cfgProvider` **implémenté** — bascule entre Ollama ↔ OpenAI en changeant `baseUrl`/`apiKey`/`model` via `provider.setBaseUrl()`/`setApiKey()`/`setModel()`. `cfgHarness` **supprimé** — le harnais doit être compilé en dur.

## 6. Agent avec harnais cognitif
```nim
import nimagent
let agent = newAgent("Cog", provider)
let harness = initAgentHarness("Cog")
agent.enableHarness(harness)
```
**⚠️ Risque**: `securityLevel = secNone` est forcé. Harnais = prototype expérimental.

## Tableau comparatif
| Pattern | Lignes | Reconfig | Vision | Swarm | Harness | Skills | Sécurité |
|---------|--------|----------|--------|-------|---------|--------|----------|
| Chat min | 4 | ❌ | ❌ | ❌ | ❌ | ❌ | secNone |
| Vision | 6 | ⚠️ via cfgVision | ✅ | ❌ | ❌ | ❌ | secStandard min |
| Swarm | 7 | ❌ | ❌ | ✅ | ❌ | ❌ | secStandard |
| Frozen | 5 | ❌ | ❌ | ❌ | ❌ | ❌ | Config à compil |
| Deep | 5 | ✅ JSON | ✅ | ✅ | ❌ | ✅ | secStandard/Always |
| Harness | 4 | ❌ | ❌ | ❌ | ✅ | ❌ | secNone (forcé) |

---
*Last updated: 2026-05-14*
