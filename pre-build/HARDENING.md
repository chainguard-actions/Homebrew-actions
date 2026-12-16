<!-- markdownlint-disable -->

# Hardening Report: Homebrew--actions--pre-build/2026.12.07.1

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **Homebrew--actions--pre-build/2026.12.07.1** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

Step 'Set up bottles directory' builds bottle_specifier from MACOS_VERSION and ARCH, which come from env vars set to ${{ steps.setup-cache.outputs.macos_version }} and ${{ steps.setup-cache.outputs.arch }}. It then writes the value to $GITHUB_OUTPUT with `echo "bottle_specifier=$bottle_specifier" >> "$GITHUB_OUTPUT"` and never strips newlines with `printf '%s' ... | tr -d '\n\r'`. The check treats step outputs as untrusted, so a newline in either value would add extra output entries.

Locations:

- `action.yml:88`

### prior-fix (severity: high)

Carried forward from this version's previous harden, which fixed it; fix it again unless the code no longer has the problem. The previous harden changed action.yml without recording a finding for it, and this analysis reported nothing there. Re-apply its security changes unless the code no longer needs them. The previous patch:
```diff
diff --git a/pre-build/action.yml b/pre-build/action.yml
index 76fda41..8818896 100644
--- a/pre-build/action.yml
+++ b/pre-build/action.yml
@@ -47,13 +47,16 @@ runs:
           arch="$(uname -m)"
           cache_key_prefix="${macos_version}-${arch}"
         fi
-        echo "cache_key_prefix=${cache_key_prefix}" >> "${GITHUB_OUTPUT}"
-        echo "macos_version=${macos_version:-}" >> "${GITHUB_OUTPUT}"
-        echo "arch=${arch:-}" >> "${GITHUB_OUTPUT}"
+        safe_cache_key_prefix="$(printf '%s' "$cache_key_prefix" | tr -d '\n\r')"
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

Both fixes are in action.yml. In the 'Set up bottles directory' step, bottle_specifier now has newlines and carriage returns stripped (printf '%s' ... | tr -d '\n\r') before it is written to $GITHUB_OUTPUT. I also re-applied the previous harden's change to the 'Set up RubyGems cache' step: cache_key_prefix, macos_version and arch get the same stripping before they are written. Nothing was run or tested after the edits. The 'uses: $/setup-homebrew' line looks malformed, but no finding covers it, so I left it alone.

