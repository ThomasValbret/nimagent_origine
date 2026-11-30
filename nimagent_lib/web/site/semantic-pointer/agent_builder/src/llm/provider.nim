## COMPATIBILITY SHIM: llm/provider → providers/base
## Re-exports LLMProvider for backward compatibility.
## DO NOT add new code here — use src/providers/base.nim instead.

import ../providers/base
export base