## COMPATIBILITY SHIM: utils/error_handling → runtime/errors
## Re-exports the unified error handling module.
## DO NOT add new code here — use src/runtime/errors.nim instead.

import ../runtime/errors
export errors

import ../providers/base
import ../memory/vector