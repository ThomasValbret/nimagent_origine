## COMPATIBILITY SHIM: core/engine → agent
## This file re-exports the unified Agent from src/agent.nim
## so that existing cognitive_harness/swarm code (which imports ../core/engine) continues to work.
## DO NOT add new code here — use src/agent.nim instead.

import ../agent
export agent