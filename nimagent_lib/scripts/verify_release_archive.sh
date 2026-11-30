#!/usr/bin/env bash
# ==============================================================================
# NimAgent - Verify Release Candidate Archive Integrity
# ==============================================================================

set -euo pipefail

if [ "$#" -ne 1 ]; then
  echo "Usage: $0 <path_to_tar_gz_archive>"
  exit 1
fi

ARCHIVE_PATH="$1"
if [ ! -f "$ARCHIVE_PATH" ]; then
  echo "ERROR: Archive file not found: $ARCHIVE_PATH"
  exit 1
fi

ARCHIVE_DIR="$(dirname "$ARCHIVE_PATH")"
ARCHIVE_BASE="$(basename "$ARCHIVE_PATH")"
VERSION_BASE="${ARCHIVE_BASE%.tar.gz}"

MANIFEST_PATH="$ARCHIVE_DIR/$VERSION_BASE.manifest"
SHA_PATH="$ARCHIVE_DIR/$VERSION_BASE.sha256"

if [ ! -f "$MANIFEST_PATH" ]; then
  echo "ERROR: Associated manifest file not found: $MANIFEST_PATH"
  exit 1
fi

if [ ! -f "$SHA_PATH" ]; then
  echo "ERROR: Associated SHA-256 file not found: $SHA_PATH"
  exit 1
fi

echo "======================================================================"
echo "Verifying Release Candidate Archive: $ARCHIVE_BASE"
echo "======================================================================"

# 1. Verify SHA-256 checksum
echo "Verifying SHA-256 checksum..."
EXPECTED_SHA="$(cat "$SHA_PATH")"
ACTUAL_SHA="$(sha256sum "$ARCHIVE_PATH" | cut -d ' ' -f 1)"

if [ "$EXPECTED_SHA" != "$ACTUAL_SHA" ]; then
  echo "ERROR: Checksum mismatch!"
  echo "  Expected: $EXPECTED_SHA"
  echo "  Actual  : $ACTUAL_SHA"
  exit 1
fi
echo "SHA-256 checksum is valid."

# 2. Verify file manifest
echo "Verifying file manifest contents..."
TEMP_VERIFY_DIR="$(mktemp -d -t nimagent-verify-XXXXXX)"
tar -czf - -C "$TEMP_VERIFY_DIR" . > /dev/null # warm up

tar -xf "$ARCHIVE_PATH" -C "$TEMP_VERIFY_DIR"

# Generate actual manifest of extracted files
ACTUAL_MANIFEST="$TEMP_VERIFY_DIR/actual.manifest"
find "$TEMP_VERIFY_DIR" -type f -o -type d | sed "s|^$TEMP_VERIFY_DIR/||" | sed 's|^\.||' | grep -v -E "^$" | grep -v "actual.manifest" | sort > "$ACTUAL_MANIFEST"

# Check if there are any differences between files in archive and manifest
# Using tar -tf is simpler and directly matches what was generated
tar -tf "$ARCHIVE_PATH" | sort > "$TEMP_VERIFY_DIR/archive.manifest"

if ! diff -u "$MANIFEST_PATH" "$TEMP_VERIFY_DIR/archive.manifest"; then
  echo "ERROR: Manifest mismatch found between expected and archive contents!"
  rm -rf "$TEMP_VERIFY_DIR"
  exit 1
fi
echo "Manifest file listing is identical."

# 3. Verify no forbidden dev files are in the archive contents
echo "Checking for prohibited dev files in the archive..."
for bad in backups .quarantine src/.pi logs .nimagent .remember/tmp nimcache lab_notebook.md walkthrough.md task.md; do
  if [ -e "$TEMP_VERIFY_DIR/$bad" ]; then
    echo "ERROR: Prohibited dev file/directory '$bad' found inside the archive contents!"
    rm -rf "$TEMP_VERIFY_DIR"
    exit 1
  fi
done

# Clean up verify temp dir
rm -rf "$TEMP_VERIFY_DIR"

echo "======================================================================"
echo "SUCCESS: Archive integrity, manifest, and hygiene verified!"
echo "======================================================================"
