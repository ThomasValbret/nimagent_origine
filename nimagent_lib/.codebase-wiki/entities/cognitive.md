---
id: cognitive
type: entity
last_updated: "2026-05-14"
---
# cognitive

> **Summary**: Appliance cognitive enveloppant l'agent : décomposition hybride (heuristique/template/auto), réflexion structurée, questions ciblées, orchestration swarm. Nouveauté 2026-05-14 : `dsAuto` avec `DecomposePolicy`.

## Location
- `src/cognitive/appliance.nim` — appliance principale (TaskManager, ReflectionLog, QuestionQueue)
- `src/cognitive/reflection.nim` — génération de réflexions textuelles
- `src/cognitive/questioning.nim` — questions ciblées pour lever l'ambiguïté
- `src/cognitive/long_term_task.nim` — gestion de tâches long terme
- `src/cognitive/templates.nim` — templates de décomposition prédéfinis

---

## Pourquoi décomposition ? (Théorie)

Un LLM a une fenêtre de contexte limitée. Une tâche complexe ("Build a SaaS API with auth, payments, and admin dashboard") ne tient pas dans un seul prompt. La décomposition divise l'objectif en sous-tâches :

1. **Subgoal generation** — générer des sous-objectifs
2. **Dependency tracking** — savoir quels sous-objectifs dépendent des autres
3. **Progressive execution** — exécuter pas à pas, mettre à jour l'état

**Approche nimagent** : la décomposition est séparable du LLM. On peut utiliser :
- Heuristique (gratuit, rapide, limité)
- Templates (prédéfini, prévisible, extensible)
- LLM (intelligent, coûteux, généraliste)
- **Auto** (choisit automatiquement selon la complexité)

---

## DecomposeStrategy — 4 modes

```nim
type DecomposeStrategy* = enum
  dsAuto        ## Sélection automatique via DecomposePolicy
  dsHeuristic   ## Mots-clés (build → 6 steps, review → 4 steps)
  dsTemplate    ## Match de templates prédéfinis
  dsLLM         ## Délégation au LLM (placeholder)
```

### Arbre de décision dsAuto

```
Objective
    │
    ├── scoreTemplateMatch ≥ 8 ? ──► dsTemplate
    │
    ├── words ≤ 5 ? ────────────────► dsHeuristic
    │
    ├── allowLLM=true ∧ words > 15 ? ──► dsLLM
    │
    └── fallback ───────────────────► dsHeuristic
```

### Exemple : dsAuto en action

```nim
let cap = newCognitiveAppliance(agent)  # dsAuto par défaut

# Court → heuristic
let t1 = cap.decompose("fix bug", "")
# → 3 steps: [Clarify, Execute, Validate]

# Match template → template
let t2 = cap.decompose("build api for user auth", "")
# → 6 steps: [Research, Design, Implement, Test, Review, Integrate]

# Long + allowLLM=true → LLM (placeholder)
cap.decomposePolicy.allowLLM = true
let t3 = cap.decompose("Design a microservices architecture with event sourcing...")
# → ValueError("LLM decomposition not yet implemented")
```

### Configuration DecomposePolicy

```nim
cap.decomposePolicy = DecomposePolicy(
  maxWordsForHeuristic: 5,   # ≤ 5 mots → heuristic
  minScoreForTemplate: 8,      # score ≥ 8 → template
  allowLLM: false,             # LLM désactivé par défaut
  maxWordsForLLM: 15           # > 15 mots → LLM si autorisé
)
```

---

## Templates prédéfinis

| Template | Patterns | Steps |
|----------|----------|-------|
| build_api | build api, create api, develop api | Research → Design → Implement → Test → Review → Integrate |
| write_docs | write docs, readme, documentation | Audience → Outline → Draft → Review → Publish |
| code_review | review code, audit, security audit | Gather → Identify → Evaluate → Report |
| debug_issue | debug, fix bug, troubleshoot | Reproduce → Analyze → Fix → Test → Document |

**Extensibilité** : `cap.templates.add(myCustomTemplate)` à runtime.

---

## runTask avec swarm

```nim
let cap = newCognitiveAppliance(agent, enableSwarm = true)
let task = cap.decompose("Build an API", "")
await cap.runTask(task)
```

Chaque step est délégué à un sub-agent par rôle :
- "Research..." → sub-agent `researcher`
- "Design..." → sub-agent `architect`
- "Implement..." → sub-agent `coder`

---

## reflect et askAndAnswer

```nim
# Réflexion structurée après un step
let reflection = cap.reflect("Step 3 failed because...")
# → ajouté au ReflectionLog

# Questionner l'utilisateur si ambiguïté
let question = cap.askAndAnswer("Quel langage de programmation?")
# → ajouté au QuestionQueue
```

---

## Évolution
- ✅ `dsAuto` + `DecomposePolicy` (2026-05-14)
- ✅ Templates prédéfinis (2026-05-14)
- 🟡 `dsLLM` — placeholder, pas encore implémenté
- 🟡 Swarm polling actif (`sleepAsync(100)`) — à remplacer par Event async

---
*Last updated: 2026-05-14*
