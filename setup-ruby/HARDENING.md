<!-- markdownlint-disable -->

# Hardening Report: Homebrew--actions--setup-ruby/2026.12.07.1

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **Homebrew--actions--setup-ruby/2026.12.07.1** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

In the 'Configure Bundler cache' step, values that come from outside the step are written to $GITHUB_OUTPUT without first removing newlines. RUBY_VERSION and PORTABLE_RUBY are taken from steps.setup.outputs.*, and RUNNER_OS and RUNNER_ARCH are inherited from the calling environment. All four are joined into cache_prefix (line 138: cache_prefix="setup-ruby-${RUNNER_OS}-${RUNNER_ARCH}-${RUBY_VERSION}-${PORTABLE_RUBY}-${ruby_prefix_hash}"). That value is then written to the output file with `echo "cache-key=${cache_prefix}-${source_hash}" >> "${GITHUB_OUTPUT}"` (line 141) and `echo "restore-key=${cache_prefix}-" >> "${GITHUB_OUTPUT}"` (line 142). Fix: pass the value through `printf '%s' ... | tr -d '\n\r'` before writing it.

Locations:

- `action.yml:141`
- `action.yml:142`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection

**Notes:**

In the 'Configure Bundler cache' step, cache_prefix and bundle_path are now passed through printf '%s' | tr -d '\n\r' before the step writes bundle-path, cache-key and restore-key to GITHUB_OUTPUT. The step's shell runs with pipefail, so a failing command still stops the step. Not tested. Separately, I found that the 'Set up Homebrew' step has 'uses: $/setup-homebrew', which looks wrong (it may have come from an earlier rewrite of an expression). It wasn't in the findings, so I left it unchanged, but it should be checked.

