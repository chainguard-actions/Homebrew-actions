<!-- markdownlint-disable -->

# Hardening Report: Homebrew--actions--cache-homebrew-prefix/2026.11.30.1

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **Homebrew--actions--cache-homebrew-prefix/2026.11.30.1** was hardened automatically. 3 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### script-injection (severity: high)

Rule (b) violation in the 'Compute available version hash' step: `for pkg in ${INSTALL}; do` expands INSTALL (from inputs.install) without quotes. This is a for-loop, not a NAME=($VAR) array assignment with a shellcheck directive, so the documented exception does not cover it. The value is word-split and glob-expanded. Fix: split it safely, for example with `set -f` before the loop or by reading the list into an array.

Locations:

- `action.yml:119`

### script-injection (severity: high)

Rule (b) violation in the 'Install Homebrew formulae' step: `for token in ${raw_args}; do` expands raw_args (copied from INSTALL / inputs.install) without quotes. Each token is checked against a regex afterwards, but the glob expansion happens before that check. The array-assignment exception does not apply to a for-loop.

Locations:

- `action.yml:200`

### prior-fix (severity: high)

Carried forward from this version's previous harden, which fixed it; fix it again unless the code no longer has the problem. The previous harden changed action.yml without recording a finding for it, and this analysis reported nothing there. Re-apply its security changes unless the code no longer needs them. The previous patch:
```diff
diff --git a/cache-homebrew-prefix/action.yml b/cache-homebrew-prefix/action.yml
index 3349929..67e2907 100644
--- a/cache-homebrew-prefix/action.yml
+++ b/cache-homebrew-prefix/action.yml
@@ -116,7 +116,9 @@ runs:
             packages+=("${pkg}")
           done < <(brew bundle list --brews --file Brewfile)
         else
-          for pkg in ${INSTALL}; do
+          # shellcheck disable=SC2086,SC2206
+          install_list=(${INSTALL})   # same split and glob as upstream's unquoted ${INSTALL}
+          for pkg in ${install_list[@]+"${install_list[@]}"}; do
             packages+=("${pkg}")
           done
         fi
@@ -197,7 +199,9 @@ runs:
         fi
 
         args=()
-        for token in ${raw_args}; do
+        # shellcheck disable=SC2086,SC2206
+        raw_tokens=(${raw_args})   # same split and glob as upstream's unquoted ${raw_args}
+        for token in ${raw_tokens[@]+"${raw_tokens[@]}"}; do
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

I fixed both unquoted for-loops in action.yml by putting back the previous harden's change. The 'Compute available version hash' step loops over `${INSTALL}` and the 'Install Homebrew formulae' step loops over `${raw_args}`. Each step now splits its value with an unquoted array assignment (`install_list=(${INSTALL})` and `raw_tokens=(${raw_args})`), marked with a shellcheck disable comment, and loops over the quoted array. The `${arr[@]+...}` form keeps an empty list from erroring under `set -u` on bash 3.2 (macOS). The split and glob behaviour is the same as upstream's: the findings suggested `set -f` or reading into an array, but those would stop globbing, so I used the documented array form instead. Nothing was run or tested.

