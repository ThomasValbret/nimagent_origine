# Chapter 50 – M8 Coordination Swarm : Consensus distribué

## 🎓 Guide du débutant

**M8** est le **diplomate** du harness. Il gère la communication entre agents et trouve des décisions acceptées par tous.

### 50.1. Pourquoi le consensus ?

Quand plusieurs agents travaillent ensemble, ils doivent s'accorder sur des règles communes :
- Quel outil utiliser ?
- Quelle politique suivre ?
- Qui fait quoi ?

Le **consensus distribué** permet aux agents de voter sur des propositions sans leader central.

### 50.2. Principe du vote majoritaire

```
Agent A propose : "Utiliser la stratégie explore"
  ↓
Agent B vote POUR
Agent C vote POUR
Agent D vote CONTRE
  ↓
Résultat : ACCEPTÉE (2/3 = 66% ≥ seuil de 66%)
```

Le seuil par défaut est **66%** : une proposition doit obtenir les deux tiers des voix pour être acceptée.

### 50.3. Types de messages

| Type | Usage | Broadcast ? |
|---|---|---|
| `mtProposal` | Proposer une nouvelle politique | ✅ Oui |
| `mtVote` | Voter sur une proposition | ❌ Point à point |
| `mtState` | Partager son état interne | ✅ Oui |
| `mtRequest` | Demander de l'aide | ❌ Point à point |
| `mtBroadcast` | Message à tous | ✅ Oui |
| `mtDirect` | Message privé | ❌ Point à point |

---

## 🔧 Guide du développeur

### Créer un coordonnateur

```nim
import nimagent/harness/m8_swarm

var swarm = initSwarmCoordinator("alpha_agent")
echo "Mon ID : ", swarm.agent_id
```

### Proposer une politique

```nim
let config = %*{"custom_param": 42, "strategy": "explore"}
let propId = swarm.proposePolicy("adaptive_search", ptObserve, config)
echo "Proposition lancée : ", propId
```

La proposition est automatiquement diffusée à tous les agents connus.

### Voter

```nim
swarm.voteOnProposal(propId, approve = true, voter = swarm.agent_id)
```

Le premier vote (du proposer) est automatiquement `POUR`. Les autres agents doivent voter explicitement.

### Récupérer les politiques acceptées

```nim
let accepted = swarm.getAcceptedPolicies()
for p in accepted:
  echo p.policy_name, " acceptée"
```

---

## 🔬 Expert Corner

### Implémentation interne (`src/harness/m8_swarm.nim`)

#### Types principaux (lignes 12–83)

```nim
type
  AgentId* = distinct string

  MessageType* = enum
    mtProposal, mtVote, mtState, mtRequest, mtBroadcast, mtDirect

  MessagePriority* = enum
    mpLow, mpNormal, mpHigh, mpCritical

  AgentMessage* = object
    id*: string
    sender*: AgentId
    recipients*: seq[AgentId]
    msg_type*: MessageType
    priority*: MessagePriority
    timestamp*: float
    ttl*: int                # Time-to-live (hops max)
    payload*: JsonNode
    signature*: string       # Simple hash

  AgentInfo* = object
    id*: AgentId
    name*: string
    capabilities*: seq[string]
    last_seen*: float
    trust_score*: float      # 0.0–1.0
    latency_ms*: float

  ConsensusState* = enum
    csIdle, csProposing, csVoting, csAccepted, csRejected

  PolicyProposal* = object
    proposal_id*: string
    proposer*: AgentId
    policy_name*: string
    policy_type*: PolicyType
    policy_config*: JsonNode
    votes_for*: int
    votes_against*: int
    voters*: HashSet[AgentId]
    state*: ConsensusState
    created_at*: float
    expires_at*: float
```

**Pourquoi `AgentId` est `distinct string` ?** Le type `distinct` empêche de mélanger accidentellement un `AgentId` avec une chaîne quelconque. Si une fonction attend `AgentId`, passer `string` donne une erreur de compilation. C'est une sécurité de type.

#### Initialisation (`initSwarmCoordinator`, ligne 96)

```nim
proc initSwarmCoordinator*(agentName: string): SwarmCoordinator =
  SwarmCoordinator(
    agent_id: initAgentId(agentName),  ## "alpha_agent_169988..."
    registry: AgentRegistry(
      agents: initTable[AgentId, AgentInfo](),
      groups: initTable[string, seq[AgentId]]()
    ),
    mailbox: @[],
    proposals: initTable[string, PolicyProposal](),
    default_ttl: 5,                  ## 5 hops max
    consensus_threshold: 0.66,       ## 66% pour consensus
    vote_timeout_sec: 30.0           ## 30s pour voter
  )
```

**TTL (Time-To-Live)** : Chaque message traverse au maximum 5 agents avant d'être jeté. Cela évite les boucles infinies dans un réseau maillé.

