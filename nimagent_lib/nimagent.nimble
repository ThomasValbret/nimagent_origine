# Package
version       = "0.1.0"
author        = "quentin"
description   = "SDK Nim pour agents IA compiles — ReAct, memoire multi-niveaux, outils, essaims et harnais cognitif"
license       = "MIT"
srcDir        = "src"
installExt    = @["nim", "md"]

# Dependencies
requires "nim >= 2.0.0"
requires "db_connector >= 0.1.0"
requires "nimcrypto >= 0.7.3"
requires "nim_kyber >= 1.1.0"
requires "checksums >= 0.1.0"

# Optional dependencies:
# requires "chronos >= 4.0.0"    # for -d:useChronos

# ─── Binaries ───
# No binaries compiled by default for the library package

task test, "Run tests":
  # Core / Baseline
  exec "nim c -r tests/test_tools.nim"
  exec "nim c -r tests/test_memory.nim"
  exec "nim c -r tests/test_crypto.nim"
  
  # Cognitive Harness
  exec "nim c -r tests/test_cognitive.nim"
  exec "nim c -r tests/test_m7_meta.nim"
  exec "nim c -r tests/test_m8_consensus.nim"
  exec "nim c -r tests/test_autonomy.nim"
  exec "nim c -r tests/test_companion.nim"
  exec "nim c -r tests/test_harness.nim"

  # Contextual Safety Runtime
  exec "nim c -r tests/test_contextual_runtime_e2e.nim"
  exec "nim c -r tests/test_patch_proposal.nim"
  exec "nim c -r tests/test_sandbox_test_runner.nim"
  exec "nim c -r tests/test_sandbox_patch_apply.nim"
  exec "nim c -r tests/test_promote_patch.nim"
  exec "nim c -r tests/test_provider_tool_call_adapter.nim"

  # Assistant Backend RC
  exec "nim c -r tests/test_assistant_intent_priority.nim"
  exec "nim c -r tests/test_assistant_mission.nim"
  exec "nim c -r tests/test_assistant_runtime_adapter.nim"
  exec "nim c -r tests/test_memory_write_gate.nim"
  exec "nim c -r tests/test_memory_commit_adapter.nim"
  exec "nim c -r tests/test_assistant_personal_memory_e2e.nim"
  exec "nim c -r tests/test_assistant_runner_memory_commit.nim"
  exec "nim c -r tests/test_assistant_multitask.nim"
  exec "nim c -r tests/test_assistant_swarm_scenarios.nim"
  exec "nim c -r tests/test_mission_workspace.nim"
  exec "nim c -r tests/test_assistant_async_runner_workspace.nim"
  
  # Audit & Cleanup (Passe 108)
  exec "nim c -r tests/test_cleanup_quarantine.nim"
  exec "nim c -r tests/test_repo_publication_audit.nim"
  
  # Docs & Examples (Passe 109 & 110)
  exec "nim c -r tests/test_docs_publication_links.nim"
  exec "nim c -r tests/test_docs_publication_claims.nim"
  exec "nim c -r tests/test_examples_compile.nim"
  exec "nim c -r tests/test_examples_documentation_links.nim"
  exec "nim c -r tests/test_examples_safety_claims.nim"

  # Reference Docs & API Surface (Passe 111)
  exec "nim c -r tests/test_reference_docs_exist.nim"
  exec "nim c -r tests/test_reference_docs_examples_sync.nim"
  exec "nim c -r tests/test_reference_docs_no_imaginary_api.nim"
  exec "nim c -r tests/test_public_api_candidates.nim"

  # Public API / Quickstart Facade (Passe 112)
  exec "nim c -r tests/test_public_api_smoke.nim"
  exec "nim c -r tests/test_public_api_memory.nim"
  exec "nim c -r tests/test_public_api_project_readonly.nim"
  exec "nim c -r tests/test_public_api_rag_hint_contract.nim"
  exec "nim c -r tests/test_public_api_debug_dryrun.nim"
  exec "nim c -r tests/test_public_api_background_jobs.nim"
  exec "nim c -r tests/test_public_api_safety_surface.nim"
  exec "nim c -r tests/test_public_examples_no_internal_imports.nim"
  exec "nim c -r tests/test_public_api_async_contracts.nim"
  
  # Clean Clone / Installation Acceptance (Passe 113A)
  exec "nim c -r tests/test_clean_install_package.nim"
  exec "nim c -r tests/test_external_consumer_smoke.nim"
  
  # Release Candidate Hygiene (Passe 114A)
  exec "nim c -r tests/test_release_metadata.nim"
  exec "nim c -r tests/test_release_package_contents.nim"
  exec "nim c -r tests/test_release_no_local_artifacts.nim"
  exec "nim c -r tests/test_release_resource_loading.nim"
  exec "nim c -r tests/test_release_public_surface.nim"

  # Release Candidate Hygiene & Workflows (Passe 114B)
  exec "nim c -r tests/test_github_release_metadata.nim"
  exec "nim c -r tests/test_ci_contract.nim"
  exec "nim c -r tests/test_public_install_instructions.nim"

  # Repository Reorganization (Passe 115A)
  exec "nim c -r tests/test_repository_layout.nim"
  exec "nim c -r tests/test_no_public_doc_links_to_private_artifacts.nim"
  exec "nim c -r tests/test_nimble_package_layout.nim"
  exec "nim c -r tests/test_examples_public_import_only.nim"
  exec "nim c -r tests/test_legacy_modules_are_documented.nim"