# User Guide

Welcome to the `nimagent_lib` User Guide. 

## Initialization
Creating an assistant requires explicit instantiation of a `ProjectWorkspace`, a `Provider` (LLM), and a `Memory` backend.

```nim
import nimagent_lib

let workspace = initProjectWorkspace("/path/to/project", readOnly = true)
let provider = initLMStudioProvider("http://localhost:1234/v1")
let assistant = initAssistant(workspace, provider)

waitFor assistant.runMission("Analyze the project architecture")
```

## Configuring Safety
By default, the SDK operates with `ApprovalCheckpoint` enabled for any mutation attempt. To perform a dry-run without applying changes, you can use the debug sandbox mode.

Read the [Safety Model](SAFETY_MODEL.md) carefully to understand how to handle patches and proposals.
