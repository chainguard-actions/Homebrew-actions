<!-- markdownlint-disable -->

# Hardening Report: Homebrew--actions--pre-build/2026.12.28.1

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **Homebrew--actions--pre-build/2026.12.28.1** was hardened automatically. 1 finding(s) were identified and resolved across 2 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

Step 'Set up bottles directory' builds bottle_specifier from the MACOS_VERSION and ARCH env vars. Those come from ${{ steps.setup-cache.outputs.macos_version }} and ${{ steps.setup-cache.outputs.arch }}, which are untrusted step outputs. The value is written with `echo "bottle_specifier=$bottle_specifier" >> "$GITHUB_OUTPUT"` and no `printf '%s' ... | tr -d '\n\r'` step first, so a newline in the value could add extra output entries.

Locations:

- `action.yml:85`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection

**Notes:**

In the 'Set up bottles directory' step, bottle_specifier is now cleaned with printf '%s' | tr -d '\n\r' before it is written to $GITHUB_OUTPUT. The step runs with -euo pipefail. I didn't verify anything by running it. Separately, I noticed the 'Set up Homebrew' step has 'uses: $/setup-homebrew'. That isn't a valid reference and looks broken, so it's worth checking. It wasn't part of this finding and I left it as it is.

### Iteration 2

**Fixes applied:** github-env-injection

**Notes:**

In the 'Set up RubyGems cache' step, cache_key_prefix, macos_version and arch are now sanitized with printf '%s' | tr -d '\n\r' before being written to $GITHUB_OUTPUT. Captures are separate assignments, so errexit behavior of sw_vers/uname is unchanged. Note: the 'uses: $/setup-homebrew' line looks malformed from an earlier stage, but it is outside this finding and was not changed.

