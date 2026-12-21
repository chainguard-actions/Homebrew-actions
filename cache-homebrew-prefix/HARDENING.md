<!-- markdownlint-disable -->

# Hardening Report: Homebrew--actions--cache-homebrew-prefix/2026.12.21.1

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **Homebrew--actions--cache-homebrew-prefix/2026.12.21.1** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b): in the 'Compute available version hash' step, the workflow-controlled env var INSTALL (from inputs.install) is expanded without quotes: `for pkg in ${INSTALL}; do`. This is a for-loop, not a NAME=($VAR) array assignment with a shellcheck SC2086/SC2206 directive, so the exemption does not cover it. The shell splits the value on whitespace and expands glob characters in it.

Locations:

- `action.yml:122`

### script-injection (severity: high)

Rule (b): in the 'Install Homebrew formulae' step, raw_args (set from INSTALL, which comes from inputs.install) is expanded without quotes: `for token in ${raw_args}; do`. This is a for-loop, not an array assignment with a shellcheck SC2086/SC2206 directive, so the exemption does not cover it. The shell splits the value on whitespace and expands glob characters in it before the loop checks each token against the allowed-character pattern.

Locations:

- `action.yml:191`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

I fixed both script-injection findings in action.yml, in the 'Compute available version hash' and 'Install Homebrew formulae' steps. Nothing was run or tested.

Both steps used to loop over the install input unquoted (`for pkg in ${INSTALL}` and `for token in ${raw_args}`). Each one now first loads the input into an array with an unquoted assignment marked `# shellcheck disable=SC2086,SC2206`, then loops over that array quoted. This is the documented exemption form, and it splits on whitespace and expands glob patterns exactly as upstream's loops did, so a space-separated list of formula names behaves the same.

The loops use `${arr[@]+"${arr[@]}"}` so an empty input doesn't trip `set -u` under bash 3.2 on macOS. An empty input still gives no packages and the step fails with the same error as before. The check that rejects options and invalid package names is unchanged.

