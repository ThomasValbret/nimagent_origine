## Chapitre 6 — Introduction à nimagent

### 1.0. 🎓 Si vous ne savez pas ce qu'est un LLM, commencez ici

**LLM** = *Large Language Model* = "Grand Modèle de Langage".

Imaginez un livre contenant tout Internet. Un LLM a "lu" ce livre et peut maintenant répondre à des questions en utilisant ce qu'il a appris. Mais attention : il ne "réfléchit" pas vraiment — il prédit le mot suivant le plus probable, comme une saisie automatique ultra-puissante.

Un **agent LLM** c'est ce LLM, mais avec des super-pouvoirs :
- Il peut **chercher** dans Google
- Il peut **calculer** avec une calculatrice
- Il peut **écrire** des fichiers
- Il peut **vérifier** ses propres réponses
- Il peut **réessayer** s'il se trompe

**nimagent** est une bibliothèque (un ensemble de fichiers de code) qui vous aide à construire cet agent. Vous ne partez pas de zéro.

---

Un agent LLM n'est pas un simple chatbot. C'est un **programme qui raisonne et agit** en boucle, en utilisant un modèle de langage (LLM) comme moteur de décision. Le cycle fondamental est le **ReAct** (Reason + Act) :

```
OBSERVE → THINK → ACT → OBSERVE → …
```

Concrètement :
1. L'utilisateur donne une tâche
2. L'agent envoie le contexte au LLM
3. Le LLM décide soit de **répondre**, soit d'**appeler un outil
4. Si un outil est appelé, le résultat est ajouté au contexte
5. Retour à l'étape 2 jusqu'à obtention d'une réponse finale

Cepattern est puissant car il permet à l'agent de **décomposer** des tâches complexes, de **vérifier** ses résultats, et de **corriger** ses erreurs — tout ce qu'un chatbot standard ne peut pas faire.

### 1.2. La philosophie nimagent : compilé, typé, sûr

Pourquoi Nim et pas Python ?

| Aspect | Python (LangChain, etc.) | Nim (nimagent) |
|--------|------------------------|----------------|
| **Exécution** | Interprété, lent | Compilé en binaire natif |
| **Typage** | Dynamique, erreurs au runtime | Statique, erreurs à la compilation |
| **Async** | asyncio, GIL | Chronos (sans GC) ou asyncdispatch |
| **Déploiement** | Docker + Python + dépendances | Binaire unique, 0 dépendance |
| **Mémoire** | GC non déterministe | GC déterministe ou ARC |
| **Macros** | Décorateurs limités | Macros de compile-time puissantes |

La philosophie nimagent :
- **Compilé** : Votre agent est un binaire. Pas d'interpréteur. Pas de `pip install`. Vous le compilez une fois, il tourne partout.
- **Typé** : Le compilateur attrape les erreurs de type avant l'exécution. Un `Message` est un `Message`, pas un dictionnaire vague.
- **Sûr** : Les macros `llmTool` génèrent automatiquement le schéma JSON de vos outils. Pas de décalage entre votre code et ce que le LLM voit.
- **Modulaire** : Importez ce dont vous avez besoin. Un agent minimal pèse quelques Ko. Un agent cognitif complet avec 7 types de mémoire utilise tout le framework.

### 1.3. Architecture générale

```
┌─────────────────────────────────────────────────────────────────┐
│                        nimagent                                  │
├─────────┬──────────┬──────────┬──────────┬───────────┬──────────┤
│Messages │  Agent   │Providers │  Memory  │   Tools   │  Swarm   │
│ Role    │ AgentCfg │ LLMBase  │ Basic    │ Registry  │ EventBus │
│ ToolCall│ RuntimeHk│ OpenAI   │ Vector   │ llmTool   │ Actor    │
│ Message │ run()    │ Anthropic│ Episodic │ Permissions│ HITL    │
│         │ chat()   │ Ollama   │ Semantic │ Builtins  │ Node     │
│         │          │ Gemini   │ Working  │           │          │
│         │          │ llama.cpp│ Procedur │           │          │
│         │          │ LMStudio│ Prospect │           │          │
│         │          │          │ Letta    │           │          │
│         │          │          │ M6 Syst  │           │          │
├─────────┴──────────┴──────────┴──────────┴───────────┴──────────┤
│                    Runtime (trace, errors, hooks)                │
├────────────────────────────────────────────────────────────────┤
│                    Skills (SkillManager)                         │
├────────────────────────────────────────────────────────────────┤
│                    Config (API keys)                            │
├────────────────────────┬───────────────────────────────────────┤
│  Security              │  Utils (async/json/http compat)       │
│  quantum_crypto        │  Chronos ↔ asyncdispatch bridge      │
├────────────────────────┴───────────────────────────────────────┤
│                  Architecture Cognitive                          │
│  ┌────────────────────┬──────────────────────┐                 │
│  │    Harness (37     │  SemanticPointers    │                 │
│  │    modules M1-M17) │  (Arraymancer Tensors)│                │
│  │    Active Inference│  VSA / HRR encoding  │                 │
│  └────────────────────┴──────────────────────┘                 │
└────────────────────────────────────────────────────────────────┘
```

### 1.4. Les deux mondes : SDK public et architecture cognitive

nimagent contient **deux couches** :

**Le SDK public** (Parties I–VII de ce manuel) est l'interface stable que vous utilisez pour construire des agents. Types messages, Agent ReAct, fournisseurs LLM, mémoire, outils, swarm, compétences, traçage. Tout est conçu pour être simple à apprendre et puissant à utiliser.

**L'architecture cognitive** (Partie VIII) est un système expérimental inspiré de l'**inférence active** (active inference) et des **architectures vectorielles symboliques** (VSA). Le harness (37 modules M1–M17) implémente un cycle cognitif complet. Les SemanticPointers utilisent des tenseurs Arraymancer pour l'encodage symbolique-distribué. Ces modules sont plus complexes mais ouvrent des possibilités fascinantes.

### 1.5. Comment lire ce manuel

- **Débutant** : Lisez les chapitres 1–7 dans l'ordre. Vous aurez un agent fonctionnel au chapitre 2 et une compréhension complète au chapitre 7.
- **Intermédiaire** : Ajoutez les Parties III (Fournisseurs), IV (Mémoire), V (Outils) selon vos besoins.
- **Avancé** : Les Parties VI (Swarm) et VIII (Architecture Cognitive) ouvrent des possibilités de recherche.
- **Chaque chapitre** est auto-suffisant — un «manuel dans le manuel»— avec sa propre section d'améliorations proposées.

---

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne du Chapitre 1

*Cette section est destinée aux contributeurs et utilisateurs avancés.*


---

*Voir aussi : Chapitre 7 (Installation), Chapitre 10 (Agent), Chapitre 36 (Harness).*
