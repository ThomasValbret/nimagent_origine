## COMPATIBILITY SHIM: core/types → messages
## This file re-exports the unified Message types from src/messages.nim
## so that existing harness code (which imports ../core/types) continues to work.
## DO NOT add new code here — use src/messages.nim instead.

import ../messages
export messages