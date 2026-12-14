<!-- markdownlint-disable -->

# Hardening Report: Homebrew--actions--pre-build/2026.12.14.1

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **Homebrew--actions--pre-build/2026.12.14.1** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

Step 'Set up bottles directory' builds bottle_specifier from the env vars MACOS_VERSION and ARCH, which come from ${{ steps.setup-cache.outputs.macos_version }} and ${{ steps.setup-cache.outputs.arch }}. It then writes the value to $GITHUB_OUTPUT with `echo "bottle_specifier=$bottle_specifier" >> "$GITHUB_OUTPUT"` and never strips newlines (`printf '%s' ... | tr -d '\n\r'`). A newline in the value could add extra outputs.

Locations:

- `action.yml:85`

### github-env-injection (severity: high)

Step 'Set up RubyGems cache' copies the inherited process env var RUNNER_OS into cache_key_prefix (`cache_key_prefix="${RUNNER_OS}"`). The script reads RUNNER_OS but does not set it, so in a composite action the calling workflow controls it. The value is then written with `echo "cache_key_prefix=${cache_key_prefix}" >> "${GITHUB_OUTPUT}"` and never sanitized with `printf '%s' ... | tr -d '\n\r'`.

Locations:

- `action.yml:50`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection

**Notes:**

I fixed both github-env-injection findings in action.yml. In 'Set up RubyGems cache' and 'Set up bottles directory', each value is now passed through printf '%s' ... | tr -d '\n\r' to remove newlines just before it is written to GITHUB_OUTPUT. That covers cache_key_prefix, macos_version, arch and bottle_specifier. I wrote the raw values to separate variables first, so a failing command still stops the step under the existing 'bash -euo pipefail'. Nothing else in the steps changed. Not tested. I left the 'uses: $/setup-homebrew' line untouched: it looks malformed, but no finding covered it.

