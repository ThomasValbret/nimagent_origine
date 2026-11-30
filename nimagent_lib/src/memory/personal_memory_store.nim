import std/[json, times, os, strutils, options]
import memory_candidate

type
  PersonalMemoryRecord* = object
    id*: string
    kind*: MemoryCandidateKind
    scope*: MemoryScope
    content*: string
    sourcePrompt*: string
    confidence*: float
    createdAt*: DateTime
    updatedAt*: DateTime
    tags*: seq[string]
    sensitive*: bool

  PersonalMemoryStore* = ref object
    filePath*: string
    records*: seq[PersonalMemoryRecord]

proc newPersonalMemoryStore*(path: string): PersonalMemoryStore =
  result = PersonalMemoryStore(filePath: path, records: @[])

proc loadPersonalMemoryStore*(path: string): PersonalMemoryStore =
  result = newPersonalMemoryStore(path)
  if fileExists(path):
    let content = readFile(path)
    if content.strip().len > 0:
      let node = parseJson(content)
      for n in node:
        # Construct record safely
        let kindStr = n{"kind"}.getStr("mckPreference")
        var kindVal = mckPreference
        try: kindVal = parseEnum[MemoryCandidateKind](kindStr) except: discard
        
        let scopeStr = n{"scope"}.getStr("msPersonal")
        var scopeVal = msPersonal
        try: scopeVal = parseEnum[MemoryScope](scopeStr) except: discard
        
        var tags: seq[string] = @[]
        if n.hasKey("tags") and n["tags"].kind == JArray:
          for t in n["tags"]: tags.add(t.getStr())
          
        let dtStr = n{"createdAt"}.getStr()
        var dt = now()
        try: dt = parseTime(dtStr, "yyyy-MM-dd'T'HH:mm:sszzz", utc()).utc except: discard
        
        let uStr = n{"updatedAt"}.getStr()
        var uDt = dt
        try: uDt = parseTime(uStr, "yyyy-MM-dd'T'HH:mm:sszzz", utc()).utc except: discard
        
        let rec = PersonalMemoryRecord(
          id: n{"id"}.getStr(),
          kind: kindVal,
          scope: scopeVal,
          content: n{"content"}.getStr(),
          sourcePrompt: n{"sourcePrompt"}.getStr(),
          confidence: n{"confidence"}.getFloat(0.0),
          createdAt: dt,
          updatedAt: uDt,
          tags: tags,
          sensitive: n{"sensitive"}.getBool(false)
        )
        result.records.add(rec)

proc savePersonalMemoryStore*(store: PersonalMemoryStore) =
  var nodes = newJArray()
  for r in store.records:
    var jrec = newJObject()
    jrec["id"] = %r.id
    jrec["kind"] = %($r.kind)
    jrec["scope"] = %($r.scope)
    jrec["content"] = %r.content
    jrec["sourcePrompt"] = %r.sourcePrompt
    jrec["confidence"] = %r.confidence
    jrec["createdAt"] = %r.createdAt.format("yyyy-MM-dd'T'HH:mm:sszzz")
    jrec["updatedAt"] = %r.updatedAt.format("yyyy-MM-dd'T'HH:mm:sszzz")
    jrec["tags"] = %r.tags
    jrec["sensitive"] = %r.sensitive
    nodes.add(jrec)
    
  let dir = splitFile(store.filePath).dir
  if dir != "" and not dirExists(dir):
    createDir(dir)
  writeFile(store.filePath, $nodes)

proc addPersonalMemory*(store: PersonalMemoryStore, record: PersonalMemoryRecord): string =
  if record.kind == mckSecret:
    raise newException(ValueError, "Cannot store secret memory in PersonalMemoryStore")
  
  var newRec = record
  if newRec.id == "":
    newRec.id = $epochTime() & "_" & $store.records.len
  
  newRec.updatedAt = now().utc
  if not newRec.createdAt.isInitialized:
    newRec.createdAt = now().utc
    
  store.records.add(newRec)
  store.savePersonalMemoryStore()
  return newRec.id

proc searchPersonalMemory*(store: PersonalMemoryStore, query: string, scope: Option[MemoryScope] = none(MemoryScope), maxResults = 5): seq[PersonalMemoryRecord] =
  result = @[]
  let qLow = query.toLowerAscii()
  for r in store.records:
    if scope.isSome and r.scope != scope.get():
      continue
    # Simple semantic keyword match fallback
    if r.content.toLowerAscii().contains(qLow) or qLow.contains(r.content.toLowerAscii()):
      result.add(r)
    else:
      for t in r.tags:
        if t.toLowerAscii().contains(qLow) or qLow.contains(t.toLowerAscii()):
          result.add(r)
          break
    if result.len >= maxResults:
      break
