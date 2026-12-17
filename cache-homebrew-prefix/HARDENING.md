<!-- markdownlint-disable -->

# Hardening Report: Homebrew--actions--cache-homebrew-prefix/2026.12.16.1

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **Homebrew--actions--cache-homebrew-prefix/2026.12.16.1** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b) violation in the 'Compute available version hash' step: env var INSTALL (from inputs.install) is expanded unquoted in `for pkg in ${INSTALL}; do`. The unquoted expansion goes through word splitting and glob expansion. It is not the exempted NAME=($VAR) array form with a shellcheck SC2086/SC2206 directive.

Locations:

- `action.yml:119`

### script-injection (severity: high)

Rule (b) violation in the 'Install Homebrew formulae' step: raw_args (copied from INSTALL / inputs.install) is expanded unquoted in `for token in ${raw_args}; do`. Each token is validated afterwards, but the unquoted expansion still goes through word splitting and glob expansion. It is not the exempted array-assignment form with a shellcheck directive.

Locations:

- `action.yml:200`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

I fixed both script-injection findings in action.yml. Both steps looped straight over an unquoted variable (`for pkg in ${INSTALL}` and `for token in ${raw_args}`). Each one now first builds a list with the allowed form, `install_list=(${INSTALL})` and `raw_tokens=(${raw_args})`, with a `# shellcheck disable=SC2206` comment above it, and then loops over that list. This splits the input on whitespace and expands wildcards the same way upstream did. The loops read the list as ${arr[@]+"${arr[@]}"}, so that when the install input is empty on macOS (bash 3.2 with `-u` set), the step reaches upstream's 'No packages' error instead of stopping on an 'unbound variable' error. The package-name checks and everything else in both steps are unchanged. I haven't run the action to test the change.

