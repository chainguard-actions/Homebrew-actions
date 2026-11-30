<!-- markdownlint-disable -->

# Hardening Report: Homebrew--actions--pre-build/2026.11.30.1

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **Homebrew--actions--pre-build/2026.11.30.1** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

Step 'Set up bottles directory' builds bottle_specifier from the env vars MACOS_VERSION and ARCH. Those env vars come from steps.setup-cache.outputs.macos_version and steps.setup-cache.outputs.arch. The value is then written with `echo "bottle_specifier=$bottle_specifier" >> "$GITHUB_OUTPUT"`, and newlines are never stripped first with `printf '%s' ... | tr -d '\n\r'`. Step outputs count as untrusted input under this check, so a value containing a newline could inject extra output entries.

Locations:

- `action.yml:85`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection

**Notes:**

In the 'Set up bottles directory' step, bottle_specifier is now passed through printf '%s' | tr -d '\n\r' before it is written to $GITHUB_OUTPUT. The value is built from MACOS_VERSION and ARCH, so removing line breaks stops a newline in either one from adding extra output entries. Nothing else in the step changed. I haven't run the action to test this. Separately, the 'Set up Homebrew' step says 'uses: $/setup-homebrew', which isn't a valid reference. It was outside this finding so I left it alone, but it should be checked.

