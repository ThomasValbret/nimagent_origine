## Chapitre 7 — Installation et premier pas

### 2.1. Prérequis

**Nim** (≥ 1.6) :
```bash
# Via choosenim (recommandé)
curl https://nim-lang.org/choosenim/init.sh -sSf | sh
choosenim stable

# Via Homebrew (macOS/Linux)
brew install nim

# Vérification
nim --version  # doit afficher ≥ 1.6
```

**Ollama** (pour le LLM local, recommandé pour commencer) :
```bash
# Linux
curl -fsSL https://ollama.com/install.sh | sh
ollama pull llama3.2
ollama serve &

# Vérification
curl http://localhost:11434/api/tags
```

**Clés API** (si vous utilisez des fournisseurs cloud) :
```bash
export OPENAI_API_KEY="sk-..."
export ANTHROPIC_API_KEY="sk-ant-..."
export GEMINI_API_KEY="AIza..."
```

**Arraymancer** (uniquement pour les SemanticPointers, optionnel) :
```bash
nimble install arraymancer
```

### 2.2. Installation de la bibliothèque

nimagent est une bibliothèque locale. Pour l'utiliser dans votre projet :

```bash
# Cloner ou copier
cd ~/Work/nim/
# La bibliothèque est dans nimagent_lib/

# Créer votre projet
mkdir mon_agent && cd mon_agent
```

Créez un fichier `mon_agent.nimble` :
```ini
[Package]
name = "mon_agent"
version = "0.1.0"

[Dependencies]
nim = ">= 1.6"
```

Et un fichier de configuration Nim `config.nims` :
```nim
--path: "../nimagent_lib/src"
--threads: on
--define: useOllama
```

### 2.3. Votre premier agent en 10 lignes

```nim
import nimagent

proc main() {.async.} =
  # 1. Créer un fournisseur (Ollama local)
  let provider = newOllamaProvider("http://localhost:11434", "llama3.2")

  # 2. Créer l'agent
  let agent = newAgent("MonPremierAgent", provider)

  # 3. Lui parler
  let reponse = await agent.run("Bonjour ! Qui es-tu ?")
  echo reponse

waitFor main()
```

Compilez et exécutez :
```bash
nim c -r mon_agent.nim
```

Si tout est bien configuré, vous verrez la réponse du LLM dans votre terminal, avec des traces colorées.

### 2.4. Vérification et dépannage

**Erreur : `Cannot find nimagent`
→ Vérifiez que `--path: "../nimagent_lib/src"` est dans votre `config.nims`.

**Erreur : `Connection refused` (Ollama)
→ Vérifiez qu'Ollama tourne : `curl http://localhost:11434/api/tags`

**Erreur : `API key not found`
→ Vérifiez vos variables d'environnement : `echo $OPENAI_API_KEY`

**Erreur de compilation avec Chronos
→ nimagent supporte deux moteurs async. Par défaut, `asyncdispatch`. Pour Chronos :
```nim
--define:useChronos
```

### 2.5. Structure des fichiers du projet

```
nimagent_lib/src/
├── nimagent.nim          # Point d'entrée principal (exporte tout)
├── agent.nim             # Agent ReAct + AgentConfig + RuntimeHooks
├── messages.nim          # Role, ToolCall, Message
├── config.nim            # Gestion des clés API
├── providers/            # 7 fournisseurs LLM
│   ├── base.nim          #   LLMProvider (abstrait)
│   ├── openai_compatible.nim
│   ├── anthropic.nim
│   ├── ollama.nim
│   ├── gemini.nim
│   ├── llamacpp.nim
│   └── lmstudio.nim
├── memory/               # 9 modules mémoire
│   ├── basic_memory.nim  #   MemoryHistory
│   ├── vector.nim        #   InMemoryStore + RAG
│   ├── episodic.nim      #   Souvenirs d'expériences
│   ├── semantic.nim      #   Réseau de concepts
│   ├── working.nim       #   Focus attentionnel
│   ├── procedural.nim   #   Savoir-faire
│   ├── prospective.nim  #   Intentions futures
│   ├── letta.nim        #   Auto-édition MemGPT
│   └── m6_memory.nim    #   Orchestrateur 5 niveaux
├── tools/                # 4 modules + builtins
│   ├── registry.nim     #   ToolRegistry
│   ├── macros.nim       #   llmTool (macro)
│   ├── permissions.nim  #   Modèle de sécurité
│   ├── builtin.nim      #   Pack d'outils intégrés
│   └── builtin/         #   calculator, echo, time, workspace
├── swarm/               # 3 modules + HITL
│   ├── bus.nim          #   EventBus (pub/sub)
│   ├── actor.nim        #   SwarmActor
│   └── human_in_the_loop.nim
├── runtime/             # 3 modules d'exécution
│   ├── trace.nim        #   Logging
│   ├── errors.nim       #   Gestion d'erreurs
│   └── hooks.nim        #   RuntimeHooks (réexport)
├── skills/              # SkillManager
│   └── skill_manager.nim
├── harness/             # 37 modules cognitifs (M1–M17)
├── SemanticPointer/     # 3 modules VSA (Arraymancer)
├── security/            # Cryptographie quantique
└── utils/               # Compatibilité async/json/http
```

---

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne du Chapitre 2

*Cette section est destinée aux contributeurs et utilisateurs avancés.*


---

*Voir aussi : Chapitre 6 (Introduction), Chapitre 8 (Messages), Chapitre 9 (Configuration).*
