##
## M8: Inter-Agent Communication / Swarm
##
## Responsabilité: communication multi-agent, consensus distribué
## - Messages entre agents (directs/broadcast)
## - Consensus sur politiques/actions
## - Coordination de groupe (swarm intelligence)
##
## Contrainte: pas de dépendance externe, pure Nim standard library
##

import std/[json, tables, times, sets, sequtils, hashes, random]
import harness_types

type
  AgentId* = distinct string

  MessageType* = enum
    mtProposal,  ## Proposition de politique/action
    mtVote,      ## Vote sur proposition
    mtState,     ## Partage d'état interne
    mtRequest,   ## Demande d'aide/info
    mtBroadcast, ## Message à tous
    mtDirect     ## Message point à point

  MessagePriority* = enum
    mpLow, mpNormal, mpHigh, mpCritical

  AgentMessage* = object
    ## Message échangé entre agents
    id*: string                ## UUID unique
    sender*: AgentId           ## Émetteur
    recipients*: seq[AgentId]  ## Destinataires (vide = broadcast)
    msg_type*: MessageType     ## Type
    priority*: MessagePriority ## Priorité
    timestamp*: float          ## Émission
    ttl*: int                  ## Time-to-live (hops max)
    payload*: JsonNode         ## Contenu
    signature*: string         ## Simple hash pour validation

  AgentRegistry* = object
    ## Registre local des agents connus
    agents*: Table[AgentId, AgentInfo]
    groups*: Table[string, seq[AgentId]] ## Groupes thématiques

  AgentInfo* = object
    id*: AgentId
    name*: string
    capabilities*: seq[string] ## Compétences déclarées
    last_seen*: float          ## Dernière activité
    trust_score*: float        ## 0.0-1.0
    latency_ms*: float         ## RTT estimé

  ConsensusState* = enum
    csIdle, csProposing, csVoting, csAccepted, csRejected

  PolicyProposal* = object
    ## Proposition de nouvelle politique (formulaire libre)
    proposal_id*: string
    proposer*: AgentId
    policy_name*: string
    policy_type*: PolicyType
    policy_config*: JsonNode  ## Config libre (JSON)
    votes_for*: int
    votes_against*: int
    voters*: HashSet[AgentId] ## Qui a voté
    state*: ConsensusState
    created_at*: float
    expires_at*: float

  SwarmCoordinator* = object
    ## Module M8 - coordonnateur swarm
    agent_id*: AgentId          ## Notre identité
    registry*: AgentRegistry    ## Agents connus
    mailbox*: seq[AgentMessage] ## Messages reçus
    proposals*: Table[string, PolicyProposal]

    # Config
    default_ttl*: int
    consensus_threshold*: float ## % nécessaire pour consensus
    vote_timeout_sec*: float    ## Délai de vote

proc hash*(a: AgentId): Hash {.borrow.}
proc `==`*(a, b: AgentId): bool {.borrow.}
proc `$`*(a: AgentId): string {.borrow.}

proc initAgentId*(name: string): AgentId =
  ## Crée un ID d'agent unique
  AgentId(name & "_" & $epochTime().uint64)

proc initSwarmCoordinator*(agentName: string): SwarmCoordinator =
  ## Initialise le coordonnateur
  SwarmCoordinator(
    agent_id: initAgentId(agentName),
    registry: AgentRegistry(
      agents: initTable[AgentId, AgentInfo](),
      groups: initTable[string, seq[AgentId]]()
    ),
    mailbox: @[],
    proposals: initTable[string, PolicyProposal](),
    default_ttl: 5,
    consensus_threshold: 0.66,
    vote_timeout_sec: 30.0
  )

proc generateMessageId(): string =
  ## Génère un ID unique simple
  "msg_" & $epochTime().uint64 & "_" & $rand(10000)

proc createMessage*(
  swarm: SwarmCoordinator,
  msgType: MessageType,
  payload: JsonNode,
  recipients: seq[AgentId] = @[]
): AgentMessage =
  ## Crée un nouveau message
  AgentMessage(
    id: generateMessageId(),
    sender: swarm.agent_id,
    recipients: if recipients.len == 0: @[] else: recipients,
    msg_type: msgType,
    priority: mpNormal,
    timestamp: epochTime(),
    ttl: swarm.default_ttl,
    payload: payload,
    signature: "" # Simplifié - pas de crypto
  )

proc sendMessage*(
  swarm: var SwarmCoordinator,
  msg: AgentMessage
): bool =
  ## Simule l'envoi d'un message (stub - à implémenter avec transport réel)
  ## Retourne true si "envoyé avec succès"
  echo "[M8] Sending " & $msg.msg_type & " msg from " & $msg.sender
  true

