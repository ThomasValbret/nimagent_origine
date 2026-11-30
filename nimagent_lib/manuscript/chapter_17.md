## Chapitre 17 — Mémoire épisodique : Souvenirs d'expériences

### 12.1. EpisodicEntry et EpisodicMemory

La mémoire épisodique stocke les **expériences vécues** par l'agent — pas juste les messages, mais le contexte complet (observation, action, résultat, émotion) :

```nim
type
  EpisodicEntry* = object  # (défini dans harness_types)
    observation*: string    # Ce que l'agent a observé
    action*: string         # Ce que l'agent a fait
    outcome*: string        # Ce qui s'est passé
    valence*: float         # Émotion associée (-1.0 à 1.0)

  EpisodicMemory* = ref object
    maxEpisodes*: int
    episodes*: seq[EpisodicEntry]
    llm*: LLMProvider
    vector_store*: InMemoryStore
```

### 12.2. store() — Enregistrer un épisode

```nim
proc store*(mem: EpisodicMemory, entry: EpisodicEntry): Future[void] {.async.}
```

Enregistre un épisode et l'indexe dans le vector store pour la recherche sémantique :

```nim
let episodic = newEpisodicMemory(maxEpisodes = 500, llm = provider)

await episodic.store(EpisodicEntry(
  observation: "L'utilisateur demande de compiler un fichier Nim",
  action: "J'ai exécuté nim check sur le fichier",
  outcome: "Erreur: identifiant non déclaré à la ligne 42",
  valence: -0.5  # Expérience négative — l'agent s'est trompé
))
```

### 12.3. retrieveSimilar() — Retrouver par similarité sémantique

```nim
proc retrieveSimilar*(mem: EpisodicMemory, query: string, topK = 3): Future[seq[EpisodicEntry]] {.async.}
```

Recherche les épisodes passés les plus similaires à une requête :

```nim
let similaires = await episodic.retrieveSimilar("comment compiler un fichier", topK = 3)
for ep in similaires:
  echo "Observation: ", ep.observation
  echo "Action: ", ep.action
  echo "Résultat: ", ep.outcome
  echo "Valence: ", ep.valence
```

### 12.4. Cycle de vie d'un souvenir épisodique

```
┌──────────────┐     ┌──────────────┐     ┌──────────────────┐
│  EXPÉRIENCE  │────►│   STORAGE    │────►│   INDEXATION     │
│  (live)      │     │  (episodes)  │     │  (vector_store)  │
└──────────────┘     └──────────────┘     └──────────────────┘
                                                  │
                                                  ▼
                     ┌──────────────┐     ┌──────────────────┐
                     │  RAPPEL      │◄────│   RECHERCHE     │
                     │  (contexte)  │     │  (similarité)    │
                     └──────────────┘     └──────────────────┘
```

### 12.5. Exemple : Agent qui apprend de ses erreurs

```nim
import nimagent

proc main() {.async.} =
  let provider = newOllamaProvider()
  let episodic = newEpisodicMemory(maxEpisodes = 1000, llm = provider)

  # Enregistrer des expériences passées
  await episodic.store(EpisodicEntry(
    observation: "Tentative de nim check sur fichier avec import manquant",
    action: "Ajouté l'import manquant",
    outcome: "Compilation réussie",
    valence: 0.8  # Expérience positive
  ))

  await episodic.store(EpisodicEntry(
    observation: "Oublié de fermer un bloc with",
    action: "Ajouté le end manquant",
    outcome: "Erreur de syntaxe corrigée",
    valence: 0.5
  ))

  # Plus tard : retrouver l'expérience pertinente
  let souvenirs = await episodic.retrieveSimilar("erreur de compilation Nim", topK = 2)
  var contextEpisodes = "Expériences passées:\n"
  for s in souvenirs:
    contextEpisodes &= "- " & s.observation & " → " & s.action & " → " & s.outcome & "\n"

  # Injecter dans l'agent
  let agent = newAgent("ApprentiNim", provider,
    config = AgentConfig(
      systemPrompt: "Tu es un expert Nim. Tiens compte de tes expériences passées."
    )
  )
  let reponse = await agent.run("J'ai une erreur de compilation, que faire ?")
  echo reponse

waitFor main()
```

### 12.6. Améliorations proposées

1. **Décroissance temporelle** : Les vieux épisodes perdent en activation — valence *= decay^(age). Les expériences récentes sont plus pertinentes.
2. **Consolidation nocturne** : Un processus qui, périodiquement, résume les épisodes en concepts sémantiques (épisode → concept).
3. **Replay** : Rejouer les épisodes de haute valence pour renforcer l'apprentissage (similaire au sleep replay en neurosciences).
4. **Émotion catégorielle** : Au lieu d'un seul float `valence`, utiliser des catégories (surprise, frustration, satisfaction, curiosité).
5. **Compression progressive** : Les épisodes de plus de N jours sont compressés en résumé, économisant l'espace.

---

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne — Mémoire épisodique (`src/memory/episodic.nim`)

#### Types et indexation

```nim
type
  EpisodicMemory* = ref object
    episodes*: seq[EpisodicEntry]
    by_time*: Table[string, seq[int]]      ## Index par période temporelle
    by_valence*: Table[float, seq[int]]    ## Index par valence (positif/négatif)
    by_who*: Table[string, seq[int]]       ## Index par agent
    episode_vectors*: Table[string, SemanticPointer]  ## Encodage M16
    max_episodes*: int
    consolidation_threshold*: float
    llm*: LLMProvider
    vector_store*: InMemoryStore
```

**Trois index secondaires** permettent de retrouver un épisode rapidement sans scanner toute la `seq` :
- `by_time` : "2024-01", "matin", "hier"
- `by_valence` : regroupement par émotion (0.8 = joyeux, -0.5 = triste)
- `by_who` : filtrage par agent/source

#### Consolidation

```nim
proc consolidate*(mem: EpisodicMemory): Future[void] {.async.} =
  ## Fusionne les épisodes similaires pour libérer des slots
  if mem.episodes.len < mem.max_episodes * 0.8:
    return
  ## 1. Clustering vectoriel (M16) sur les episodes les plus anciens
  ## 2. Fusion des clusters dont la similarité > threshold
  ## 3. Index mis à jour
```

**Pourquoi la consolidation ?**  
La mémoire épisodique a une limite (`max_episodes`). Sans consolidation, les épisodes s'accumulent et la recherche devient lente. La consolidation est équivalente au **sommeil** chez les humains : pendant le sommeil, l'hippocampe rejoue les épisodes et les compresse.

#### Intégration M16

Chaque épisode est encodé en `SemanticPointer` (vecteur 512 dimensions) via `episode_vectors`. Cela permet de :
1. Rechercher par similarité sémantique (ex: « trouve un épisode comme celui où j'ai discuté de chats »)
2. Clusterer automatiquement les épisodes similaires
3. Calculer la valence via la projection du vecteur épisode sur l'axe "positif/négatif"

### Idées d'amélioration (non implémentées)

- **Dreaming** : Un processus offline qui « rejoue » les épisodes de la journée pour consolider la mémoire — inspiré du replay hippocampique pendant le sommeil.
- **Flashbulb memory** : Marquer certains épisodes comme « inoubliables » (ex: première erreur critique) avec une activation permanente qui ne décroît jamais.



---

*Voir aussi : Chapitre 16 (Vectorielle), Chapitre 18 (Sémantique), Chapitre 19 (Travail).*
