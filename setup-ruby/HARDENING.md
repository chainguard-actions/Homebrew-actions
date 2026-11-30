<!-- markdownlint-disable -->

# Hardening Report: Homebrew--actions--setup-ruby/2026.11.30.1

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **Homebrew--actions--setup-ruby/2026.11.30.1** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

The 'Configure Bundler cache' step writes untrusted values to $GITHUB_OUTPUT without first stripping newlines. RUBY_VERSION and PORTABLE_RUBY come from steps.setup.outputs.*, and RUNNER_OS and RUNNER_ARCH are inherited process env vars. All four go into cache_prefix, which is written out by: echo "cache-key=${cache_prefix}-${source_hash}" >> "${GITHUB_OUTPUT}" and echo "restore-key=${cache_prefix}-" >> "${GITHUB_OUTPUT}". bundle_path comes from $(pwd), which depends on the working-directory input, and is written by echo "bundle-path=${bundle_path}" >> "${GITHUB_OUTPUT}". If any of these values contains a newline, it can inject extra outputs. Fix: run each value through printf '%s' "$VAR" | tr -d '\n\r' right before the write.

Locations:

- `action.yml:149`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection

**Notes:**

In the 'Configure Bundler cache' step, bundle_path, cache_prefix (built from RUNNER_OS, RUNNER_ARCH, RUBY_VERSION, PORTABLE_RUBY and the prefix hash) and source_hash are now each passed through printf '%s' | tr -d '\n\r' before being written to GITHUB_OUTPUT. The commands that produce them are still captured directly, so a failure still stops the step under errexit. No other changes.

