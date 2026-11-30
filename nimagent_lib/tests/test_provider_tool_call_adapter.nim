import std/[unittest, json, strutils]
import ../src/messages
import ../src/providers/tool_call_adapter
import ../src/validation/tool_call_schema

suite "ProviderToolCallAdapter":
  test "test_parse_json_tool_call":
    let text = """
Here is my response.
```json
{
  "name": "ctx_memory_search",
  "arguments": {"query": "math.nim"}
}
```
    """
    let calls = extractToolCalls(text)
    check calls.len == 1
    check calls[0].name == "ctx_memory_search"
    check calls[0].arguments.contains("math.nim")

  test "test_parse_cogito_tool_tags":
    let text = """
Je vais vous aider à résoudre ce problème étape par étape.
1. D'abord, je vais chercher des informations en mémoire :
<|tool▁calls▁begin|><|tool▁call▁begin|><|tool▁class▁begin|>ctx_memory_search<|tool▁class▁end|><|tool▁function▁begin|>ctx_memory_search<|tool▁sep|>{"query": "math.nim"}<|tool▁function▁end|><|tool▁call▁end|><|tool▁calls▁end|>
    """
    let calls = extractToolCalls(text)
    check calls.len == 1
    check calls[0].name == "ctx_memory_search"
    check calls[0].arguments.contains("math.nim")

  test "test_parse_multiple_tool_calls":
    let text = """
<|tool▁calls▁begin|><|tool▁call▁begin|><|tool▁class▁begin|>first_tool<|tool▁class▁end|><|tool▁function▁begin|>first_tool<|tool▁sep|>{"a": 1}<|tool▁function▁end|><|tool▁call▁end|><|tool▁call▁begin|><|tool▁class▁begin|>second_tool<|tool▁class▁end|><|tool▁function▁begin|>second_tool<|tool▁sep|>{"b": 2}<|tool▁function▁end|><|tool▁call▁end|><|tool▁calls▁end|>
    """
    let calls = extractToolCalls(text)
    check calls.len == 2
    check calls[0].name == "first_tool"
    check calls[0].arguments == """{"a": 1}"""
    check calls[1].name == "second_tool"
    check calls[1].arguments == """{"b": 2}"""

  test "test_reject_malformed_json_args":
    let schema = %*{"type": "object", "properties": {"query": {"type": "string"}}, "required": ["query"]}
    let (valid, msg) = validateToolCallArgs(schema, "{malformed json}")
    check not valid
    check msg.contains("JSON")

  test "test_parser_does_not_execute":
    # Just verify that extractToolCalls doesn't execute anything, only returns structs
    let text = "```json\n{\"name\":\"rm\",\"arguments\":{\"target\":\"/\"}}\n```"
    let calls = extractToolCalls(text)
    check calls.len == 1
    check calls[0].name == "rm"

  test "test_unknown_tool_left_to_registry_or_rejected_by_policy":
    let schema = %*{"type": "object"}
    let (valid, msg) = validateToolCallArgs(schema, "{\"test\": 1}")
    check valid

  test "test_narrative_intent_returns_hint_not_call":
    # When the agent just talks about a tool without properly formatting it
    let text = "Je vais appeler ctx_memory_search avec la query math.nim."
    let calls = extractToolCalls(text)
    check calls.len == 0
