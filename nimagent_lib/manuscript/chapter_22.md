## Chapitre 22 — Mémoire Letta : L'agent qui s'édite lui-même

### 17.1. Architecture MemGPT (Core + Archival)

La mémoire Letta implémente l'architecture **MemGPT** (Memory-GPT) où l'agent gère **lui-même** sa propre mémoire à travers des outils d'auto-édition :

```
┌─────────────────────────────────────────────────────┐
│                    AGENT LETTA                        │
├─────────────────────────────────────────────────────┤
│                                                      │
│  ┌──────────────┐         ┌──────────────────┐       │
│  │  CORE MEMORY │         │  ARCHIVAL MEMORY │       │
│  │  (systemPrompt│        │  (InMemoryStore) │       │
│  │   persistant) │        │  Vectorielle     │       │
│  │               │         │  Permanente      │       │
│  │  • Faits      │         │  • Documents    │       │
│  │  • Règles     │         │  • Historique   │       │
│  │  • Préférences│        │  • Connaissances │       │
│  └──────────────┘         └──────────────────┘       │
│         ▲                         ▲                  │
│         │                         │                  │
│  Outil: core_memory_append  Outil: archival_*       │
│         │                         │                  │
└─────────┼─────────────────────────┼──────────────────┘
          │                         │
    L'Agent décide LUI-MÊME        L'Agent décide LUI-MÊME
    quand et quoi ajouter          quand et quoi archiver
```

### 17.2. LettaMemory, newLettaMemory()

```nim
type
  LettaMemory* = ref object
    core*: MemoryHistory       # Mémoire centrale (éditable directement)
    archival*: InMemoryStore   # Archives vectorielles (recherche sémantique)
    llm*: LLMProvider          # Pour les embeddings
    archivalPath*: string      # Chemin de persistance

proc newLettaMemory*(llm: LLMProvider, core: MemoryHistory,
  archivalPath = "archives_letta.json"): LettaMemory
```

### 17.3. registerLettaTools() — Les 3 outils d'auto-édition

```nim
proc registerLettaTools*(registry: ToolRegistry, letta: LettaMemory)
```

Enregistre 3 outils dans le registre. L'agent peut ensuite les appeler **de lui-même** :

### 17.4. core_memory_append — Modifier sa mémoire centrale

**Outil 1**: `core_memory_append`

Description : «Ajoute un fait essentiel sur l'utilisateur ou tes règles dans ta mémoire centrale persistante.»

```nim
# L'agent appelle cet outil quand il juge qu'une information mérite d'être mémorisée
# Exemple: si l'utilisateur dit "Je suis végétarien", l'agent décide de le mémoriser
# Schema: { "fait": string }
```

Quand l'agent appelle cet outil, le fait est ajouté au `systemPrompt` de la mémoire centrale :
```
[systemPrompt original]
Fait connu : L'utilisateur est végétarien
Fait connu : L'utilisateur préfère les réponses en français
```

### 17.5. archival_memory_insert/search — Gérer ses archives

**Outil 2**: `archival_memory_insert`
Description : «Sauvegarde un document ou un long texte dans tes archives vectorielles infinies.»

```nim
# L'agent décide quand archiver un contenu
# Exemple: après une longue discussion technique, archiver le résumé
# Schema: { "contenu": string }
```

**Outil 3**: `archival_memory_search`
Description : «Cherche une information dans tes archives infinies en utilisant une requête sémantique.»

```nim
# L'agent cherche dans ses archives quand il a besoin d'une information
# Schema: { "requete": string }
# Retourne: le contenu du document le plus similaire
```

### 17.6. Exemple : Agent autonome avec mémoire Letta

```nim
import nimagent

proc main() {.async.} =
  let provider = newOllamaProvider(model = "llama3.2")

  # Créer la mémoire Letta
  let core = newMemoryHistory("Tu es un assistant personnel intelligent. " &
    "Tu peux mémoriser des informations importantes dans ta mémoire centrale. " &
    "Tu peux aussi archiver des documents pour les retrouver plus tard.")
  let letta = newLettaMemory(provider, core, "archives_alice.json")

  # Enregistrer les outils Letta
  let registry = newToolRegistry()
  letta.registerLettaTools(registry)

  # Créer l'agent avec les outils Letta
  let agent = newAgent("AliceLetta", provider,
    tools = registry,
    config = AgentConfig(
      maxSteps: 50,
      systemPrompt: "Tu es un assistant personnel avec mémoire automatique. " &
        "Quand l'utilisateur te donne une information personnelle, mémorise-la " &
        "avec core_memory_append. Pour les documents longs, utilise " &
        "archival_memory_insert."
    )
  )

  # L'agent va gérer sa mémoire de manière autonome
  let r1 = await agent.run("Je m'appelle Alice et j'adore le jazz.")
  # → L'agent devrait appeler core_memory_append pour "Alice aime le jazz"

  let r2 = await agent.run("Voici un article long sur l'histoire du jazz: " &
    readFile("jazz_article.md"))
  # → L'agent devrait appeler archival_memory_insert pour archiver l'article

  let r3 = await agent.run("Quel était cet article sur le jazz ?")
  # → L'agent devrait appeler archival_memory_search pour retrouver l'article

  echo r3

  # Vérifier ce que l'agent a mémorisé
  echo "\nMémoire centrale de l'agent:"
  echo agent.memory.systemPrompt  # Contient les faits ajoutés

waitFor main()
```

### 17.7. Améliorations proposées

1. **core_memory_delete** : Un outil pour supprimer un fait obsolète de la mémoire centrale.
2. **core_memory_replace** : Remplacer un fait par un autre (ex: "déménagé: Paris→Lyon").
3. **Archival avec chunks** : Découper les documents longs en chunks pour un RAG plus fin.
4. **Politique de rétention** : Les archives ont une date d'expiration configurable.
5. **Rappel proactif** : L'agent consulte ses archives automatiquement au début de chaque session, sans qu'on lui demande.
6. **MCP (Memory Control Protocol)** : Un protocole standardisé pour que les agents partagent leur état mémoire.

---

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne du Chapitre 17

*Cette section est destinée aux contributeurs et utilisateurs avancés.*


---

*Voir aussi : Chapitre 24 (Validation JSON Schema), Chapitre 25 (Macro llmTool), Chapitre 43 (Validation).*
