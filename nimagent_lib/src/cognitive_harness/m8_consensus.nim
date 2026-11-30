import std/[json, tables, times, sets, sequtils, hashes, random, asyncnet, asyncdispatch, net, strutils, nativesockets]
import harness_types
import ../crypto/encryption
import nimcrypto/[hmac, sha2, utils]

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

  TransportMode* = enum
    tmSimulated, ## Mode simulé en mémoire / console (comportement d'origine)
    tmSockets    ## Mode réseau réel par sockets TCP/UDP (avec chiffrement et signatures)

  SwarmCoordinator* = ref object
    ## Module M8 - coordonnateur swarm
    agent_id*: AgentId          ## Notre identité
    registry*: AgentRegistry    ## Agents connus
    mailbox*: seq[AgentMessage] ## Messages reçus
    proposals*: Table[string, PolicyProposal]

    # Config
    default_ttl*: int
    consensus_threshold*: float ## % nécessaire pour consensus
    vote_timeout_sec*: float    ## Délai de vote

    # Transport / Réseau
    transportMode*: TransportMode
    listenPort*: Port
    discoveryPort*: Port
    running*: bool
    bindAddress*: string
    broadcastAddress*: string
    tcpServer*: AsyncSocket
    discoverySocket*: Socket
    peers*: Table[AgentId, AsyncSocket]
    encryption*: EncryptionManager

proc hash*(a: AgentId): Hash {.borrow.}
proc `==`*(a, b: AgentId): bool {.borrow.}
proc `$`*(a: AgentId): string {.borrow.}

proc toHex*(bytes: openArray[byte]): string =
  ## Convertit un tableau de bytes en chaîne hexadécimale
  result = ""
  for b in bytes:
    result.add(toHex(int(b), 2).toLowerAscii())

proc initAgentId*(name: string): AgentId =
  ## Crée un ID d'agent unique
  AgentId(name & "_" & $epochTime().uint64)

const SWARM_SALT: array[32, byte] = [
  1.byte, 2, 3, 4, 5, 6, 7, 8,
  9, 10, 11, 12, 13, 14, 15, 16,
  17, 18, 19, 20, 21, 22, 23, 24,
  25, 26, 27, 28, 29, 30, 31, 32
]

proc initSwarmCoordinator*(agentName: string): SwarmCoordinator =
  ## Initialise le coordonnateur avec les paramètres par défaut
  new(result)
  result.agent_id = initAgentId(agentName)
  result.registry = AgentRegistry(
    agents: initTable[AgentId, AgentInfo](),
    groups: initTable[string, seq[AgentId]]()
  )
  result.mailbox = @[]
  result.proposals = initTable[string, PolicyProposal]()
  result.default_ttl = 5
  result.consensus_threshold = 0.66
  result.vote_timeout_sec = 30.0
  
  result.transportMode = tmSimulated # Par défaut, en mode simulé
  result.listenPort = Port(0)
  result.discoveryPort = Port(0)
  result.running = false
  result.bindAddress = "127.0.0.1"
  result.broadcastAddress = "127.0.0.1"
  result.tcpServer = nil
  result.discoverySocket = nil
  result.peers = initTable[AgentId, AsyncSocket]()
  let defaultKey = deriveKey("default_swarm_secret", SWARM_SALT)
  result.encryption = newEncryptionManagerFromKey(defaultKey)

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
    signature: ""
  )

# --- Chiffrement & Signature Spécifique ---

proc packMessage*(swarm: SwarmCoordinator, msg: AgentMessage): string =
  ## Enchiffre et signe le message
  let plainText = $msg.payload
  let ciphertext = swarm.encryption.encrypt(plainText)
  
  var hmctx: HMAC[sha256]
  hmctx.init(swarm.encryption.key)
  var cipherBytes = newSeq[byte](ciphertext.len)
  for i in 0 ..< ciphertext.len:
    cipherBytes[i] = byte(ciphertext[i])
  hmctx.update(cipherBytes)
  var hmacResult: array[32, byte]
  discard hmctx.finish(hmacResult)
  hmctx.clear()
  
  let specificSig = toHex(hmacResult)
  
  let packedJson = %*{
    "id": msg.id,
    "sender": $msg.sender,
    "recipients": msg.recipients.mapIt($it),
    "msg_type": $msg.msg_type,
    "priority": $msg.priority,
    "timestamp": msg.timestamp,
    "ttl": msg.ttl,
    "payload": ciphertext,
    "signature": specificSig
  }
  return $packedJson & "\n"

