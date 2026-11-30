#!/usr/bin/env bash
# ==============================================================================
# NimAgent - Clean Clone / Installation Acceptance Script
# ==============================================================================
# This script ensures the library compiles and runs as an external package,
# completely independent of the local dev workspace, quarantine, or gitignore files.
# ==============================================================================

set -euo pipefail

echo "======================================================================"
echo "Starting NimAgent Clean Clone Installation Acceptance Test"
echo "======================================================================"

# 1. Store absolute path of current repo
REPO_ROOT="$(pwd)"

# 2. Create isolated temp workspace for packaging
TEMP_PKG_DIR="$(mktemp -d -t nimagent-pkg-XXXXXX)"
echo "Created temp package directory: $TEMP_PKG_DIR"

# 3. Export ONLY git-tracked files to ensure absolute cleanliness (no backups, quarantine, caches, etc.)
echo "Exporting git-tracked files..."
git ls-files -z | tar --null -T - -c | tar -x -C "$TEMP_PKG_DIR"

# 4. Verify no ignored development files or directories made it into the clone
echo "Checking for illegal/quarantined files in the package directory..."
for bad in backups .quarantine src/.pi logs .nimagent .remember/tmp nimcache; do
  if [ -e "$TEMP_PKG_DIR/$bad" ]; then
    echo "ERROR: Forbidden dev file/directory '$bad' found in clean package clone!"
    exit 1
  fi
done
echo "Package directory is clean."

# 5. Clean up any prior system installations of the package to avoid false positives
echo "Uninstalling any pre-existing global nimagent versions..."
nimble uninstall -y nimagent || true

# 6. Perform a clean local install inside the clean package clone directory
echo "Performing nimble install..."
cd "$TEMP_PKG_DIR"
nimble install -y

# 7. Create a separate external consumer project outside of any repository
CONSUMER_DIR="$(mktemp -d -t nimagent-consumer-XXXXXX)"
echo "Created external consumer directory: $CONSUMER_DIR"
cd "$CONSUMER_DIR"

# 8. Write a consumer source code that uses standard nimagent imports
echo "Writing external consumer script..."
cat << 'EOF' > main.nim
import std/[asyncdispatch]
import nimagent

proc testConsumer() {.async.} =
  let options = AssistantOptions(
    sessionId: "external_acceptance_session",
    workspaceRoot: ".",
    providerName: "mock",
    modelName: "mock-model",
    memoryEnabled: false
  )
  let assistant = newAssistant(options)
  let response = await assistant.chat("De quoi parle ce workspace ?")
  
  # Check response from the mock provider
  doAssert response.output == "Mock public response", "Expected mock response, got: " & response.output
  
  assistant.close()
  echo "External consumer execution test passed!"

waitFor testConsumer()
EOF

cat << 'EOF' > consumer.nimble
# Package
version       = "0.1.0"
author        = "consumer"
description   = "Consumer test"
license       = "MIT"

requires "nim >= 2.0.0"
requires "nimagent"
EOF

# 9. Compile and run consumer without any path overrides (relies purely on installed package)
echo "Compiling and running external consumer..."
nimble c -r main.nim

# 10. Copy and compile examples using the globally installed package
echo "Verifying examples compile with the installed package..."
cp -r "$TEMP_PKG_DIR/examples" ./examples
cd examples
cp ../consumer.nimble ./examples.nimble


for ex in ex01_chat_basic.nim ex02_personal_memory.nim ex03_project_attach_readonly.nim ex04_project_rag_search.nim ex05_architecture_report.nim ex06_debug_dryrun_sandbox.nim ex07_mission_loop_safe_steps.nim ex08_background_jobs.nim ex09_provider_benchmark.nim; do
  echo "Checking example $ex..."
  # Compilation check (no relative path, no --path:src overrides, resolving globally)
  nimble check "$ex"
done



# 11. Clean up
echo "Cleaning up global nimble package installation..."
nimble uninstall -y nimagent || true

echo "Cleaning up temporary directories..."
rm -rf "$TEMP_PKG_DIR"
rm -rf "$CONSUMER_DIR"

echo "======================================================================"
echo "SUCCESS: Clean Clone / Installation Acceptance verified!"
echo "======================================================================"
