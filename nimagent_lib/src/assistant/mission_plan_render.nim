import json, mission_plan

proc renderSafeMissionPlan*(plan: MissionPlan): JsonNode =
  var jsteps = newJArray()
  var completed = 0
  var blocked = 0
  var approval = 0
  for s in plan.steps:
    var jstep = newJObject()
    jstep["id"] = %s.id
    jstep["kind"] = %($s.kind)
    jstep["title"] = %s.title
    jstep["status"] = %($s.status)
    jstep["readOnly"] = %s.readOnly
    jstep["requiresApproval"] = %s.requiresApproval
    var jfA = newJArray()
    for fa in s.forbiddenActions:
      jfA.add(%fa)
    jstep["forbiddenActions"] = jfA
    
    var jtP = newJArray()
    for tp in s.targetPaths:
      jtP.add(%tp)
    jstep["targetPaths"] = jtP
    
    var jcV = newJArray()
    for cv in s.contextViewKinds:
      jcV.add(%cv)
    jstep["contextViewKinds"] = jcV
    
    jstep["suggestedSwarmProfile"] = %s.suggestedSwarmProfile
    jstep["maxFiles"] = %s.maxFiles
    
    jsteps.add(jstep)
    
    if s.status == pssCompleted: completed += 1
    if s.status == pssBlocked: blocked += 1
    if s.requiresApproval: approval += 1

  var res = newJObject()
  res["missionPlanCreated"] = %true
  res["missionPlanId"] = %plan.id
  res["stepCount"] = %plan.steps.len
  res["completedSteps"] = %completed
  res["blockedSteps"] = %blocked
  res["requiresApprovalSteps"] = %approval
  res["steps"] = jsteps

  var jrisks = newJArray()
  for r in plan.risks: jrisks.add(%r)
  res["risks"] = jrisks

  var jmissing = newJArray()
  for m in plan.missingInfo: jmissing.add(%m)
  res["missingInfo"] = jmissing

  var jstop = newJArray()
  for sc in plan.stopConditions: jstop.add(%sc)
  res["stopConditions"] = jstop

  var jwarn = newJArray()
  for w in plan.warnings: jwarn.add(%w)
  res["warnings"] = jwarn

  return res

proc renderEmptyMissionPlan*(): JsonNode =
  var res = newJObject()
  res["missionPlanCreated"] = %false
  res["stepCount"] = %0
  res["completedSteps"] = %0
  res["blockedSteps"] = %0
  res["requiresApprovalSteps"] = %0
  res["steps"] = newJArray()
  res["risks"] = newJArray()
  res["missingInfo"] = newJArray()
  res["stopConditions"] = newJArray()
  res["warnings"] = newJArray()
  return res
