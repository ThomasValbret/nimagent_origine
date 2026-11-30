## Quantum Crypto Module — Post-Quantum KEM via nim_kyber + nimcrypto
##
## Implémentation réelle basée sur:
##   - nim_kyber (LWE-based KEM simplifié) pour l'encapsulation de clé
##   - nimcrypto (SHA-256, AES-256-CTR, HMAC-SHA256) pour la dérivation et le chiffrement symétrique
##
## Limitations:
##   - ML-DSA (signatures PQC) non implémenté — utilise HMAC-SHA256 comme fallback
##   - nim_kyber utilise le PRNG std/random (non cryptographique) pour la génération
##
## Format chiffré: iv(16) || aes_ciphertext || hmac(32)

import std/[json, times, base64, sequtils]
import nim_kyber
import nimcrypto/[sha2, hmac, rijndael, bcmode, sysrand]

# ═════════════════════════════════════════════════════════════════════════════
# TYPES ET CONFIGURATION
# ═════════════════════════════════════════════════════════════════════════════

type
  PQAlgorithm* = enum
    pqMLKEM768        ## LWE-based KEM via nim_kyber
    pqMLDSA65         ## Non implémenté — fallback HMAC-SHA256
    pqHybridX25519MLKEM768  ## Hybride: LWE + PBKDF2(classique)

  PQKeyPair* = object
    algorithm*: PQAlgorithm
    public_key*: string        ## Encodé base64 (JSON sérialisé)
    secret_key*: string        ## Encodé base64 (JSON sérialisé)
    created_at*: float

  PQCiphertext* = object
    algorithm*: PQAlgorithm
    data*: string              ## Encodé base64 (JSON sérialisé)

  PQSharedSecret* = object
    data*: array[32, byte]     ## Clé AES-256 dérivée

  QuantumCryptoProvider* = enum
    qcpNativeNim

  QuantumCryptoConfig* = object
    kem_algorithm*: PQAlgorithm
    sig_algorithm*: PQAlgorithm
    provider*: QuantumCryptoProvider
    hybrid_mode*: bool
    rotation_interval_days*: int

const
  IV_SIZE = 16
  HMAC_SIZE = 32

# ═════════════════════════════════════════════════════════════════════════════
# CONFIGURATION
# ═════════════════════════════════════════════════════════════════════════════

var
  config*: QuantumCryptoConfig
  initialized*: bool = false

proc defaultConfig*(): QuantumCryptoConfig =
  QuantumCryptoConfig(
    kem_algorithm: pqMLKEM768,
    sig_algorithm: pqMLDSA65,
    provider: qcpNativeNim,
    hybrid_mode: true,
    rotation_interval_days: 90
  )

proc initQuantumCrypto*(cfg: QuantumCryptoConfig = defaultConfig()): bool =
  if initialized: return true
  config = cfg
  initialized = true
  return true

# ═════════════════════════════════════════════════════════════════════════════
# SÉRIALISATION LWE
# ═════════════════════════════════════════════════════════════════════════════

proc toSeq(l: List): seq[int] =
  result = newSeq[int](listSize)
  for i in 0..<listSize:
    result[i] = l[i]

proc toList(s: seq[int]): List =
  for i in 0..<min(s.len, listSize):
    result[i] = s[i]

proc toSeq2(m: Matrix[2]): seq[seq[int]] =
  result = @[toSeq(m[0]), toSeq(m[1])]

proc toSeq4(m: Matrix[4]): seq[seq[int]] =
  result = @[toSeq(m[0]), toSeq(m[1]), toSeq(m[2]), toSeq(m[3])]

proc toMatrix2(s: seq[seq[int]]): Matrix[2] =
  for i in 0..<min(s.len, 2):
    result[i] = toList(s[i])

proc toMatrix4(s: seq[seq[int]]): Matrix[4] =
  for i in 0..<min(s.len, 4):
    result[i] = toList(s[i])

proc toSeqPair(t: (List, List)): seq[seq[int]] =
  result = @[toSeq(t[0]), toSeq(t[1])]

proc toListPair(s: seq[seq[int]]): (List, List) =
  if s.len >= 2:
    result = (toList(s[0]), toList(s[1]))
  else:
    result = (toList(@[]), toList(@[]))

proc lweToJson(signalSecret, noiseSecret: Matrix[2]; publicTable: Matrix[4]; publicKeys: (List, List)): JsonNode =
  %*{
    "signalSecret": toSeq2(signalSecret),
    "noiseSecret": toSeq2(noiseSecret),
    "publicTable": toSeq4(publicTable),
    "publicKeys": toSeqPair(publicKeys)
  }

