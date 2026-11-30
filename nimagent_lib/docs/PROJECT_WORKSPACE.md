# Project Workspace

The `ProjectWorkspace` is a foundational boundary in `nimagent_lib`. It encapsulates all interactions between the agent and the file system.

## The Zero-Trust Boundary
Agents do not receive raw paths to read from or write to. All access is mediated by the `ProjectWorkspacePolicy`.

## Read-Only by Default
When a workspace is initialized, it is inherently read-only.
- The agent can request `ContextViews` of specific files or directories.
- Searching (RAG) within the workspace is allowed, but **RAG is a hint, not evidence**. An agent must explicitly request a `ContextView` of the source file to verify retrieved content.

## Patch Proposals
To modify a file, the agent must generate a `PatchProposal`. The SDK then creates an isolated `PatchSandbox` to apply the patch, run validation tests, and formulate a `PromotionPlan`. Only after passing the `ApprovalCheckpoint` and `FinalPromotionGate` are the changes merged back into the live workspace.