proc unpackMessage*(swarm: SwarmCoordinator, line: string, msg: var AgentMessage): bool =
  ## Vérifie la signature spécifique et déchiffre le message
  try:
    let msgJson = parseJson(line)
    let sender = AgentId(msgJson["sender"].getStr())
    let recipients = msgJson["recipients"].getElems().mapIt(AgentId(it.getStr()))
    let msgType = parseEnum[MessageType](msgJson["msg_type"].getStr())
    let priority = parseEnum[MessagePriority](msgJson["priority"].getStr())
    let timestamp = msgJson["timestamp"].getFloat()
    let ttl = msgJson["ttl"].getInt()
    let ciphertext = msgJson["payload"].getStr()
    let receivedSig = msgJson["signature"].getStr()
    
    var hmctx: HMAC[sha256]
    hmctx.init(swarm.encryption.key)
    var cipherBytes = newSeq[byte](ciphertext.len)
    for i in 0 ..< ciphertext.len:
      cipherBytes[i] = byte(ciphertext[i])
    hmctx.update(cipherBytes)
    var computedHmac: array[32, byte]
    discard hmctx.finish(computedHmac)
    hmctx.clear()
    
    let computedSig = toHex(computedHmac)
    if computedSig != receivedSig:
      echo "[M8] Specific signature verification failed for message from ", $sender
      return false
      
    let decrypted = swarm.encryption.decrypt(ciphertext)
    let payloadJson = parseJson(decrypted)
    
    msg = AgentMessage(
      id: msgJson["id"].getStr(),
      sender: sender,
      recipients: recipients,
      msg_type: msgType,
      priority: priority,
      timestamp: timestamp,
      ttl: ttl,
      payload: payloadJson,
      signature: receivedSig
    )
    return true
  except Exception as e:
    echo "[M8] Decryption/Parsing error: ", e.msg
    return false

# Forward declarations for async networking
proc readLoop(swarm: SwarmCoordinator, client: AsyncSocket) {.async.}
proc acceptLoop(swarm: SwarmCoordinator) {.async.}
proc connectToPeer*(swarm: SwarmCoordinator, peerId: AgentId, ip: string, port: Port): Future[AsyncSocket] {.async.}

proc sendMessage*(
  swarm: SwarmCoordinator,
  msg: AgentMessage
): bool =
  ## Envoie un message selon la modalité active (Sockets ou Simulé)
  if swarm.transportMode == tmSockets:
    let msgStr = swarm.packMessage(msg)
    if msg.recipients.len == 0:
      if swarm.peers.len == 0:
        return false
      for peerId, socket in swarm.peers:
        try:
          asyncCheck socket.send(msgStr)
        except Exception as e:
          echo "[M8] Send error to ", $peerId, " -> ", e.msg
      return true
    else:
      var sent = false
      for r in msg.recipients:
        if r in swarm.peers:
          try:
            asyncCheck swarm.peers[r].send(msgStr)
            sent = true
          except Exception as e:
            echo "[M8] Send error to ", $r, " -> ", e.msg
      return sent
  else:
    # tmSimulated
    echo "[M8] Sending " & $msg.msg_type & " msg from " & $msg.sender
    return true

proc broadcastMessage*(swarm: SwarmCoordinator, msg: AgentMessage) =
  ## Broadcaste un message à tous les pairs connectés
  discard swarm.sendMessage(msg)

proc broacastState*(swarm: SwarmCoordinator, state: JsonNode) =
  ## Diffuse notre état à tous les agents
  let msg = createMessage(swarm, mtState, state)
  if not sendMessage(swarm, msg):
    echo "[M8] State broadcast failed (no peers connected yet)"

