#!/bin/bash
# run_tests.sh - Lance la suite de tests M4 bypass

set -e

cd "$(dirname "$0")"

echo "=============================================="
echo "  M4 Bypass Security Test Suite"
echo "=============================================="
echo ""

# Vérifier nim
if ! command -v nim &> /dev/null; then
    echo "ERROR: nim not found"
    exit 1
fi

echo "Building test runner..."
nim c -d:release --verbosity:0 m4_bypass_runner.nim

echo ""
echo "Running tests..."
echo ""
./m4_bypass_runner

exit_code=$?

echo ""
if [ $exit_code -eq 0 ]; then
    echo "✓ All tests passed!"
else
    echo "✗ Some tests failed (exit code: $exit_code)"
fi

exit $exit_code
