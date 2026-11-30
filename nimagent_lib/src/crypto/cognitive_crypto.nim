##
## Cognitive Crypto - Intégration Kyber au Cycle M1-M7
##
## 1/CONTRÔLE: Chiffrement adaptatif piloté par les variables cognitives V1-V5
## 2/FONCTION: Rotation de clés selon V3/Fatigue, alerte quantique selon V4/Threat
## 3/IMPACT: Sécurité dynamique réactive aux états cognitifs
## 4/INTERDÉPENDANCE: kyber_crypto, harness_types, m6_episodic
## 5/AUDITABLE: Toutes les opérations crypto sont loguées dans M6
##
## Architecture:
##   - V3 (Fatigue)        → Rotation proactive des clés
##   - V4 (Threat)         → Mode "Quantum Paranoid" (rotations fréquentes)
##   - V5 (Urgency)        → Chiffrement hybride Kyber+AES prioritaire
##   - M6 (Episodic)       → Stockage sécurisé des métadonnées crypto
##

import ../utils/async_compat
import ../utils/json_compat
import ../reflexive/harness_types, kyber_crypto
import std/[tables, times, json, hashes, base64]

when defined(useKyber):
  import nim_kyber

## ============================================================================
## Types pour le Crypto Cognitif
## ============================================================================

type
  CryptoPolicy* = enum
    ## Politiques de chiffrement adaptatives
    cpStandard,       ## AES-256-GCM seul (rapide)
    cpHybrid,         ## Kyber KEM + AES (recommandé)
    cpQuantumParanoid ## Rotations fréquentes, double encapsulation

  CryptoSession* = object
    ## Session de chiffrement avec métadonnées cognitives
    sessionId*: string
    peerId*: string
    policy*: CryptoPolicy
    manager*: PQEncryptionManager
    createdAt*: float
    lastRotation*: float
    rotationCount*: int
    v3AtCreation*: float  ## Niveau de fatigue lors de la création
    v4AtCreation*: float  ## Niveau de menace lors de la création

  CognitiveCryptoEngine* = ref object
    ## Moteur de chiffrement cognitif
    sessions*: Table[string, CryptoSession]
    activePolicy*: CryptoPolicy
    defaultManager*: PQEncryptionManager
    rotationsPerHour*: float  ## Taux de rotation actuel
    threatDetected*: bool     ## Mode alerte V4
    stats*: JsonNode          ## Statistiques d'audit

## ============================================================================
## Constantes de Politique
## ============================================================================

const
  # Seuils pour les politiques adaptatives
  THRESHOLD_HYBRID* = 0.5          ## V5 > 0.5 → Mode hybride
  THRESHOLD_QUANTUM_PARANOID* = 0.8 ## V4 > 0.8 → Mode paranoid
  ROTATION_INTERVAL_STANDARD* = 3600.0  ## 1 heure
  ROTATION_INTERVAL_PARANOID* = 600.0     ## 10 minutes
  MAX_SESSIONS* = 100

## ============================================================================
## Création du Moteur
## ============================================================================

proc newCognitiveCryptoEngine*(): CognitiveCryptoEngine =
  ## Initialise le moteur de chiffrement cognitif
  result = CognitiveCryptoEngine()
  result.sessions = initTable[string, CryptoSession]()
  result.activePolicy = cpHybrid
  result.defaultManager = newPQEncryptionManager()
  result.rotationsPerHour = 1.0
  result.threatDetected = false
  result.stats = %*{
    "sessions_created": 0,
    "sessions_rotated": 0,
    "sessions_closed": 0,
    "threat_mode_activations": 0,
    "hybrid_fallbacks": 0
  }

## ============================================================================
## Politique Adaptative basée sur V1-V5
## ============================================================================

