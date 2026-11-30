# Release Candidate Checklist

This checklist documents the sanity steps that MUST be executed before finalizing a release candidate.

## 1. Version and Alignment Checks
- [ ] Confirm that version matches `"0.1.0"` in `nimagent.nimble` (due to Nimble dot-and-numeric constraints).
- [ ] Confirm that version matches `(Version 0.1.0-beta.1)` in `README.md`.
- [ ] Confirm that the latest entry in `CHANGELOG.md` matches `[0.1.0-beta.1]`.

## 2. Integrity and Cleanliness Checks
- [ ] Run `git status` and confirm there are no untracked/modified files in the local repository.
- [ ] Check `src/` for any legacy `*memory.json`, `.swp`, or compiled binary artifacts.
- [ ] Run `find tests -type f` to ensure no transient test binaries are tracked.

## 3. Test Suites Executions
- [ ] Run `nimble test` locally to ensure all 40+ unit and integration tests are green.
- [ ] Run `bash scripts/clean_clone_acceptance.sh` to confirm the package compiles and runs in an isolated consumer context.

## 4. Archive Verification
- [ ] Run `bash scripts/build_release_candidate.sh` to generate the release archive, SHA-256 hash, and manifest file.
- [ ] Run `bash scripts/verify_release_archive.sh` to verify that the generated archive matches the manifest.
