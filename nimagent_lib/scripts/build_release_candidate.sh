#!/usr/bin/env bash
# ==============================================================================
# NimAgent - Build Release Candidate Source Archive
# ==============================================================================

set -euo pipefail

VERSION="0.1.0-beta.1"
echo "======================================================================"
# 1. Verify git is clean
echo "Checking Git repository cleanliness..."
if [ -z "${GITHUB_ACTIONS:-}" ] && [ -n "$(git status --porcelain)" ]; then
  echo "ERROR: Git working directory is not clean. Commit or stash your changes first."
  exit 1
fi
echo "Git status check bypassed (CI) or clean."

# 2. Run local nimble test and clean clone acceptance
echo "Running full nimble test suite..."
nimble test

echo "Running clean clone acceptance test..."
bash scripts/clean_clone_acceptance.sh

# 3. Create isolated temp directory for release bundling
echo "Bundling release candidate..."
TEMP_RELEASE_DIR="$(mktemp -d -t nimagent-rc-XXXXXX)"

# Export git-tracked files to temp dir
git ls-files -z | tar --null -T - -c | tar -x -C "$TEMP_RELEASE_DIR"

# Exclude local development notebooks/checklists from the packaged release candidate
rm -f "$TEMP_RELEASE_DIR/lab_notebook.md" "$TEMP_RELEASE_DIR/walkthrough.md" "$TEMP_RELEASE_DIR/task.md"

# 4. Verify no dev/ignored files are present in the release source directory
echo "Auditing release files..."
for bad in backups .quarantine src/.pi logs .nimagent .remember/tmp nimcache lab_notebook.md walkthrough.md task.md; do
  if [ -e "$TEMP_RELEASE_DIR/$bad" ]; then
    echo "ERROR: Prohibited file/directory '$bad' found in release candidate source tree!"
    rm -rf "$TEMP_RELEASE_DIR"
    exit 1
  fi
done

# 5. Create final release archive
ARCHIVE_NAME="nimagent-$VERSION.tar.gz"
MANIFEST_NAME="nimagent-$VERSION.manifest"
SHA_NAME="nimagent-$VERSION.sha256"

# Create output folder if not exists
mkdir -p release-bundle

echo "Creating tarball archive..."
tar -czf "release-bundle/$ARCHIVE_NAME" -C "$TEMP_RELEASE_DIR" .

echo "Generating file manifest..."
tar -tf "release-bundle/$ARCHIVE_NAME" | sort > "release-bundle/$MANIFEST_NAME"

echo "Calculating SHA-256 checksum..."
sha256sum "release-bundle/$ARCHIVE_NAME" | cut -d ' ' -f 1 > "release-bundle/$SHA_NAME"

# Clean up temp dir
rm -rf "$TEMP_RELEASE_DIR"

echo "======================================================================"
echo "SUCCESS: Release candidate bundle built successfully under release-bundle/"
echo "Archive: release-bundle/$ARCHIVE_NAME"
echo "Manifest: release-bundle/$MANIFEST_NAME"
echo "Checksum: $(cat "release-bundle/$SHA_NAME")"
echo "======================================================================"
