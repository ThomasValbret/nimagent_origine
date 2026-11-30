##
## Test EXP-002 : Mémoire prospective active
## ==========================================

import std/[math, times, json, random]
import m6_prospective_lab

randomize(epochTime().int)
let t0 = epochTime()

# ─────────────────────────────────────────────────────────────────────────────
# Setup : deux goals prospectifs
# ─────────────────────────────────────────────────────────────────────────────

var mem = initProspectiveMemory()
mem.addGoal(ProspectiveGoal(
  description: "Envoyer rapport",
  triggerCondition: "rédiger AND réviser AND envoyer",
  priority: 0.8,
  deadline: t0 + 10.0
))
mem.addGoal(ProspectiveGoal(
  description: "Planifier réunion",
  triggerCondition: "vérifier dispo THEN envoyer invit",
  priority: 0.2,
  deadline: t0 + 60.0
))

# ─────────────────────────────────────────────────────────────────────────────
# T1 : Deadline pressure
# ─────────────────────────────────────────────────────────────────────────────

echo "=== Théorie T1 : Deadline pressure ==="
var gUrgent = mem.goals[0]
var gDistant = mem.goals[1]

let g0_u = computeTemporalGradient(gUrgent, t0)
let g5_u = computeTemporalGradient(gUrgent, t0 + 5.0)

let g0_d = computeTemporalGradient(gDistant, t0)
let g5_d = computeTemporalGradient(gDistant, t0 + 5.0)

echo "Urgent  (T+0 T+5): ", g0_u, " ", g5_u
echo "Distant (T+0 T+5): ", g0_d, " ", g5_d

let steepUrgent = abs(g5_u - g0_u)
let steepDistant = abs(g5_d - g0_d)
echo "Pente urgente : ", steepUrgent, " | Pente distante : ", steepDistant
if steepUrgent > steepDistant * 1.5:
  echo "  [PASS] T1 : Gradient urgent > 1.5× distante"
else:
  echo "  [FAIL] T1 : Pas assez de différence de pente"

# ─────────────────────────────────────────────────────────────────────────────
# T2 : Backward chaining
# ─────────────────────────────────────────────────────────────────────────────

echo ""
echo "=== Théorie T2 : Backward chaining ==="
let subGoals = backwardChain(gUrgent)
echo "Sous-goals générés : ", subGoals.len
for i, sg in subGoals:
  echo "  [", i, "] ", sg.description, " | cond=", sg.triggerCondition, " | prio=", sg.priority, " | dl=", sg.deadline - t0
if subGoals.len >= 2 and subGoals.len <= 3:
  echo "  [PASS] T2 : 2-3 sous-goals générés"
else:
  echo "  [FAIL] T2 : Nombre de sous-goals hors plage (2-3)"

# ─────────────────────────────────────────────────────────────────────────────
# T3 : Effort budget allocation
# ─────────────────────────────────────────────────────────────────────────────

echo ""
echo "=== Théorie T3 : Effort budget allocation ==="
let allocations = allocateBudget(100.0, mem.goals)
echo "Allocations : ", allocations
echo "Ratio prio 0.8 / prio 0.2 = ", allocations[0], " / ", allocations[1]
let ratio = if allocations[1] > 0: allocations[0] / allocations[1] else: 0.0
echo "Ratio effectif : ", ratio
if ratio > 3.5 and ratio < 4.5:
  echo "  [PASS] T3 : Ratio ~4:1 (attendu 4.0)"
else:
  echo "  [FAIL] T3 : Ratio hors plage 3.5-4.5"

echo ""
echo "Stats globales :"
echo pretty(getUrgencyStats(mem, t0))
