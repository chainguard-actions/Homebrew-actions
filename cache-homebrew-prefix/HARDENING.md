<!-- markdownlint-disable -->

# Hardening Report: Homebrew--actions--cache-homebrew-prefix/2026.12.07.1

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **Homebrew--actions--cache-homebrew-prefix/2026.12.07.1** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b): in the 'Compute available version hash' step, the workflow-controlled env var INSTALL (from inputs.install) is expanded without quotes: `for pkg in ${INSTALL}; do`. This line is a for-loop, not an array assignment with a shellcheck SC2086/SC2206 directive, so the exemption does not cover it. The shell splits the value on whitespace and expands glob characters. It cannot run commands, but the expansion is still unquoted.

Locations:

- `action.yml:119`

### script-injection (severity: high)

Rule (b): in the 'Install Homebrew formulae' step, raw_args (copied from INSTALL / inputs.install) is expanded without quotes: `for token in ${raw_args}; do`. The shell splits the value on whitespace and expands glob characters before the per-token regex check runs. It is not an exempt array assignment with a shellcheck directive.

Locations:

- `action.yml:200`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

I fixed both script-injection findings in action.yml. The steps no longer loop over the raw input text. In 'Compute available version hash' and 'Install Homebrew formulae', the INSTALL input (and raw_args, its copy) is first split into an array with an unquoted assignment marked with a shellcheck SC2206 directive. This splits on whitespace and expands globs exactly as upstream's loop did. The loops then run over the quoted array elements. The array is written as ${arr[@]+"${arr[@]}"} because the steps run with -u, and macOS ships bash 3.2, which stops with an 'unbound variable' error on an empty array. With the guard, an empty install list still reaches upstream's own 'No packages' error. The per-token checks are unchanged. Nothing was run or tested.

