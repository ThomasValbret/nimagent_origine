# Chapter 49 – Télémétrie M14 : Surveillance du harness

## 🎓 Guide du débutant

**M14** est le "témoin" du harness. Il observe chaque cycle M1–M7 et envoie un rapport.

| Différence | M9 (Ch. 46) | M14 |
|---|---|---|
| Protocole | TCP binaire | UDP binaire |
| Fiabilité | Avec reconnexion | Fire-and-forget |
| Usage | Monitoring agent | Audit du harness |
| Objectif | Santé générale | Sécurité et conformité |

### 49.1. Pourquoi UDP ?

UDP est **plus rapide** que TCP car il n'établit pas de connexion. Si le serveur est down, le packet est simplement perdu — sans bloquer l'agent.

```
[Agent] ──UDP──→ [Serveur audit]
   │
   └── Si le serveur est injoignable → le packet est jeté, pas d'attente
```

### 49.2. Buffer circulaire

Quand le réseau est coupé (ou le serveur indisponible), les packets s'accumulent dans un **buffer circulaire** local :

```
┌───┬───┬───┬───┬───┬───┬───┬───┐
│ 1 │ 2 │ 3 │ 4 │ 5 │ 6 │ 7 │ 8 │  ← Buffer circulaire (capacité 10 000)
└───┴───┴───┴───┴───┴───┴───┴───┘
      ↑           ↑
    TAIL         HEAD
```

Quand le buffer est plein, le packet le plus ancien est écrasé. Le compteur `dropped` est incrémenté pour informer l'opérateur.

### 49.3. Niveaux d'alerte

| Niveau | Déclencheur |
|---|---|
| `alInfo` | Cycle normal |
| `alWatch` | Valeur anormale (V1 < 0.2) |
| `alWarning` | Fréquence de stops M4 élevée |
| `alCritical` | Erreurs répétées → arrêt recommandé |

---

## 🔧 Guide du développeur

### Initialiser M14

```nim
import nimagent/harness/m14_telemetry

let m14 = initTelemetryM14(
  enabled = true,
  serverHost = "audit.enterprise.com",
  serverPort = 9999,
  agentId = "agent_prod_42",
  bufferCapacity = 50000
)
```

### Émettre un événement

```nim
m14.emitEvent(teM4Stop, stateVars, alertLevel = alWarning)
```

### Vérifier les alertes comportementales

```nim
m14.checkBehavioralAlerts(cycleCount, stateVars)
```

Détecte automatiquement :
- **Alerte fatigue** : V3 reste > 0.8 sur 10 cycles consécutifs
- **Alerte précision** : V1 reste < 0.2 sur 5 cycles consécutifs
- **Alerte menace** : V4 dépasse 0.9

### Afficher les statistiques

```nim
echo getStats(m14)
```

---

## 🔬 Expert Corner

### Implémentation interne (`src/harness/m14_telemetry.nim`)

#### Types principaux (lignes 12–103)

```nim
type
  AlertLevel* = enum
    alInfo, alWatch, alWarning, alCritical

  TelemetryEvent* = enum
    teCycleStart, teM1Routing, teM2State, teM3Selection,
    teM4Stop, teM5Learning, teM7Meta, teVariableChange,
    teAlert, teCycleEnd

  TelemetryPacket* = object
    timestamp*: float
    cycle_id*: uint32
    event_type*: uint8
    alert_level*: uint8
    v1_precision*: uint16
    v2_arousal*: uint16
    v3_fatigue*: uint16
    v4_threat*: uint16
    v5_urgency*: uint16
    payload_type*: uint8
    payload_len*: uint8
    payload*: array[24, uint8]

  CircularBuffer* = object
    buffer*: seq[TelemetryPacket]
    capacity*: int
    head*: Atomic[int]
    tail*: Atomic[int]
    dropped*: Atomic[int]
    lock*: Lock
```

**Buffer atomique** : `head` et `tail` sont `Atomic[int]` pour permettre l'accès lock-free en lecture. Le `Lock` est utilisé seulement pour l'écriture, minimisant la contention.

