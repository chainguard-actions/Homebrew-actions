<!-- markdownlint-disable -->

# Hardening Report: Homebrew--actions--setup-ruby/2026.11.30.1

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **Homebrew--actions--setup-ruby/2026.11.30.1** was hardened automatically. 2 finding(s) were identified and resolved across 2 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

The 'Configure Bundler cache' step builds cache_prefix from workflow-controlled values: RUBY_VERSION and PORTABLE_RUBY (both from steps.setup.outputs.*) and the inherited RUNNER_OS/RUNNER_ARCH env vars. It then writes cache_prefix to $GITHUB_OUTPUT with `echo "cache-key=${cache_prefix}-${source_hash}" >> "${GITHUB_OUTPUT}"` and `echo "restore-key=${cache_prefix}-" >> "${GITHUB_OUTPUT}"`. Newlines are not stripped first with printf '%s' ... | tr -d '\n\r', so a value containing a newline could add extra output entries.

Locations:

- `action.yml:138`
- `action.yml:141`
- `action.yml:142`

### prior-fix (severity: high)

Carried forward from this version's previous harden, which fixed it; fix it again unless the code no longer has the problem. The previous harden changed action.yml without recording a finding for it, and this analysis reported nothing there. Re-apply its security changes unless the code no longer needs them. The previous patch:
```diff
diff --git a/setup-ruby/action.yml b/setup-ruby/action.yml
index ba4634a..b71bc96 100644
--- a/setup-ruby/action.yml
+++ b/setup-ruby/action.yml
@@ -137,14 +137,18 @@ runs:
         bundle_path="$(pwd)/vendor/bundle"
         cache_prefix="setup-ruby-${RUNNER_OS}-${RUNNER_ARCH}-${RUBY_VERSION}-${PORTABLE_RUBY}-${ruby_prefix_hash}"
 
-        echo "bundle-path=${bundle_path}" >> "${GITHUB_OUTPUT}"
-        echo "cache-key=${cache_prefix}-${source_hash}" >> "${GITHUB_OUTPUT}"
-        echo "restore-key=${cache_prefix}-" >> "${GITHUB_OUTPUT}"
+        safe_bundle_path="$(printf '%s' "${bundle_path}" | tr -d '\n\r')"
+        safe_cache_prefix="$(printf '%s' "${cache_prefix}" | tr -d '\n\r')"
+        safe_source_hash="$(printf '%s' "${source_hash}" | tr -d '\n\r')"
+
+        echo "bundle-path=${safe_bundle_path}" >> "${GITHUB_OUTPUT}"
+        echo "cache-key=${safe_cache_prefix}-${safe_source_hash}" >> "${GITHUB_OUTPUT}"
+        echo "restore-key=${safe_cache_prefix}-" >> "${GITHUB_OUTPUT}"
 
     - name: Cache Bundler gems
       if: inputs.bundler-cache == 'true'
       id: bundler-cache
       uses: actions/cache@55cc8345863c7cc4c66a329aec7e433d2d1c52a9 # v6.1.0
       with:
         path: ${{ steps.bundler-cache-config.outputs.bundle-path }}
         key: ${{ steps.bundler-cache-config.outputs.cache-key }}

```

Locations:

- `action.yml`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection, prior-fix

**Notes:**

In the 'Configure Bundler cache' step of action.yml, newlines and carriage returns are now stripped from bundle_path, cache_prefix and source_hash with printf '%s' | tr -d '\n\r' before they are written to $GITHUB_OUTPUT. This puts back the change from the previous harden, and it covers the bundle-path, cache-key and restore-key outputs. Each value is assigned first and then cleaned, so the step's existing errexit/pipefail checks still work. Nothing was tested. Separately, the 'Set up Homebrew' step uses an odd reference, 'uses: $/setup-homebrew'. It looks like it was rewritten before this pass, and I left it alone.

### Iteration 2

**Fixes applied:** github-env-injection

**Notes:**

I fixed the 'Set up Ruby' step in action.yml. It now strips newlines and carriage returns from ruby_path, ruby_version, ruby_bin and ruby_prefix before writing them to $GITHUB_OUTPUT and $GITHUB_PATH. Each value goes through `printf '%s' ... | tr -d '\n\r'` into a separate safe_* variable. The commands that produce the values are still captured in plain assignments first, so a failing `brew --repository`, `brew --prefix ruby` or ruby call still stops the step under the existing `-euo pipefail` shell. I also removed the zizmor ignore comment, since it called these 'fixed values' and they come from command output. Nothing was run or tested; the change was only edited into the file. I left the odd `uses: $/setup-homebrew` line as it was, because it wasn't part of this finding.

