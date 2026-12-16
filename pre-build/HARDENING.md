<!-- markdownlint-disable -->

# Hardening Report: Homebrew--actions--pre-build/2026.12.14.1

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **Homebrew--actions--pre-build/2026.12.14.1** was hardened automatically. 3 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

Step 'Set up bottles directory' writes bottle_specifier to $GITHUB_OUTPUT without sanitising it first. The value is built from MACOS_VERSION and ARCH, which come from steps.setup-cache.outputs.* (untrusted per the check's scope). Offending line: echo "bottle_specifier=$bottle_specifier" >> "$GITHUB_OUTPUT". Fix: strip newlines with printf '%s' "$bottle_specifier" | tr -d '\n\r' before the write.

Locations:

- `action.yml:87`

### github-env-injection (severity: high)

Step 'Set up RubyGems cache' writes cache_key_prefix to $GITHUB_OUTPUT without sanitising it first. On non-macOS runners the value is the inherited process env var RUNNER_OS, which this script reads but does not set. Offending line: echo "cache_key_prefix=${cache_key_prefix}" >> "${GITHUB_OUTPUT}". Fix: apply printf '%s' ... | tr -d '\n\r' before writing.

Locations:

- `action.yml:50`

### prior-fix (severity: high)

Carried forward from this version's previous harden, which fixed it; fix it again unless the code no longer has the problem. The previous harden changed action.yml without recording a finding for it, and this analysis reported nothing there. Re-apply its security changes unless the code no longer needs them. The previous patch:
```diff
diff --git a/pre-build/action.yml b/pre-build/action.yml
index 76fda41..e9ab5a3 100644
--- a/pre-build/action.yml
+++ b/pre-build/action.yml
@@ -47,13 +47,16 @@ runs:
           arch="$(uname -m)"
           cache_key_prefix="${macos_version}-${arch}"
         fi
-        echo "cache_key_prefix=${cache_key_prefix}" >> "${GITHUB_OUTPUT}"
-        echo "macos_version=${macos_version:-}" >> "${GITHUB_OUTPUT}"
-        echo "arch=${arch:-}" >> "${GITHUB_OUTPUT}"
+        safe_cache_key_prefix="$(printf '%s' "${cache_key_prefix}" | tr -d '\n\r')"
+        safe_macos_version="$(printf '%s' "${macos_version:-}" | tr -d '\n\r')"
+        safe_arch="$(printf '%s' "${arch:-}" | tr -d '\n\r')"
+        echo "cache_key_prefix=${safe_cache_key_prefix}" >> "${GITHUB_OUTPUT}"
+        echo "macos_version=${safe_macos_version}" >> "${GITHUB_OUTPUT}"
+        echo "arch=${safe_arch}" >> "${GITHUB_OUTPUT}"
 
     - name: Cache Homebrew Bundler RubyGems
       id: cache
       uses: actions/cache/restore@55cc8345863c7cc4c66a329aec7e433d2d1c52a9 # v6.1.0
       with:
         path: ${{ steps.set-up-homebrew.outputs.gems-path }}
         key: ${{ steps.setup-cache.outputs.cache_key_prefix }}-rubygems-${{ steps.set-up-homebrew.outputs.gems-hash }}
@@ -82,7 +85,8 @@ runs:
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

Edited action.yml so every value written to $GITHUB_OUTPUT has newlines stripped first (printf '%s' ... | tr -d '\n\r'). In the 'Set up RubyGems cache' step this covers cache_key_prefix, macos_version and arch. In the 'Set up bottles directory' step it covers bottle_specifier. This puts back what the previous harden did. Each value is still captured on its own line, so no command's exit status is hidden. Nothing was tested. Separate from these findings: the 'Set up Homebrew' step reads 'uses: $/setup-homebrew', which doesn't look like a valid uses: reference and may stop the step from resolving. I didn't change it because no finding covered it and I couldn't tell what it should be; it needs checking.

