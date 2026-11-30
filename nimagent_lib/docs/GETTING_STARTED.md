# Getting Started

Welcome to `nimagent_lib`! This guide will help you set up your first strictly-bounded, memory-aware agent.

## Installation

Ensure you have Nim installed (v2.0+). 

Clone the repository and install dependencies:

```bash
git clone https://github.com/Tr1umV1RAT/nimagent_lib.git
cd nimagent_lib
nimble install -y

```

## First Steps

All examples are now migrated to use the stable public API facade (`import nimagent`). Start by exploring `examples/`:

```bash
nim c -r examples/ex01_chat_basic.nim
```

### Writing Your First Assistant

Create a file `my_assistant.nim`:

```nim
import std/[asyncdispatch]
import nimagent

proc main() {.async.} =
  let assistant = newAssistant(AssistantOptions(
    sessionId: "my_session",
    workspaceRoot: "./",
    providerName: "mock",
    modelName: "mock-model",
    memoryEnabled: false
  ))
  
  let resp = await assistant.chat("De quoi parle ce workspace ?")
  echo "Assistant: ", resp.output
  
  assistant.close()

waitFor main()
```

Compile and run:
```bash
nim c -r my_assistant.nim
```

## Next Steps
- Read the [Public API Guide](PUBLIC_API.md) for a complete list of procedures and contracts.
- Read the [Safety Model](SAFETY_MODEL.md) before executing tasks on real workspaces.
- Check the [Examples Directory](EXAMPLES.md) to understand the different features.
- If you are migrating from an older codebase using internal modules, check the [Migration Guide](MIGRATING_FROM_INTERNAL_API.md).
- See the [User Guide](USER_GUIDE.md) for deeper integration.
