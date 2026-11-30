
import std/[json]
import ../utils/async_compat
import ../core/[engine, types]
import ./[precision_router, state_dynamics, policy_gate]

type
  RuntimeHarness* = ref object
    ## Le Scaphandre : Orchestre l'interaction entre l'agent et le monde.
    router*: Router
    state*: AgentState
    gate*: PolicyGate
    engine*: Engine

proc newRuntimeHarness*(engine: Engine): RuntimeHarness =
  RuntimeHarness(
    router: newRouter(),
    state: newAgentState(),
    gate: newPolicyGate(),
    engine: engine
  )

proc step*(harness: RuntimeHarness, agent: Agent, input: string) {.async.} =
  ## Un cycle complet de pensée/action (Respiration du scaphandre).
  
  # 1. Perception (Router)
  let signal = Signal(source: "user", content: input, urgency: 0.8, importance: 0.9)
  let routed = harness.router.route(@[signal])
  
  if routed.len > 0:
    # 2. Mise à jour de l'état interne (State Dynamics)
    harness.state.update(input, Planning)
    
    # 3. Décision de la politique (Policy Gate)
    let policy = harness.gate.decideNext(0.8, 0.5, false)
    
    # 4. Exécution (Engine)
    echo "[Harnais] Politique choisie : ", policy
    let response = await harness.engine.run(agent, input)
    
    # 5. Observation du résultat
    harness.state.status = Success
    echo "[Harnais] Résultat : ", response