#### Encodage compact (`floatToUint16`, ligne 149)

```nim
proc floatToUint16*(f: float): uint16 =
  ## Encode float 0.0–1.0 sur 16 bits
  let clamped = clamp(f, 0.0, 1.0)
  result = uint16(clamped * 65535.0)
```

**Pourquoi clamp ?** Si le float vient d'un calcule avec erreur numérique (ex: `0.0001 + 0.9999 = 1.00001`), le clamp reste dans les bornes [0,1] avant la conversion.

#### Buffer circulaire (`pushToBuffer`, ligne 202)

```nim
proc pushToBuffer*(buf: var CircularBuffer, packet: TelemetryPacket) =
  withLock buf.lock:
    let head = buf.head.load()
    let next = (head + 1) mod buf.capacity
    let tail = buf.tail.load()

    if next == tail:
      # Buffer plein : drop le plus ancien
      discard buf.dropped.fetchAdd(1)
      buf.tail.store((tail + 1) mod buf.capacity)

    buf.buffer[head] = packet
    buf.head.store(next)
```

**Lock scope minimal** : Le verrou est acquis seulement pendant l'opération atomique head/tail, pas pendant l'envoi réseau. Cela évite le blocage de l'agent si le réseau est lent.

#### Envoi UDP (`sendPacket`, ligne 217)

```nim
proc sendPacket*(m14: var TelemetryM14, packet: TelemetryPacket): bool =
  if m14.socket == nil:
    return false
  try:
    let encoded = encodePacketBinary(packet)
    m14.socket.sendTo(m14.config.host, m14.config.port, encoded)
    m14.packetsSent += 1
    return true
  except:
    m14.packetsDropped += 1
    return false
```

**Fire-and-forget** : `sendTo` est non-bloquant. Si le réseau est saturé, le système d'exploitation met le packet dans sa file d'attente UDP. Si la file est pleine, le packet est silencieusement perdu ( comportement UDP normal ).

#### Alertes comportementales (`checkBehavioralAlerts`, ligne 264)

```nim
proc checkBehavioralAlerts*(m14: var TelemetryM14,
                            cycleCount: int,
                            vars: StateVariables) =
  # Fatigue chronique
  if vars.v3_fatigue_level > 0.8:
    m14.fatigueCounter += 1
    if m14.fatigueCounter >= 10:
      m14.emitEvent(teAlert, vars, alCritical)
  else:
    m14.fatigueCounter = 0

  # Précision faible prolongée
  if vars.v1_precision < 0.2:
    m14.precisionCounter += 1
    if m14.precisionCounter >= 5:
      m14.emitEvent(teAlert, vars, alWarning)
  else:
    m14.precisionCounter = 0
```

**Hystérèse** : Un pic unique de V3 à 0.85 n'active pas l'alerte. Il faut 10 cycles consécutifs. C'est crucial : un bruit de mesure ne doit pas déclencher des alertes fausses.

### Idées d'amélioration (non implémentées)

1. **Compression différentielle** : Envoyer seulement les changements de V1–V5 par rapport au cycle précédent (deltas) au lieu de valeurs absolues. Réduit la taille de 70%.
2. **Stream processing** : Connecter M14 à un système type Kafka/Kinesis pour traquer les patterns dans le temps (fréquence des alertes, corrélation entre V1 et V4).
3. **Machine learning sur le serveur** : Entraîner un anomaly detector sur le stream M14 pour détecter les comportements jamais vus (zero-day anomalies).
4. **Rétention configurable** : Actuellement, le buffer circulaire est en RAM. Ajouter une option pour écrire sur disque ( SQLite / fichier journal ) quand le buffer est plein.
5. **Multi-destination** : Envoyer les packets à plusieurs serveurs d'audit simultanément pour redondance (configuration primaire + secondaire).

---

*Voir aussi : Chapitre 36 (Harness), Chapitre 46 (Télémétrie M9), Chapitre 34 (Tracing).*