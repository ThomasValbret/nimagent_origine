# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.1.0-beta.1] - 2026-06-15

### Added
- **Public API Facade** (`src/nimagent.nim`, `src/nimagent/`): Created a clean, robust, and secure facade to wrap internal complexities, masking daemons and sandbox details under limited capabilities.
- **Bounded Safe Mission Loops** (`SafeMissionResult`, `runSafeSteps`): Enable step-by-step strategetic executions with hard thresholds and dynamic constraints.
- **Read-only Project Workspace Policies** (`attachProjectReadonly`): Explicit directory boundaries preventing path traversal, secret file leaks, or unauthorized modifications.
- **Background Jobs Interface** (`enqueueSafeJob`, `startJob`): Execute maintenance tasks (e.g. workspace scans, RAG indexes) safely in the background.
- **Model Capability Benchmarks**: Automated testing to qualify LLM capabilities before allocating mission access.
- **Symmetric & Post-Quantum Encryption** (`AES-256-CTR`, `Kyber`): Key exchange, hybrid crypto wrappers, and adaptive memory-level crypto controls.
- **Clean Clone Installation verification**: Automated testing to ensure clean package compilation and consumption under isolated environments.
- **Unified Swarm Consensus Protocol**: Networking real consensus among peers over secure TCP/UDP broadcast.

### Changed
- Refactored cognitive harness M1-M8 components to be unified and managed by `harness/orchestrator.nim`.
- Migrated all examples (`ex01` to `ex09`) to consume the clean public API facade directly via `import nimagent`.
