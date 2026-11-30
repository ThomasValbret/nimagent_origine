##
## Module Kyber Crypto - Chiffrement Post-Quantique
##
## 1/CONTRÔLE: Échange de clés post-quantique via Kyber KEM (NIST Level 1)
## 2/FONCTION: Génération de paires, encapsulation/décapsulation, dérivation AES
## 3/IMPACT: Sécurité future-proof contre les ordinateurs quantiques
## 4/INTERDÉPENDANCE: nim-kyber externe, nimcrypto pour AES
## 5/AUDITABLE: Toutes les opérations KEM sont comptabilisées
##
## Architecture hybride:
##   - Kyber768 (KEM) pour l'échange de clés sécurisé
##   - AES-256-GCM pour le chiffrement symétrique rapide des données
##

import std/json

const hexChars = "0123456789abcdef"

when defined(useKyber):
  import std/[strutils, base64, times]
  ## Mode avec Kyber (production post-quantique)
  import nim_kyber
  import nimcrypto/[aes, gcm, hmac, sha2]

  type
    KyberKeyPair* = object
      ## Paire de clés Kyber (publique/secrète)
      publicKey*: KyberPublicKey
      secretKey*: KyberSecretKey
      generatedAt*: float  # Timestamp génération

    KyberCiphertext* = object
      ## Ciphertext Kyber (taille fixe ~1088 bytes pour Kyber768)
      data*: seq[byte]

    KyberSharedSecret* = object
      ## Secret partagé dérivé (32 bytes)
      bytes*: array[32, byte]

    PQEncryptionManager* = object
      ## Manager hybride Post-Quantique + Symétrique
      keyPair*: KyberKeyPair           # Clés Kyber
      aesKey*: array[32, byte]         # Clé AES dérivée (cache)
      opsKeygen*: int                  # Compteur générations
      opsEncapsulate*: int             # Compteur encapsulations
      opsDecapsulate*: int             # Compteur décapsulations
      opsEncrypt*: int                 # Compteur chiffrements AES
      opsDecrypt*: int                 # Compteur déchiffrements AES

  # ============================================================================
  # Fonctions utilitaires
  # ============================================================================

  proc toHex*(data: openArray[byte]): string =
    ## Convertit des bytes en hexadécimal
    result = newString(data.len * 2)
    for i, b in data:
      result[i*2] = hexChars[b shr 4]
      result[i*2+1] = hexChars[b and 0x0F]

  proc fromHex*(hexStr: string): seq[byte] =
    ## Convertit un hex string en bytes
    assert hexStr.len mod 2 == 0
    result = newSeq[byte](hexStr.len div 2)
    for i in 0 ..< result.len:
      result[i] = byte(parseHexInt(hexStr[i*2 ..< i*2+2]))

  proc deriveAESKey*(sharedSecret: KyberSharedSecret): array[32, byte] =
    ## Dérive une clé AES-256 à partir du secret partagé Kyber
    ## Utilise SHA3-256 pour la dérivation
    var sha: Sha3_256
    sha.init()
    sha.update(sharedSecret.bytes)
    result = sha.finish()

  # ============================================================================
  # Génération de clés Kyber
  # ============================================================================

  proc generateKyberKeypair*(): KyberKeyPair =
    ## Génère une nouvelle paire de clés Kyber-768
    ## NIST Security Level 1 (équivalent AES-128)
    let (pk, sk) = kyberKeyGen()
    result.publicKey = pk
    result.secretKey = sk
    result.generatedAt = epochTime()

  proc exportPublicKey*(kp: KyberKeyPair): string =
    ## Exporte la clé publique (format hex)
    toHex(kp.publicKey.raw)

  proc exportSecretKey*(kp: KyberKeyPair): string =
    ## Exporte la clé secrète (format hex) - UTILISER AVEC PRÉCAUTION
    toHex(kp.secretKey.raw)

  # ============================================================================
  # Encapsulation / Décapsulation KEM
  # ============================================================================

  proc encapsulate*(publicKey: KyberPublicKey): tuple[ciphertext: KyberCiphertext, sharedSecret: KyberSharedSecret] =
    ## Encapsule un secret partagé pour la clé publique donnée
    ## Retourne (ciphertext à envoyer, secret partagé)
    let (ct, ss) = kyberEncapsulate(publicKey)
    result.ciphertext.data = ct.raw
    result.sharedSecret.bytes = ss.raw

  proc decapsulate*(secretKey: KyberSecretKey, ciphertext: KyberCiphertext): KyberSharedSecret =
    ## Décapsule le secret partagé avec la clé secrète
    let ctObj = KyberCiphertextObj(raw: ciphertext.data)
    let ss = kyberDecapsulate(secretKey, ctObj)
    result.bytes = ss.raw

  # ============================================================================
  # Chiffrement AES-256-GCM avec clé dérivée
  # ============================================================================

  proc aesEncrypt*(key: array[32, byte], plaintext: string, associatedData: string = ""): tuple[ciphertext: seq[byte], nonce: array[12, byte], tag: array[16, byte]] =
    ## Chiffre avec AES-256-GCM
    var cipher: GCM[aes256]
    var nonce: array[12, byte]
    # Génère nonce aléatoire (dans la vraie implémentation, utiliser urandom)
    for i in 0 ..< 12:
      nonce[i] = byte(i)  # TODO: remplacer par source aléatoire

    cipher.init(key, nonce, associatedData)
    result.ciphertext = newSeq[byte](plaintext.len)
    var tag: array[16, byte]
    cipher.encrypt(cast[ptr byte](addr plaintext[0]), addr result.ciphertext[0], plaintext.len)
    cipher.getTag(tag)
    result.nonce = nonce
    result.tag = tag

  proc aesDecrypt*(key: array[32, byte], ciphertext: seq[byte], nonce: array[12, byte], tag: array[16, byte], associatedData: string = ""): string =
    ## Déchiffre avec AES-256-GCM
    var cipher: GCM[aes256]
    cipher.init(key, nonce, associatedData)
    result = newString(ciphertext.len)
    cipher.decrypt(addr ciphertext[0], cast[ptr byte](addr result[0]), ciphertext.len)
    var computedTag: array[16, byte]
    cipher.getTag(computedTag)
    # Vérifie l'authentification
    if not equalMem(addr tag[0], addr computedTag[0], 16):
      raise newException(ValueError, "AES-GCM: authentication tag mismatch")

  # ============================================================================
  # Manager hybride complet
  # ============================================================================

  proc newPQEncryptionManager*(): PQEncryptionManager =
    ## Initialise un nouveau manager avec paire Kyber fraîche
    result.keyPair = generateKyberKeypair()
    result.aesKey = deriveAESKey(KyberSharedSecret(bytes: result.keyPair.secretKey.raw[0..31]))
    result.opsKeygen = 1

  proc rotateKeys*(em: var PQEncryptionManager) =
    ## Génère une nouvelle paire de clés (forward secrecy)
    em.keyPair = generateKyberKeypair()
    em.aesKey = deriveAESKey(KyberSharedSecret(bytes: em.keyPair.secretKey.raw[0..31]))
    em.opsKeygen += 1

  proc getPublicKeyForExchange*(em: PQEncryptionManager): string =
    ## Retourne la clé publique à partager avec les pairs
    exportPublicKey(em.keyPair)

  proc encapsulateFor*(em: var PQEncryptionManager, recipientPubKeyHex: string): tuple[ciphertext: string, encryptedData: string] =
    ## Encapsule pour un destinataire et chiffre des données
    let recipientPubKey = KyberPublicKey(raw: fromHex(recipientPubKeyHex))
    let (ct, ss) = encapsulate(recipientPubKey)
    em.opsEncapsulate += 1

    let aesKey = deriveAESKey(ss)
    let enc = aesEncrypt(aesKey, "data")  # TODO: accepter data en param
    em.opsEncrypt += 1

    result.ciphertext = encode(ct.data)  # Ciphertext Kyber à envoyer
    result.encryptedData = $(%*{
      "ct": encode(enc.ciphertext),
      "nonce": toHex(enc.nonce),
      "tag": toHex(enc.tag)
    })

  proc decryptReceived*(em: var PQEncryptionManager, kyberCiphertext: string, encryptedPayload: string): string =
    ## Déchiffre des données reçues
    let ct = KyberCiphertext(data: decode(kyberCiphertext))
    let ss = decapsulate(em.keyPair.secretKey, ct)
    em.opsDecapsulate += 1

    let aesKey = deriveAESKey(ss)
    let payload = parseJson(encryptedPayload)
    let ctBytes = decode(payload["ct"].getStr())
    let nonce = fromHex(payload["nonce"].getStr())
    let tag = fromHex(payload["tag"].getStr())

    var nonceArr: array[12, byte]
    var tagArr: array[16, byte]
    copyMem(addr nonceArr[0], addr nonce[0], 12)
    copyMem(addr tagArr[0], addr tag[0], 16)

    result = aesDecrypt(aesKey, ctBytes, nonceArr, tagArr)
    em.opsDecrypt += 1

  proc getAuditStats*(em: PQEncryptionManager): JsonNode =
    ## Retourne les statistiques d'utilisation cryptographique
    %*{
      "kyber_version": "768",
      "nist_level": 1,
      "key_generation": em.opsKeygen,
      "encapsulations": em.opsEncapsulate,
      "decapsulations": em.opsDecapsulate,
      "aes_encryptions": em.opsEncrypt,
      "aes_decryptions": em.opsDecrypt,
      "post_quantum": true,
      "hybrid_mode": "KyberKEM + AES-256-GCM"
    }

