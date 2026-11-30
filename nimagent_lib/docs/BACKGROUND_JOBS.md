# Background Jobs

The Background Jobs system (BETA) in `nimagent_lib` allows agents to dispatch long-running, asynchronous tasks.

## Read-Only Constraints
Background Jobs are strictly bounded and **read-only**. 
They are designed for:
- Codebase indexing
- Static analysis
- Metric gathering
- Security auditing

They **cannot**:
- Modify workspace state
- Emit patch proposals
- Mutate the `MissionLoop` state of the main execution

## Job Executors
Jobs are placed in a queue and processed by dedicated executors. The state of a job (Queued, Running, Failed, Completed) is highly observable.

## Model Suitability
Before a background job starts, the SDK checks the `ModelSuitabilityGate` to ensure the background task does not exceed the provider's token limits or tool capabilities.
