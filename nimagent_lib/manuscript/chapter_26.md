## Chapitre 26 — Permissions — Le modèle de sécurité

### 21.1. ToolPermission — 7 niveaux de permission

Le module `permissions.nim` définit un système de classification de sécurité pour les outils. Chaque outil peut porter plusieurs drapeaux de permission, formant un ensemble (`set`).

```nim
type ToolPermission* = enum
  tpSafe                    ## Sûr, pas de risque
  tpDangerous               ## Potentiellement dangereux (delete, execute, etc.)
  tpRequiresConfirmation    ## Requiert confirmation explicite de l'utilisateur
  tpWorkspaceOnly           ## Restreint au répertoire workspace
  tpNoNetwork               ## Ne fait pas de requête réseau
  tpReadOnly                ## Lecture seule, jamais d'écriture
  tpWriteOnly               ## Écriture seule, jamais de lecture

type ToolPermissions* = set[ToolPermission]
```

**La philosophie des permissions :

Les permissions ne sont pas des verrous automatiques — ce sont des **étiquettes déclaratives** que vos hooks et votre code interrogent au runtime. Elles forment un contrat que vous, développeur, choisissez d'honorer ou non.

```
┌────────────────────────────────────────────────────────────┐
│                   ToolPermissions                          │
│                                                            │
│  tpSafe ───► tpReadOnly ───► tpWorkspaceOnly               │
│    │              │                  │                      │
│    │              └── tpNoNetwork ───┘                      │
│    │                                                       │
│    └── tpRequiresConfirmation ◄── tpDangerous              │
│                                                            │
│  Combinaisons typiques :                                   │
│   {tpSafe, tpReadOnly, tpWorkspaceOnly}  ← Lecture sûre  │
│   {tpWorkspaceOnly, tpRequiresConfirmation} ← Écriture   │
│   {tpDangerous, tpRequiresConfirmation}  ← Suppression   │
└────────────────────────────────────────────────────────────┘
```

### 21.2. defaultSafePermissions() et defaultWritePermissions()

Deux ensembles prédéfinis couvrent les cas les plus courants :

```nim
proc defaultSafePermissions*(): ToolPermissions =
  ## Lecture seule, workspace, pas de réseau
  return {tpSafe, tpWorkspaceOnly, tpNoNetwork, tpReadOnly}

proc defaultWritePermissions*(): ToolPermissions =
  ## Écriture workspace, confirmation requise
  return {tpWorkspaceOnly, tpNoNetwork, tpRequiresConfirmation}
```

**Utilisation typique :

```nim
let readPerms = defaultSafePermissions()    # {tpSafe, tpWorkspaceOnly, tpNoNetwork, tpReadOnly}
let writePerms = defaultWritePermissions()  # {tpWorkspaceOnly, tpNoNetwork, tpRequiresConfirmation}
```

### 21.3. Fonctions de vérification

```nim
proc isDangerous*(perms: ToolPermissions): bool =
  ## Retourne true si tpDangerous est dans l'ensemble
  return tpDangerous in perms

proc requiresConfirmation*(perms: ToolPermissions): bool =
  ## Retourne true si confirmation requise (tpDangerous implique confirmation)
  return tpRequiresConfirmation in perms or tpDangerous in perms

proc isWorkspaceOnly*(perms: ToolPermissions): bool =
  ## Retourne true si l'outil est restreint au workspace
  return tpWorkspaceOnly in perms
```

**Attention** : `requiresConfirmation()` retourne `true` si l'outil est **dangereux** même sans `tpRequiresConfirmation` explicite. C'est une règle de sécurité défensive — un outil dangereux doit toujours requérir une confirmation.

### 21.4. toJson() — Sérialisation des permissions

```nim
proc toJson*(perms: ToolPermissions): JsonNode =
  ## Convertit l'ensemble en tableau JSON
```

Exemple :

```nim
let perms: ToolPermissions = {tpSafe, tpReadOnly, tpWorkspaceOnly}
echo perms.toJson()
# → ["read_only", "workspace_only"]
# Note: tpSafe n'est pas sérialisé (il n'a pas de contrepartie JSON)
```

La sérialisation omet `tpSafe` car c'est la permission par défaut (absence de restriction).

### 21.5. Intégration permissions + hooks de sécurité

Le vrai pouvoir des permissions vient de leur combinaison avec les hooks `beforeToolCall`. Voici un pattern complet de sécurité :

