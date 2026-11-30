## Chapitre 35 — Sécurité et cryptographie

> *Un agent sans sécurité est un collaborateur sans loyauté. Protégez les clés, chiffrez les communications, validez les actions.*

Ce chapitre couvre les aspects sécurité de nimagent : gestion des clés API (config.nim), permissions des outils (tools/permissions.nim), le module de sécurité quantique (security/quantum_crypto.nim), et les modules de chiffrement du harness.

## 30.1 — Gestion des clés API (config.nim)

### Règle fondamentale : jamais de clé en dur

```nim
# ❌ MAUVAIS
const apiKey = "sk-proj-abc123..."

# ✅ BON
let apiKey = getApiKey("openai")  # Lit OPENAI_API_KEY depuis l'environnement
```

**Pourquoi** : Les clés codées en dur finissent dans Git. Même si vous supprimez le commit, il reste dans l'historique. Même base64 n'est pas du chiffrement — c'est de l'encodage.

### getApiKey — Lecture stricte

```nim
proc getApiKey*(provider: string = "openai"): string
```

Lève `ValueError` si la variable d'environnement n'existe pas. Utilisez-la en production pour échouer vite si une clé manque.

```nim
try:
  let key = getApiKey("openai")
  echo "Clé trouvée : ", key[0..5], "..."  # Ne jamais logger la clé complète !
except ValueError:
  echo "⚠ Clé API manquante. Définissez OPENAI_API_KEY"
```

### getApiKeyOrDefault — Lecture tolérante

```nim
proc getApiKeyOrDefault*(provider: string, default: string = ""): string
```

Retourne `default` si la variable n'existe pas. Utile pour les providers locaux (Ollama) qui n'ont pas besoin de clé :

```nim
let key = getApiKeyOrDefault("ollama", "")  # Ollama n'a pas de clé
```

### Fournisseurs locaux

```nim
proc getOllamaHost*(): string    # OLLAMA_HOST → défaut: http://localhost:11434
proc getLlamaCppHost*(): string  # LLAMACPP_HOST → défaut: http://localhost:8080
proc getLMStudioHost*(): string # LMSTUDIO_HOST → défaut: http://localhost:1234/v1
```

### Bonnes pratiques pour les clés

1. **Fichier `.env`** ( développement) :
```bash
# .env (AJOUTER AU .gitignore !)
export OPENAI_API_KEY="sk-proj-..."
export ANTHROPIC_API_KEY="sk-ant-..."
export GEMINI_API_KEY="AIza..."
```

2. **Vault / SOPS** (production) : Utilisez HashiCorp Vault ou Mozilla SOPS pour gérer les secrets.

3. **Rotation** : Changez les clés régulièrement. Ajoutez un check de validité au démarrage.

4. **Principe du moindre privilège** : Utilisez des clés de projet avec des scopes limités quand c'est possible.

## 30.2 — Permissions des outils (tools/permissions.nim)

### ToolPermission — Les 7 drapeaux de sécurité

```nim
type ToolPermission* = enum
  tpSafe                     ## Sans danger (lecture, calcul)
  tpDangerous                ## Dangereux (exécution de code, suppression)
  tpRequiresConfirmation    ## Nécessite confirmation humaine
  tpWorkspaceOnly            ## Limité au workspace (pas d'accès système)
  tpNoNetwork                ## Interdit l'accès réseau
  tpReadOnly                 ## Lecture seule
  tpWriteOnly                ## Écriture seule
```

### ToolPermissions — Set de drapeaux

```nim
type ToolPermissions* = set[ToolPermission]
```

### defaultSafePermissions / defaultWritePermissions

```nim
proc defaultSafePermissions*(): ToolPermissions  # {tpSafe, tpReadOnly, tpWorkspaceOnly, tpNoNetwork}
proc defaultWritePermissions*(): ToolPermissions  # {tpSafe, tpWorkspaceOnly}
```

### Fonctions de vérification

```nim
proc isDangerous*(perms: ToolPermissions): bool
proc requiresConfirmation*(perms: ToolPermissions): bool
proc isWorkspaceOnly*(perms: ToolPermissions): bool
```

### Exemple : Agent sandboxé

