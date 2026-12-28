<!-- markdownlint-disable -->

# Hardening Report: Homebrew--actions--cache-homebrew-prefix/2026.12.28.1

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **Homebrew--actions--cache-homebrew-prefix/2026.12.28.1** was hardened automatically. 2 finding(s) were identified and resolved across 2 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b): in the 'Compute available version hash' step, the workflow-controlled env var INSTALL (from inputs.install) is expanded without quotes: `for pkg in ${INSTALL}; do`. This is a for-loop, not an array assignment, and no shellcheck directive covers it, so the array exemption does not apply. The unquoted value goes through word splitting and glob expansion, so a value such as `*` pulls in file names from the working directory.

Locations:

- `action.yml:119`

### script-injection (severity: high)

Rule (b): in the 'Install Homebrew formulae' step, raw_args (copied from INSTALL, which comes from inputs.install) is expanded without quotes: `for token in ${raw_args}; do`. The regex check on each token runs only after glob expansion, so glob characters in the input are expanded against the filesystem before validation.

Locations:

- `action.yml:200`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection

**Notes:**

Swapped the two unquoted for-loops over ${INSTALL} and ${raw_args} in action.yml for a split that does no glob expansion: IFS=$' \t\n' read -r -d '' -a arr < <(printf '%s' "$VAR") || true, then a loop over the quoted array ("${arr[@]+"${arr[@]}"}"). The '|| true' is needed because read -d '' returns non-zero at end of input, which would stop the step under errexit. The array guard keeps 'set -u' from failing on an empty array in bash 3.2 on macOS runners. The input is still split on spaces, tabs and newlines as before. The only change is that '*' and other glob characters now reach the existing package-name checks as literal text instead of being expanded against the working directory first. I haven't run the changed steps.

### Iteration 1

**Fixes applied:** publish-gate

**Notes:**

In action.yml, two splits of the install list used `read -a`, which splits on whitespace but never expands globs, unlike upstream. Both now use an unquoted array assignment, which matches upstream: `install_list=($INSTALL)` in the version-hash step and `raw_list=($raw_args)` in the install step, each with a `# shellcheck disable=SC2086` line. The code that reads the arrays afterwards is unchanged: the `"${arr[@]+...}"` expansions that keep `set -u` happy with an empty list, and the install step's check that rejects option-style and invalid package names. Nothing else was changed, and I haven't run the action or re-run the publish checks after the edit.

