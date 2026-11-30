## Role Prompts
## Compile-time embedded role prompts for swarm subagents.
## These are embedded via staticRead so they travel with the binary.

const
  RoleCoderPrompt* = staticRead("../prompts/roles/coder.md")
  RoleReviewerPrompt* = staticRead("../prompts/roles/reviewer.md")
  RoleArchitectPrompt* = staticRead("../prompts/roles/architect.md")
  RoleTesterPrompt* = staticRead("../prompts/roles/tester.md")
  RoleResearcherPrompt* = staticRead("../prompts/roles/researcher.md")
  RoleDebuggerPrompt* = staticRead("../prompts/roles/debugger.md")
  RoleOptimizerPrompt* = staticRead("../prompts/roles/optimizer.md")
  RoleLibrarianPrompt* = staticRead("../prompts/roles/librarian.md")
  RoleCoordinatorPrompt* = staticRead("../prompts/roles/coordinator.md")
  RoleGatekeeperPrompt* = staticRead("../prompts/roles/gatekeeper.md")

proc getRolePrompt*(role: string): string =
  ## Return the embedded prompt for a given role name.
  ## Falls back to empty string if the role is unknown.
  case role
  of "coder"       : RoleCoderPrompt
  of "reviewer"    : RoleReviewerPrompt
  of "architect"   : RoleArchitectPrompt
  of "tester"      : RoleTesterPrompt
  of "researcher"  : RoleResearcherPrompt
  of "debugger"    : RoleDebuggerPrompt
  of "optimizer"   : RoleOptimizerPrompt
  of "librarian"   : RoleLibrarianPrompt
  of "coordinator" : RoleCoordinatorPrompt
  of "gatekeeper"  : RoleGatekeeperPrompt
  else:
    ""
