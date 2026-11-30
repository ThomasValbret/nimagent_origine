# nimagent_lib

**nimagent_lib is a Nim framework for building local, memory-aware, safety-gated assistants and bounded agents.**

It focuses on explicit control, project-bounded context, auditable mission loops, provider qualification, and safe local automation.

## 1. What is nimagent_lib?
It is a strictly bounded, highly observable agent SDK built in Nim. It gives developers the primitives to build AI assistants that operate within predefined workspaces, leverage local or cloud LLMs, and follow a strict, read-only by default, gated-promotion philosophy.

## 2. What it is not
To set expectations and prevent misuse, **nimagent_lib is:**
- **Not a malware framework:** It is designed for transparent, developer-assisted operations, not stealth or unauthorized access.
- **Not an auto-promotion coding agent:** It does not autonomously commit or deploy code. All modifications require explicit promotion gates.
- **Not a C2 (Command and Control) framework:** It does not manage remote fleets of unauthorized nodes.
- **Not a fully autonomous unsupervised agent:** It operates in a strict MissionLoop bounded by `maxSteps`, heavily gated by human oversight.
- **Not production-stable yet:** The APIs and architectures are evolving. Do not deploy in mission-critical environments.

## 3. Current Maturity Status (Version 0.1.0-beta.1)
- **Core runtime:** BETA / RC
- **Assistant layer:** BETA / RC
- **Background jobs:** BETA
- **Project debug dry-run:** Experimental but heavily tested
- **Final promotion:** Guarded, not default
- **CTF/Arena:** Roadmap, not implemented yet

## 4. Quickstart
The stable public API facade allows constructing and running an assistant in just a few lines:

```nim
import std/[asyncdispatch]
import nimagent

let options = AssistantOptions(
  sessionId: "quickstart_session",
  workspaceRoot: "./",
  providerName: "mock",
  modelName: "mock-model",
  memoryEnabled: false
)

let assistant = newAssistant(options)
let response = waitFor assistant.chat("Hello!")
echo response.output
assistant.close()
```

For a step-by-step introduction, read the [Getting Started Guide](docs/GETTING_STARTED.md).

## 5. Core Concepts
nimagent_lib is built on a modular architecture separating cognitive orchestration from workspace access. Learn more in the [Architecture Overview](docs/ARCHITECTURE.md).

## 6. Safety Model
Security and predictability are first-class citizens. Everything is read-only by default. See our strict [Safety Model](docs/SAFETY_MODEL.md) for details on `ApprovalCheckpoint`, `FinalPromotionGate`, and more.

## 7. Local Providers
We heavily support local inference (LMStudio, Ollama, Llama.cpp) alongside cloud providers. See [Providers](docs/PROVIDERS.md).

## 8. Project Workspace
Agents are bounded to a `ProjectWorkspace`. See [Project Workspace](docs/PROJECT_WORKSPACE.md) to understand isolation.

## 9. Memory
nimagent_lib implements semantic, episodic, and working memory. Read the [API Overview](docs/API_OVERVIEW.md) for details.

## 10. MissionLoop
The agent's execution is defined by an auditable, bounded `MissionLoop`. 

## 11. Background Jobs
Agents can run [Background Jobs](docs/BACKGROUND_JOBS.md) that are strictly read-only and bounded.

## 12. Examples
See the [Examples Catalog](docs/EXAMPLES.md) to explore reference implementations.

## 13. Roadmap
Check our [Roadmap](docs/ROADMAP.md) for upcoming features, including the CTF/Arena environment.

## 14. License
This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

