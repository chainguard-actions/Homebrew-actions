<!-- markdownlint-disable -->

# Hardening Report: Homebrew--actions--setup-ruby/2026.12.14.1

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **Homebrew--actions--setup-ruby/2026.12.14.1** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

The 'Configure Bundler cache' step writes values from outside the step to $GITHUB_OUTPUT without first running `printf '%s' ... | tr -d '\n\r'` on them. RUBY_VERSION and PORTABLE_RUBY come from `steps.setup.outputs.*` through env:. RUNNER_OS and RUNNER_ARCH are inherited process env vars. All four are joined into cache_prefix (line 138: `cache_prefix="setup-ruby-${RUNNER_OS}-${RUNNER_ARCH}-${RUBY_VERSION}-${PORTABLE_RUBY}-${ruby_prefix_hash}"`). cache_prefix is then written by `echo "cache-key=${cache_prefix}-${source_hash}" >> "${GITHUB_OUTPUT}"` (line 141) and by the restore-key line after it. A newline in any of these values could inject extra outputs.

Locations:

- `action.yml:138`
- `action.yml:141`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection

**Notes:**

In the 'Configure Bundler cache' step of action.yml, the values are now cleaned before they are written to $GITHUB_OUTPUT. cache_prefix (built from RUNNER_OS, RUNNER_ARCH, RUBY_VERSION, PORTABLE_RUBY and the prefix hash), bundle_path and source_hash each go through `printf '%s' | tr -d '\n\r'`, so a newline in any of them can no longer add extra outputs. The raw values are stored in their own variables first and cleaned in a separate assignment; the step's shell sets errexit (-e) and pipefail, so a failing command still stops the step. Nothing else in the file was changed. I didn't test this. Separately, the 'Set up Homebrew' step has `uses: $/setup-homebrew`, which looks malformed. It's outside this finding, so I left it alone, but it should be checked.

