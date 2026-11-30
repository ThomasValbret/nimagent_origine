# Post-Release Monitoring

This document defines the rules and guidelines for monitoring `nimagent_lib` after its public pre-release (`v0.1.0-beta.1`).

## 1. Monitoring Incoming Issues
- **Issue Templates**: Check GitHub Issues for entries created with the `Bug Report` or `Feature Request` templates.
- **Security Check**: Review each issue to verify the user did not accidentally paste API keys, confidential LLM configurations, or `.nimagent` configurations. If they did, immediately mark the issue private or edit/delete the sensitive contents, and cycle the corresponding API keys if necessary.
- **Environment Context**: Use the provided Nim version, Nimble version, and OS info to categorize problems.

## 2. Multi-platform Portability Tracking
The SDK interacts heavily with system shells (e.g. executing compilation sandbox tests, sandbox patch proposal scripts). This is prone to OS-specific quirks:
- **Windows Compatibility**:
  - Check for path separator issues (`\` vs `/`).
  - Monitor line endings (`\r\n` vs `\n`) when processing patch diffs and hashes.
  - Watch for permissions/locking bugs during file deletion in sandbox tests.
- **macOS Compatibility**:
  - Keep an eye on differences between GNU `sed`/`awk` vs BSD tools (often installed by default on macOS).
  - Watch ARM64 architectures for build/run differences in external tools.

## 3. Stabilization Rules (Zero-Feature Expansion)
During the beta pre-release phase, we enforce a strict **feature freeze**:
- **No new features**: Do not add new scheduler options, multi-agent frameworks, Arena/CTF capabilities, or change public API structures.
- **Bugfixes only**: Only accept PRs or write commits addressing stability, portability, compiler compatibility, or doc fixes.
- **API Surface**: Keep the public API facade stable to prevent breaking early adopters.

## 4. Transitioning to Stable (v0.1.0)
The package will transition from `v0.1.0-beta.x` to the official `v0.1.0` release only when:
1. No critical or blocking bugs have been reported for at least 14 days.
2. Windows and macOS CI runs are completely green and verified.
3. The installation and smoke tests succeed repeatedly across multiple platforms.
4. After achieving stability, we will publish the package to the official Nimble package registry.
