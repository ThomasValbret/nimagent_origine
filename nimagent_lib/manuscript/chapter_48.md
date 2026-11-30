# Chapter 48 – Crypto Cognitif : Chiffrement adaptatif

## 🎓 Guide du débutant

Le **crypto cognitif** change de politique de chiffrement selon l'état mental de l'agent.

### 48.1. La menace quantique

Les ordinateurs quantiques pourraient casser RSA et ECC (les algorithmes actuels). Les algorithmes à **résistance quantique** comme **Kyber** (NIST standard) protègent contre cette menace.

| Type | Exemple | Résistance quantique |
|---|---|---|
| Traditionnel | RSA, ECC | ❌ Non (Shor's algorithm) |
| Hybride | Kyber + AES | ⚠️ Partielle |
| Post-quantique | Kyber pur | ✅ Oui |

### 48.2. Adatptation aux variables cognitives

Le module `cognitive_crypto.nim` ajuste la politique selon les variables V1–V5 du harness :

| Variable | Politique chiffrement | Pourquoi ? |
|---|---|---|
| **V3 (Fatigue)** | Rotation de clés plus fréquente | Agent fatigué → plus vulnérable |
| **V4 (Menace)** | Mode "Quantum Paranoid" | Menace élevée → double chiffrement |
| **V5 (Urgence)** | Priorise AES (rapide) | Urgent → vitesse > sécurité |

### 48.3. Exemple rapide

```nim
import nimagent/harness/cognitive_crypto

let engine = newCognitiveCryptoEngine()

# Session standard
let session = engine.createSession(peerId = "server_01", policy = cpHybrid)

# Vérifier si rotation nécessaire
if engine.shouldRotate(session):
  engine.rotateSession("server_01")

# Chiffrer avec adaptation cognitive
let encrypted = engine.encryptWithCognition(
  data = "Message secret",
  peerId = "server_01",
  stateVars = StateVariables(v3_fatigue_level: 0.2, v4_threat_level: 0.8, v5_urgency: 0.1)
)
```

Si V4 (menace) = 0.8, le moteur bascule automatiquement en mode `cpQuantumParanoid` (rotations fréquentes + double encapsulation).

---

## 🔧 Guide du développeur

### Récupérer le rapport crypto

```nim
let report = engine.getCryptoReport()
echo report["active_sessions"]
echo report["total_rotations"]
echo report["current_policy"]
```

### Enregistrer un événement crypto

```nim
engine.logCryptoEvent(
  event = ceRotation,
  session = session,
  reason = "Threat level exceeded 0.7"
)
```

Les événements crypto sont journalisés dans M6 (mémoire épisodique) pour audit post-mortem.

### Sélection de politique automatique

```nim
proc selectPolicy(engine: CognitiveCryptoEngine,
                  defaultPolicy: CryptoPolicy,
                  stateVars: StateVariables): CryptoPolicy
```

- Si V4 > 0.7 et V3 > 0.8 : `cpQuantumParanoid`
- Si V5 > 0.8 : `cpStandard` (AES-256 seul, rapide)
- Sinon : `defaultPolicy` (souvent `cpHybrid`)

---

## 🔬 Expert Corner

### Implémentation interne (`src/harness/cognitive_crypto.nim`)

#### Types et politiques (lignes 25–63)

```nim
type
  CryptoPolicy* = enum
    cpStandard,       ## AES-256-GCM seul (rapide)
    cpHybrid,         ## Kyber KEM + AES (recommandé)
    cpQuantumParanoid ## Rotations fréquentes, double encapsulation

  CryptoSession* = object
    sessionId*: string
    peerId*: string
    policy*: CryptoPolicy
    created_at*: float
    last_used*: float
    rotations*: int
    keyMaterial*: JsonNode  ## Données de clés (opaque)

  CognitiveCryptoEngine* = ref object
    sessions*: Table[string, CryptoSession]
    defaultPolicy*: CryptoPolicy
    rotationInterval*: float  ## Secondes entre rotations
    threatThreshold*: float   ## V4 > threshold → paranoid
    fatigueThreshold*: float  ## V3 > threshold → rotation
    urgencyThreshold*: float  ## V5 > threshold → standard
```

**Architecture cognitive** : Le moteur crypto est piloté par `updatePolicyFromState` qui lit les variables V1–V5 et choisit la politique optimale.

#### Sélection de politique (`selectPolicy`, ligne 93)

```nim
proc selectPolicy*(engine: CognitiveCryptoEngine,
                   defaultPolicy: CryptoPolicy,
                   stateVars: StateVariables): CryptoPolicy =
  if stateVars.v4_threat_level > engine.threatThreshold:
    if stateVars.v3_fatigue_level > engine.fatigueThreshold:
      return cpQuantumParanoid
    return cpHybrid

  if stateVars.v5_urgency > engine.urgencyThreshold:
    return cpStandard  # Vitesse avant sécurité

  return defaultPolicy
```

**Double seuil** : Le passage à `cpQuantumParanoid` nécessite à la fois `V4 > threshold` ET `V3 > fatigueThreshold`. Cela évite le switch trop fréquent entre modes. Un agent menacé mais alerte reste en `cpHybrid`.

#### Rotation de clés (`rotateSession`, ligne 186)

```nim
proc rotateSession*(engine: CognitiveCryptoEngine, peerId: string): bool =
  if not engine.sessions.hasKey(peerId):
    return false
  var session = engine.sessions[peerId]

  # Générer nouvelle clé
  let newKeyMaterial = generateNewKeyMaterial(session.policy)
  session.keyMaterial = newKeyMaterial
  session.rotations += 1
  session.last_used = epochTime()

  engine.logCryptoEvent(ceRotation, session,
    "Manual rotation triggered")
  return true
```

La rotation de clés est **forward secure** : compromettre une clé ne compromet pas les messages antérieurs (les clés sont indépendantes).

#### Chiffrement adaptatif (`encryptWithCognition`, ligne 205)

```nim
proc encryptWithCognition*(engine: CognitiveCryptoEngine,
                           data: string,
                           peerId: string,
                           stateVars: StateVariables): JsonNode =
  let policy = selectPolicy(engine, engine.defaultPolicy, stateVars)
  var session = engine.sessions[peerId]

  # Vérifier rotation
  if shouldRotate(engine, session):
    rotateSession(engine, peerId)
    session = engine.sessions[peerId]  ## Recharger après rotation

  # Dual-encrypt en mode paranoid
  if policy == cpQuantumParanoid:
    let inner = encryptAES(data, session.keyMaterial)
    let outer = encryptKyber(inner, session.keyMaterial)
    result = %*{
      "cipher": outer,
      "policy": "quantum_paranoid",
      "double_encrypted": true
    }
  elif policy == cpHybrid:
    let kem = encapsulateKyber(session.keyMaterial)
    let encrypted = encryptAES(data, kem.sharedSecret)
    result = %*{"cipher": encrypted, "policy": "hybrid"}
  else:
    ## cpStandard
    result = %*{"cipher": encryptAES(data, session.keyMaterial), "policy": "standard"}
```

**Double encapsulation** : En mode `cpQuantumParanoid`, le message est d'abord chiffré avec AES, puis l'enveloppe AES est chiffrée avec Kyber. Si Kyber est cassé un jour, l'attaquant ne récupère encore que du texte AES-chiffré.

### Idées d'amélioration (non implémentées)

1. **Hardware Security Module (HSM) integration** : Générer les clés Kyber dans un HSM physique au lieu de software-only.
2. **Zero-knowledge proofs** : Prouver qu'un message a été chiffré avec une certaine politique sans révéler le contenu — utile pour audit externe.
3. **Quantum key distribution (QKD)** : Intégrer un canal QKD physique pour distribuer les clés avec sécurité informationnelle (impossible à casser même avec un ordinateur quantique).
4. **Blockchain anchoring** : Hasher les clés publiques sur une blockchain pour empêcher les attaques man-in-the-middle par substitution de clés.
5. **Méta-apprentissage** : Utiliser M5 pour apprendre quelle politique est optimale pour chaque type de tâche (chat vs file access vs HTTP call).

---

*Voir aussi : Chapitre 35 (Sécurité Crypto), Chapitre 36 (Harness), Chapitre 37 (Semantic Pointers).*