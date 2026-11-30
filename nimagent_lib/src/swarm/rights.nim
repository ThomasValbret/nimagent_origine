## Rights and Privileges System
## Fine-grained ACL for subagents: what they can invoke, access, and modify.

import std/[strutils]

type
  Permission* = enum
    pRead       # Read files, memory, state
    pWrite      # Write/modify files, memory
    pExec       # Execute tools
    pDelegate   # Spawn other subagents
    pNetwork    # Make HTTP requests
    pFileSystem # Access local filesystem
    pMemoryAll  # Access all memory (not just own)
    pPrivileged # Override restrictions

  RoleTier* = enum
    TierWorker,      # Single-task, limited tools, no delegation
    TierSpecialist,  # Domain expert, broader tool access
    TierLead,        # Can coordinate 2-3 workers
    TierOrchestrator # Full swarm control

  RightsProfile* = object
    name*: string
    tier*: RoleTier
    allowedTools*: seq[string]    # Empty = all allowed (if privileged)
    deniedTools*: seq[string]       # Explicit blacklist
    allowedPaths*: seq[string]      # Glob patterns like "src/tools/*"
    deniedPaths*: seq[string]      # Cannot touch these
    maxConcurrentTasks*: int
    canDelegateTo*: seq[string]    # Which roles this agent can spawn
    permissions*: set[Permission]

proc defaultWorkerRights*(): RightsProfile =
  RightsProfile(
    tier: TierWorker,
    maxConcurrentTasks: 1,
    permissions: {pRead, pExec},
    allowedTools: @[],
    deniedTools: @["delegate", "orchestrate"],
    allowedPaths: @["src/*", "tests/*"],
    deniedPaths: @["docs/", "config/", ".env", "credentials"],
    canDelegateTo: @[]
  )

proc defaultSpecialistRights*(): RightsProfile =
  RightsProfile(
    tier: TierSpecialist,
    maxConcurrentTasks: 3,
    permissions: {pRead, pWrite, pExec, pNetwork, pFileSystem},
    allowedTools: @[],
    deniedTools: @["orchestrate"],
    allowedPaths: @["*"],
    deniedPaths: @["credentials", "secrets*"],
    canDelegateTo: @["reviewer", "tester"]
  )

proc defaultOrchestratorRights*(): RightsProfile =
  RightsProfile(
    tier: TierOrchestrator,
    maxConcurrentTasks: 50,
    permissions: {pRead, pWrite, pExec, pNetwork, pFileSystem, pMemoryAll, pPrivileged, pDelegate},
    allowedTools: @[],
    deniedTools: @[],
    allowedPaths: @["*"],
    deniedPaths: @[],
    canDelegateTo: @["architect", "coder", "reviewer", "tester",
                     "security", "optimizer", "researcher",
                     "librarian", "debugger", "orchestrator"]
  )

proc canUseTool*(rights: RightsProfile; toolName: string): bool =
  ## Check if a subagent is allowed to use a given tool.
  if pExec notin rights.permissions:
    return false
  if toolName in rights.deniedTools:
    return false
  if rights.allowedTools.len == 0 or pPrivileged in rights.permissions:
    return true
  return toolName in rights.allowedTools

proc canAccessPath*(rights: RightsProfile; path: string): bool =
  ## Check filesystem access.
  if pFileSystem notin rights.permissions:
    return false
  for denied in rights.deniedPaths:
    if path.contains(denied):
      return false
  if rights.allowedPaths.len == 0 or pPrivileged in rights.permissions:
    return true
  for allowed in rights.allowedPaths:
    # Very naive glob check
    if allowed == "*" or path.startsWith(allowed.replace("*", "")):
      return true
  return false

proc canDelegateTo*(rights: RightsProfile; targetRole: string): bool =
  if pDelegate notin rights.permissions:
    return false
  return targetRole in rights.canDelegateTo or pPrivileged in rights.permissions

proc canReadAllMemory*(rights: RightsProfile): bool =
  pMemoryAll in rights.permissions or pPrivileged in rights.permissions

proc makeCoderRights*(): RightsProfile =
  result = defaultSpecialistRights()
  result.name = "coder"
  result.allowedTools = @["readFile", "writeFile", "editFile", "searchCode",
                          "compileCheck", "calculator", "workspace"]

proc makeReviewerRights*(): RightsProfile =
  result = defaultSpecialistRights()
  result.name = "reviewer"
  result.permissions = {pRead, pExec, pNetwork, pFileSystem}
  result.allowedTools = @["readFile", "searchCode", "searchWeb", "fetchWebPage",
                          "calculator", "workspace"]
  result.canDelegateTo = @[]

proc makeArchitectRights*(): RightsProfile =
  result = defaultSpecialistRights()
  result.name = "architect"
  result.allowedTools = @["readFile", "searchCode", "searchWeb", "workspace",
                          "calculator"]

proc makeTesterRights*(): RightsProfile =
  result = defaultWorkerRights()
  result.name = "tester"
  result.permissions = {pRead, pExec, pFileSystem}
  result.allowedTools = @["readFile", "compileCheck", "runTests", "workspace"]

proc makeSecurityRights*(): RightsProfile =
  result = defaultSpecialistRights()
  result.name = "security"
  result.permissions = {pRead, pExec, pNetwork, pFileSystem}
  result.allowedTools = @["readFile", "searchCode", "searchWeb", "workspace"]

proc makeOptimizerRights*(): RightsProfile =
  result = defaultSpecialistRights()
  result.name = "optimizer"
  result.allowedTools = @["readFile", "compileCheck", "runTests", "searchCode",
                          "calculator", "workspace", "profile"]

proc makeResearcherRights*(): RightsProfile =
  result = defaultSpecialistRights()
  result.name = "researcher"
  result.permissions = {pRead, pNetwork, pExec}
  result.allowedTools = @["searchWeb", "fetchWebPage", "calculator", "workspace"]
  result.allowedPaths = @[]

proc makeLibrarianRights*(): RightsProfile =
  result = defaultWorkerRights()
  result.name = "librarian"
  result.permissions = {pRead, pNetwork, pFileSystem, pExec}
  result.allowedTools = @["searchWeb", "fetchWebPage", "readFile",
                          "workspace", "calculator"]

proc makeDebuggerRights*(): RightsProfile =
  result = defaultSpecialistRights()
  result.name = "debugger"
  result.allowedTools = @["readFile", "compileCheck", "runTests", "workspace",
                          "searchCode", "calculator"]
