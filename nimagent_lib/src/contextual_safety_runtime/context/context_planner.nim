import std/[tables, strutils]
import ../core/context_types
import ../router/intent_router

type
  PlanStepKind* = enum
    psToolCall,
    psAddWarning,
    psStop

  PlanStep* = object
    kind*: PlanStepKind
    toolName*: string
    args*: Table[string, string]
    required*: bool
    reason*: string

  ContextPlan* = object
    task*: string
    profile*: TaskProfile
    steps*: seq[PlanStep]
    warnings*: seq[string]

proc planContext*(task: string, profile: TaskProfile, root = "."): ContextPlan =
  var plan = ContextPlan(
    task: task,
    profile: profile,
    steps: @[],
    warnings: @[]
  )

  # Always list project to orient the agent, except in specific cases (like translation if we want to be strict, but let's do it generally)
  if profile.primaryKind != tkTranslation:
    plan.steps.add(PlanStep(
      kind: psToolCall,
      toolName: "list_project",
      args: {"root": root}.toTable(),
      required: true,
      reason: "Initial project orientation"
    ))

  case profile.primaryKind:
  of tkCode, tkDebug:
    plan.steps.add(PlanStep(
      kind: psToolCall,
      toolName: "read_diff",
      args: initTable[string, string](),
      required: false,
      reason: "Check current modifications"
    ))
    plan.steps.add(PlanStep(
      kind: psToolCall,
      toolName: "grep_errors",
      args: {"path": root}.toTable(),
      required: false,
      reason: "Look for error patterns"
    ))
    
  of tkArchitecture:
    # MVP strategy: just list_project, a more advanced planner would extract central modules
    plan.warnings.add("Architecture planning requires specific module paths to read symbols.")
    
  of tkDocs:
    # Naive extraction, ideally we parse the prompt for file names
    if "readme" in task.toLowerAscii():
      plan.steps.add(PlanStep(
        kind: psToolCall,
        toolName: "read_raw",
        args: {"path": "README.md"}.toTable(),
        required: false,
        reason: "Read README documentation"
      ))
      
  of tkLogs:
    plan.steps.add(PlanStep(
      kind: psToolCall,
      toolName: "grep_errors",
      args: {"path": root}.toTable(),
      required: false,
      reason: "Look for error patterns in logs"
    ))
    
  of tkTranslation:
    plan.warnings.add("Translation requires specific file paths to translate.")
    
  of tkUnknown:
    plan.warnings.add("Task intent unknown. Applying conservative planning.")
    
  else:
    discard

  if cvLLMSummary in profile.forbiddenViews:
    plan.warnings.add("LLM summaries are forbidden for this task.")

  return plan
