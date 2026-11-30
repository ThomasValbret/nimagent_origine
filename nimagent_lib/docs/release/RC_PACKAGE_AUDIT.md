# Release Candidate Package Audit

This document classifies every major directory and component of `nimagent_lib` into official categories.

---

## 1. Core / Supported Components
These components are fully supported, actively maintained, and form the stable public facade API:
* **`src/nimagent.nim` & `src/nimagent/`** : Single entry point, stable facade API (`public_api.nim`, `public_types.nim`, `public_errors.nim`).
* **`src/assistant/`** : Core assistant daemon, mission strategic loops, workspace policies, reports, and background job stores.
* **`src/contextual_safety_runtime/`** : Zero-trust sandboxing, diff validation, sandbox compiling, human-in-the-loop validation, and final promotion rules.
* **`src/memory/`** : Multi-level memory store and write gates.
* **`src/providers/`** : Unified LLM connector interface and capability matrices.
* **`src/core/`** : Base types and shared schemas.
* **`src/crypto/`** : AES-256 PBKDF2/HMAC encryption and hybrid Kyber PQC managers.
* **`src/tools/`** : Project workspace context scanning and ingestion tools.
* **`src/validation/`** : Schema and tool-call sanitization logic.
* **`src/prompts/`** : Built-in Swarm role templates (`coder.md`, etc.).

---

## 2. Experimental / In Development
These modules are included in the source tree but are considered experimental and not covered by the stable public facade guarantees:
* **`src/cognitive_harness/`** : Unified cognitive loop orchestrator and reservoir competition components (M1-M8).
* **`src/companion/`** : Skills library parsers, receptive option templates, and linguistic analyzers.

---

## 3. Legacy / Excluded Components
These folders represent old prototypes or external workspace files. They are NOT part of the library distribution:
* **`src/web/site/semantic-pointer/`** : Legacy admin dashboard server prototype.
* **`src/workspace/`** : Temporary developer-workspace directory.
* **`web/`** : The Cockpit web-app frontend (HTML/CSS/JS). It is loaded dynamically by the HTTP daemon server from the current working directory, and is excluded from the packaged `.tar.gz` and global nimble package to avoid packaging bloating.
