## Role Prompts
## Compile-time embedded role prompts for swarm subagents.
## These are embedded via staticRead so they travel with the binary.

const
  RoleCoderPrompt* = staticRead("roles/coder.md")
  RoleReviewerPrompt* = staticRead("roles/reviewer.md")
  RoleArchitectPrompt* = staticRead("roles/architect.md")
  RoleTesterPrompt* = staticRead("roles/tester.md")
  RoleResearcherPrompt* = staticRead("roles/researcher.md")
  RoleDebuggerPrompt* = staticRead("roles/debugger.md")
  RoleOptimizerPrompt* = staticRead("roles/optimizer.md")
  RoleLibrarianPrompt* = staticRead("roles/librarian.md")
  RoleCoordinatorPrompt* = staticRead("roles/coordinator.md")
  RoleGatekeeperPrompt* = staticRead("roles/gatekeeper.md")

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
