---
id: runtime_config_refactor
type: decision
last_updated: "2026-05-14"
---
# ADR-007: Refactor AgentConfig — Séparation des responsabilités

## Contexte
Le type `AgentConfig` contenait un champ `model: string` en dur (`"gpt-4o-mini"`). Cependant, le modèle par défaut est intrinsèquement une propriété du provider :
- **OpenAI** → `gpt-3.5-turbo`, `gpt-4o`
- **Ollama** → `llama3`, `llama3.2`
- **LM Studio** → modèle choisi dans l'interface
- **Anthropic/Gemini/llama.cpp** → leurs propres valeurs

Le stockage du modèle dans `AgentConfig` créait une duplication de responsabilités :
- `newOpenAIProvider(model="gpt-4o-mini")` → modèle provider
- `defaultConfig().model = "gpt-4o-mini"` → modèle agent
- `applyRuntimeConfig` changeait `agent.config.model` sans mettre à jour le provider

Parallèlement, `compactContext` utilisait deux constantes magiques :
- `threshold = int(float(limit) * 0.8)` → seuil de compaction
- `actualKeepCount = 12` → nombre de messages conservés

Ces valeurs n'étaient ni configurables, ni documentées, ni testables de manière paramétrique.

## Décision
1. **Retirer `model` de `AgentConfig`** : le modèle appartient au provider. `cfgModel` délègue directement à `provider.setModel()`.
2. **Ajouter `compactThreshold: float`** (défaut 0.8) : fraction de la limite de contexte à partir de laquelle la compaction est déclenchée.
3. **Ajouter `keepCount: int`** (défaut 12) : nombre minimum de messages récents conservés lors de la compaction.

## Mise en œuvre
```nim
type AgentConfig* = object
  maxSteps*: int
  maxContextTokens*: int
  enableTracing*: bool
  compactEvery*: int
  systemPrompt*: string
  heartbeatMs*: int
  autoSaveMemory*: bool
  autoSavePath*: string
  compactThreshold*: float   # fraction 0.0–1.0
  keepCount*: int            # messages conservés
```

`applyRuntimeConfig` pour `cfgModel` :
```nim
if config.hasKey("model") and cfgModel in agent.allowedRuntimeConfigs:
  let model = config["model"].getStr()
  agent.provider.setModel(model)  # directement sur le provider
  echo "⚙️ [CONFIG] Provider model updated: ", model
```

`compactContext` :
```nim
let threshold = int(float(limit) * agent.config.compactThreshold)
...
var actualKeepCount = agent.config.keepCount
```

## Conséquences

| Avant | Après |
|-------|-------|
| `model` dupliqué agent/provider | `model` uniquement dans le provider |
| `0.8` et `12` magiques | `compactThreshold` et `keepCount` configurables |
| `cfgModel` modifiait `agent.config.model` (orphelin) | `cfgModel` appelle `provider.setModel()` |
| Tests non paramétriques | Tests paramétriques possibles avec `AgentConfig` personnalisé |

## Statut
Décision active. Mise en œuvre commit 8a37fcc sur master.

---
*Last updated: 2026-05-14*