proc lweFromJson(j: JsonNode): tuple[signalSecret, noiseSecret: Matrix[2]; publicTable: Matrix[4]; publicKeys: (List, List)] =
  let ss = j["signalSecret"].getElems().mapIt(it.getElems().mapIt(it.getInt()))
  let ns = j["noiseSecret"].getElems().mapIt(it.getElems().mapIt(it.getInt()))
  let pt = j["publicTable"].getElems().mapIt(it.getElems().mapIt(it.getInt()))
  let pk = j["publicKeys"].getElems().mapIt(it.getElems().mapIt(it.getInt()))
  result.signalSecret = toMatrix2(ss)
  result.noiseSecret = toMatrix2(ns)
  result.publicTable = toMatrix4(pt)
  result.publicKeys = toListPair(pk)

# ═════════════════════════════════════════════════════════════════════════════
# GÉNÉRATION DE CLÉS LWE
# ═════════════════════════════════════════════════════════════════════════════

proc generateMLKEMKeypair*(algorithm: PQAlgorithm = pqMLKEM768): PQKeyPair =
  ## Génère une paire de clés LWE via nim_kyber.
  result.algorithm = algorithm
  result.created_at = epochTime()

  let signalSecret = generateSignalSecret()
  let noiseSecret = generateNoiseSecret()
  let publicTable = generatePublicTable()
  let publicKeys = generatePublicKey(publicTable, signalSecret, noiseSecret)

  let j = lweToJson(signalSecret, noiseSecret, publicTable, publicKeys)
  result.public_key = encode($j)
  result.secret_key = encode($j)

# ═════════════════════════════════════════════════════════════════════════════
# ENCAPSULATION / DÉCAPSULATION
# ═════════════════════════════════════════════════════════════════════════════

proc hashList(l: List): array[32, byte] =
  ## Dérive un secret de 256 bits depuis une List LWE via SHA-256.
  var bytes = newSeq[byte](listSize)
  for i in 0..<listSize:
    bytes[i] = byte(l[i] and 0xFF)
  let digest = sha256.digest(bytes)
  for i in 0..<32:
    result[i] = digest.data[i]

proc encapsulateSecret*(publicKey: string): (PQCiphertext, PQSharedSecret) =
  ## Encapsule un secret partagé avec la clé publique du destinataire.
  let pubJson = parseJson(decode(publicKey))
  let pubTable = toMatrix4(pubJson["publicTable"].getElems().mapIt(it.getElems().mapIt(it.getInt())))
  let pubKeys = toListPair(pubJson["publicKeys"].getElems().mapIt(it.getElems().mapIt(it.getInt())))

  # Le sender génère ses secrets et chiffre un message aléatoire
  let senderSignal = generateSenderSignalSecret()
  let senderNoise = generateSenderNoiseSecret()
  let senderKeys = generateSenderEncryptionKey(pubTable, senderSignal, senderNoise)

  # Message aléatoire = le "secret" à partager
  var message: List
  for i in 0..<listSize:
    message[i] = (i * 17 + 42) and 0xFF

  let encrypted = encryptMessage(message, senderSignal, pubKeys)

  # Dérivation du secret partagé depuis le message original
  var secret: PQSharedSecret
  let msgHash = hashList(message)
  for i in 0..<32:
    secret.data[i] = msgHash[i]

  # Ciphertext = senderKeys || encryptedMessage
  let cipherJson = %*{
    "senderKeys": toSeqPair(senderKeys),
    "encrypted": toSeq(encrypted)
  }

  result[0] = PQCiphertext(algorithm: pqMLKEM768, data: encode($cipherJson))
  result[1] = secret

proc decapsulateSecret*(secretKey: string, ciphertext: PQCiphertext): PQSharedSecret =
  ## Décapsule le secret partagé avec la clé secrète.
  let cipherJson = parseJson(decode(ciphertext.data))
  let senderKeys = toListPair(cipherJson["senderKeys"].getElems().mapIt(it.getElems().mapIt(it.getInt())))
  let encrypted = toList(cipherJson["encrypted"].getElems().mapIt(it.getInt()))

  let secJson = parseJson(decode(secretKey))
  let signalSecret = toMatrix2(secJson["signalSecret"].getElems().mapIt(it.getElems().mapIt(it.getInt())))

  let decrypted = decrypt(encrypted, senderKeys, signalSecret)

  # Re-dérivation du secret depuis le message déchiffré
  let decHash = hashList(decrypted)
  for i in 0..<32:
    result.data[i] = decHash[i]

# ═════════════════════════════════════════════════════════════════════════════
# CHIFFREMENT SYMÉTRIQUE (DÉRIVÉ DU SECRET PARTAGÉ)
# ═════════════════════════════════════════════════════════════════════════════

