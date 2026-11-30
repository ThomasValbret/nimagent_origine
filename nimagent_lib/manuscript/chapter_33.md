## Chapitre 33 — Skills : injecter l'expertise dans l'agent

> *Un agent sans compétences est un généraliste. Avec des Skills, il devient un spécialiste à la demande.*

Le module `skills/skill_manager.nim` fournit un système léger pour charger des fichiers Markdown contenant des expertise et les injecter dans le contexte de l'agent. C'est le mécanisme le plus simple et le plus puissant pour spécialiser un agent : écrivez un fichier `.md`, posez-le dans un dossier, et l'agent le sait.

## 28.1 — Philosophie des Skills

Les Skills sont des **fichiers Markdown** contenant du savoir, des instructions, ou des exemples. Ils sont :

- **Non-code** : Un skill est un texte, pas un programme. N'importe qui peut en écrire un.
- **Composable** : Les skills se chargent ensemble et forment un "bagage" de l'agent.
- **Dynamique** : Chargez les skills au démarrage ou à la volée.

```
skills/
├── nim_expert.md       ← Expertise Nim
├── architect.md        ← Architecture logicielle
├── reviewer.md         ← Revue de code
└── debug_tricks.md     ← Techniques de débogage
```

## 28.2 — Types

### Skill

```nim
type Skill* = object
  name*: string       ## Nom du skill (nom du fichier sans extension)
  content*: string   ## Contenu Markdown complet
  category*: string  ## Catégorie (défaut: "general")
```

### SkillManager

```nim
type SkillManager* = ref object
  skills*: seq[Skill]     ## Liste des compétences chargées
  skillDir*: string       ## Répertoire des fichiers .md (défaut: "skills")
```

## 28.3 — Constructeur

```nim
proc newSkillManager*(skillDir: string = "skills"): SkillManager
```

Crée un SkillManager vide. Le répertoire `skillDir` sera consulté au premier `loadSkills()`.

```nim
let sm = newSkillManager()               # Répertoire par défaut: "skills"
let sm2 = newSkillManager("docs/expertise")  # Répertoire personnalisé
```

## 28.4 — loadSkills : charger les compétences

```nim
proc loadSkills*(sm: SkillManager)
```

Parcourt le répertoire `skillDir`, charge tous les fichiers `.md`, et peuple `sm.skills`. Si le répertoire n'existe pas, `sm.skills` reste vide (pas d'erreur).

```nim
sm.loadSkills()
echo "Compétences chargées : ", sm.skills.len
for skill in sm.skills:
  echo "  - ", skill.name, " (", skill.content.len, " caractères)"
```

**Important** : `loadSkills()` réinitialise `sm.skills` à chaque appel. Si vous ajoutez de nouveaux fichiers dans le répertoire après le premier chargement, appelez `loadSkills()` à nouveau pour les détecter.

## 28.5 — getSkillPrompt : le prompt d'injection

```nim
proc getSkillPrompt*(sm: SkillManager): string
```

Génère le bloc de texte à injecter dans le contexte de l'agent :

```
--- COMPÉTENCES ACTIVES ---

### nim_expert
[contenu du fichier nim_expert.md]

### architect
[contenu du fichier architect.md]

--- FIN COMPÉTENCES ---
```

Si aucun skill n'est chargé, retourne `""` (chaîne vide).

**Comment c'est utilisé** : L'Agent appelle `agent.skills.getSkillPrompt()` dans `agent.run()`, et le résultat est passé via `ragContext` à `memory.buildContext()`. Les compétences sont visibles par l'agent à chaque cycle.

## 28.6 — getSkill : récupérer une compétence par nom

```nim
proc getSkill*(sm: SkillManager, name: string): string
```

Retourne le contenu du skill nommé, ou `""` si inexistant.

```nim
let nimContent = sm.getSkill("nim_expert")
if nimContent.len > 0:
  echo "Compétence Nim trouvée : ", nimContent.len, " caractères"
else:
  echo "Compétence Nim non trouvée"
```

## 28.7 — Workflow complet : Créer et utiliser des Skills

### Étape 1 : Créer les fichiers de compétences