proc proposePolicy*(
  swarm: SwarmCoordinator,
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
  discard sendMessage(swarm, msg)

  proposalId

proc voteOnProposal*(
  swarm: SwarmCoordinator,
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

  # Nombre total d'agents participant au consensus (nous + pairs enregistrés)
  let totalAgents = swarm.registry.agents.len + 1
  let ratio_for = proposal.votes_for.float / totalAgents.float

  if ratio_for >= swarm.consensus_threshold:
    proposal.state = csAccepted
    echo "[M8] Proposal ", proposalId, " ACCEPTED by consensus (", proposal.votes_for, "/", totalAgents, ")"
  elif (proposal.votes_against.float / totalAgents.float) > (1.0 - swarm.consensus_threshold):
    proposal.state = csRejected
    echo "[M8] Proposal ", proposalId, " REJECTED"

  swarm.proposals[proposalId] = proposal
  true

proc processIncomingMessage*(
  swarm: SwarmCoordinator,
  msg: AgentMessage
) =
  ## Traite un message reçu
  swarm.mailbox.add(msg)

  case msg.msg_type:
  of mtProposal:
    let payload = msg.payload
    let propId = payload["proposal_id"].getStr()
    let name = payload["name"].getStr()
    let ptype = parseEnum[PolicyType](payload["type"].getStr())
    let config = payload["config"]
    let proposer = AgentId(payload["proposer"].getStr())
    let expires = payload["expires"].getFloat()
    
    if propId notin swarm.proposals:
      swarm.proposals[propId] = PolicyProposal(
        proposal_id: propId,
        proposer: proposer,
        policy_name: name,
        policy_type: ptype,
        policy_config: config,
        votes_for: 0,
        votes_against: 0,
        voters: initHashSet[AgentId](),
        state: csVoting,
        created_at: epochTime(),
        expires_at: expires
      )
      echo "[M8] Received proposal ", propId, " from ", $msg.sender
      
      # Vote automatique positif pour démonstration coopérative
      if proposer != swarm.agent_id:
        let votePayload = %*{
          "proposal_id": propId,
          "approve": true,
          "voter": $swarm.agent_id
        }
        let voteMsg = swarm.createMessage(mtVote, votePayload)
        discard swarm.sendMessage(voteMsg)
        discard swarm.voteOnProposal(propId, approve = true, voter = swarm.agent_id)
        
  of mtVote:
    let payload = msg.payload
    let propId = payload["proposal_id"].getStr()
    let approve = payload["approve"].getBool()
    let voter = AgentId(payload["voter"].getStr())
    echo "[M8] Recorded vote from ", $voter, " on proposal ", propId
    discard swarm.voteOnProposal(propId, approve, voter)
    
  of mtState:
    # Mettre à jour registre
    if msg.sender notin swarm.registry.agents:
      swarm.registry.agents[msg.sender] = AgentInfo(
        id: msg.sender,
        name: $msg.sender,
        last_seen: epochTime(),
        trust_score: 0.8
      )
    else:
      swarm.registry.agents[msg.sender].last_seen = epochTime()
      
  of mtRequest:
    echo "[M8] Received request from " & $msg.sender
  else:
    echo "[M8] Ignored message type"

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

proc cleanupExpired*(swarm: SwarmCoordinator) =
  ## Nettoie les propositions expirées
  var toRemove: seq[string]
  let now = epochTime()

  for id, prop in swarm.proposals:
    if prop.expires_at < now and prop.state == csVoting:
      toRemove.add(id)

  for id in toRemove:
    swarm.proposals.del(id)
    echo "[M8] Expired proposal removed: " & id

# --- Asynchronous loops implementations ---

proc readLoop(swarm: SwarmCoordinator, client: AsyncSocket) {.async.} =
  var clientAgentId: AgentId
  var registered = false
  try:
    while swarm.running:
      let line = await client.recvLine()
      if line == "":
        break # Déconnexion
      
      var msg: AgentMessage
      if not swarm.unpackMessage(line, msg):
        continue
      
      if not registered:
        clientAgentId = msg.sender
        swarm.peers[clientAgentId] = client
        registered = true
        
        if clientAgentId notin swarm.registry.agents:
          swarm.registry.agents[clientAgentId] = AgentInfo(
            id: clientAgentId,
            name: $clientAgentId,
            last_seen: epochTime(),
            trust_score: 0.8
          )
      
      swarm.processIncomingMessage(msg)
  except Exception as e:
    discard
  finally:
    if registered and clientAgentId in swarm.peers:
      swarm.peers.del(clientAgentId)
    client.close()

proc acceptLoop(swarm: SwarmCoordinator) {.async.} =
  while swarm.running:
    try:
      let client = await swarm.tcpServer.accept()
      asyncCheck swarm.readLoop(client)
    except OSError:
      discard
    except Exception as e:
      await sleepAsync(10)

proc connectToPeer*(swarm: SwarmCoordinator, peerId: AgentId, ip: string, port: Port): Future[AsyncSocket] {.async.} =
  if peerId in swarm.peers:
    return swarm.peers[peerId]

  let client = newAsyncSocket()
  try:
    await client.connect(ip, port)
    swarm.peers[peerId] = client
    asyncCheck swarm.readLoop(client)
    
    # Envoyer immédiatement un message d'état initial pour nous faire connaître
    let stateMsg = swarm.createMessage(mtState, %*{"status": "connected"})
    let msgStr = swarm.packMessage(stateMsg)
    await client.send(msgStr)
    
    return client
  except Exception as e:
    client.close()
    return nil

proc udpBroadcastLoop(swarm: SwarmCoordinator) {.async.} =
  while swarm.running:
    let pingMsg = $(%*{
      "agent_id": $swarm.agent_id,
      "port": swarm.listenPort.int
    })
    
    try:
      var s = newSocket(AF_INET, SOCK_DGRAM, IPPROTO_UDP)
      s.setSockOpt(OptBroadcast, true)
      s.sendTo(swarm.broadcastAddress, swarm.discoveryPort, pingMsg)
      s.close()
    except Exception as e:
      discard
      
    await sleepAsync(1000)

proc udpReceiveLoop(swarm: SwarmCoordinator) {.async.} =
  while swarm.running:
    var data = ""
    var address = ""
    var port: Port
    try:
      let size = swarm.discoverySocket.recvFrom(data, 1024, address, port)
      if size > 0:
        let pingJson = parseJson(data)
        let peerId = AgentId(pingJson["agent_id"].getStr())
        let peerPort = Port(pingJson["port"].getInt())
        
        if peerId != swarm.agent_id:
          if peerId notin swarm.peers:
            if peerId notin swarm.registry.agents:
              swarm.registry.agents[peerId] = AgentInfo(
                id: peerId,
                name: $peerId,
                last_seen: epochTime(),
                trust_score: 0.8
              )
            let targetIp = if swarm.bindAddress == "127.0.0.1": "127.0.0.1" else: address
            asyncCheck swarm.connectToPeer(peerId, targetIp, peerPort)
    except OSError:
      discard
    except Exception as e:
      discard
      
    await sleepAsync(100)

proc startTransport*(
  swarm: SwarmCoordinator,
  port: Port,
  discoveryPort: Port = 9999.Port,
  bindAddress: string = "127.0.0.1",
  broadcastAddress: string = "127.0.0.1",
  password: string = "default_swarm_secret"
) =
  if swarm.running:
    return

  swarm.running = true
  swarm.transportMode = tmSockets # Passer au mode socket réseau
  swarm.discoveryPort = discoveryPort
  swarm.bindAddress = bindAddress
  swarm.broadcastAddress = broadcastAddress
  
  # Initialiser l'EncryptionManager avec la clé dérivée d'un salt fixe
  let key = deriveKey(password, SWARM_SALT)
  swarm.encryption = newEncryptionManagerFromKey(key)

  # Serveur TCP
  swarm.tcpServer = newAsyncSocket()
  swarm.tcpServer.setSockOpt(OptReuseAddr, true)
  swarm.tcpServer.bindAddr(port, bindAddress)
  swarm.tcpServer.listen()

  let actualPort = swarm.tcpServer.getLocalAddr()[1]
  swarm.listenPort = Port(actualPort)

  # Socket UDP
  swarm.discoverySocket = newSocket(AF_INET, SOCK_DGRAM, IPPROTO_UDP)
  swarm.discoverySocket.setSockOpt(OptReuseAddr, true)
  swarm.discoverySocket.setSockOpt(OptBroadcast, true)
  swarm.discoverySocket.bindAddr(discoveryPort, bindAddress)
  setBlocking(swarm.discoverySocket.getFd(), false)

  # Spawning loops
  asyncCheck swarm.acceptLoop()
  asyncCheck swarm.udpBroadcastLoop()
  asyncCheck swarm.udpReceiveLoop()

  echo "[M8] Transport started on TCP ", bindAddress, ":", $swarm.listenPort, " UDP Port ", $swarm.discoveryPort, " (Discovery: ", broadcastAddress, ")"

proc stopTransport*(swarm: SwarmCoordinator) =
  if not swarm.running:
    return
  swarm.running = false
  swarm.transportMode = tmSimulated # Repasser au mode simulé/local
  
  if swarm.tcpServer != nil:
    swarm.tcpServer.close()
    swarm.tcpServer = nil
    
  if swarm.discoverySocket != nil:
    swarm.discoverySocket.close()
    swarm.discoverySocket = nil
    
  for peerId, socket in swarm.peers:
    socket.close()
  swarm.peers.clear()

when isMainModule:
  echo "=== M8 Swarm Module Test ==="
  var swarm = initSwarmCoordinator("alpha_agent")
  echo "✓ Agent created: " & $swarm.agent_id
  let config = %*{"custom_param": 42, "strategy": "explore"}
  let propId = swarm.proposePolicy("adaptive_search", ptObserve, config)
  echo "✓ Proposed new policy: " & propId