else:
  ## Mode STUB (sans dépendance nim-kyber)
  ## Permet compilation/test sans la librairie

  type
    KyberKeyPair* = object
      stubKey*: string

    PQEncryptionManager* = object
      stubMode*: bool
      opsKeygen*: int
      opsEncapsulate*: int
      opsDecapsulate*: int
      opsEncrypt*: int
      opsDecrypt*: int

  proc newPQEncryptionManager*(): PQEncryptionManager =
    ## Create a fallback manager without post-quantum support
    result.stubMode = true
    result.opsKeygen = 0

  proc generateKyberKeypair*(): KyberKeyPair =
    ## Return a placeholder keypair
    result.stubKey = "PLACEHOLDER_KEY"

  proc exportPublicKey*(kp: KyberKeyPair): string =
    ## Export the stub public key
    kp.stubKey

  proc getPublicKeyForExchange*(em: PQEncryptionManager): string =
    ## Return the current exchange key for this manager
    "EXCHANGE_" & $em.opsKeygen

  proc rotateKeys*(em: var PQEncryptionManager) =
    ## Increment the key generation counter
    em.opsKeygen += 1

  proc getAuditStats*(em: PQEncryptionManager): JsonNode =
    ## Return audit statistics for this encryption manager
    %*{
      "kyber_version": "STUB",
      "nist_level": 0,
      "key_generation": em.opsKeygen,
      "encapsulations": em.opsEncapsulate,
      "decapsulations": em.opsDecapsulate,
      "aes_encryptions": em.opsEncrypt,
      "aes_decryptions": em.opsDecrypt,
      "post_quantum": false,
      "hybrid_mode": "STUB MODE - install nim-kyber for PQ crypto",
      "warning": "Post-quantum cryptography not available"
    }

# ============================================================================
# Tests
# ============================================================================

when isMainModule:
  when defined(useKyber):
    echo "=== Test Module Kyber Crypto ==="
    echo "Mode: POST-QUANTUM (Kyber768 + AES-256-GCM)"
    echo ""

    var em = newPQEncryptionManager()
    echo "✅ Paire de clés générée"

    let pubKey = em.getPublicKeyForExchange()
    echo "Clé publique (hex): ", pubKey[0..<64], "..."

    # Simulation d'échange
    let recipient = newPQEncryptionManager()
    let recipientPubKey = recipient.getPublicKeyForExchange()

    echo ""
    echo "=== Audit Stats ==="
    echo em.getAuditStats().pretty()

  else:
    echo "=== Test Module Kyber Crypto ==="
    echo "Mode: STUB (définir -d:useKyber pour activer)"
    echo ""
    echo "Pour installer: nimble install nim_kyber"
    echo "Pour activer: nim c -d:useKyber fichier.nim"
    echo ""

    var em = newPQEncryptionManager()
    echo em.getAuditStats().pretty()
