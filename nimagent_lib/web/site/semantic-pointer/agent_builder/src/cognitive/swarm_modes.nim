## Swarm Modes & Shared Types
## Defines the operating modes for swarm-enabled agents and membership contracts.
## This module is intentionally lightweight to avoid circular imports.

import ../swarm/rights
import std/[times, tables]

type
  SwarmMode* = enum
    smDisabled          # No swarm capability (default)
    smOrchestrator      # Agent IS the swarm controller (owns orchestrator)
    smTeamLeader        # Agent leads a predefined team pattern
    smMember            # Agent belongs to an external swarm
    smMultiMember       # Agent belongs to multiple swarms partially
    smDistributed       # Real distributed mode (networked nodes, equality)
    smSimulated         # Local simulation — all agents in one process (default for subAg)

  TeamWorkflow* = enum
    twSequential        # Roles execute one after another (pipeline)
    twParallel          # Roles execute simultaneously (async gather)
    twAdaptive          # Dynamic fork/join based on intermediate results
    twDebate            # Multiple agents debate then synthesize (brainstorm mode)
    twReview            # Primary agent + reviewer agent (coder + reviewer)

  SwarmMembership* = object
    swarmId*: string
    role*: string
    rights*: RightsProfile
    isActive*: bool
    joinDate*: Time
    capabilities*: seq[string]    # What this agent contributes to the swarm

  SwarmCapabilities* = object
    canOrchestrate*: bool
    canSpawnAgents*: bool
    canInvokeTeams*: bool
    canJoinSwarms*: bool
    canBridgeSwarms*: bool       # Act as liaison between two swarms
    maxConcurrentTeams*: int
    defaultWorkflow*: TeamWorkflow
