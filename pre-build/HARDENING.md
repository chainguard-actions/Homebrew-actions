<!-- markdownlint-disable -->

# Hardening Report: Homebrew--actions--pre-build/2026.12.07.1

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **Homebrew--actions--pre-build/2026.12.07.1** was hardened automatically. 1 finding(s) were identified and resolved across 2 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

Step 'Set up bottles directory' (id: setup-bottles) takes the untrusted step outputs MACOS_VERSION (from steps.setup-cache.outputs.macos_version) and ARCH (from steps.setup-cache.outputs.arch) through env vars and uses them to build bottle_specifier="{macos-${MACOS_VERSION},${MACOS_VERSION}-${ARCH}}". It then writes the result with `echo "bottle_specifier=$bottle_specifier" >> "$GITHUB_OUTPUT"` and never strips newlines first (no `printf '%s' ... | tr -d '\n\r'`). A value containing a newline could add extra outputs. Fix: run the value through `printf '%s' "$bottle_specifier" | tr -d '\n\r'` right before the write.

Locations:

- `action.yml:86`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection

**Notes:**

In the 'Set up bottles directory' step, bottle_specifier now goes through printf '%s' | tr -d '\n\r' before it is written to $GITHUB_OUTPUT, so a newline can't add extra outputs. Nothing was run to test it. The step's shell runs with -euo pipefail, so the sanitizing pipeline still fails the step if something goes wrong. Separately, line 25 of action.yml has 'uses: $/setup-homebrew', which doesn't look like a valid reference. It wasn't part of this finding, so I didn't change it, but it may stop the action from running and should be checked.

### Iteration 2

**Fixes applied:** github-env-injection

**Notes:**

In the 'Set up RubyGems cache' step of action.yml, cache_key_prefix, macos_version and arch now have newlines and carriage returns removed with printf '%s' ... | tr -d '\n\r' before they are written to $GITHUB_OUTPUT. The commands that produce these values still run as their own assignments first, so under -euo pipefail a failing command still stops the step. I did not change anything else. Not fixed: the step reads 'uses: $/setup-homebrew', which looks malformed. It was not part of this finding, so I left it as it is, but someone should check it.

