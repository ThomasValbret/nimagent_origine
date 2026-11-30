# Release Candidate Known Limitations

This document lists the limitations, constraints, and known behaviors of the `nimagent_lib` version `0.1.0-beta.1`.

---

## 1. RAG as Contextual Hints Only
* **Mechanism** : The Project RAG Index (`buildProjectRag`) is designed solely to guide the agent toward likely source files (`cvHypothesis`).
* **Limit** : It cannot be used as canonical evidence for patch validation by the `ActionGate`. The validator will refuse any patch that relies on RAG hypotheses alone without direct, raw file read context (`freshContextRequiredAfterRag`).

## 2. Strict Read-Only Default
* **Mechanism** : Any attached local workspace is scanned under strict read-only constraints by default.
* **Limit** : The facade explicitly hides any auto-promotion or git commit capabilities. Modifying code requires using `runDebugDryRun` which executes within `/tmp/` sandboxes. Promotion to the workspace requires human approval tokens.

## 3. Compile-Time Resource Dependency
* **Mechanism** : The Swarm roles use `staticRead` to bake prompt templates (`coder.md`, etc.) at compile time.
* **Limit** : Although this ensures the resulting binary contains the prompts, the client project compiling against `nimagent` must have access to the `.md` templates in the installed package path at compile time.

## 4. Local-Only Swarm Network Transport
* **Mechanism** : The Swarm network Consensus transport (`m8_consensus`) supports TCP/UDP broadcast.
* **Limit** : It is designed and optimized for secure localhost-only (`127.0.0.1`) environments. Running it across public networks requires configuring customized credentials and network-specific firewall rules.