```nim
import nimagent
import nimagent/tools/permissions

# ─── Définir les permissions de chaque outil ───
type SecureTool = object
  tool: Tool
  permissions: ToolPermissions

var secureTools: Table[string, SecureTool] = initTable[string, SecureTool]()

# Enregistrer un outil avec ses permissions
proc registerSecure(registry: ToolRegistry, tool: Tool, perms: ToolPermissions) =
  registry.register(tool)
  secureTools[tool.name] = SecureTool(tool: tool, permissions: perms)

# ─── Hook de sécurité ───
let securityHooks = RuntimeHooks(
  beforeToolCall: proc(agent: Agent, toolName: string, args: JsonNode): Future[bool] {.async.} =
    if not secureTools.hasKey(toolName):
      traceInfo(agent.name, "Outil inconnu: " & toolName)
      return true  # Laisser le registre gérer l'erreur

    let perms = secureTools[toolName].permissions

    # 1. Outil dangereux → confirmation obligatoire
    if perms.requiresConfirmation():
      traceInfo(agent.name, "⚠️ Outil dangereux détecté: " & toolName)
      echo "L'agent veut appeler: " & toolName
      echo "Arguments: " & args.pretty()
      echo "Autoriser ? (o/n) "
      let answer = readLine(stdin)
      if answer.toLowerAscii() != "o":
        traceInfo(agent.name, "Appel refusé par l'utilisateur")
        return false

    # 2. Outil limité au workspace → vérifier les chemins
    if perms.isWorkspaceOnly():
      # Vérifier que les arguments ne contiennent pas de chemins absolus
      let argsStr = $args
      if "/etc/" in argsStr or "/root/" in argsStr or isAbsolute(argsStr.extractFilename()):
        traceInfo(agent.name, "❌ Chemin hors workspace détecté")
        return false

    # 3. Outil en lecture seule → pas de modification
    if tpReadOnly in perms and tpWriteOnly notin perms:
      traceInfo(agent.name, "✅ Lecture seule autorisée: " & toolName)

    return true
)

# ─── Agent avec sécurité ───
let tools = newToolRegistry()
registerSecure(tools, Tool(
  name: "delete_all_files",
  description: "Supprime tous les fichiers (DANGEREUX)",
  schema: %*{"type": "object", "properties": {}, "required": []},
  action: proc(args: JsonNode): Future[string] {.async, closure.} =
    return "Tous les fichiers supprimés (simulation)"
), {tpDangerous})

registerSecure(tools, workspaceReadTool(), defaultSafePermissions())
registerSecure(tools, workspaceWriteTool(), defaultWritePermissions())

let agent = newAgent(
  name = "SecureAgent",
  provider = provider,
  tools = tools,
  hooks = securityHooks
)
```

**Ce que fait le hook :

1. L'agent veut appeler `delete_all_files` → `tpDangerous` détecté → confirmation utilisateur
2. L'agent veut appeler `workspaceWrite` → `tpRequiresConfirmation` → confirmation
3. L'agent veut appeler `workspaceRead` → `tpSafe, tpReadOnly` → autorisé automatiquement

### 21.6. Exemple : Agent sandboxé complet

```nim
import nimagent
import nimagent/tools/[registry, permissions, builtin]

# ─── Politique de sécurité stricte ───
const ALLOWED_PERMS: ToolPermissions = {tpSafe, tpReadOnly, tpNoNetwork, tpWorkspaceOnly}

proc isToolAllowed(tool: Tool): bool =
  ## Un outil est autorisé seulement s'il ne viole aucune politique
  # Pour cet exemple, nous utilisons une convention de nommage
  let name = tool.name
  if name in ["delete", "execute", "shell", "rm", "rmdir"]:
    return false
  if name.startsWith("workspace") or name in ["calculator", "echo", "timeNow"]:
    return true
  return false  # Par défaut, refuser

# ─── Registre filtré ───
let tools = newToolRegistry()
# N'enregistrer que les outils sûrs
tools.register(calculatorTool())
tools.register(echoMessageTool())
tools.register(timeNowTool())
# workspace tools: seulement la lecture
tools.register(workspaceListTool())
tools.register(workspaceReadTool())
# PAS workspaceWrite — l'agent ne peut pas écrire

let agent = newAgent(
  name = "SandboxAgent",
  provider = newOllamaProvider(model = "llama3.2"),
  tools = tools,
  config = AgentConfig(
    maxSteps: 20,
    enableTracing: true,
    systemPrompt: "Tu es un agent en lecture seule. Tu peux analyser, calculer et lister, mais jamais modifier."
  )
)
```

### 21.7. Permissions et audit — Le logging de sécurité

Couplé avec le module `trace`, on peut créer un audit trail complet :

```nim
const SECURITY_LOG = "security_audit.log"

proc logSecurityEvent(event, agentName, toolName, decision: string) =
  let f = open(SECURITY_LOG, fmAppend)
  let ts = now().format("yyyy-MM-dd HH:mm:ss")
  f.write(ts & " | " & event & " | " & agentName & " | " & toolName & " | " & decision & "\n")
  f.close()

# Dans le hook beforeToolCall:
var hooks = defaultHooks()
hooks.beforeToolCall = proc(agent: Agent, toolName: string, args: JsonNode): Future[bool] {.async.} =
  let perms = getUserPermissions(toolName)  # Fonction à implémenter
  let allowed = not perms.requiresConfirmation()  # ou votre logique
  let decision = if allowed: "ALLOWED" else: "BLOCKED"
  logSecurityEvent("TOOL_CALL", agent.name, toolName, decision)
  return allowed
```

### 21.8. Améliorations proposées

1. **Permissions intégrées à Tool** : Le type `Tool` devrait avoir un champ `permissions: ToolPermissions` au lieu de le gérer séparément. Le macro `llmTool` pourrait accepter un paramètre de permissions :

```nim
llmTool "Supprime un fichier", perms = {tpDangerous, tpRequiresConfirmation}:
  proc deleteFile(path: string): Future[string] {.async.} =
    discard
```

2. **RBAC (Role-Based Access Control)** : Définir des rôles (admin, user, readonly) avec des ensembles de permissions associés. L'agent hérite des permissions de son rôle.

3. **Permission dynamique** : Permettre la modification des permissions au runtime (promotion temporaire pour une opération critique, puis rétrogradation).

4. **Rate limiting par permission** : Les outils `tpDangerous` pourraient avoir un nombre maximal d'appels par session.

5. **Policy engine** : Un mini-langage de politiques déclaratives (`deny(tool="delete", path ~ "/etc/*")`) interprété au runtime.

6. **Sandboxing OS-level** : Coupler les permissions nimagent avec des mécanismes de sandboxing du système (seccomp, namespaces Linux, containers).

---

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne du Chapitre 21

*Cette section est destinée aux contributeurs et utilisateurs avancés.*


---

*Voir aussi : Chapitre 24 (Validation), Chapitre 25 (Macro), Chapitre 34 (Tracing).*
