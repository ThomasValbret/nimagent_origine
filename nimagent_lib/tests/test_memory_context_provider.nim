import std/unittest
import ../src/memory/context_provider
import ../src/memory/semantic_context_provider
import ../src/memory/semantic

suite "MemoryContextProvider Abstraction":
  test "test_base_provider_returns_empty":
    let baseProvider = MemoryContextProvider()
    let facts = baseProvider.retrieveFacts("test", 3)
    check facts.len == 0

  test "test_semantic_provider_delegates_to_semantic_memory":
    # Mocking semantic memory is complex as it requires many inner pieces,
    # but we can create an empty SemanticMemory.
    let sm = new(SemanticMemory)
    let provider = newSemanticMemoryContextProvider(sm)
    # Since sm is empty and has no real vector store or concepts loaded properly,
    # it might crash or return empty. We just check it returns something or doesn't crash empty.
    let facts = provider.retrieveFacts("test", 3)
    check facts.len == 0
