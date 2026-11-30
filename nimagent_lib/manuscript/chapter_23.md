## Chapitre 23 — Système M6 : L'orchestrateur de mémoires

### 18.1. Vue d'ensemble des 5 niveaux (diagramme)

Le système M6 est l'**orchestrateur** qui relie les 5 types de mémoire en un système cognitif unifié :

```
┌─────────────────────────────────────────────────────────────────┐
│                     M6 MEMORY SYSTEM                             │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  ┌────────────────────────────────────────────────┐             │
│  │        WORKING MEMORY (Niveau 1)                │             │
│  │    7±2 slots · Focus attentionnel               │             │
│  │    Décroissance + Répétition                   │             │
│  └──────────────┬─────────────────────────────────┘             │
│                 │ Consolidation                                  │
│                 ▼                                                │
│  ┌────────────────────────────────────────────────┐             │
│  │        EPISODIC MEMORY (Niveau 2)               │             │
│  │    Expériences vécues · Vectoriel               │             │
│  │    Observation → Action → Résultat             │             │
│  └──────────────┬─────────────────────────────────┘             │
│                 │ Extraction semantic                           │
│                 ▼                                                │
│  ┌────────────────────────────────────────────────┐             │
│  │        SEMANTIC MEMORY (Niveau 3)               │             │
│  │    Concepts + Relations · Graphe                │             │
│  │    Propagation d'activation                     │             │
│  └──────────────┬─────────────────────────────────┘             │
│                 │ Compilation fréquente                        │
│                 ▼                                                │
│  ┌────────────────────────────────────────────────┐             │
│  │        PROCEDURAL MEMORY (Niveau 4)             │             │
│  │    Procédures · Appris → Automatique           │             │
│  │    Novice → Advanced → ... → Master            │             │
│  └──────────────┬─────────────────────────────────┘             │
│                 │ Planification                                  │
│                 ▼                                                │
│  ┌────────────────────────────────────────────────┐             │
│  │        PROSPECTIVE MEMORY (Niveau 5)            │             │
│  │    Intentions futures · Rappels               │             │
│  │    Temporel / Événementiel / Conditionnel      │             │
│  └────────────────────────────────────────────────┘             │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

### 18.2. M6MemorySystem — Toutes les fonctions détaillées

```nim
type
  M6MemorySystem* = ref object
    working*: WorkingMemory
    episodic*: EpisodicMemory
    semantic*: SemanticMemory
    procedural*: ProceduralMemory
    prospective*: ProspectiveMemory
    llm*: LLMProvider
```

**Fonctions principales :

| Fonction | Description |
|----------|-------------|
| `loadIntoWorkingMemory(content, activation)` | Charge un item en WM |
| `getWorkingMemoryContext()` | Retourne le contexte WM actif |
| `maintainWorkingMemory()` | Décroissance + répétition WM |
| `storeEpisode(observation, action, outcome)` | Stocke un épisode |
| `retrieveRelevantEpisodes(query)` | Retrouve des épisodes similaires |
| `addConcept(name, desc)` | Ajoute un concept sémantique |
| `addRelation(src, tgt, type)` | Ajoute une relation sémantique |
| `retrieveByConcept(name)` | Récupère un concept et ses voisins |
| `getSemanticContext()` | Contexte sémantique activé |
| `learnProcedure(id, name, steps)` | Apprend une procédure |
| `addProcedureStep(procId, step)` | Ajoute une étape |
| `recordProcedureExecution(id, ok)` | Enregistre un résultat |
| `setIntention(desc, type, cond)` | Programme une intention future |
| `checkIntentions()` | Vérifie les intentions prêtes |
| `completeIntention(id)` | Termine une intention |
| `consolidateWorkingMemory()` | WM → Épisodique |
| `extractSemanticFromEpisodes()` | Épisodique → Sémantique |
| `compileFrequentEpisodes()` | Épisodique → Procédural |
| `maintain()` | Maintenance globale de tous les niveaux |
| `getGlobalContext()` | Contexte unifié des 5 niveaux |
| `getStats()` | Statistiques de tous les niveaux |
| `saveAll()` | Sauvegarde tous les niveaux |
| `loadAll()` | Recharge tous les niveaux |
| `clearAll()` | Efface toutes les mémoires |

### 18.3. Le flux de consolidation (working → episodic → semantic)

Le flux de consolidation automatique :

```
WORKING (volatile) ──consolidateWorkingMemory()──► EPISODIC (expériences)
EPISODIC (expériences) ──extractSemanticFromEpisodes()──► SEMANTIC (concepts)
EPISODIC (fréquent) ──compileFrequentEpisodes()──► PROCEDURAL (routines)
```

Exemple de consolidation :
```nim
let m6 = newM6MemorySystem(provider)

# Simuler une session de travail
m6.loadIntoWorkingMemory("Erreur: identifiant non déclaré à ligne 42", 0.9)
m6.loadIntoWorkingMemory("Action: ajouté import std/strutils", 0.8)
m6.loadIntoWorkingMemory("Résultat: compilation réussie", 0.95)

# Consolidation automatique
m6.consolidateWorkingMemory()
# → Les items WM sont transférés en épisodes épisodiques

m6.extractSemanticFromEpisodes()
# → Les patterns récurrents deviennent des concepts sémantiques
# → Nouveau concept: "debug_import_manquant"
# → Nouvelle relation: "compile_error" → cause → "import_manquant"

