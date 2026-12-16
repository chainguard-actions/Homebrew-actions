<!-- markdownlint-disable -->

# Hardening Report: Homebrew--actions--pre-build/2026.11.30.1

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **Homebrew--actions--pre-build/2026.11.30.1** was hardened automatically. 3 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

Step 'Set up bottles directory' writes bottle_specifier to $GITHUB_OUTPUT. On macOS the value is built from MACOS_VERSION and ARCH, which come from steps.setup-cache.outputs.* through env. The write `echo "bottle_specifier=$bottle_specifier" >> "$GITHUB_OUTPUT"` has no `printf '%s' ... | tr -d '\n\r'` step before it. A value with a newline in it could add extra output lines.

Locations:

- `action.yml:85`

### github-env-injection (severity: high)

Step 'Set up RubyGems cache' writes cache_key_prefix to $GITHUB_OUTPUT. On non-macOS runners the value is the RUNNER_OS process env var, which the composite action inherits from its environment and does not compute itself. The write `echo "cache_key_prefix=${cache_key_prefix}" >> "${GITHUB_OUTPUT}"` is not sanitized with `printf '%s' ... | tr -d '\n\r'`.

Locations:

- `action.yml:50`

### prior-fix (severity: high)

Carried forward from this version's previous harden, which fixed it; fix it again unless the code no longer has the problem. The previous harden changed action.yml without recording a finding for it, and this analysis reported nothing there. Re-apply its security changes unless the code no longer needs them. The previous patch:
```diff
diff --git a/pre-build/action.yml b/pre-build/action.yml
index 76fda41..8126a4d 100644
--- a/pre-build/action.yml
+++ b/pre-build/action.yml
@@ -82,7 +82,8 @@ runs:
           bottle_specifier="{macos-${MACOS_VERSION},${MACOS_VERSION}-${ARCH}}"
         fi
 
-        echo "bottle_specifier=$bottle_specifier" >> "$GITHUB_OUTPUT"
+        safe_bottle_specifier="$(printf '%s' "$bottle_specifier" | tr -d '\n\r')"
+        echo "bottle_specifier=$safe_bottle_specifier" >> "$GITHUB_OUTPUT"
       shell: /bin/bash -euo pipefail {0}
       env:
         BOTTLES_DIR: ${{ inputs.bottles-directory }}

```

Locations:

- `action.yml`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection, prior-fix

**Notes:**

I fixed both GITHUB_OUTPUT writes in action.yml. Each value now goes through printf '%s' ... | tr -d '\n\r' before it is written. In 'Set up RubyGems cache' that covers cache_key_prefix, plus macos_version and arch for the same reason. In 'Set up bottles directory' it covers bottle_specifier, which re-applies the previous harden's patch. The command substitutions run under bash -euo pipefail, so an error inside them still stops the step. Nothing was run or tested. Not changed: the line 'uses: $/setup-homebrew' looks broken (the part before '/setup-homebrew' is missing) and probably needs checking against upstream, but it was not in the findings.

