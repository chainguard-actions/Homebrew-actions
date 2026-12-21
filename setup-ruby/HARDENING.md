<!-- markdownlint-disable -->

# Hardening Report: Homebrew--actions--setup-ruby/2026.12.21.1

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **Homebrew--actions--setup-ruby/2026.12.21.1** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

In the 'Configure Bundler cache' step, untrusted values go into $GITHUB_OUTPUT without the newline strip (printf '%s' ... | tr -d '\n\r'). The values are RUBY_VERSION and PORTABLE_RUBY (from steps.setup.outputs.*) and the inherited process env vars RUNNER_OS and RUNNER_ARCH. They are joined into cache_prefix (line 138: cache_prefix="setup-ruby-${RUNNER_OS}-${RUNNER_ARCH}-${RUBY_VERSION}-${PORTABLE_RUBY}-${ruby_prefix_hash}"), which is then written with echo "cache-key=${cache_prefix}-${source_hash}" >> "${GITHUB_OUTPUT}" (line 141) and echo "restore-key=${cache_prefix}-" >> "${GITHUB_OUTPUT}" (line 142). A value containing a newline could add extra output entries. Fix: strip newlines from cache_prefix (or from each part) before writing it.

Locations:

- `action.yml:138`
- `action.yml:141`
- `action.yml:142`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection

**Notes:**

In the 'Configure Bundler cache' step of action.yml, cache_prefix, bundle_path and source_hash now have newlines stripped with printf '%s' ... | tr -d '\n\r' before they are written to $GITHUB_OUTPUT. The step runs under bash -euo pipefail, so a failing command still stops it. Not addressed, outside this finding: 'uses: $/setup-homebrew' in the 'Set up Homebrew' step is not a valid uses: reference and looks like an earlier substitution went wrong. It needs checking against upstream.

