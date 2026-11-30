## Chapitre 20 — Mémoire procédurale : Savoir-faire

### 15.1. ProceduralUnit, ProcedureStep, SkillLevel

La mémoire procédurale stocke les **procédures** — des séquences d'actions apprises qui, avec la pratique, deviennent automatiques :

```nim
type
  SkillLevel* = enum
    Novice      # Débutant — exécution consciente, lente
    Advanced     # Avancé — quelques raccourcis
    Competent    # Compétent — exécution fluide
    Expert       # Expert — quasi-automatique
    Master       # Maître — entièrement automatique, inconscient

  ProcedureStep* = object
    id*: string
    action_type*: string         # Type d'action (ex: "tool_call", "think", "verify")
    parameters*: string          # Paramètres en JSON
    preconditions*: string       # Conditions préalables

  ProceduralUnit* = object
    id*: string
    name*: string
    description*: string
    category*: string            # ex: "debugging", "coding", "research"
    steps*: seq[ProcedureStep]
    skill_level*: SkillLevel
    proficiency*: float          # 0.0–1.0
    success_count*: int
    failure_count*: int
    execution_count*: int
    avg_execution_time*: float
```

### 15.2. addProcedure(), addStep(), recordExecution()

```nim
let procMem = newProceduralMemory()

# Créer une procédure
procMem.addProcedure(ProceduralUnit(
  id: "debug_compile_error",
  name: "Déboguer une erreur de compilation",
  category: "debugging",
  skill_level: Novice,
  steps: @[]
))

# Ajouter les étapes
procMem.addStep("debug_compile_error", ProcedureStep(
  id: "step_1",
  action_type: "tool_call",
  parameters: """{"tool": "nim_check", "file": "$FILE"}""",
  preconditions: "Le fichier doit exister"
))

procMem.addStep("debug_compile_error", ProcedureStep(
  id: "step_2",
  action_type: "analyze",
  parameters: """{"focus": "error_line"}""",
  preconditions: "Résultat de nim_check obtenu"
))

# Enregistrer une exécution (succès ou échec)
procMem.recordExecution("debug_compile_error", success = true, executionTime = 2.5)
```

### 15.3. updateSkillLevel() — Progression de novice à maître

```nim
# Après plusieurs exécutions réussies:
procMem.recordExecution("debug_compile_error", success = true)
procMem.recordExecution("debug_compile_error", success = true)
procMem.recordExecution("debug_compile_error", success = true)

# Vérifier le niveau de compétence
procMem.updateSkillLevel("debug_compile_error")
echo procMem.procedures["debug_compile_error"].skill_level  # → Advanced
echo procMem.procedures["debug_compile_error"].proficiency   # → 0.75
```

La progression suit une courbe d'apprentissage :
```
Novice → Advanced:  3 succès consécutifs
Advanced → Competent:  7 succès consécutifs
Competent → Expert: 15 succès consécutifs
Expert → Master: 30 succès consécutifs
```

### 15.4. compileToAutomatic() — Automatisation des procédures

```nim
proc compileToAutomatic*(mem: ProceduralMemory, procId: string): bool
```

Quand une procédure atteint le niveau `Expert` ou `Master`, elle peut être «compilée» — c'est-à-dire que ses étapes deviennent une action unique, automatique :

```nim
if procMem.isProcedureCompiled("debug_compile_error"):
  let nextStep = procMem.getNextStep("debug_compile_error")
  # → Retourne l'action compilée automatique au lieu de la séquence pas à pas
```

### 15.5. getNextStep() — Exécution pas à pas

```nim
proc getNextStep*(mem: ProceduralMemory, procId: string): Option[ProcedureStep]
```

Retourne la prochaine étape à exécuter dans une procédure, en tenant compte des préconditions :

```nim
while true:
  let step = procMem.getNextStep("debug_compile_error")
  if step.isNone:
    echo "Procédure terminée !"
    break
  echo "Étape: ", step.get().action_type, " → ", step.get().parameters
  # Exécuter l'étape...
```

### 15.6. Exemple : Agent qui apprend des routines