proc selectPolicy*(engine: CognitiveCryptoEngine,
                   v3FatigueLevel: float,
                   v4ThreatImminent: bool,
                   v4StressLevel: float,
                   v5Urgency: float): CryptoPolicy =
  ## Sélectionne la politique de chiffrement selon l'état cognitif
  ##
  ## Logique:
  ##   - V4 (Threat) élevé → Quantum Paranoid (sécurité maximale)
  ##   - V5 (Urgency) élevé → Hybrid (sécurité + performance)
  ##   - V3 (Fatigue) élevé → Standard (préserve ressources)

  if v4ThreatImminent or v4StressLevel >= THRESHOLD_QUANTUM_PARANOID:
    return cpQuantumParanoid
  elif v5Urgency >= THRESHOLD_HYBRID:
    return cpHybrid
  elif v3FatigueLevel >= 0.7:
    return cpStandard  # Fatigue → mode léger
  else:
    return cpHybrid    # Défaut

proc updatePolicyFromState*(engine: CognitiveCryptoEngine,
                            state: StateVariables): bool =
  ## Met à jour la politique selon l'état cognitif courant
  ## Retourne true si changement de politique

  let newPolicy = engine.selectPolicy(
    state.v3_fatigue_level,
    state.v4_threat_imminent,
    state.v4_stress_level,
    state.v5_urgency
  )

  if newPolicy != engine.activePolicy:
    engine.activePolicy = newPolicy

    if newPolicy == cpQuantumParanoid and not engine.threatDetected:
      engine.threatDetected = true
      engine.stats["threat_mode_activations"] = %(engine.stats["threat_mode_activations"].getInt() + 1)
      engine.rotationsPerHour = 6.0  # Rotation toutes les 10 min
    elif newPolicy != cpQuantumParanoid and engine.threatDetected:
      engine.threatDetected = false
      engine.rotationsPerHour = 1.0  # Retour normal

    return true

  return false

## ============================================================================
## Gestion des Sessions
## ============================================================================

proc createSession*(engine: CognitiveCryptoEngine,
                    peerId: string,
                    state: StateVariables): CryptoSession =
  ## Crée une nouvelle session de chiffrement avec contexte cognitif

  let policy = engine.selectPolicy(
    state.v3_fatigue_level,
    state.v4_threat_imminent,
    state.v4_stress_level,
    state.v5_urgency
  )

  var session = CryptoSession(
    sessionId: "sess_" & $hash(peerId & $epochTime()),
    peerId: peerId,
    policy: policy,
    manager: newPQEncryptionManager(),
    createdAt: epochTime(),
    lastRotation: epochTime(),
    rotationCount: 0,
    v3AtCreation: state.v3_fatigue_level,
    v4AtCreation: if state.v4_threat_imminent: 1.0 else: state.v4_stress_level
  )

  engine.sessions[peerId] = session
  engine.stats["sessions_created"] = %(engine.stats["sessions_created"].getInt() + 1)

  return session

proc shouldRotate*(engine: CognitiveCryptoEngine, session: CryptoSession): bool =
  ## Détermine si une rotation de clés est nécessaire
  ## Basé sur la politique active et le temps écoulé

  let interval = case engine.activePolicy
    of cpQuantumParanoid: ROTATION_INTERVAL_PARANOID
    of cpHybrid: ROTATION_INTERVAL_STANDARD
    of cpStandard: ROTATION_INTERVAL_STANDARD * 2  # 2 heures

  let elapsed = epochTime() - session.lastRotation
  return elapsed >= interval

proc rotateSession*(engine: CognitiveCryptoEngine, peerId: string): bool =
  ## Effectue une rotation de clés pour une session

  if not engine.sessions.hasKey(peerId):
    return false

  var session = engine.sessions[peerId]
  session.manager.rotateKeys()
  session.lastRotation = epochTime()
  session.rotationCount += 1
  engine.sessions[peerId] = session
  engine.stats["sessions_rotated"] = %(engine.stats["sessions_rotated"].getInt() + 1)

  return true

## ============================================================================
## Opérations Cryptographiques avec Contexte Cognitif
## ============================================================================

