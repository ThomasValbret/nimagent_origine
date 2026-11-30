## Encryption Module - AES-256-CTR + HMAC-SHA256
##
## 1/CONTRÔLE: Chiffre/déchiffre, sauvegarde/charge chiffré
## 2/FONCTION: Protection cryptographique, persistance sécurisée, dérivation de clé
## 3/IMPACT: Données at-rest protégées, compteurs d'opérations
## 4/INTERDÉPENDANCE: nimcrypto (AES-256-CTR, PBKDF2-SHA256, HMAC-SHA256, sysrand)
## 5/AUDITABLE: compteur d'opérations, stats exportables
##
## Format chiffré: salt(32) || iv(16) || ciphertext || hmac(32)

import std/[json, strutils, base64]
import nimcrypto/[rijndael, bcmode, pbkdf2, sha2, hmac, sysrand, utils]

type
  EncryptionManager* = object
    key*: array[32, byte]      ## Clé AES-256 dérivée
    salt*: array[32, byte]     ## Salt PBKDF2
    ops_encrypt*: int          ## Compteur chiffrements
    ops_decrypt*: int          ## Compteur déchiffrements
    key_derived*: bool         ## Clé dérivée depuis password ?

const
  SALT_SIZE = 32
  IV_SIZE = 16
  KEY_SIZE = 32
  HMAC_SIZE = 32
  PBKDF2_ITERATIONS = 100_000

# ─── Helpers ───

proc randomBytes*(size: int): seq[byte] =
  ## Génère des bytes aléatoires cryptographiquement sécurisés.
  result = newSeq[byte](size)
  if size > 0:
    discard sysrand.randomBytes(result)

# ─── Construction ───

proc deriveKey*(password: string, salt: openArray[byte]): array[KEY_SIZE, byte] =
  ## Dérive une clé AES-256 à partir d'un password via PBKDF2-SHA256.
  var ctx: HMAC[sha256]
  var keySeq = newSeq[byte](KEY_SIZE)
  discard pbkdf2(ctx, password, salt, PBKDF2_ITERATIONS, keySeq)
  for i in 0 ..< KEY_SIZE:
    result[i] = keySeq[i]

proc newEncryptionManager*(password: string): EncryptionManager =
  ## Initialise le manager avec dérivation de clé PBKDF2-SHA256.
  var salt: array[SALT_SIZE, byte]
  discard sysrand.randomBytes(salt)
  let key = deriveKey(password, salt)
  EncryptionManager(key: key, salt: salt, ops_encrypt: 0, ops_decrypt: 0, key_derived: true)

proc newEncryptionManagerFromKey*(key: array[32, byte]): EncryptionManager =
  ## Initialise le manager avec une clé brute (pas de dérivation).
  EncryptionManager(key: key, salt: default(array[32, byte]), ops_encrypt: 0, ops_decrypt: 0, key_derived: false)

# ─── Chiffrement ───

proc encrypt*(em: var EncryptionManager, plaintext: string): string =
  ## Chiffre les données avec AES-256-CTR + HMAC-SHA256.
  ## Format sortie: salt(32) || iv(16) || ciphertext || hmac(32)
  em.ops_encrypt += 1

  var iv: array[IV_SIZE, byte]
  discard sysrand.randomBytes(iv)

  # Chiffrement CTR
  var ctx: CTR[aes256]
  var ciphertext = newSeq[byte](plaintext.len)
  ctx.init(em.key, iv)

  var plainBytes = newSeq[byte](plaintext.len)
  for i in 0 ..< plaintext.len:
    plainBytes[i] = byte(plaintext[i])

  ctx.encrypt(plainBytes, ciphertext)
  ctx.clear()

  # HMAC-SHA256 pour authentification
  var hmctx: HMAC[sha256]
  hmctx.init(em.key)
  hmctx.update(iv)
  hmctx.update(ciphertext)
  var hmacResult: array[HMAC_SIZE, byte]
  discard hmctx.finish(hmacResult)
  hmctx.clear()

  # Assemblage: salt || iv || ciphertext || hmac
  var output = newSeq[byte](SALT_SIZE + IV_SIZE + ciphertext.len + HMAC_SIZE)
  for i in 0 ..< SALT_SIZE: output[i] = em.salt[i]
  for i in 0 ..< IV_SIZE: output[SALT_SIZE + i] = iv[i]
  for i in 0 ..< ciphertext.len: output[SALT_SIZE + IV_SIZE + i] = ciphertext[i]
  for i in 0 ..< HMAC_SIZE: output[SALT_SIZE + IV_SIZE + ciphertext.len + i] = hmacResult[i]

  result = encode(output)

proc decrypt*(em: var EncryptionManager, ciphertext: string): string =
  ## Déchiffre les données avec AES-256-CTR + HMAC-SHA256.
  em.ops_decrypt += 1

  let data = decode(ciphertext)
  if data.len < SALT_SIZE + IV_SIZE + HMAC_SIZE:
    raise newException(ValueError, "Ciphertext too short")

  var salt: array[SALT_SIZE, byte]
  var iv: array[IV_SIZE, byte]
  var storedHmac: array[HMAC_SIZE, byte]
  let encLen = data.len - SALT_SIZE - IV_SIZE - HMAC_SIZE
  var encData = newSeq[byte](encLen)

  for i in 0 ..< SALT_SIZE: salt[i] = byte(data[i])
  for i in 0 ..< IV_SIZE: iv[i] = byte(data[SALT_SIZE + i])
  for i in 0 ..< encLen: encData[i] = byte(data[SALT_SIZE + IV_SIZE + i])
  for i in 0 ..< HMAC_SIZE: storedHmac[i] = byte(data[SALT_SIZE + IV_SIZE + encLen + i])

  # Vérification HMAC (authentification)
  var hmctx: HMAC[sha256]
  hmctx.init(em.key)
  hmctx.update(iv)
  hmctx.update(encData)
  var computedHmac: array[HMAC_SIZE, byte]
  discard hmctx.finish(computedHmac)
  hmctx.clear()

  var hmacValid = true
  for i in 0 ..< HMAC_SIZE:
    if storedHmac[i] != computedHmac[i]:
      hmacValid = false
      break
  if not hmacValid:
    raise newException(ValueError, "Authentication failed — data tampered or wrong key")

  # Déchiffrement CTR
  var ctx: CTR[aes256]
  var plaintext = newSeq[byte](encData.len)
  ctx.init(em.key, iv)
  ctx.decrypt(encData, plaintext)
  ctx.clear()

  result = newString(plaintext.len)
  for i in 0 ..< plaintext.len:
    result[i] = char(plaintext[i])

# ─── Persistance ───

proc saveEncrypted*(em: var EncryptionManager, path: string, data: JsonNode) =
  ## Sauvegarde des données chiffrées sur disque.
  let encrypted = em.encrypt($data)
  writeFile(path, encrypted)

proc loadEncrypted*(em: var EncryptionManager, path: string): JsonNode =
  ## Charge et déchiffre des données depuis disque.
  let encrypted = readFile(path)
  let decrypted = em.decrypt(encrypted)
  result = parseJson(decrypted)

# ─── Audit ───

proc getAuditStats*(em: EncryptionManager): JsonNode =
  %*{
    "encryptions": em.ops_encrypt,
    "decryptions": em.ops_decrypt,
    "key_derived": em.key_derived,
    "pbkdf2_iterations": PBKDF2_ITERATIONS,
    "algorithm": "AES-256-CTR+HMAC-SHA256",
    "stub_mode": false
  }
