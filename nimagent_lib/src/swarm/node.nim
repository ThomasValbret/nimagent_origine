## nimagent - Swarm Node
## ========================
## A Node is a self-contained unit in a distributed swarm.
## Unlike SwarmActor (which wraps an existing Agent), a Node has:
## - Its own identity (nodeId) and capabilities declaration
## - A routing table of known neighbors
## - Message forwarding and gossip protocols
## - Health monitoring and heartbeat
## - State that can be queried by other nodes
##
## Design principles:
## - Nodes are autonomous: they decide what to process and when
## - Nodes are discoverable: they announce their capabilities
## - Nodes are resilient: they handle neighbor failures gracefully
## - Nodes are composable: they form topologies (rings, meshes, stars, trees)

import ../utils/async_compat
import ../utils/json_compat
import ./bus
import ../agent
import std/[tables, times, strutils, hashes, options, algorithm, sequtils]

type
  NodeState* = enum
    nsOffline       ## Node is not running
    nsStarting      ## Node is initializing
    nsReady         ## Node is ready to receive messages
    nsBusy          ## Node is processing a task
    nsDegraded      ## Node is operational but with reduced capacity
    nsStopped       ## Node was gracefully stopped

  NodeCapability* = object
    name*: string        ## e.g. "research", "coding", "review"
    description*: string ## Human-readable description
    confidence*: float  ## 0.0-1.0 self-assessed confidence for this capability

  NeighborInfo* = object
    nodeId*: string
    lastSeen*: float     ## epochTime of last heartbeat
    capabilities*: seq[string]  ## Names of capabilities this neighbor offers
    latency*: float      ## Estimated latency in ms (0 = unknown)
    reliability*: float  ## 0.0-1.0 historical reliability score

  SwarmNode* = ref object
    nodeId*: string
    agent*: Agent
    bus*: SwarmBus
    state*: NodeState
    capabilities*: seq[NodeCapability]
    inboxTopics*: seq[string]
    outboxTopic*: string
    neighbors*: Table[string, NeighborInfo]
    metadata*: JsonNode                  ## Arbitrary node metadata
    heartbeatIntervalMs*: int            ## Default: 5000
    lastHeartbeat*: float
    messageCount*: int                   ## Total messages processed
    startTime*: float                     ## When the node started
    topologyRole*: string                 ## "leader", "worker", "relay", "observer"

  # ── Gossip message types ──
  GossipKind* = enum
    gkHeartbeat     ## Regular heartbeat: "I'm alive"
    gkDiscovery     ## New node announcement: "Here I am"
    gkCapability    ## Capability change: "I can now do X"
    gkStateChange   ## State transition: "I'm now busy"
    gkRetirement    ## Node leaving: "Goodbye"
    gkNeighborList  ## Share known neighbors: "Here's who I know"

  GossipMessage* = object
    kind*: GossipKind
    senderId*: string
    payload*: JsonNode

# ── Constructor ──

proc newSwarmNode*(
  agent: Agent,
  bus: SwarmBus,
  capabilities: seq[NodeCapability] = @[],
  inboxTopics: seq[string] = @[],
  outboxTopic: string = "",
  heartbeatIntervalMs: int = 5000,
  topologyRole: string = "worker"
): SwarmNode =
  ## Creates a new SwarmNode with the given identity, capabilities, and configuration.
  ## The nodeId is derived from the agent's name for consistency.
  let nodeId = agent.name & "_" & $hash(agent.name)
  SwarmNode(
    nodeId: nodeId,
    agent: agent,
    bus: bus,
    state: nsOffline,
    capabilities: capabilities,
    inboxTopics: inboxTopics,
    outboxTopic: outboxTopic,
    neighbors: initTable[string, NeighborInfo](),
    metadata: newJObject(),
    heartbeatIntervalMs: heartbeatIntervalMs,
    lastHeartbeat: 0.0,
    messageCount: 0,
    startTime: 0.0,
    topologyRole: topologyRole
  )

