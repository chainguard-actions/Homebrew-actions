<!-- markdownlint-disable -->

# Hardening Report: Homebrew--actions--setup-ruby/2026.12.07.1

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **Homebrew--actions--setup-ruby/2026.12.07.1** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

Step 'Configure Bundler cache' writes values derived from workflow-controlled data to $GITHUB_OUTPUT without the `printf '%s' ... | tr -d '\n\r'` step first. The values are RUBY_VERSION and PORTABLE_RUBY, which come from steps.setup.outputs.*, and RUNNER_OS and RUNNER_ARCH, which are inherited process env vars. All four go into cache_prefix, which is then written with `echo "cache-key=${cache_prefix}-${source_hash}" >> "${GITHUB_OUTPUT}"` and `echo "restore-key=${cache_prefix}-" >> "${GITHUB_OUTPUT}"`. bundle_path is also written as-is; it comes from $(pwd), and the working directory is set by inputs.working-directory. Strip newlines from each value before writing it.

Locations:

- `action.yml:152`
- `action.yml:153`
- `action.yml:154`

### prior-fix (severity: high)

Carried forward from this version's previous harden, which fixed it; fix it again unless the code no longer has the problem. The previous harden changed action.yml without recording a finding for it, and this analysis reported nothing there. Re-apply its security changes unless the code no longer needs them. The previous patch:
```diff
diff --git a/setup-ruby/action.yml b/setup-ruby/action.yml
index ba4634a..7b64a5a 100644
--- a/setup-ruby/action.yml
+++ b/setup-ruby/action.yml
@@ -137,6 +137,9 @@ runs:
         bundle_path="$(pwd)/vendor/bundle"
         cache_prefix="setup-ruby-${RUNNER_OS}-${RUNNER_ARCH}-${RUBY_VERSION}-${PORTABLE_RUBY}-${ruby_prefix_hash}"
 
+        bundle_path="$(printf '%s' "${bundle_path}" | tr -d '\n\r')"
+        cache_prefix="$(printf '%s' "${cache_prefix}" | tr -d '\n\r')"
+
         echo "bundle-path=${bundle_path}" >> "${GITHUB_OUTPUT}"
         echo "cache-key=${cache_prefix}-${source_hash}" >> "${GITHUB_OUTPUT}"
         echo "restore-key=${cache_prefix}-" >> "${GITHUB_OUTPUT}"

```

Locations:

- `action.yml`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection, prior-fix

**Notes:**

In action.yml, the 'Configure Bundler cache' step now runs `printf '%s' ... | tr -d '\n\r'` to strip newlines before anything is written to $GITHUB_OUTPUT. This covers RUNNER_OS, RUNNER_ARCH, RUBY_VERSION, PORTABLE_RUBY, bundle_path, cache_prefix and source_hash. This also re-applies the previous harden's patch. The `$(pwd)` result is now saved to a variable first. Nothing was run to test the change. Separately, the 'Set up Homebrew' step has `uses: $/setup-homebrew`, which looks malformed and may not work at runtime. It is outside these findings, so I left it unchanged.