#### Proposer une politique (`proposePolicy`, ligne 133)

```nim
proc proposePolicy*(swarm: var SwarmCoordinator,
                    name: string,
                    ptype: PolicyType,
                    config: JsonNode): string =
  let proposalId = "prop_" & $epochTime().uint64
  var proposal = PolicyProposal(
    proposal_id: proposalId,
    proposer: swarm.agent_id,
    policy_name: name,
    policy_type: ptype,
    policy_config: config,
    votes_for: 1,              # Vote automatique du proposer
    votes_against: 0,
    voters: toHashSet([swarm.agent_id]),
    state: csVoting,
    created_at: epochTime(),
    expires_at: epochTime() + swarm.vote_timeout_sec
  )
  swarm.proposals[proposalId] = proposal

  # Broadcast la proposition
  let payload = %*{...}
  let msg = createMessage(swarm, mtProposal, payload)
  discard sendMessage(swarm, msg)
  proposalId
```

**Auto-vote** : Le créateur de la proposition vote automatiquement "pour". Cela évite le blocage quand un seul agent est présent (vote minimum = 1 ≥ 66% de 1).

#### Vote et consensus (`voteOnProposal`, ligne 170)

```nim
proc voteOnProposal*(swarm: var SwarmCoordinator,
                     proposalId: string,
                     approve: bool,
                     voter: AgentId): bool =
  if proposalId notin swarm.proposals:
    return false
  var proposal = swarm.proposals[proposalId]

  if voter in proposal.voters:    # Anti vote double
    return false

  proposal.voters.incl(voter)
  if approve:
    proposal.votes_for += 1
  else:
    proposal.votes_against += 1

  let total = proposal.voters.len
  let ratio_for = proposal.votes_for.float / total.float

  if ratio_for >= swarm.consensus_threshold:
    proposal.state = csAccepted
  elif (proposal.votes_against.float / total.float) > (1.0 - swarm.consensus_threshold):
    proposal.state = csRejected

  swarm.proposals[proposalId] = proposal
  true
```

**Double seuil** : Une proposition est acceptée si `ratio_for ≥ 0.66`, rejetée si `ratio_against > 0.34`. Entre les deux (ex: 50/50), elle reste `csVoting`.

#### Traitement des messages entrants (`processIncomingMessage`, ligne 216)

```nim
proc processIncomingMessage*(swarm: var SwarmCoordinator, msg: AgentMessage) =
  swarm.mailbox.add(msg)
  case msg.msg_type:
  of mtState:
    # Mettre à jour le registre si nouvel agent
    if msg.sender notin swarm.registry.agents:
      swarm.registry.agents[msg.sender] = AgentInfo(
        id: msg.sender,
        name: $msg.sender,
        last_seen: epochTime(),
        trust_score: 0.5        # Neutre par défaut
      )
  of mtProposal:
    echo "[M8] Received proposal from ", $msg.sender
    # Auto-vote coopératif à personnaliser
  else: discard
```

**Trust score par défaut = 0.5** : Un agent inconnu démarre avec une confiance neutre. C'est au système de l'utilisateur (ou M5) de la mettre à jour selon les interactions.

#### Nettoyage (`cleanupExpired`, ligne 260)

```nim
proc cleanupExpired*(swarm: var SwarmCoordinator) =
  var toRemove: seq[string]
  let now = epochTime()
  for id, prop in swarm.proposals:
    if prop.expires_at < now and prop.state == csVoting:
      toRemove.add(id)
  for id in toRemove:
    swarm.proposals.del(id)
```

**Garbage collection** : Les propositions en vote qui dépassent les 30 secondes sont supprimées. Cela évite la fuite mémoire si un agent propose sans jamais recevoir de votes.

### Idées d'amélioration (non implémentées)

1. **Transport réel** : Actuellement `sendMessage` est un stub (retourne toujours `true`). Implémenter avec le bus d'événements (Ch. 28) ou les sockets M9 (Ch. 46).
2. **Réputation pondérée** : Au lieu de `1 agent = 1 vote`, pondérer par `trust_score`. Un agent de confiance 0.9 compte pour 0.9 vote, un agent de confiance 0.1 pour 0.1.
3. **Preuve de travail** : Exiger un petit calcul CPU pour voter, empêchant les agents malveillants de créer des millions de faux votes (Sybil attack).
4. **Byzantine Fault Tolerance** : Adapter PBFT (Practical Byzantine Fault Tolerance) pour résister à un tiers d'agents malveillants.
5. **Économie interne** : Chaque proposition coûte des "crédits de swarm" à l'auteur, limitant le spam de propositions.

---

*Voir aussi : Chapitre 28 (EventBus), Chapitre 31 (SwarmNode), Chapitre 32 (Patterns), Chapitre 40 (Swarm Patterns).*