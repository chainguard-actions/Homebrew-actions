<!-- markdownlint-disable -->

# Hardening Report: Homebrew--actions--pre-build/2026.12.21.1

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **Homebrew--actions--pre-build/2026.12.21.1** was hardened automatically. 1 finding(s) were identified and resolved across 2 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

Step 'Set up bottles directory' (id: setup-bottles) builds bottle_specifier from the env vars MACOS_VERSION and ARCH. These come from ${{ steps.setup-cache.outputs.macos_version }} and ${{ steps.setup-cache.outputs.arch }}, which count as untrusted steps.*.outputs.* sources. The value is then written with `echo "bottle_specifier=$bottle_specifier" >> "$GITHUB_OUTPUT"` without the sanitization step `printf '%s' ... | tr -d '\n\r'` before the write. A newline in either value would add extra output entries.

Locations:

- `action.yml:74`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection

**Notes:**

In the 'Set up bottles directory' step, bottle_specifier now has newlines and carriage returns stripped with printf '%s' | tr -d '\n\r' before it is written to $GITHUB_OUTPUT. A newline in MACOS_VERSION or ARCH can no longer add extra output entries. Because printf and tr are pure, the pipeline cannot fail and hide another command's error. Nothing else was changed. I noticed that 'uses: $/setup-homebrew' looks malformed, but it isn't part of this finding, so I left it as is.

### Iteration 2

**Fixes applied:** github-env-injection

**Notes:**

In the 'Set up RubyGems cache' step, cache_key_prefix is now run through printf '%s' | tr -d '\n\r' before it is written to $GITHUB_OUTPUT. The step runs under bash -euo pipefail, so a failure inside the pipeline still stops the step. Not checked or changed: the 'Set up Homebrew' step has 'uses: $/setup-homebrew', which doesn't look like a valid reference. It may be a broken leftover from earlier processing and should be compared with upstream.

