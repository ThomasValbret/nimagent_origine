import ./semantic
import ./context_provider

type
  SemanticMemoryContextProvider* = ref object of MemoryContextProvider
    memory*: SemanticMemory

proc newSemanticMemoryContextProvider*(memory: SemanticMemory): SemanticMemoryContextProvider =
  return SemanticMemoryContextProvider(memory: memory)

method retrieveFacts*(provider: SemanticMemoryContextProvider, query: string, topK: int = 3): seq[MemoryFact] =
  result = @[]
  if provider.memory == nil: return
  let res = provider.memory.retrieveBySimilarity(query, topK)
  for (c, score) in res:
    result.add(MemoryFact(
      label: c.label,
      category: c.category,
      content: c.definition,
      score: score
    ))