# ── Identity and capabilities ──

proc addCapability*(node: SwarmNode, cap: NodeCapability) =
  ## Declares a new capability for this node.
  node.capabilities.add(cap)
  # Announce on the bus
  node.bus.publish("node.capability", node.nodeId, cap.name,
    %*{"description": cap.description, "confidence": cap.confidence})

proc removeCapability*(node: SwarmNode, capName: string) =
  ## Removes a capability from this node.
  node.capabilities = node.capabilities.filterIt(it.name != capName)

proc getCapabilities*(node: SwarmNode): seq[string] =
  ## Returns the names of all declared capabilities.
  for cap in node.capabilities:
    result.add(cap.name)

proc hasCapability*(node: SwarmNode, capName: string): bool =
  ## Checks if the node has a specific capability.
  for cap in node.capabilities:
    if cap.name == capName: return true
  return false

proc getCapabilityConfidence*(node: SwarmNode, capName: string): float =
  ## Returns the self-assessed confidence for a capability (0.0 if not found).
  for cap in node.capabilities:
    if cap.name == capName: return cap.confidence
  return 0.0

# ── Neighbor management ──

proc addNeighbor*(node: SwarmNode, info: NeighborInfo) =
  ## Registers a known neighbor.
  node.neighbors[info.nodeId] = info

proc removeNeighbor*(node: SwarmNode, neighborId: string) =
  ## Removes a neighbor (e.g. after timeout).
  node.neighbors.del(neighborId)

proc getNeighbor*(node: SwarmNode, neighborId: string): Option[NeighborInfo] =
  ## Looks up a neighbor by ID.
  if node.neighbors.hasKey(neighborId):
    return some(node.neighbors[neighborId])
  return none(NeighborInfo)

proc findNeighborsWithCapability*(node: SwarmNode, capName: string): seq[NeighborInfo] =
  ## Finds all neighbors that declare a specific capability.
  for id, info in node.neighbors:
    if capName in info.capabilities:
      result.add(info)

proc getNeighborCount*(node: SwarmNode): int =
  ## Returns the number of known neighbors.
  return node.neighbors.len

# ── Routing ──

proc routeTo*(node: SwarmNode, targetCapability: string): string =
  ## Routes a request to the best neighbor for a given capability.
  ## Selection criteria: highest reliability, then lowest latency.
  var candidates = node.findNeighborsWithCapability(targetCapability)
  if candidates.len == 0:
    return ""  # No neighbor can handle this

  # Sort by reliability (descending), then latency (ascending)
  candidates.sort(proc(a, b: NeighborInfo): int =
    if a.reliability != b.reliability:
      cmp(b.reliability, a.reliability)  # Higher reliability first
    else:
      cmp(a.latency, b.latency)  # Lower latency first
  )

  return candidates[0].nodeId

proc broadcastToNeighbors*(node: SwarmNode, topic: string, content: string, metadata: JsonNode = newJNull()) =
  ## Sends a message to all known neighbors via their shared bus topics.
  for id, info in node.neighbors:
    node.bus.publish(topic, node.nodeId, content, metadata)

# ── Heartbeat and health ──

proc heartbeat*(node: SwarmNode) =
  ## Sends a heartbeat signal on the bus.
  node.lastHeartbeat = epochTime()
  node.bus.publish("node.heartbeat", node.nodeId, $node.state, %*{
    "capabilities": node.getCapabilities(),
    "messageCount": node.messageCount,
    "uptime": $(epochTime() - node.startTime),
    "topologyRole": node.topologyRole
  })

proc isHealthy*(node: SwarmNode): bool =
  ## Checks if the node appears healthy based on recent heartbeat.
  if node.state in {nsOffline, nsStopped}:
    return false
  let age = epochTime() - node.lastHeartbeat
  return age < float(node.heartbeatIntervalMs * 3) / 1000.0  # 3x interval = stale

