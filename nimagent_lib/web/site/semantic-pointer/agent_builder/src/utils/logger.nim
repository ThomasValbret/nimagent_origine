## COMPATIBILITY SHIM: utils/logger → runtime/trace
## Re-exports the unified tracing/logging module.
## DO NOT add new code here — use src/runtime/trace.nim instead.

import ../runtime/trace
export trace