```nim
import nimagent

proc main() {.async.} =
  let procMem = newProceduralMemory()

  # Créer une procédure de revue de code
  procMem.addProcedure(ProceduralUnit(
    id: "code_review",
    name: "Revue de code structurée",
    category: "quality",
    steps: @[]
  ))

  procMem.addStep("code_review", ProcedureStep(
    id: "cr1", action_type: "check", parameters: "Compile le code d'abord"
  ))
  procMem.addStep("code_review", ProcedureStep(
    id: "cr2", action_type: "analyze", parameters: "Vérifie les types"
  ))
  procMem.addStep("code_review", ProcedureStep(
    id: "cr3", action_type: "analyze", parameters: "Vérifie la gestion d'erreurs"
  ))
  procMem.addStep("code_review", ProcedureStep(
    id: "cr4", action_type: "report", parameters: "Résume les problèmes trouvés"
  ))

  # Simuler l'apprentissage
  for i in 1..20:
    procMem.recordExecution("code_review", success = true, executionTime = 5.0 - float(i) * 0.2)
  procMem.updateSkillLevel("code_review")

  let stats = procMem.getExecutionStats("code_review")
  echo "Niveau: ", procMem.procedures["code_review"].skill_level
  echo "Temps moyen: ", stats.avgTime, "s"
  echo "Taux succès: ", stats.successRate

  # Obtenir les procédures automatiques
  let autoProcs = procMem.getAutomaticProcedures()
  echo "Procédures automatiques: ", autoProcs.len

  # Sauvegarder
  procMem.saveToDisk("procedural_memory.json")

waitFor main()
```

### 15.7. Améliorations proposées

1. **Branchement conditionnel** : Les procédures actuelles sont linéaires. Ajouter des branchements (si erreur → étape de récupération, sinon → étape suivante).
2. **Sous-procédures** : Une procédure peut appeler une autre procédure (composition).
3. **Paramétrisation** : Les procédures acceptent des paramètres (pas juste des placeholders `$FILE`).
4. **Visualisation** : Exporter une procédure en diagramme de flux (Mermaid/GraphViz).
5. **Apprentissage par observation** : L'agent observe ses propres exécutions réussies et propose automatiquement de créer une procédure.

---

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne — Mémoire procédurale (`src/memory/procedural.nim`)

#### Niveaux de compétence

```nim
type
  SkillLevel* = enum
    slNovice      ## 0–25% - Apprentissage déclaratif explicite
    slAdvanced    ## 25–50% - Début d'automatisation
    slCompetent   ## 50–75% - Exécution fluide
    slExpert      ## 75–90% - Maîtrise
    slMaster      ## 90–100% - Automatisation totale

  ProcedureStep* = object
    id*: string
    action_type*: PolicyType
    parameters*: JsonNode
    preconditions*: seq[string]
    expected_outcome*: string

  ProceduralUnit* = object
    id*: string
    name*: string
    steps*: seq[ProcedureStep]
    skill_level*: SkillLevel
    proficiency*: float
    success_count*: int
    failure_count*: int
    execution_count*: int
    avg_execution_time*: float   ## Temps moyen d'exécution (ms)
    procedure_vector*: SemanticPointer
```

**Le modèle Dreyfus** : Les 5 niveaux correspondent directement au modèle Dreyfus de l'acquisition des compétences. Un agent "novice" suit les étapes de manière explicite, un "master" saute des étapes par chunking automatique.

#### Compilation procédurale

```nim
type
  ProceduralMemory* = ref object
    compilation_threshold*: int   ## 5 exécutions pour compiler
    min_practice_interval*: float ## 60.0 secondes
```

Après 5 exécutions réussies (`compilation_threshold`), une procédure est « compilée » : les étapes explicites deviennent un chunk unique stocké en `procedure_vector` (M16). L'exécution devient plus rapide car l'agent n'a plus à délibérer entre chaque étape.

**Pourquoi un intervalle de pratique minimum ?**  
La consolidation déclarative → procédurale nécessite du temps (consolidation synaptique). Si on répète trop vite (ex: 10× en 1 seconde), le cerveau ne consolide pas. D'où `min_practice_interval = 60s`.

### Idées d'amélioration (non implémentées)

- **Transfer learning** : Si une procédure A ressemble à une procédure B (similarité vectorielle > 0.8), transférer les étapes communes pour accélérer l'apprentissage de B.
- **Erreur-driven learning** : Quand `expected_outcome ≠ actual_outcome`, ajuster automatiquement les préconditions de l'étape problematique.



---

*Voir aussi : Chapitre 19 (Travail), Chapitre 21 (Prospective), Chapitre 22 (Letta).*