proc broacastState*(swarm: var SwarmCoordinator, state: JsonNode) =
  ## Diffuse notre état à tous les agents
  let msg = createMessage(swarm, mtState, state)
  if not sendMessage(swarm, msg):
    echo "[M8] State broadcast failed"

proc proposePolicy*(
  swarm: var SwarmCoordinator,
  name: string,
  ptype: PolicyType,
  config: JsonNode
): string =
  ## Soumet une proposition de politique au groupe
  let proposalId = "prop_" & $epochTime().uint64

  var proposal = PolicyProposal(
    proposal_id: proposalId,
    proposer: swarm.agent_id,
    policy_name: name,
    policy_type: ptype,
    policy_config: config,
    votes_for: 1, # Vote automatique du proposer
    votes_against: 0,
    voters: toHashSet([swarm.agent_id]),
    state: csVoting,
    created_at: epochTime(),
    expires_at: epochTime() + swarm.vote_timeout_sec
  )

  swarm.proposals[proposalId] = proposal

  # Broadcast la proposition
  let payload = %*{
    "proposal_id": proposalId,
    "name": name,
    "type": $ptype,
    "config": config,
    "proposer": $swarm.agent_id,
    "expires": proposal.expires_at
  }
  let msg = createMessage(swarm, mtProposal, payload)
  if not sendMessage(swarm, msg):
    echo "[M8] Proposal broadcast failed"

  proposalId

proc voteOnProposal*(
  swarm: var SwarmCoordinator,
  proposalId: string,
  approve: bool,
  voter: AgentId
): bool =
  ## Vote sur une proposition existante
  if proposalId notin swarm.proposals:
    return false

  var proposal = swarm.proposals[proposalId]

  # Vérifier doublon
  if voter in proposal.voters:
    return false

  # Enregistrer vote
  proposal.voters.incl(voter)
  if approve:
    proposal.votes_for += 1
  else:
    proposal.votes_against += 1

  # Vérifier consensus
  let total = proposal.voters.len
  let ratio_for = proposal.votes_for.float / total.float

  if ratio_for >= swarm.consensus_threshold:
    proposal.state = csAccepted
    echo "[M8] Proposal " & proposalId & " ACCEPTED by consensus"
  elif (proposal.votes_against.float / total.float) > (1.0 -
      swarm.consensus_threshold):
    proposal.state = csRejected
    echo "[M8] Proposal " & proposalId & " REJECTED"

  swarm.proposals[proposalId] = proposal
  true

proc processIncomingMessage*(
  swarm: var SwarmCoordinator,
  msg: AgentMessage
) =
  ## Traite un message reçu
  swarm.mailbox.add(msg)

  case msg.msg_type:
  of mtProposal:
    echo "[M8] Received proposal from " & $msg.sender
    # Auto-vote positif en mode coopératif (à personnaliser)
  of mtVote:
    echo "[M8] Received vote"
  of mtState:
    # Mettre à jour registre
    if msg.sender notin swarm.registry.agents:
      swarm.registry.agents[msg.sender] = AgentInfo(
        id: msg.sender,
        name: $msg.sender,
        last_seen: epochTime(),
        trust_score: 0.5
      )
  of mtRequest:
    echo "[M8] Received request from " & $msg.sender
  else:
    echo "[M8] Ignored unknown message type"

proc getPendingProposals*(swarm: SwarmCoordinator): seq[PolicyProposal] =
  ## Liste les propositions en cours de vote
  for _, prop in swarm.proposals:
    if prop.state == csVoting:
      result.add(prop)

proc getAcceptedPolicies*(swarm: SwarmCoordinator): seq[PolicyProposal] =
  ## Liste les politiques acceptées
  for _, prop in swarm.proposals:
    if prop.state == csAccepted:
      result.add(prop)

proc cleanupExpired*(swarm: var SwarmCoordinator) =
  ## Nettoie les propositions expirées
  var toRemove: seq[string]
  let now = epochTime()

  for id, prop in swarm.proposals:
    if prop.expires_at < now and prop.state == csVoting:
      toRemove.add(id)

  for id in toRemove:
    swarm.proposals.del(id)
    echo "[M8] Expired proposal removed: " & id

when isMainModule:
  ## Test basique
  echo "=== M8 Swarm Module Test ==="

  var swarm = initSwarmCoordinator("alpha_agent")
  echo "✓ Agent created: " & $swarm.agent_id

  # Simuler proposition
  let config = %*{"custom_param": 42, "strategy": "explore"}
  let propId = swarm.proposePolicy("adaptive_search", ptObserve, config)
  echo "✓ Proposed new policy: " & propId

  echo "\n=== Proposals ==="
  for p in swarm.getPendingProposals():
    echo "- " & p.policy_name & " (" & p.proposal_id & ")"