```nim
import nimagent
import nimagent/tools/permissions

# ── Registry avec permissions ──
let registry = newToolRegistry()

# Enregistrement avec permissions
registry.register(Tool(
  name: "safe_calculator",
  description: "Calculatrice sûre",
  schema: calculatorSchema(),
  action: calculatorAction(),
  permissions: defaultSafePermissions()
))

registry.register(Tool(
  name: "system_exec",
  description: "Exécution système (dangereux)",
  schema: execSchema(),
  action: execAction(),
  permissions: {tpDangerous, tpRequiresConfirmation}
))

# ── Hook de sécurité basé sur les permissions ──
let securityHooks = RuntimeHooks(
  beforeToolCall: proc(agent: Agent, toolName: string, args: JsonNode): Future[bool] {.async.} =
    let tool = agent.tools.tools.getOrDefault(toolName)
    if tool.isNil: return true  # Outil non trouvé dans registry

    if isDangerous(tool.permissions):
      traceError(agent.name, "Outil dangereux bloqué: " & toolName)
      return false  # BLOQUER

    if requiresConfirmation(tool.permissions):
      echo "⚠ L'agent veut utiliser: ", toolName
      echo "  Arguments: ", args
      echo "Autoriser ? (o/n)"
      let answer = readLine(stdin)
      return answer.toLowerAscii() in ["o", "oui", "y", "yes"]

    return true
)
```

## 30.3 — Chiffrement quantique (security/quantum_crypto.nim)

Le module `security/quantum_crypto.nim` (18 KB) est un module standalone qui fournit des primitives cryptographiques inspirées de la cryptographie quantique. C'est un module avancé, optionnel, et indépendant du reste du framework.

### Concepts

La cryptographie quantique repose sur les principes de la mécanique quantique :
- **Indétection** : Toute mesure perturbe l'état quantique
- **Non-clonage** : Impossible de copier un état quantique inconnu
- **Intrication** : Deux particules corrélées quelle que soit la distance

**Attention** : Ce module est une simulation logicielle des concepts quantiques, pas une implémentation sur du vrai hardware quantique. Il est utile pour comprendre les concepts et pour des démonstrations pédagogiques.

### Quand l'utiliser

| Scénario | Utiliser quantum_crypto ? |
|----------|------------------------|
| Chiffrement de communication inter-agents | Oui (si haute sécurité requise) |
| Génération de nombres aléatoires | Oui (QBGN - Quantum-Based Random Number Generator) |
| Distribution de clés | Oui (QKD - Quantum Key Distribution) |
| Stockage de secrets | Oui (avec clé dérivée QKD) |
| API web standard | Non (TLS suffit) |
| Données publiques | Non (pas besoin) |

### Intégration avec les agents

```nim
import nimagent/security/quantum_crypto

# ── Générer une clé quantique pour chiffrer les mémoires ──
let qkd = newQuantumKeyDistribution()
let key = qkd.generateKey(keyLength = 256)

# ── Chiffrer les données sensibles avant sauvegarde ──
let sensitive = "Donnée sensible de l'agent"
let encrypted = qkd.encrypt(sensitive, key)

# ── Sauvegarder les données chiffrées ──
writeFile("secure_memory.dat", encrypted)

# ── Déchiffrer au chargement ──
let loaded = readFile("secure_memory.dat")
let decrypted = qkd.decrypt(loaded, key)
```

## 30.4 — Chiffrement AES-GCM (harness/encryption.nim)

Le module `harness/encryption.nim` fournit un chiffrement AES-GCM symétrique pour les communications inter-agents :

```nim
import nimagent/harness/encryption

var enc = newEncryptionManager()
enc.generateKey()  # Clé AES-256 aléatoire

let message = "Message secret entre agents"
let cipher = enc.encrypt(message)
let plain = enc.decrypt(cipher)

assert plain == message
```

**Usage** : Chiffrer les messages transitant sur le bus d'essaim ou les données sauvegardées sur disque.

## 30.5 — Audit de sécurité : Checklist

Pour déployer un agent en production, vérifiez chaque point :

| # | Point de contrôle | Statut |
|---|------------------|--------|
| 1 | Aucune clé API dans le code source | ☐ |
| 2 | `.env` dans `.gitignore` | ☐ |
| 3 | Outils dangereux ont des permissions | ☐ |
| 4 | Hook beforeToolCall filtre les outils par permission | ☐ |
| 5 | Workspace tools valident les chemins (pas de traversal) | ☐ |
| 6 | Communications chiffrées si nécessaire | ☐ |
| 7 | Logs ne contiennent pas de secrets | ☐ |
| 8 | Rate limiting sur les appels LLM | ☐ |
| 9 | Validation des entrées JSON (schema) | ☐ |
| 10 | Tests de sécurité automatisés | ☐ |

## Améliorations proposées

1. **Audit automatique des permissions** : Créer un outil qui scanne tous les outils enregistrés et rapporte ceux sans permissions définies, ceux qui sont dangereux, etc.

2. **Chiffrement de la mémoire** : Chiffrer automatiquement les fichiers `saveToDisk()` de MemoryHistory avec AES-GCM, en utilisant une clé dérivée de l'environnement.

3. **Rotation automatique des clés** : Implémenter un mécanisme qui régénère les clés AES périodiquement et re-chiffre les données.

