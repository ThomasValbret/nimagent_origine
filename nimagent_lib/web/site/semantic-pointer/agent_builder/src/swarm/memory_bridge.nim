## Memory Bridge
## Shared memory fabric for swarm. Ephemeral, persistent, and hierarchical tiers.
## Agents can "see" only what their rights allow.

import ../utils/json_compat
import rights
import std/[tables, json, times, sequtils, hashes, sets, os, algorithm, random]

type
  MemoryTier* = enum
    mtEphemeral,     # Lasts one inference step, cheapest
    mtSession,       # Survives one full task/session
    mtPersistent,    # Written to disk, reloads across restarts
    mtGlobal         # Shared by all agents, highest rights needed

  MemoryScope* = object
    ownerAgentId*: string
    sharedWith*: HashSet[string]   # Agent IDs who can read this
    tier*: MemoryTier
    acl*: RightsProfile            # Minimum rights to access

  MemoryEntry* = object
    id*: string
    timestamp*: Time
    scope*: MemoryScope
    topic*: string                  # Semantic tag: "code", "plan", "error", "context"
    content*: string
    embeddingHint*: string          # Optional: how to index/retrieve this
    ttlSeconds*: int                # Time-to-live; 0 = indefinite

  MemoryBridge* = ref object
    entries*: Table[string, MemoryEntry]
    byOwner*: Table[string, seq[string]]   # ownerId -> entryIds
    byTopic*: Table[string, seq[string]]    # topic -> entryIds
    persistentPath*: string
    globalRights*: RightsProfile

proc hash*(t: Time): Hash =
  hash(t.toUnix)

proc newMemoryBridge*(persistentPath: string = ""; globalRights: RightsProfile = defaultOrchestratorRights()): MemoryBridge =
  MemoryBridge(
    entries: initTable[string, MemoryEntry](),
    byOwner: initTable[string, seq[string]](),
    byTopic: initTable[string, seq[string]](),
    persistentPath: persistentPath,
    globalRights: globalRights
  )

proc generateMemoryId*(): string =
  $getTime().toUnix() & "_" & $rand(9999)

proc store*(bridge: MemoryBridge; content, ownerId, topic: string;
           tier: MemoryTier = mtSession; ttlSeconds: int = 0;
           sharedWith: seq[string] = @[];
           minRights: RightsProfile = defaultWorkerRights()): string =
  ## Store a memory entry and return its ID.
  let id = generateMemoryId()
  let entry = MemoryEntry(
    id: id,
    timestamp: getTime(),
    scope: MemoryScope(
      ownerAgentId: ownerId,
      sharedWith: sharedWith.toHashSet,
      tier: tier,
      acl: minRights
    ),
    topic: topic,
    content: content,
    ttlSeconds: ttlSeconds
  )
  bridge.entries[id] = entry
  if not bridge.byOwner.hasKey(ownerId):
    bridge.byOwner[ownerId] = @[]
  bridge.byOwner[ownerId].add(id)
  if not bridge.byTopic.hasKey(topic):
    bridge.byTopic[topic] = @[]
  bridge.byTopic[topic].add(id)
  return id

proc canRead*(bridge: MemoryBridge; entryId, readerId: string; readerRights: RightsProfile): bool =
  ## Check if an agent can read an entry.
  if not bridge.entries.hasKey(entryId):
    return false
  let entry = bridge.entries[entryId]
  # Owner always reads
  if entry.scope.ownerAgentId == readerId:
    return true
  # Explicitly shared
  if entry.scope.sharedWith.contains(readerId):
    return true
  # Global memory check
  if entry.scope.tier == mtGlobal and pMemoryAll in readerRights.permissions:
    return true
  # Persistent/session memory with rights
  if entry.scope.tier in [mtPersistent, mtSession, mtEphemeral] and
     pRead in readerRights.permissions:
    return true
  return false

proc canWrite*(bridge: MemoryBridge; entryId, writerId: string; writerRights: RightsProfile): bool =
  if not bridge.entries.hasKey(entryId):
    return false
  let entry = bridge.entries[entryId]
  if entry.scope.ownerAgentId == writerId:
    return pWrite in writerRights.permissions
  if entry.scope.tier == mtGlobal and pMemoryAll in writerRights.permissions:
    return pWrite in writerRights.permissions
  return false

proc retrieve*(bridge: MemoryBridge; readerId: string; readerRights: RightsProfile;
              topicFilter: string = ""; maxAgeSeconds: int = 0): seq[MemoryEntry] =
  ## Retrieve entries visible to the agent, filtered by topic and age.
  result = @[]
  let candidates = if topicFilter.len > 0 and bridge.byTopic.hasKey(topicFilter):
                     bridge.byTopic[topicFilter]
                   else:
                     toSeq(bridge.entries.keys)
  let now = getTime()
  for id in candidates:
    if not bridge.canRead(id, readerId, readerRights):
      continue
    let entry = bridge.entries[id]
    if entry.ttlSeconds > 0 and (now - entry.timestamp).inSeconds > entry.ttlSeconds:
      continue
    if maxAgeSeconds > 0 and (now - entry.timestamp).inSeconds > maxAgeSeconds:
      continue
    result.add(entry)
  # Sort by recency
  result.sort(proc(a, b: MemoryEntry): int = cmp(b.timestamp.toUnix, a.timestamp.toUnix))

