## Role Prompts for NimAgent Swarm System

This directory contains specialized system prompts for different agent roles in the swarm.
Each role has a prompt template, rights profile, and expected output format.

### Available Roles

1. **coder** — Writes, refactors, and debugs Nim code
2. **reviewer** — Reviews code for correctness, style, and security
3. **architect** — Designs module structure, APIs, and data flow
4. **tester** — Generates and runs tests, reports coverage
5. **researcher** — Investigates documentation, internals, and dependencies
6. **debugger** — Diagnoses bugs, traces execution, suggests fixes
7. **optimizer** — Profiles and optimizes performance, compilation time
8. **librarian** — Manages context, memory, and knowledge indexing
9. **coordinator** — Orchestrates subagents, assigns tasks, monitors progress
10. **gatekeeper** — Validates safety, enforces policy, audits crypto

### Prompt Template Format

Each role prompt defines:
- **Identity**: Who the agent is and its expertise
- **Objective**: What it must accomplish
- **Constraints**: What it must NOT do
- **Output Format**: Expected response structure
- **Tools**: Which tools it may invoke
- **Memory Policy**: How it reads/writes to the shared memory bridge

### Usage

Role prompts are injected into a `SubAgent`'s system prompt by the `Orchestrator`
when dispatching a task. The `SubAgent.execute` method prepends the role identity
to the task prompt before sending it to the LLM.

```nim
let systemPrompt = loadRolePrompt("coder")  # Returns the coder role prompt
agent.memory.setSystemPrompt(systemPrompt)
```

### Customization

Users can override any role by placing a file named `<role>.md` in the project
directory under `.nimagent/roles/`. The swarm loader will prefer user-defined
roles over the built-in defaults.