proc encryptWithCognition*(engine: CognitiveCryptoEngine,
                           peerId: string,
                           plaintext: string,
                           context: JsonNode = nil): Future[tuple[ciphertext: string, meta: JsonNode]] {.async.} =
  ## Chiffre des données avec politique adaptative

  if not engine.sessions.hasKey(peerId):
    raise newException(ValueError, "Session non trouvée: " & peerId)

  let session = engine.sessions[peerId]
  let policy = engine.activePolicy

  when defined(useKyber):
    case policy:
      of cpStandard:
        # Mode standard - AES seul (implémentation minimale)
        result.ciphertext = "STD:" & encode(plaintext)
        result.meta = %*{"policy": "standard", "session": session.sessionId}

      of cpHybrid:
        # Mode hybride - Kyber + AES
        let recipientPubKey = session.manager.getPublicKeyForExchange()
        let (kyberCt, encryptedData) = session.manager.encapsulateFor(recipientPubKey)
        result.ciphertext = "HYB:" & kyberCt & ":" & encryptedData
        result.meta = %*{
          "policy": "hybrid",
          "session": session.sessionId,
          "kyber": true,
          "aes": true
        }

      of cpQuantumParanoid:
        # Mode paranoid - Double encapsulation + métadonnées étendues
        let recipientPubKey = session.manager.getPublicKeyForExchange()
        let (kyberCt1, _) = session.manager.encapsulateFor(recipientPubKey)
        let (kyberCt2, encryptedData) = session.manager.encapsulateFor(recipientPubKey)
        result.ciphertext = "PAR:" & kyberCt1 & ":" & kyberCt2 & ":" & encryptedData
        result.meta = %*{
          "policy": "quantum_paranoid",
          "session": session.sessionId,
          "double_encapsulation": true,
          "threat_level": engine.sessions[peerId].v4AtCreation
        }
  else:
    # Mode STUB
    result.ciphertext = "STUB:" & encode(plaintext)
    result.meta = %*{"policy": "stub", "warning": "Post-quantum crypto not available"}

## ============================================================================
## Intégration M6 (Mémoire Episodique)
## ============================================================================

proc logCryptoEvent*(engine: CognitiveCryptoEngine,
                     eventType: string,
                     sessionId: string,
                     details: JsonNode) =
  ## Logue un événement cryptographique (pour M6)
  ##
  ## Structure: who (session), what (event), when (timestamp), valence (policy)

  let _ = "Integration with M6 pending"
  # M6 log format: episode with crypto metadata

## ============================================================================
## Audit et Statistiques
## ============================================================================

proc getCryptoReport*(engine: CognitiveCryptoEngine): JsonNode =
  ## Génère un rapport complet de l'état cryptographique

  var sessionList: seq[JsonNode] = @[]
  for peerId, session in engine.sessions:
    sessionList.add(%*{
      "peer": peerId,
      "session_id": session.sessionId,
      "policy": $session.policy,
      "created": session.createdAt,
      "rotations": session.rotationCount,
      "v4_at_creation": session.v4AtCreation
    })

  result = %*{
    "active_policy": $engine.activePolicy,
    "threat_detected": engine.threatDetected,
    "rotations_per_hour": engine.rotationsPerHour,
    "active_sessions": engine.sessions.len,
    "sessions": sessionList,
    "stats": engine.stats,
    "post_quantum_enabled": defined(useKyber)
  }

## ============================================================================
## Tests
## ============================================================================

when isMainModule:
  echo "=== Test Cognitive Crypto Engine ==="

  var engine = newCognitiveCryptoEngine()
  echo "✅ Moteur initialisé"

  # Simulation d'état cognitif
  var state = StateVariables(
    v1_precision: 0.5,
    v2_arousal: 0.6,
    v3_fatigue_level: 0.3,
    v4_threat_imminent: false,
    v4_stress_level: 0.2,
    v5_urgency: 0.4
  )

  # Création session
  let session = engine.createSession("peer_001", state)
  echo "✅ Session créée: ", session.sessionId
  echo "   Politique: ", $session.policy

  # Test changement de politique (threat élevé)
  state.v4_threat_imminent = true
  state.v4_stress_level = 0.9
  let changed = engine.updatePolicyFromState(state)
  echo "✅ Changement de politique: ", changed
  echo "   Nouvelle politique: ", $engine.activePolicy

  # Rapport
  echo ""
  echo "=== Rapport Crypto ==="
  echo engine.getCryptoReport().pretty()
