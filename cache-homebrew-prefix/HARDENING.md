<!-- markdownlint-disable -->

# Hardening Report: Homebrew--actions--cache-homebrew-prefix/2026.12.14.1

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **Homebrew--actions--cache-homebrew-prefix/2026.12.14.1** was hardened automatically. 3 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b) violation in step 'Compute available version hash': the env var INSTALL, which comes from inputs.install, is expanded without quotes in `for pkg in ${INSTALL}; do`. The shell word-splits and glob-expands the value. This is a for-loop, not a NAME=($VAR) array assignment with a shellcheck SC2086/SC2206 directive, so the exemption does not apply.

Locations:

- `action.yml:119`

### script-injection (severity: high)

Rule (b) violation in step 'Install Homebrew formulae': raw_args comes from the INSTALL env var (inputs.install) and is expanded without quotes in `for token in ${raw_args}; do`. The shell word-splits and glob-expands the value before the per-token regex check runs. This is not an exempt shellcheck-annotated array assignment.

Locations:

- `action.yml:200`

### prior-fix (severity: high)

Carried forward from this version's previous harden, which fixed it; fix it again unless the code no longer has the problem. The previous harden changed action.yml without recording a finding for it, and this analysis reported nothing there. Re-apply its security changes unless the code no longer needs them. The previous patch:
```diff
diff --git a/cache-homebrew-prefix/action.yml b/cache-homebrew-prefix/action.yml
index 3349929..21a2864 100644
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
@@ -193,11 +195,12 @@ runs:
           fi
           exit 0
         else
-          raw_args="${INSTALL}"
+          # shellcheck disable=SC2206
+          raw_args=(${INSTALL})   # same split and glob as upstream's unquoted ${raw_args}
         fi
 
         args=()
-        for token in ${raw_args}; do
+        for token in ${raw_args[@]+"${raw_args[@]}"}; do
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

I fixed both flagged loops in action.yml by putting back the change the previous harden had made. In the 'Compute available version hash' step and the 'Install Homebrew formulae' step, the loops used to expand INSTALL unquoted (`for x in ${INSTALL}` / `for token in ${raw_args}`). Each step now first copies the list into an array with a shellcheck SC2206 note (`arr=(${INSTALL})`). That splits on whitespace and expands globs exactly as upstream did. The loop then goes over `${arr[@]+"${arr[@]}"}`, so each package stays a separate, quoted item. That form also avoids an 'unbound variable' error when the list is empty, since these steps run with `set -u`, including under the older bash on macOS runners. Upstream's checks are unchanged: an empty install list still fails, and each token is still rejected if it starts with '-' or doesn't match the allowed package-name pattern. Nothing was run to test this.

