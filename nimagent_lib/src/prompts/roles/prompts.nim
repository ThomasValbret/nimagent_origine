## Centralized role prompt lookup
## Imported by orchestrator.nim to resolve role -> prompt mapping.

import ./architect
import ./coder
import ./reviewer
import ./tester
import ./security
import ./optimizer
import ./researcher
import ./librarian
import ./debugger
import ./orchestrator_role as orc

export makeArchitectPrompt
export makeCoderPrompt
export makeReviewerPrompt
export makeTesterPrompt
export makeSecurityPrompt
export makeOptimizerPrompt
export makeResearcherPrompt
export makeLibrarianPrompt
export makeDebuggerPrompt
export makeOrchestratorPrompt

proc getRoleSystemPrompt*(role: string): string =
  ## Return the specialized system prompt for a given role.
  case role
  of "architect": return makeArchitectPrompt()
  of "coder": return makeCoderPrompt()
  of "reviewer": return makeReviewerPrompt()
  of "tester": return makeTesterPrompt()
  of "security": return makeSecurityPrompt()
  of "optimizer": return makeOptimizerPrompt()
  of "researcher": return makeResearcherPrompt()
  of "librarian": return makeLibrarianPrompt()
  of "debugger": return makeDebuggerPrompt()
  of "orchestrator": return makeOrchestratorPrompt()
  else:
    return "You are a general-purpose subagent. Follow instructions carefully."
