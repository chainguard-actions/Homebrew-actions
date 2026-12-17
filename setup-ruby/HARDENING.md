<!-- markdownlint-disable -->

# Hardening Report: Homebrew--actions--setup-ruby/2026.12.16.1

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **Homebrew--actions--setup-ruby/2026.12.16.1** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

Step 'Configure Bundler cache' writes values from untrusted sources to $GITHUB_OUTPUT without the `printf '%s' ... | tr -d '\n\r'` sanitization step. The step reads the env vars RUBY_VERSION and PORTABLE_RUBY, which come from steps.setup.outputs.*, and the inherited RUNNER_OS/RUNNER_ARCH. These go into cache_prefix, and bundle_path is built from $(pwd), which depends on inputs.working-directory. The values are then written directly: `echo "cache-key=${cache_prefix}-${source_hash}" >> "${GITHUB_OUTPUT}"`, `echo "restore-key=${cache_prefix}-" >> "${GITHUB_OUTPUT}"`, `echo "bundle-path=${bundle_path}" >> "${GITHUB_OUTPUT}"`. A newline in any of these values could add extra output entries.

Locations:

- `action.yml:154`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection

**Notes:**

In the 'Configure Bundler cache' step, bundle_path, cache_prefix and source_hash now go through printf '%s' | tr -d '\n\r' before they are written to GITHUB_OUTPUT. Each value is already held in a variable when it is cleaned, so command failures still stop the step under errexit as before. No other behaviour changed.

