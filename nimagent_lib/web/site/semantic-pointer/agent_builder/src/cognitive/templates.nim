## Task Decomposition Templates
## Pre-defined step sequences for common objectives.
## Users can register custom templates at runtime.

import std/[sequtils, strutils, json]

type
  TaskStepTemplate* = object
    description*: string
    dependsOn*: seq[int]
    roleHint*: string

  TaskTemplate* = object
    name*: string
    patterns*: seq[string]
    steps*: seq[TaskStepTemplate]

proc defaultTemplates*(): seq[TaskTemplate] =
  ## Returns built-in templates for common objectives.
  result = @[
    TaskTemplate(
      name: "build_api",
      patterns: @["build api", "create api", "develop api", "api design"],
      steps: @[
        TaskStepTemplate(description: "Research requirements and existing code", dependsOn: @[], roleHint: "researcher"),
        TaskStepTemplate(description: "Design architecture and endpoints", dependsOn: @[0], roleHint: "architect"),
        TaskStepTemplate(description: "Implement core components", dependsOn: @[1], roleHint: "coder"),
        TaskStepTemplate(description: "Write tests", dependsOn: @[2], roleHint: "tester"),
        TaskStepTemplate(description: "Review and refine", dependsOn: @[3], roleHint: "reviewer"),
        TaskStepTemplate(description: "Integration and validation", dependsOn: @[4], roleHint: "reviewer")
      ]
    ),
    TaskTemplate(
      name: "write_docs",
      patterns: @["write docs", "create documentation", "document code", "readme"],
      steps: @[
        TaskStepTemplate(description: "Identify target audience and scope", dependsOn: @[], roleHint: "researcher"),
        TaskStepTemplate(description: "Outline structure and key sections", dependsOn: @[0], roleHint: "architect"),
        TaskStepTemplate(description: "Draft content for each section", dependsOn: @[1], roleHint: "coder"),
        TaskStepTemplate(description: "Review clarity and accuracy", dependsOn: @[2], roleHint: "reviewer"),
        TaskStepTemplate(description: "Publish or integrate", dependsOn: @[3], roleHint: "librarian")
      ]
    ),
    TaskTemplate(
      name: "code_review",
      patterns: @["review code", "audit code", "code review", "security audit"],
      steps: @[
        TaskStepTemplate(description: "Gather code under review", dependsOn: @[], roleHint: "librarian"),
        TaskStepTemplate(description: "Identify patterns and anomalies", dependsOn: @[0], roleHint: "researcher"),
        TaskStepTemplate(description: "Evaluate against standards", dependsOn: @[1], roleHint: "reviewer"),
        TaskStepTemplate(description: "Write findings report", dependsOn: @[2], roleHint: "reviewer")
      ]
    ),
    TaskTemplate(
      name: "debug_issue",
      patterns: @["debug", "fix bug", "troubleshoot", "investigate crash"],
      steps: @[
        TaskStepTemplate(description: "Reproduce and isolate the issue", dependsOn: @[], roleHint: "debugger"),
        TaskStepTemplate(description: "Analyze logs and traces", dependsOn: @[0], roleHint: "debugger"),
        TaskStepTemplate(description: "Implement fix", dependsOn: @[1], roleHint: "coder"),
        TaskStepTemplate(description: "Validate with tests", dependsOn: @[2], roleHint: "tester"),
        TaskStepTemplate(description: "Document root cause", dependsOn: @[3], roleHint: "librarian")
      ]
    )
  ]

proc scoreTemplateMatch*(objective: string; tmpl: TaskTemplate): int =
  ## Score a single template against an objective.
  ## Exact phrase match = 10 points, individual word match = 1 point.
  let obj = objective.toLowerAscii()
  result = 0
  for p in tmpl.patterns:
    if obj.contains(p): result += 10
    else:
      for word in p.splitWhitespace():
        if obj.contains(word): result += 1

proc matchTemplate*(objective: string; templates: seq[TaskTemplate]): TaskTemplate =
  ## Finds best template by keyword overlap. Returns empty template if no match.
  let obj = objective.toLowerAscii()
  var bestScore = 0
  var best = TaskTemplate(name: "")
  for t in templates:
    let score = scoreTemplateMatch(objective, t)
    if score > bestScore:
      bestScore = score
      best = t
  result = best

proc isEmpty*(t: TaskTemplate): bool = t.name.len == 0