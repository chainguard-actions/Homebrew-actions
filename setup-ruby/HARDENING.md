<!-- markdownlint-disable -->

# Hardening Report: Homebrew--actions--setup-ruby/2026.12.28.1

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **Homebrew--actions--setup-ruby/2026.12.28.1** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

The 'Configure Bundler cache' step writes values to $GITHUB_OUTPUT without first stripping newlines with printf '%s' ... | tr -d '\n\r'. Those values come from sources the action does not control: RUBY_VERSION and PORTABLE_RUBY (taken from steps.setup.outputs.*), RUNNER_OS and RUNNER_ARCH (process env inherited from the calling workflow), and bundle_path (from $(pwd), which depends on inputs.working-directory). The writes are: echo "bundle-path=${bundle_path}" >> "${GITHUB_OUTPUT}", echo "cache-key=${cache_prefix}-${source_hash}" >> "${GITHUB_OUTPUT}" and echo "restore-key=${cache_prefix}-" >> "${GITHUB_OUTPUT}". A value containing a newline could add extra output entries.

Locations:

- `action.yml:149`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection

**Notes:**

In the 'Configure Bundler cache' step, the action now strips newlines from bundle_path, cache_prefix and source_hash with printf '%s' | tr -d '\n\r' before writing bundle-path, cache-key and restore-key to $GITHUB_OUTPUT. Each value is first set from a plain assignment, so errexit still stops the step if the command producing it fails. Not changed, outside this finding: the 'Set up Homebrew' step has an odd 'uses: $/setup-homebrew' reference that may be a leftover from an earlier substitution and may need checking.