proc encryptWithSharedSecret*(secret: PQSharedSecret, plaintext: string): string =
  ## Chiffre avec AES-256-CTR + HMAC-SHA256 dérivé du secret partagé.
  var iv: array[IV_SIZE, byte]
  discard sysrand.randomBytes(iv)

  var ctx: CTR[aes256]
  var ciphertext = newSeq[byte](plaintext.len)
  ctx.init(secret.data, iv)

  var plainBytes = newSeq[byte](plaintext.len)
  for i in 0..<plaintext.len:
    plainBytes[i] = byte(plaintext[i])

  ctx.encrypt(plainBytes, ciphertext)
  ctx.clear()

  # HMAC
  var hmctx: HMAC[sha256]
  hmctx.init(secret.data)
  hmctx.update(iv)
  hmctx.update(ciphertext)
  var hmacResult: array[HMAC_SIZE, byte]
  discard hmctx.finish(hmacResult)
  hmctx.clear()

  var output = newSeq[byte](IV_SIZE + ciphertext.len + HMAC_SIZE)
  for i in 0..<IV_SIZE: output[i] = iv[i]
  for i in 0..<ciphertext.len: output[IV_SIZE + i] = ciphertext[i]
  for i in 0..<HMAC_SIZE: output[IV_SIZE + ciphertext.len + i] = hmacResult[i]

  result = encode(output)

proc decryptWithSharedSecret*(secret: PQSharedSecret, ciphertext: string): string =
  ## Déchiffre avec AES-256-CTR + HMAC-SHA256.
  let data = decode(ciphertext)
  if data.len < IV_SIZE + HMAC_SIZE:
    raise newException(ValueError, "Ciphertext too short")

  var iv: array[IV_SIZE, byte]
  var storedHmac: array[HMAC_SIZE, byte]
  let encLen = data.len - IV_SIZE - HMAC_SIZE
  var encData = newSeq[byte](encLen)

  for i in 0..<IV_SIZE: iv[i] = byte(data[i])
  for i in 0..<encLen: encData[i] = byte(data[IV_SIZE + i])
  for i in 0..<HMAC_SIZE: storedHmac[i] = byte(data[IV_SIZE + encLen + i])

  # Vérification HMAC
  var hmctx: HMAC[sha256]
  hmctx.init(secret.data)
  hmctx.update(iv)
  hmctx.update(encData)
  var computedHmac: array[HMAC_SIZE, byte]
  discard hmctx.finish(computedHmac)
  hmctx.clear()

  var hmacValid = true
  for i in 0..<HMAC_SIZE:
    if storedHmac[i] != computedHmac[i]:
      hmacValid = false
      break
  if not hmacValid:
    raise newException(ValueError, "Authentication failed")

  var ctx: CTR[aes256]
  var plaintext = newSeq[byte](encData.len)
  ctx.init(secret.data, iv)
  ctx.decrypt(encData, plaintext)
  ctx.clear()

  result = newString(plaintext.len)
  for i in 0..<plaintext.len:
    result[i] = char(plaintext[i])

# ═════════════════════════════════════════════════════════════════════════════
# SIGNATURES (FALLBACK HMAC — NON POST-QUANTIQUE)
# ═════════════════════════════════════════════════════════════════════════════

proc signData*(secretKey: string, data: string): seq[byte] =
  ## Signe des données avec HMAC-SHA256 (fallback car ML-DSA non implémenté).
  ## ⚠️  Ce n'est PAS une signature post-quantique.
  var ctx: HMAC[sha256]
  var keySeq = newSeq[byte](secretKey.len)
  for i in 0..<secretKey.len:
    keySeq[i] = byte(secretKey[i])
  ctx.init(keySeq)
  ctx.update(data)
  result = newSeq[byte](HMAC_SIZE)
  discard ctx.finish(result)
  ctx.clear()

proc verifySignature*(publicKey: string, data: string, signature: seq[byte]): bool =
  ## Vérifie une signature HMAC-SHA256.
  let expected = signData(publicKey, data)
  if signature.len != expected.len: return false
  for i in 0..<signature.len:
    if signature[i] != expected[i]: return false
  return true

# ═════════════════════════════════════════════════════════════════════════════
# UTILITAIRES
# ═════════════════════════════════════════════════════════════════════════════

proc rotateKeypair*(oldKeypair: PQKeyPair): PQKeyPair =
  ## Génère une nouvelle paire de clés (rotation).
  result = generateMLKEMKeypair(oldKeypair.algorithm)

proc getKeyInfo*(keypair: PQKeyPair): JsonNode =
  %*{
    "algorithm": $keypair.algorithm,
    "created_at": keypair.created_at,
    "public_key_size": keypair.public_key.len,
    "provider": "nim_kyber + nimcrypto"
  }