4. **Analyse de vulnérabilité des prompts** : Un hook `beforeInference` qui détecte les tentatives de prompt injection (instructions système contradictoires, tentatives de manipulation, etc.).

5. **Sandbox système** : Pour les outils qui exécutent du code (Python, Nim, etc.), exécuter dans un conteneur Docker ou un chroot isolé.

6. **Zero-knowledge proofs** : Permettre à un agent de prouver qu'il a exécuté une action correctement sans révéler les données sous-jacentes (utile pour les agents de confidentialité).

---
---

# Partie VIII — Architecture Cognitive

Les deux chapitres les plus profonds du manuel : le Harness (M1-M7) et les SemanticPointers.

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne — Post-quantum crypto (`src/security/quantum_crypto.nim`)

#### Algorithmes supportés

```nim
type
  PQAlgorithm* = enum
    pqMLKEM768,         ## Kyber-768 (clés 1184B, ctxt 1088B)
    pqMLKEM1024,        ## Kyber-1024 (clés 1568B, ctxt 1568B)
    pqMLDSA44,          ## Dilithium-2 (signatures 2.4KB)
    pqMLDSA65,          ## Dilithium-3 (signatures 3.3KB)
    pqMLDSA87,          ## Dilithium-5 (signatures 4.6KB)
    pqSLHDSA128s,       ## SPHINCS+-128s (signatures 7.8KB)
    pqSLHDSA128f,       ## SPHINCS+-128f (signatures 17KB)
    pqHybridX25519MLKEM768  ## Hybride classique + PQC
```

**Pourquoi plusieurs algorithmes ?**  
Le NIST recommande la **diversification algorithmique** : si un algorithme est cassé (ex: une faille structurelle dans les réseaux euclidiens de Kyber), les données protégées par Dilithium (base sur les problèmes des modules de treillis) restent sûres.

#### Types de clés et signatures

```nim
type
  PQKeyPair* = object
    algorithm*: PQAlgorithm
    public_key*: seq[byte]
    secret_key*: seq[byte]
    created_at*: float

  PQSharedSecret* = object
    data*: array[32, byte]   ## 256 bits

  PQSignature* = object
    algorithm*: PQAlgorithm
    data*: seq[byte]
```

**État actuel :** Le fichier quantum_crypto.nim **définit** les types et constantes mais ne contient **pas encore** les implémentations réelles des opérations cryptographiques (encapsulation, décapsulation, signature, vérification). Les procédures `generateKeyPair`, `encapsulate`, `sign`, etc. sont des stubs ou des imports vers `liboqs`.

#### Constantes de taille

```nim
const
  MLKEM768_PUBLICKEYBYTES = 1184
  MLKEM768_SECRETKEYBYTES = 2400
  MLKEM768_CIPHERTEXTBYTES = 1088
  MLKEM768_SSBYTES = 32

  MLDSA65_PUBLICKEYBYTES = 1952
  MLDSA65_SECRETKEYBYTES = 4032
  MLDSA65_SIGBYTES = 3293

  SLHDSA128F_PUBLICKEYBYTES = 32
  SLHDSA128F_SECRETKEYBYTES = 64
  SLHDSA128F_SIGBYTES = 17088
```

**Observation :** Les signatures SPHINCS+ sont **énormes** (17KB). Sur une chaîne de messages dans un swarm, chaque message signé ajoute 17KB de overhead. Pour un swarm de milliers de messages/seconde, cela devient un goulot d'étranglement réseau.

#### Fournisseurs disponibles

```nim
type
  QuantumCryptoProvider* = enum
    qcpLibOQS         ## liboqs (Open Quantum Safe) — C wrapper
    qcpSodiumPQ       ## libsodium avec extensions PQ
    qcpNativeNim      ## Implémentation Nim pure (fallback)
    qcpHardware        ## Accélérateur matériel (T1, etc.)
```

**État actuel :** `qcpNativeNim` est le fallback mais ne contient pas encore d'implémentation complète (les algorithmes post-quantiques nécessitent de la FFT NTT et sont complexes à implémenter correctement en pur Nim).

### Idées d'amélioration (non implémentées)

- **Rotation automatique** : Changer la clé ML-KEM tous les 30 jours pour limiter la fenêtre d'exposition en cas de fuite.
- **Batch signatures** : Signer un lot de 100 messages en une seule signature Merkle pour réduire l'overhead.
- **Hardware acceleration** : Utiliser les instructions AVX2/AVX-512 pour accélérer les opérations de treillis (NTT).
- **Signature stateless avec XMSS** : Remplacer SPHINCS+ par XMSS (eXtended Merkle Signature Scheme) pour des signatures plus petites au prix d'un état à maintenir.



---

*Voir aussi : Chapitre 33 (Skills), Chapitre 34 (Tracing), Chapitre 35 (Sécurité), Chapitre 36 (Harness).*
