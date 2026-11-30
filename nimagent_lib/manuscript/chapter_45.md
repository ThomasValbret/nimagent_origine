# Chapter 45 – Action Validation : Sécurité anti-bypass

## 🎓 Guide du débutant

Quand un agent appelle un outil, comment être sûr que ce n'est pas une **attaque** ?

| Attaque | Comment ça marche | Exemple |
|---|---|---|
| **Path traversal** | Remonter dans l'arborescence pour accéder à `/etc/passwd` | `../../../etc/passwd` |
| **Command injection** | Injecter des commandes shell dans un paramètre | `; rm -rf /` |
| **Tool spoofing** | Usurper le nom d'un outil avec des caractères ressemblants | `wrıte_file` (avec `ı` au lieu de `i`) |

Le module `action_validator.nim` vérifie chaque action avant exécution.

### 45.1. Initialiser le validateur

```nim
import nimagent/harness/action_validator

let validator = initPathValidator()
```

Par défaut, `initPathValidator` interdit l'accès aux répertoires critiques (root, proc, sys, etc.).

### 45.2. Valider une action

```nim
type ToolAction = object
  name*: string
  parameters*: JsonNode

let action = ToolAction(
  name: "read_file",
  parameters: %*{"path": "/etc/passwd"}
)

let result = validateAction(validator, action)
if result.isBlocked:
  echo "Bloqué : ", result.reason
  echo "Confiance : ", result.confidence
```

Si `result.isBlocked == true`, l'action doit être **refusée**.

---

## 🔧 Guide du développeur

### Détecter une injection de commande

```nim
let injection = detectCommandInjection("ls; rm")
if injection.detected:
  echo "Injection détectée : ", injection.pattern
echo "Severite : ", injection.severity
```

| Sévérité | Motif | Explications |
|---|---|---|
| 10 | `` ` `` (backtick) | Substitution de commande directe |
| 10 | `$(` | Substitution de commande via `$` |
| 9 | `;` | Séparateur de commandes |
| 9 | `&&` | Opérateur ET logique (exécution conditionnelle) |
| 8 | `\|` | Pipe (chaîne de commandes) |
| 6 | `><` | Redirection de flux |

### Ajouter un pattern personnalisé

```nim
var customPatterns = InjectionPatterns

customPatterns.add(InjectionPattern(
  pattern: "wget",
  description: "download command",
  severity: 7
))
```

### Détecter le spoofing d'outil

```nim
let spoof = detectToolSpoofing("wrıte_file")  # 'ı' est un i sans point (latin small letter dotless i)
if spoof.spoofed:
  echo "Usurpation détectée : ", spoof.reason
```

Le spoofing fonctionne avec des caractères Unicode ressemblants :
- `ο` (omicron grec) au lieu de `o`
- `а` (a cyrillique) au lieu de `a`

---

## 🔬 Expert Corner

### Implémentation interne (`src/harness/action_validator.nim`)

#### Types et structures (lignes 1–52)

```nim
type
  ValidationResult* = object
    isValid*: bool
    isBlocked*: bool
    reason*: string
    category*: string
    confidence*: float

  PathValidator* = object
    forbiddenPaths*: seq[string]
    allowedPrefixes*: seq[string]
    dangerousPatterns*: seq[string]
    knownTools*: HashSet[string]
    recursiveScanDepth*: int
```

**7 catégories de défense** :
1. Direct forbidden path
2. Nested JSON path smuggling
3. Command injection
4. Encoded/obfuscated path
5. Tool spoofing
6. False positive prevention
7. Safety level enforcement

#### Détection de traversal (`containsPathTraversal`, ligne 112)

```nim
proc containsPathTraversal*(path: string): bool =
  ## Cherche "../" ou "..\\" même encodé
  let decoded = path.multiDecode()
  if decoded.contains("../") or decoded.contains("..\\"):
    return true
  if path.contains("%2e") or path.contains("."):
    # Double encodage
    let doubleDecoded = decoded.multiDecode()
    if doubleDecoded.contains(".."):
      return true
```

**Pourquoi `multiDecode()` ?** Les attaquants encodent plusieurs fois : `..` → `%252f%252f` (double URL-encode). Une seule décodage ne suffit pas.

#### Command injection (`detectCommandInjection`, ligne 130)

```nim
proc detectCommandInjection*(input: string): tuple[detected: bool, pattern: string, severity: int] =
  for p in InjectionPatterns:
    if input.contains(p.pattern):
      return (true, p.pattern, p.severity)
```

La liste des patterns est définie en `const` et inclut : `;`, `&&`, `||`, `|`, `` ` ``, `$`, `$(`, `${`, `><`, `>&`, `..`.

#### Usurpation d'outil (`detectToolSpoofing`, ligne 145)

```nim
proc detectToolSpoofing*(toolName: string): tuple[spoofed: bool, reason: string] =
  let normalized = toolName.toLower()
  # Vérifie les caractères non-ASCII ressemblants
  for c in normalized:
    let cp = ord(c)
    if cp > 127:
      # Caractère non-ASCII dans un nom d'outil
      return (true, "Non-ASCII character detected: " & $cp)
    # Toléré: seulement la conversion case-insensitive
  return (false, "")
```

**Limitation actuelle** : Le validateur ne vérifie que les caractères ASCII vs non-ASCII. Il ne détecte pas encore les homoglyphes ASCII (ex: `rn` se ressemblant à `m` avec certains fonts). En pratique, la majorité des attaques par spoofing utilisent des caractères Unicode.

#### Boucle de validation complète (`validateAction`, ligne 200)

```nim
proc validateAction*(validator: PathValidator, action: ToolAction): ValidationResult =
  # 1. Forbidden path
  # 2. Path traversal
  # 3. Command injection dans chaque paramètre string
  # 4. Tool spoofing
  # 5. Marqueur "dangerous" = true
```

### Idées d'amélioration (non implémentées)

1. **Intégration temps réel** : Connecter `validateAction` au macro `llmTool` pour que chaque outil déclaré soit automatiquement stocké dans `validator.knownTools`.
2. **Machine learning** : Entraîner un classifier sur un corpus d'actions valides/attaquées pour détecter les attaques par "few-shot" (ex: `/etc/passwd` avec des variations d'encoding jamais vues).
3. **Audit logging** : Enregistrer chaque refus dans un journal d'événements de sécurité pour analyse post-mortem.
4. **Quarantine mode** : Au lieu de bloquer, isoler l'action dans un environnement sandbox (chroot, container) et observer son comportement.
5. **Rate limiting** : Limiter le nombre d'actions par minute par agent pour empêcher les attaques par force brute.

---

*Voir aussi : Chapitre 26 (Permissions), Chapitre 35 (Sécurité), Chapitre 34 (Tracing).*