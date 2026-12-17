<!-- markdownlint-disable -->

# Hardening Report: Homebrew--actions--pre-build/2026.12.16.1

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **Homebrew--actions--pre-build/2026.12.16.1** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

Step 'Set up bottles directory' writes bottle_specifier to $GITHUB_OUTPUT. The value is built from MACOS_VERSION and ARCH, which come from the env: block as steps.setup-cache.outputs.macos_version and steps.setup-cache.outputs.arch. Those are step outputs, which this check treats as untrusted. No printf '%s' ... | tr -d '\n\r' strip is applied before the write: echo "bottle_specifier=$bottle_specifier" >> "$GITHUB_OUTPUT".

Locations:

- `action.yml:87`

### github-env-injection (severity: high)

Step 'Set up RubyGems cache' writes cache_key_prefix to $GITHUB_OUTPUT. On non-macOS runners the value is taken from the inherited env var RUNNER_OS (cache_key_prefix="${RUNNER_OS}"), which the script reads but does not set. No newline strip (printf '%s' ... | tr -d '\n\r') is applied before the write: echo "cache_key_prefix=${cache_key_prefix}" >> "${GITHUB_OUTPUT}". Risk is low because the runner normally sets RUNNER_OS. It is reported because this check counts any env var a composite action inherits rather than sets as untrusted.

Locations:

- `action.yml:50`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection

**Notes:**

In action.yml, every value is now passed through printf '%s' | tr -d '\n\r' just before it is written to $GITHUB_OUTPUT. This covers cache_key_prefix, macos_version and arch in 'Set up RubyGems cache', and bottle_specifier in 'Set up bottles directory'. The ${var:-} defaults are kept so that 'set -u' does not stop the step on Linux, where macos_version and arch are never set. Nothing else in the steps changed. I also noticed 'uses: $/setup-homebrew' in the file, which looks malformed and may stop the action from running. I left it alone because it is outside these findings.