proc retrieveByOwner*(bridge: MemoryBridge; ownerId: string;
                     topicFilter: string = ""): seq[MemoryEntry] =
  result = @[]
  if not bridge.byOwner.hasKey(ownerId):
    return
  let candidates = bridge.byOwner[ownerId]
  for id in candidates:
    let entry = bridge.entries[id]
    if topicFilter.len == 0 or entry.topic == topicFilter:
      result.add(entry)
  result.sort(proc(a, b: MemoryEntry): int = cmp(b.timestamp.toUnix, a.timestamp.toUnix))

proc shareWith*(bridge: MemoryBridge; entryId, targetAgentId: string;
               ownerId: string; ownerRights: RightsProfile): bool =
  ## Grant read access to another agent.
  if not bridge.canWrite(entryId, ownerId, ownerRights):
    return false
  bridge.entries[entryId].scope.sharedWith.incl(targetAgentId)
  return true

proc revokeAccess*(bridge: MemoryBridge; entryId, targetAgentId: string;
                  ownerId: string; ownerRights: RightsProfile): bool =
  if not bridge.canWrite(entryId, ownerId, ownerRights):
    return false
  bridge.entries[entryId].scope.sharedWith.excl(targetAgentId)
  return true

proc pruneExpired*(bridge: MemoryBridge) =
  ## Remove entries past their TTL.
  let now = getTime()
  var toRemove: seq[string]
  for id, entry in bridge.entries:
    if entry.ttlSeconds > 0 and (now - entry.timestamp).inSeconds > entry.ttlSeconds:
      toRemove.add(id)
  for id in toRemove:
    let entry = bridge.entries[id]
    bridge.entries.del(id)
    if bridge.byOwner.hasKey(entry.scope.ownerAgentId):
      bridge.byOwner[entry.scope.ownerAgentId] = bridge.byOwner[entry.scope.ownerAgentId].filterIt(it != id)
    if bridge.byTopic.hasKey(entry.topic):
      bridge.byTopic[entry.topic] = bridge.byTopic[entry.topic].filterIt(it != id)

proc toJson*(bridge: MemoryBridge; readerId: string; readerRights: RightsProfile): JsonNode =
  ## Export visible entries as JSON.
  var arr = newJArray()
  for id, entry in bridge.entries:
    if bridge.canRead(id, readerId, readerRights):
      var obj = newJObject()
      obj["id"] = %entry.id
      obj["timestamp"] = %($entry.timestamp)
      obj["topic"] = %entry.topic
      obj["content"] = %entry.content
      obj["owner"] = %entry.scope.ownerAgentId
      arr.add(obj)
  arr

proc savePersistent*(bridge: MemoryBridge) =
  ## Write mtPersistent entries to disk.
  if bridge.persistentPath.len == 0:
    return
  var persistentEntries: seq[tuple[id, content: string, topic: string, owner: string, ts: Time]]
  for id, entry in bridge.entries:
    if entry.scope.tier == mtPersistent:
      persistentEntries.add((id: id, content: entry.content, topic: entry.topic,
                             owner: entry.scope.ownerAgentId, ts: entry.timestamp))
  var arr = newJArray()
  for e in persistentEntries:
    arr.add(%*{
      "id": e.id, "content": e.content, "topic": e.topic,
      "owner": e.owner, "timestamp": e.ts.toUnix
    })
  try:
    writeFile(bridge.persistentPath, pretty(arr))
  except CatchableError:
    return

proc loadPersistent*(bridge: MemoryBridge) =
  ## Restore mtPersistent entries from disk.
  if bridge.persistentPath.len == 0 or not fileExists(bridge.persistentPath):
    return
  try:
    let data = parseJson(readFile(bridge.persistentPath))
    for entry in data:
      let id = entry{"id"}.getStr
      let content = entry{"content"}.getStr
      let topic = entry{"topic"}.getStr("general")
      let owner = entry{"owner"}.getStr("system")
      let ts = entry{"timestamp"}.getInt.fromUnix
      bridge.entries[id] = MemoryEntry(
        id: id,
        timestamp: ts,
        scope: MemoryScope(
          ownerAgentId: owner,
          sharedWith: initHashSet[string](),
          tier: mtPersistent,
          acl: defaultWorkerRights()
        ),
        topic: topic,
        content: content
      )
      if not bridge.byOwner.hasKey(owner):
        bridge.byOwner[owner] = @[]
      bridge.byOwner[owner].add(id)
      if not bridge.byTopic.hasKey(topic):
        bridge.byTopic[topic] = @[]
      bridge.byTopic[topic].add(id)
  except CatchableError:
    return