```bash
mkdir -p skills
cat > skills/nim_expert.md << 'EOF'
# Expertise Nim

## Règles de base
- Toujours utiliser `result` pour les valeurs de retour
- Préférer les `type` avec constructeurs explicites
- Utiliser les `Option[T]` au lieu de nil
- Les `async` doivent utiliser `Chronos` si disponible

## Style de code
- Indentation: 2 espaces
- Noms de types: PascalCase
- Noms de procs: camelCase
- Noms de constantes: PascalCase (pas ALL_CAPS en Nim)

## Erreurs courantes
- Ne pas oublier `{.async.}` sur les procs async
- `await` ne fonctionne que dans les procs async
- Les `ref object` sont alloués sur le tas
EOF

cat > skills/reviewer.md << 'EOF'
# Reviewer de Code

## Critères de revue
1. **Correction** : Le code fait-il ce qui est demandé ?
2. **Sécurité** : Y a-t-il des injections, des fuites, des accès non contrôlés ?
3. **Performance** : Complexité temporelle acceptable ?
4. **Lisibilité** : Un nouveau développeur comprend-il le code ?
5. **Idiomaticité** : Le code est-il idiomatique Nim ?

## Format de revue
Pour chaque point, noter : ✅ Conforme, ⚠️ Attention, ❌ Problème
EOF
```

### Étape 2 : Utiliser dans un agent

```nim
import nimagent

let skills = newSkillManager("skills")
skills.loadSkills()

let agent = newAgent(
  "CodeurExpert",
  newOllamaProvider(model="deepseek-coder-v2:16b"),
  skills = skills,
  config = AgentConfig(systemPrompt: "Tu es un expert codeur Nim.")
)

# L'agent a maintenant accès à nim_expert.md et reviewer.md
let code = await agent.run("Écris un module de cache LRU en Nim")
# Le code généré sera influencé par les compétences chargées !
```

## 28.8 — Injection manuelle : sans SkillManager

Si vous voulez injecter du contexte sans fichier, vous pouvez modifier le `systemPrompt` directement :

```nim
let expert = await readFile("mes_connaissances.md")
agent.setSystemPrompt(expert)
```

Ou utiliser `getSkillPrompt()` pour construire un RAG personnalisé :

```nim
let skillBlock = skills.getSkillPrompt()
let fullContext = agent.memory.buildContext(ragContext = skillBlock)
```

## 28.9 — Skills vs Memory : quand utiliser quoi ?

| Critère | Skills | Memory (MemoryHistory) |
|---------|--------|----------------------|
| Nature | Savoir statique (documentation) | Conversation dynamique |
| Persistence | Fichiers .md modifiables manuellement | JSON sauvegardé par saveToDisk |
| Quand l'injecter | Avant chaque cycle (dans ragContext) | Dans l'historique des messages |
| Qui l'écrit | L'humain | L'agent (via addMessage) |
| Taille | Peut être long (1-50 KB par fichier) | Doit rester compact (compactContext) |
| Modification | Éditez le fichier .md et rechargez | L'agent modifie sa mémoire |

**Règle d'or** : Skills = ce que l'agent *sait*. Memory = ce que l'agent *se souvient*.

## 28.10 — Exemple avancé : Agent avec Skills dynamiques

```nim
import nimagent
import std/os

# ── Créer des compétences à la volée ──
proc createSkillFile*(dir, name, content: string) =
  createDir(dir)
  writeFile(dir / name & ".md", content)

# Créer une compétence spécifique au projet
createSkillFile("skills", "project_context", """
# Contexte du projet: ChatBot E-commerce

## Architecture
- Frontend: React + TypeScript
- Backend: Nim + Jester
- DB: PostgreSQL avec pgvector
- Queue: Redis

## Conventions
- API REST avec versionnage /v1/
- JWT pour l'authentification
- Tests avec testament
""")

createSkillFile("skills", "security_rules", """
# Règles de sécurité

## Interdictions
- Jamais de SQL brut (toujours parameterized queries)
- Jamais de mots de passe en clair
- Pas de CORS * en production

## Obligations
- Rate limiting sur tous les endpoints publics
- Validation des entrées avec schema
- Logging des opérations sensibles
""")

# ── Agent avec compétences projet ──
let skills = newSkillManager("skills")
skills.loadSkills()

let agent = newAgent(
  "DevSecOps",
  newOllamaProvider(model="qwen3:8b"),
  skills = skills,
  config = AgentConfig(
    systemPrompt: "Tu es un développeur et expert sécurité pour ce projet.",
    enableTracing: true
  )
)

# L'agent connaît le contexte du projet ET les règles de sécurité
let response = await agent.run(
  "Comment implémenter l'endpoint /v1/users/login ?"
)
```

## Améliorations proposées

1. **Catégorisation réelle** : Le champ `category` est toujours "general". Implémenter une détection automatique de catégorie via le contenu du fichier ou via un frontmatter YAML :

