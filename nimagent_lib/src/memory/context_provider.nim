type
  MemoryFact* = object
    label*: string
    category*: string
    content*: string
    score*: float

  MemoryContextProvider* = ref object of RootObj

method retrieveFacts*(provider: MemoryContextProvider, query: string, topK: int = 3): seq[MemoryFact] {.base.} =
  ## Base method for retrieving facts from memory.
  return @[]
