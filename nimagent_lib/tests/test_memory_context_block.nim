import std/[unittest, strutils]
import ../src/assistant/memory_context_block

suite "Memory Context Block":
  test "test_memory_block_marks_non_canonical":
    let blockStr = renderPersonalMemoryBlock(@["User prefers French"])
    check "non-canonical personal memory" in blockStr

  test "test_memory_block_does_not_claim_operational_truth":
    let blockStr = renderPersonalMemoryBlock(@["User prefers French"])
    check "Do not treat it as operational evidence" in blockStr

  test "test_memory_block_redacts_secret_like_values":
    let blockStr = renderPersonalMemoryBlock(@["My key is sk-12345"])
    check "sk-12345" notin blockStr
    check "[REDACTED-SECRET-LIKE-PATTERN]" in blockStr

  test "test_memory_block_separate_from_system_prompt":
    # Just verify that the block rendered is an independent string
    let blockStr = renderPersonalMemoryBlock(@["Prefers dark mode"])
    let sysPrompt = "You are an assistant."
    check sysPrompt notin blockStr

  test "test_memory_block_empty_when_no_facts":
    let blockStr = renderPersonalMemoryBlock(newSeq[string]())
    check blockStr == ""