proc checkNeighborHealth*(node: SwarmNode, staleThresholdMs: int = 15000) =
  ## Removes neighbors that haven't been seen recently.
  let threshold = epochTime() - float(staleThresholdMs) / 1000.0
  var toRemove: seq[string] = @[]
  for id, info in node.neighbors:
    if info.lastSeen < threshold:
      toRemove.add(id)
  for id in toRemove:
    node.neighbors.del(id)
    node.bus.publish("node.neighbor_lost", node.nodeId, id)

# ── Start and stop ──

proc start*(node: SwarmNode) =
  ## Starts the node: subscribes to inbox topics, announces itself, starts heartbeat.
  node.state = nsStarting
  node.startTime = epochTime()
  node.lastHeartbeat = epochTime()

  # Subscribe to inbox topics
  for topic in node.inboxTopics:
    node.bus.subscribe(topic, proc(msg: SwarmMessage): Future[void] {.async.} =
      node.messageCount += 1
      node.state = nsBusy
      let prompt = "Message de [" & msg.sender & "] sur [" & msg.topic & "]:\n" & msg.content
      let response = await node.agent.run(prompt)
      if node.outboxTopic != "":
        node.bus.publish(node.outboxTopic, node.nodeId, response)
      node.state = nsReady
    )

  # Subscribe to node discovery topic
  node.bus.subscribe("node.discovery", proc(msg: SwarmMessage): Future[void] {.async.} =
    if msg.sender != node.nodeId and msg.sender != "":
      var caps: seq[string] = @[]
      if msg.metadata != nil and msg.metadata.kind == JObject and msg.metadata.hasKey("capabilities") and msg.metadata["capabilities"].kind == JArray:
        for c in msg.metadata["capabilities"]:
          caps.add(c.getStr())
      let neighbor = NeighborInfo(
        nodeId: msg.sender,
        lastSeen: epochTime(),
        capabilities: caps,
        latency: 0.0,
        reliability: 1.0  # Start optimistic
      )
      node.neighbors[msg.sender] = neighbor
  )

  # Subscribe to heartbeat topic
  node.bus.subscribe("node.heartbeat", proc(msg: SwarmMessage): Future[void] {.async.} =
    if msg.sender != node.nodeId and msg.sender != "":
      if not node.neighbors.hasKey(msg.sender):
        node.neighbors[msg.sender] = NeighborInfo(
          nodeId: msg.sender,
          lastSeen: epochTime(),
          capabilities: @[],
          latency: 0.0,
          reliability: 1.0
        )
      else:
        node.neighbors[msg.sender].lastSeen = epochTime()
  )

  # Announce this node
  node.bus.publish("node.discovery", node.nodeId, node.nodeId, %*{
    "capabilities": node.getCapabilities(),
    "topologyRole": node.topologyRole
  })

  node.state = nsReady

proc stop*(node: SwarmNode) =
  ## Gracefully stops the node, announcing retirement.
  node.state = nsStopped
  node.bus.publish("node.retirement", node.nodeId, "Node stopping", %*{
    "finalMessageCount": node.messageCount,
    "uptime": $(epochTime() - node.startTime)
  })

# ── Statistics ──

proc getStats*(node: SwarmNode): JsonNode =
  ## Returns comprehensive statistics about the node.
  %*{
    "nodeId": node.nodeId,
    "state": $node.state,
    "capabilities": node.getCapabilities(),
    "neighborCount": node.neighbors.len,
    "messageCount": node.messageCount,
    "uptime": $(epochTime() - node.startTime),
    "topologyRole": node.topologyRole,
    "healthy": node.isHealthy()
  }

proc setMetadata*(node: SwarmNode, key: string, value: JsonNode) =
  ## Sets arbitrary metadata on the node.
  node.metadata[key] = value

proc getMetadata*(node: SwarmNode, key: string): JsonNode =
  ## Gets metadata by key, returns null if not found.
  if node.metadata.hasKey(key):
    return node.metadata[key]
  return newJNull()