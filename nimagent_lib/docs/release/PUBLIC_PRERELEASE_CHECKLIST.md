# Public Pre-release Checklist

This checklist documents the step-by-step actions required to publish the public pre-release of `nimagent_lib`.

## 1. Versioning Justification & Alignment
Due to Nimble's strict numeric versioning syntax constraints (e.g. only numeric characters and dots such as `0.1.0` are accepted in `.nimble` files), the library's metadata specifies `"0.1.0"`. However, for the public exposure and Git tags, the human-facing identifier is `"0.1.0-beta.1"`.

Ensure the following files reference the correct version identifiers:
- `nimagent.nimble`: `version = "0.1.0"`
- `README.md`: `Version: v0.1.0-beta.1`
- `CHANGELOG.md`: Latest entry must target `0.1.0-beta.1`
- `docs/ROADMAP.md` / `docs/PUBLIC_API.md`: Consistent metadata mentioning `v0.1.0-beta.1`

## 2. Pre-Tag Local Verification
Before executing the git tag, run the final verification pipeline:
- [ ] Run `git diff` / `git status` to ensure a completely clean working tree.
- [ ] Run `nimble test` and verify that all test suites pass.
- [ ] Run `bash scripts/clean_clone_acceptance.sh` to guarantee that external installation and consumption work properly.
- [ ] Run `bash scripts/build_release_candidate.sh` to package the release candidate.
- [ ] Run `bash scripts/verify_release_archive.sh release-bundle/nimagent-0.1.0-beta.1.tar.gz` to ensure the archive structure, file manifest, and SHA-256 are perfect.

## 3. GitHub Repository Release Actions
Perform these steps manually. Do not automate or push automatically.
1. **Push Main Branch**:
   ```bash
   git push origin main
   ```
2. **Create and Push the Git Tag**:
   ```bash
   git tag -a v0.1.0-beta.1 -m "nimagent_lib v0.1.0-beta.1 pre-release"
   git push origin v0.1.0-beta.1
   ```
3. **Draft Release on GitHub**:
   - Go to the GitHub repository page -> Releases -> Draft a new release.
   - Choose the tag `v0.1.0-beta.1` and target `main`.
   - Title: `v0.1.0-beta.1`
   - Description: Copy details from the `CHANGELOG.md` entry for `v0.1.0-beta.1`.
   - **Mark as Pre-release**: Check the box "Set as a pre-release" (this is a beta version).
4. **Attach Release Assets**:
   Upload only the following files from the `release-bundle/` directory:
   - `nimagent-0.1.0-beta.1.tar.gz` (Source Archive)
   - `nimagent-0.1.0-beta.1.sha256` (SHA-256 Checksum)
   - `nimagent-0.1.0-beta.1.manifest` (File Manifest list)
   
   *Warning*: Do not attach local files like `lab_notebook.md`, `task.md`, `walkthrough.md`, backups, or temporary folders.

## 4. Post-Release Verification
- Verify that GitHub Actions CI runs on the new tag and passes.
- Perform the acceptance testing as documented in `docs/release/PUBLIC_INSTALL_ACCEPTANCE.md`.
