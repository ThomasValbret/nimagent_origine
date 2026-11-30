# nimagent_lib Examples

This directory contains standalone, user-friendly examples demonstrating the core capabilities of `nimagent_lib`. They are numbered by increasing complexity.

## Examples Overview

| Example | Difficulty | Requires LLM | Requires project | Mutates files | Shows |
|---------|------------|--------------|------------------|---------------|-------|
| `ex01_chat_basic.nim` | Easy | Optional/mock | No | No | Assistant turn |
| `ex02_personal_memory.nim` | Easy | Optional/mock | No | Memory only | Memory gate |
| `ex03_project_attach_readonly.nim` | Easy | No | Yes | No | Project policy |
| `ex04_project_rag_search.nim` | Medium | Optional embeddings | Yes | No | RAG hint |
| `ex05_architecture_report.nim` | Medium | Yes/mock | Yes | No | Read-only report |
| `ex06_debug_dryrun_sandbox.nim` | Advanced | Yes/mock | Yes | Sandbox only | Patch safety |
| `ex07_mission_loop_safe_steps.nim` | Advanced | Yes/mock | Optional | No | Bounded autonomy |
| `ex08_background_jobs.nim` | Medium | Optional | Optional | No | Safe jobs |
| `ex09_provider_benchmark.nim` | Advanced | Provider | No | No | Model capability |

## How to run

Navigate to the root of the repository and run:
```bash
nim c -r examples/ex01_chat_basic.nim
```