m6.compileFrequentEpisodes()
# → Les épisodes fréquents deviennent des procédures
# → Nouvelle procédure: "quand erreur compil, vérifier les imports"
```

### 18.4. compileFrequentEpisodes() — De l'épisode au procédural

```nim
proc compileFrequentEpisodes*(m6: M6MemorySystem)
```

Quand les mêmes patterns épisodiques se répètent (même observation → même action → même résultat positif), le système les compile en procédures automatiques :

```
Épisode 1: "Erreur de type" → "Vérifier les types" → "Corrigé" ✅
Épisode 2: "Erreur de type" → "Vérifier les types" → "Corrigé" ✅
Épisode 3: "Erreur de type" → "Vérifier les types" → "Corrigé" ✅
                              ↓ compileFrequentEpisodes()
Procédure: "debug_type_error" [Novice → Advanced → ... → Master]
  Étape 1: Identifier la ligne en erreur
  Étape 2: Vérifier le type attendu vs. le type trouvé
  Étape 3: Corriger le type
```

### 18.5. getGlobalContext() — Le contexte unifié

```nim
proc getGlobalContext*(m6: M6MemorySystem): string
```

Assemble les contextes de tous les niveaux en un unique texte injectable dans le prompt système :

```nim
let context = m6.getGlobalContext()
# Contient:
# - Working: les items actifs et le focus
# - Episodic: les souvenirs récents pertinents
# - Semantic: les concepts activés
# - Procedural: les procédures à exécuter
# - Prospective: les intentions en attente

# Injecter dans l'agent
agent.setSystemPrompt(basePrompt & "\n\nCONTEXTE COGNITIF:\n" & context)
```

### 18.6. Exemple : Agent cognitif complet

```nim
import nimagent

proc main() {.async.} =
  let provider = newOllamaProvider(model = "llama3.2")
  let m6 = newM6MemorySystem(provider)

  # Charger l'état précédent
  try:
    m6.loadAll("m6_state/")
  except:
    echo "Nouveau système M6"

  # Enregistrer des outils pour l'agent
  let tools = newToolRegistry()

  let agent = newAgent("AgentCognitif", provider,
    tools = tools,
    config = AgentConfig(
      maxSteps: 50,
      systemPrompt: "Tu es un agent cognitif complet.",
      compactEvery: 8
    )
  )

  # Hook de maintenance M6 à chaque cycle
  let hooks = RuntimeHooks(
    onCycleEnd: proc(a: Agent, step: int, resp: string): Future[void] {.async.} =
      # Maintenance automatique
      m6.maintain()

      # Consolidation périodique
      if step mod 10 == 0:
        m6.consolidateWorkingMemory()

      if step mod 25 == 0:
        m6.extractSemanticFromEpisodes()

      if step mod 50 == 0:
        m6.compileFrequentEpisodes()

      # Vérifier les intentions prospectives
      m6.checkIntentions()

      # Injecter le contexte M6 dans le prompt système
      if step mod 5 == 0:
        let ctx = m6.getGlobalContext()
        a.setSystemPrompt("Tu es un agent cognitif.\n\n" & ctx)

      # Auto-sauvegarde
      if step mod 15 == 0:
        m6.saveAll("m6_state/")
  )

  agent.hooks = hooks

  # Session interactive
  echo "=== Agent Cognitif M6 ==="
  while true:
    stdout.write("\nVous> ")
    stdout.flushFile()
    let input = readLine(stdin)
    if input == "/quit":
      m6.saveAll("m6_state/")
      break
    if input == "/stats":
      echo m6.getStats()
      continue

    # Stocker l'observation en mémoire épisodique
    m6.storeEpisode("L'utilisateur demande: " & input, "run(prompt)", "En attente")

    # Charger dans la mémoire de travail
    m6.loadIntoWorkingMemory("Tâche courante: " & input, 0.9)

    let reponse = await agent.run(input)
    echo "\nCerveau> ", reponse

waitFor main()
```

### 18.7. Améliorations proposées

1. **Consolidation asynchrone** : Lancer la consolidation en tâche de fond (async) pour ne pas bloquer le cycle ReAct.
2. **Score de consolidation** : Chaque item WM a un «score de consolidation» qui détermine s'il mérite d'être promu au niveau supérieur.
3. **Rétroaction procédurale → sémantique** : Quand une procédure est compilée, ajouter le concept sémantique correspondant.
4. **Dream mode** : Un mode où l'agent «rêve» — rejoue ses épisodes et consolide sans interaction utilisateur.
5. **Compression hiérarchique** : Les concepts sémantiques peuvent eux-mêmes devenir des «méta-concepts» (abstraction supérieure).
6. **Métriques par niveau** : Des statistiques détaillées pour chaque niveau (hit rate, consolidation rate, etc.).

---


---

# Partie V — Outils

Les outils sont les mains de l'agent. Sans outils, un agent LLM ne peut que parler. Avec des outils, il peut calculer, lire des fichiers, appeler des API, modifier le monde. Cette partie couvre exhaustivement le système d'outils de nimagent : le registre, le macro magique, les permissions de sécurité, et les outils intégrés.

---

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne du Chapitre 18

*Cette section est destinée aux contributeurs et utilisateurs avancés.*


---

*Voir aussi : Chapitre 22 (Registre), Chapitre 25 (Macro), Chapitre 26 (Permissions).*
