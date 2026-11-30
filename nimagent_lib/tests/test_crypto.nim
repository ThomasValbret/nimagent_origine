##
## Test suite for Crypto components (encryption, kyber_crypto, cognitive_crypto, crypto_module)
##

import std/[unittest, os, json, times, base64, tables, asyncdispatch]
import ../src/crypto/encryption
import ../src/crypto/kyber_crypto
import ../src/crypto/cognitive_crypto
import ../src/crypto/crypto_module
import ../src/reflexive/harness_types

suite "Crypto Suite - baseline & integration":

  setup:
    let testPassword = "super_secure_password_123"
    let testData = "Hello Antigravity!"
    let testJson = %*{"secret": "data", "count": 42}
    let tempFile = getTempDir() / "test_encrypted_persisted.json"

  teardown:
    if fileExists(tempFile):
      try:
        removeFile(tempFile)
      except:
        discard

  test "Symmetric Encryption - derivation and encrypt/decrypt cycle":
    # 1. New manager via password (uses PBKDF2)
    var em1 = newEncryptionManager(testPassword)
    check em1.key_derived == true
    
    # 2. Encrypt/Decrypt roundtrip
    let cipher1 = em1.encrypt(testData)
    check cipher1.len > 0
    check cipher1 != testData
    
    let plain1 = em1.decrypt(cipher1)
    check plain1 == testData

    # 3. Save & Load Json Node
    em1.saveEncrypted(tempFile, testJson)
    check fileExists(tempFile)
    
    let loadedJson = em1.loadEncrypted(tempFile)
    check loadedJson["secret"].getStr() == "data"
    check loadedJson["count"].getInt() == 42

    # 4. Decrypt with wrong key (should raise ValueError)
    var emWrong = newEncryptionManager("wrong_password")
    expect ValueError:
      discard emWrong.decrypt(cipher1)

    # 5. Decrypt tampered data (should raise ValueError)
    var tamperedBytes = decode(cipher1)
    # Modify one byte in the ciphertext part
    if tamperedBytes.len > 10:
      tamperedBytes[tamperedBytes.len - 5] = char(ord(tamperedBytes[tamperedBytes.len - 5]) xor 0xFF)
    let tamperedCipher = encode(tamperedBytes)
    expect ValueError:
      discard em1.decrypt(tamperedCipher)

    # 6. Audit stats
    let stats = em1.getAuditStats()
    check stats["encryptions"].getInt() == 2 # 1 text + 1 json save
    check stats["decryptions"].getInt() == 3 # 1 text + 1 json load + 1 failed tampered decrypt
    check stats["key_derived"].getBool() == true

  test "Symmetric Encryption - brute raw key manager":
    var key: array[32, byte]
    for i in 0 ..< 32:
      key[i] = byte(i)
    var emRaw = newEncryptionManagerFromKey(key)
    check emRaw.key_derived == false
    
    let cipher = emRaw.encrypt(testData)
    let plain = emRaw.decrypt(cipher)
    check plain == testData
    
    let stats = emRaw.getAuditStats()
    check stats["key_derived"].getBool() == false

  test "Kyber Crypto Manager - lifecycle & exchange keys":
    var em = newPQEncryptionManager()
    
    # Key rotation
    let initialKeygenCount = em.opsKeygen
    em.rotateKeys()
    check em.opsKeygen == initialKeygenCount + 1
    
    # Export public key
    let pubKey = em.getPublicKeyForExchange()
    check pubKey.len > 0
    
    # Audit stats check
    let stats = em.getAuditStats()
    check stats.hasKey("kyber_version")
    check stats.hasKey("nist_level")
    check stats.hasKey("post_quantum")

  test "Cognitive Crypto - adaptive policies and dynamic updates":
    var engine = newCognitiveCryptoEngine()
    check engine.activePolicy == cpHybrid
    check engine.threatDetected == false
    
    # Setup initial state variables
    var state = initStateVariables()
    check state.v3_fatigue_level == 0.0
    check state.v4_stress_level == 0.1
    check state.v5_urgency == 0.0
    
    # Select Policy cases:
    # A. Neutral state -> default cpHybrid
    var policy = engine.selectPolicy(state.v3_fatigue_level, state.v4_threat_imminent, state.v4_stress_level, state.v5_urgency)
    check policy == cpHybrid
    
    # B. High fatigue -> cpStandard (to save resource)
    state.v3_fatigue_level = 0.8
    policy = engine.selectPolicy(state.v3_fatigue_level, state.v4_threat_imminent, state.v4_stress_level, state.v5_urgency)
    check policy == cpStandard
    
    # C. Urgency -> cpHybrid
    state.v3_fatigue_level = 0.0
    state.v5_urgency = 0.6
    policy = engine.selectPolicy(state.v3_fatigue_level, state.v4_threat_imminent, state.v4_stress_level, state.v5_urgency)
    check policy == cpHybrid
    
    # D. Threat imminent -> cpQuantumParanoid
    state.v4_threat_imminent = true
    state.v4_stress_level = 0.9
    policy = engine.selectPolicy(state.v3_fatigue_level, state.v4_threat_imminent, state.v4_stress_level, state.v5_urgency)
    check policy == cpQuantumParanoid

    # Dynamic update
    let changed = engine.updatePolicyFromState(state)
    check changed == true
    check engine.activePolicy == cpQuantumParanoid
    check engine.threatDetected == true
    check engine.rotationsPerHour == 6.0
    
    # Session management
    let session = engine.createSession("peer_A", state)
    check session.peerId == "peer_A"
    check session.policy == cpQuantumParanoid
    check engine.sessions.hasKey("peer_A")
    
    # Rotation trigger check
    check engine.shouldRotate(session) == false # fresh session
    
    let rotated = engine.rotateSession("peer_A")
    check rotated == true
    check engine.sessions["peer_A"].rotationCount == 1

  test "Cognitive Crypto - adaptive encryption":
    var engine = newCognitiveCryptoEngine()
    var state = initStateVariables()
    
    # Ensure session exists
    let session = engine.createSession("peer_B", state)
    check session.peerId == "peer_B"
    
    # Perform adaptive encryption
    let (ciphertext, meta) = waitFor engine.encryptWithCognition("peer_B", testData)
    check ciphertext.len > 0
    check meta.hasKey("policy")
    
    # Check stats
    let report = engine.getCryptoReport()
    check report["active_sessions"].getInt() == 1

  test "Crypto Checkpoint Module - levels & state transitions":
    # 1. clNone (bypass)
    var cryptoNone = newCryptoModule(clNone)
    check cryptoNone.initialized == true
    
    let stateBytes = @[byte(1), byte(2), byte(3), byte(4)]
    let encNone = cryptoNone.encryptState(stateBytes)
    check encNone == stateBytes
    check cryptoNone.decryptState(encNone) == stateBytes
    
    let signedNone = cryptoNone.signCheckpoint(stateBytes)
    check signedNone.payload == stateBytes
    check cryptoNone.verifyCheckpoint(signedNone) == true

    # 2. clFull (AES-256-GCM + HMAC-SHA256 authenticated checkpoints)
    var cryptoFull = newCryptoModule(clFull)
    check cryptoFull.initialized == true
    
    let encFull = cryptoFull.encryptState(stateBytes)
    check encFull != stateBytes
    
    let decFull = cryptoFull.decryptState(encFull)
    check decFull == stateBytes

    let signedFull = cryptoFull.signCheckpoint(stateBytes)
    check signedFull.payload == stateBytes
    check cryptoFull.verifyCheckpoint(signedFull) == true
    
    # Tampered verification
    var tamperedSigned = signedFull
    tamperedSigned.signature[0] = tamperedSigned.signature[0] xor 0xFF
    check cryptoFull.verifyCheckpoint(tamperedSigned) == false

    # 3. clKyber
    var cryptoKyber = newCryptoModule(clKyber)
    check cryptoKyber.initialized == true
    
    let encKyber = cryptoKyber.encryptState(stateBytes)
    check cryptoKyber.decryptState(encKyber) == stateBytes
    
    let signedKyber = cryptoKyber.signCheckpoint(stateBytes)
    check cryptoKyber.verifyCheckpoint(signedKyber) == true
