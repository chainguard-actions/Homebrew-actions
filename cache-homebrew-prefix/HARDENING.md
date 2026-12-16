<!-- markdownlint-disable -->

# Hardening Report: Homebrew--actions--cache-homebrew-prefix/2026.12.07.1

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **Homebrew--actions--cache-homebrew-prefix/2026.12.07.1** was hardened automatically. 3 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b) violation in step 'Compute available version hash': the workflow-controlled env var INSTALL (from inputs.install) is expanded without quotes in `for pkg in ${INSTALL}; do`. This is a for-loop, not a NAME=($VAR) array assignment with a shellcheck SC2086/SC2206 directive, so the exception does not cover it. An unquoted expansion is split on whitespace and glob characters are expanded against the working directory. A safer form is to parse the list with a shellcheck-annotated array assignment, e.g. `# shellcheck disable=SC2206` then `pkgs=(${INSTALL})`, and loop over "${pkgs[@]}".

Locations:

- `action.yml:119`

### script-injection (severity: high)

Rule (b) violation in step 'Install Homebrew formulae': `for token in ${raw_args}; do` expands raw_args without quotes. raw_args is copied directly from INSTALL (inputs.install), so it holds workflow-controlled data. Each token is checked against a regex after the split, but the unquoted expansion still splits and expands globs before that check runs. Use a shellcheck-annotated array assignment (`# shellcheck disable=SC2206` then `tokens=(${raw_args})`) and loop over "${tokens[@]}".

Locations:

- `action.yml:200`

### prior-fix (severity: high)

Carried forward from this version's previous harden, which fixed it; fix it again unless the code no longer has the problem. The previous harden changed action.yml without recording a finding for it, and this analysis reported nothing there. Re-apply its security changes unless the code no longer needs them. The previous patch:
```diff
diff --git a/cache-homebrew-prefix/action.yml b/cache-homebrew-prefix/action.yml
index 3349929..12a4b5d 100644
--- a/cache-homebrew-prefix/action.yml
+++ b/cache-homebrew-prefix/action.yml
@@ -116,7 +116,9 @@ runs:
             packages+=("${pkg}")
           done < <(brew bundle list --brews --file Brewfile)
         else
-          for pkg in ${INSTALL}; do
+          # shellcheck disable=SC2206
+          install_list=(${INSTALL})   # same split and glob as upstream's unquoted ${INSTALL}
+          for pkg in ${install_list[@]+"${install_list[@]}"}; do
             packages+=("${pkg}")
           done
         fi
@@ -197,7 +199,9 @@ runs:
         fi
 
         args=()
-        for token in ${raw_args}; do
+        # shellcheck disable=SC2206
+        raw_list=(${raw_args})   # same split and glob as upstream's unquoted ${raw_args}
+        for token in ${raw_list[@]+"${raw_list[@]}"}; do
           if [[ "${token}" = -* ]]; then
             echo "Options are not allowed in install list: ${token}" >&2
             exit 1

```

Locations:

- `action.yml`

## Iteration Notes

### Iteration 1

**Fixes applied:** script-injection, prior-fix

**Notes:**

In action.yml, two loops expanded the user-supplied install list unquoted: 'for pkg in ${INSTALL}' in the 'Compute available version hash' step and 'for token in ${raw_args}' in the 'Install Homebrew formulae' step. Each list is now loaded into an array first, with a shellcheck SC2206 comment, and the loop runs over the array with ${arr[@]+"${arr[@]}"}. That form keeps an empty list from tripping the steps' 'set -u' (the shell's unset-variable check) under older bash. This is the same change the previous harden made. Packages are still split on whitespace and glob patterns still expand, exactly as upstream's unquoted loop did, so behaviour is unchanged. The install step's checks that reject options and invalid package names are still there. Nothing was run to test this.

