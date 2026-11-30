# Chapter 53 – Kyber Crypto : Chiffrement post-quantique

## 🎓 Guide du débutant

**Kyber** est un algorithme de chiffrement résistant aux ordinateurs quantiques, standardisé par le NIST.

### Pourquoi la cryptographie post-quantique ?

Les ordinateurs quantiques pourraient casser :
- **RSA** (factorisation rapide via l'algorithme de Shor)
- **ECC** (logarithme discret rapide)

Mais pas les algorithmes basés sur les **réseaux euclidiens** comme Kyber.

### Architecture hybride

```
┌─────────────────┐      encapsulation      ┌─────────────────┐
│ Clé publique    │ ──────────────────────→ │ Ciphertext      │
│ Kyber           │                         │ + Secret partagé│
└─────────────────┘                         └─────────────────┘
         │                                           │
         │ décapsulation (avec clé secrète)        │
         └───────────────────────────────────────────┘
                           │
                           ▼
                    ┌──────────────┐
                    │ Secret 32B   │
                    │ partagé      │
                    └──────┬───────┘
                           │ SHA3-256
                           ▼
                    ┌──────────────┐
                    │ Clé AES-256  │
                    └──────┬───────┘
                           │
                           ▼
                    ┌──────────────┐
                    │ Chiffrement  │
                    │ AES-256-GCM  │
                    └──────────────┘
```

1. **Kyber** échange une clé (KEM)
2. **SHA3-256** dérive une clé AES
3. **AES-256-GCM** chiffre les données rapidement

### 53.1. Générer une paire de clés

```nim
import nimagent/harness/kyber_crypto

when defined(useKyber):
  let keypair = generateKyberKeypair()
  echo "Clé publique : ", exportPublicKey(keypair)
```

Sans le flag `useKyber`, le module est vide (compilation conditionnelle).

### 53.2. Encapsuler et décapsuler

```nim
# Alice encapsule avec la clé publique de Bob
let (ciphertext, sharedSecret) = encapsulate(keypair.publicKey)

# Bob décapsule avec sa clé secrète
let recovered = decapsulate(ciphertext, keypair.secretKey)
assert recovered.bytes == sharedSecret.bytes
```

### 53.3. Dériver une clé AES

```nim
let aesKey = deriveAESKey(sharedSecret)
# aesKey est un tableau de 32 octets, prêt pour AES-256-GCM
```

---

## 🔧 Guide du développeur

### Chiffrement hybride complet

```nim
proc hybridEncrypt*(publicKey: KyberPublicKey, plaintext: string): JsonNode =
  let (ct, secret) = encapsulate(publicKey)
  let aesKey = deriveAESKey(secret)

  # Chiffrer avec AES-256-GCM
  let (encrypted, nonce, tag) = aesGcmEncrypt(plaintext, aesKey)

  result = %*{
    "kyber_ciphertext": toHex(ct.data),
    "aes_nonce": toHex(nonce),
    "aes_ciphertext": toHex(encrypted),
    "aes_tag": toHex(tag)
  }
```

### Déchiffrement hybride

```nim
proc hybridDecrypt*(keypair: KyberKeyPair, envelope: JsonNode): string =
  let ct = fromHex(envelope["kyber_ciphertext"].getStr)
  let secret = decapsulate(KyberCiphertext(data: ct), keypair.secretKey)
  let aesKey = deriveAESKey(secret)

  let encrypted = fromHex(envelope["aes_ciphertext"].getStr)
  let nonce = fromHex(envelope["aes_nonce"].getStr)
  let tag = fromHex(envelope["aes_tag"].getStr)

  result = aesGcmDecrypt(encrypted, aesKey, nonce, tag)
```

**Pourquoi chiffrer l'enveloppe Kyber ?** Le ciphertext est public mais l'attaquant quantique doit le casser pour récupérer le secret. En hybride, même si Kyber est cassé, l'attaquant doit aussi casser AES.

---

## 🔬 Expert Corner

### Implémentation interne (`src/harness/kyber_crypto.nim`)

#### Compilation conditionnelle (lignes 1–15)

```nim
when defined(useKyber):
  import std/[strutils, base64, times]
  import nim_kyber
  import nimcrypto/[aes, gcm, hmac, sha2]
  ## ... tout le module
else:
  ## Mode sans Kyber (développement, tests)
  ## Si useKyber n'est pas défini, le module exporte des stubs vides
```

**Pourquoi `when defined` ?** `nim-kyber` et `nimcrypto` sont des dépendances lourdes. En développement, on compile sans ces dépendances pour des cycles de compilation plus rapides.

#### Types principaux (lignes 20–55)

```nim
type
  KyberKeyPair* = object
    publicKey*: KyberPublicKey
    secretKey*: KyberSecretKey
    generatedAt*: float

  KyberCiphertext* = object
    data*: seq[byte]  ## ~1088 bytes pour Kyber768

  KyberSharedSecret* = object
    bytes*: array[32, byte]

  PQEncryptionManager* = object
    keyPair*: KyberKeyPair
    aesKey*: array[32, byte]
    opsKeygen*: int        # Compteur : auditabilité
    opsEncapsulate*: int
    opsDecapsulate*: int
    opsEncrypt*: int
    opsDecrypt*: int
```

**Compteurs d'opérations** : Chaque opération KEM est comptabilisée. Cela permet d'auditer l'usage crypto : si `opsKeygen` augmente anormalement, cela peut indiquer une attaque par exhaustion de clés.

#### Encapsulation (`encapsulate`, ligne 96)

```nim
proc encapsulate*(publicKey: KyberPublicKey):
    tuple[ciphertext: KyberCiphertext, sharedSecret: KyberSharedSecret] =
  let (ct, ss) = kyberEncapsulate(publicKey)
  result.ciphertext = KyberCiphertext(data: ct.raw)
  result.sharedSecret = KyberSharedSecret(bytes: ss.raw)
```

**KEM vs ECIES** : Kyber est un KEM (Key Encapsulation Mechanism), pas un chiffrement direct. On ne chiffre pas avec la clé publique — on génère aléatoirement un secret, on l'encapsule dans un ciphertext, et on envoie le ciphertext.

#### Dérivation SHA3 (`deriveAESKey`, ligne 66)

```nim
proc deriveAESKey*(sharedSecret: KyberSharedSecret): array[32, byte] =
  var sha: Sha3_256
  sha.init()
  sha.update(sharedSecret.bytes)
  result = sha.finish()
```

**SHA3-256 vs SHA-256** : SHA3 utilise une construction sponge différente de SHA-2. L'utilisation de SHA3 ici est une précaution de defense-in-depth : si un jour une faiblesse est trouvée dans SHA-2, la dérivation de clé reste sécurisée.

#### Chiffrement AES-GCM (`aesGcmEncrypt`, ligne 150)

```nim
proc aesGcmEncrypt*(plaintext: string, key: array[32, byte]):
    tuple[ciphertext: seq[byte], nonce: array[12, byte], tag: array[16, byte]] =
  var aes: aes.AES256Context
  aes.init(key)

  var nonce: array[12, byte]
  for i in 0..<12:
    nonce[i] = byte(rand(256))  # Nonce aléatoire

  var tag: array[16, byte]
  result.ciphertext = gcmEncrypt(aes, nonce, plaintext.toBytes(), tag)
  result.nonce = nonce
  result.tag = tag
```

**Authentification** : GCM fournit à la fois le chiffrement et l'authentification (MAC). Le `tag` de 16 octets empêche les attaques par modification de ciphertext.

**Nonce aléatoire** : Un nonce de 96 bits (12 octets) permet 2^96 messages unique sans répétition de nonce. Avec des messages fréquents, la probabilité de collision négligeable.

### Idées d'amélioration (non implémentées)

1. **HQC/BIKE fallback** : Implémenter plusieurs algorithmes post-quantiques (HQC, BIKE) et sélectionner dynamiquement le plus rapide selon le profil de l'agent.
2. **Forward secrecy** : Générer un nouveau secret partagé pour chaque message (via ephemeral Kyber) plutôt que de réutiliser le même `sharedSecret`.
3. **Hardware acceleration** : Utiliser les instructions AES-NI du CPU pour accélérer le chiffrement symétrique de 10–100x.
4. **Side-channel resistance** : Implémenter des contre-mesures contre les attaques par canal auxiliaire (timing, power analysis) sur la décapsulation Kyber.
5. **Certificate transparency** : Publier les clés publiques Kyber sur un log public (inspiré de Certificate Transparency) pour détecter les clés malveillantes.

---

*Voir aussi : Chapitre 35 (Sécurité), Chapitre 48 (Crypto cognitif), Chapitre 42 (Network Architecture).*