```markdown
---
category: security
priority: high
tags: [auth, crypto]
---
# Règles de sécurité
...
```

```nim
proc parseFrontmatter*(content: string): (JsonNode, string) =
  ## Extrait le YAML frontmatter entre --- et retourne (metadata, content)
  ...
```

2. **Priorité et ordre** : Les skills sont injectés dans l'ordre du filesystem. Ajouter un champ `priority` pour contrôler l'ordre d'injection :

```nim
type Skill* = object
  name*: string
  content*: string
  category*: string
  priority*: int  ## 0 = le plus important (injecté en premier)
```

3. **Skills conditionnels** : Charger des skills en fonction du contexte de la conversation :

```nim
proc loadContextualSkills*(sm: SkillManager, context: string) =
  ## Charge uniquement les skills pertinents pour ce contexte
  for skill in sm.skills:
    if skill.isRelevantTo(context):
      sm.activeSkills.add(skill)
```

4. **Compilations de Skills** : Pour les longs fichiers de compétence, générer un résumé de 100 mots via LLM au chargement, et injecter le résumé au lieu du texte complet. Le texte complet n'est injecté que quand l'agent le demande explicitement (RAG à deux niveaux).

5. **Skills en tant qu'outils** : Permettre à l'agent de découvrir et charger de nouveaux skills en cours d'exécution via un outil dédié :

```nim
llmTool "Charge une compétence additionnelle pour enrichir tes connaissances":
  proc loadAdditionalSkill(skillName: string): Future[string] {.async.} =
    let skill = agent.skills.getSkill(skillName)
    if skill.len > 0: return "Compétence chargée : " & skillName
    return "Compétence non trouvée : " & skillName
```

6. **Veille automatique** : Surveiller le répertoire `skillDir` avec `inotify` ou un poll périodique. Quand un fichier est modifié, recharger automatiquement les skills sans redémarrage.

---

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne — Skill Manager (`src/skills/skill_manager.nim`)

#### Chargement des compétences

```nim
type
  Skill* = object
    name*: string
    content*: string
    category*: string

  SkillManager* = ref object
    skills*: seq[Skill]
    skillDir*: string   ## Répertoire des fichiers .md

proc loadSkills*(sm: SkillManager) =
  sm.skills = @[]
  if not dirExists(sm.skillDir): return
  for kind, path in walkDir(sm.skillDir):
    if kind == pcFile and path.endsWith(".md"):
      let name = extractFilename(path).changeFileExt("")
      sm.skills.add(Skill(
        name: name,
        content: readFile(path),
        category: "general"
      ))
```

**Conception : fichiers Markdown comme compétences**  
Chaque fichier `.md` dans `skills/` est une compétence. Le nom du fichier est le nom de la compétence, le contenu est le texte injecté. Cela permet de gérer les compétences dans Git, de les versionner, et de les éditer avec n'importe quel éditeur Markdown.

#### Injection dans le prompt

```nim
proc getSkillPrompt*(sm: SkillManager): string =
  if sm.skills.len == 0: return ""
  result = "\n--- COMPÉTENCES ACTIVES ---\n"
  for skill in sm.skills:
    result &= "\n### " & skill.name & "\n" & skill.content & "\n"
  result &= "--- FIN COMPÉTENCES ---\n"
```

**Où est injecté ce prompt ?**  
Dans `agent.nim`, avant chaque appel LLM :
```nim
agent.skills.loadSkills()
let skillPrompt = agent.skills.getSkillPrompt()
let context = agent.memory.buildContext(ragContext = skillPrompt)
```

Les compétences sont donc traitées comme un **RAG context** supplémentaire. Elles apparaissent dans le `systemPrompt` (via `buildContext`), pas comme des messages `User` ou `Assistant`. Cela leur donne une importance élevée car le LLM pondère le `System` plus fortement.

### Idées d'amélioration (non implémentées)

- **Chargement conditionnel** : Activer les compétences uniquement si le prompt de l'utilisateur correspond à un tag (ex: ne charger "git_expert" que si le prompt contient "git").
- **Hiérarchie de compétences** : `skills/programming/nim.md` → compétence « nim » dans la catégorie « programming ».
- **Versionnement des compétences** : Détecter si un fichier `.md` a changé (via `hash` ou `lastModified`) et recharger uniquement les modifiés.
- **Génération automatique** : Un agent qui analyse les conversations et génère automatiquement un fichier `.md` de compétence quand il identifie un pattern récurrent.



---

*Voir aussi : Chapitre 24 (Registre), Chapitre 25 (Macro), Chapitre 34 (Tracing).*
