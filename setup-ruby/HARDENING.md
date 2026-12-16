<!-- markdownlint-disable -->

# Hardening Report: Homebrew--actions--setup-ruby/2026.12.14.1

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **Homebrew--actions--setup-ruby/2026.12.14.1** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### github-env-injection (severity: high)

The 'Configure Bundler cache' step writes values that come from outside this step to $GITHUB_OUTPUT without first running printf '%s' ... | tr -d '\n\r'. RUBY_VERSION and PORTABLE_RUBY are steps.setup.outputs.*, and RUNNER_OS / RUNNER_ARCH are env vars the step inherits rather than sets. All four are combined into cache_prefix. bundle_path is built from $(pwd), which depends on the working-directory input. These values are then written with: echo "bundle-path=${bundle_path}" >> "${GITHUB_OUTPUT}", echo "cache-key=${cache_prefix}-${source_hash}" >> "${GITHUB_OUTPUT}" and echo "restore-key=${cache_prefix}-" >> "${GITHUB_OUTPUT}". If any of them contains a newline, it can add extra output entries. Fix: strip newlines from each value (printf '%s' "$v" | tr -d '\n\r') right before it is written.

Locations:

- `action.yml:143`

### prior-fix (severity: high)

Carried forward from this version's previous harden, which fixed it; fix it again unless the code no longer has the problem. The previous harden changed action.yml without recording a finding for it, and this analysis reported nothing there. Re-apply its security changes unless the code no longer needs them. The previous patch:
```diff
diff --git a/setup-ruby/action.yml b/setup-ruby/action.yml
index ba4634a..3ce6530 100644
--- a/setup-ruby/action.yml
+++ b/setup-ruby/action.yml
@@ -134,8 +134,11 @@ runs:
           ruby_prefix_hash="$(printf '%s' "${RUBY_PREFIX}" | shasum -a 256 | awk '{print $1}')"
         fi
 
-        bundle_path="$(pwd)/vendor/bundle"
-        cache_prefix="setup-ruby-${RUNNER_OS}-${RUNNER_ARCH}-${RUBY_VERSION}-${PORTABLE_RUBY}-${ruby_prefix_hash}"
+        raw_bundle_path="$(pwd)/vendor/bundle"
+        bundle_path="$(printf '%s' "${raw_bundle_path}" | tr -d '\n\r')"
+        raw_cache_prefix="setup-ruby-${RUNNER_OS}-${RUNNER_ARCH}-${RUBY_VERSION}-${PORTABLE_RUBY}-${ruby_prefix_hash}"
+        cache_prefix="$(printf '%s' "${raw_cache_prefix}" | tr -d '\n\r')"
+        source_hash="$(printf '%s' "${source_hash}" | tr -d '\n\r')"
 
         echo "bundle-path=${bundle_path}" >> "${GITHUB_OUTPUT}"
         echo "cache-key=${cache_prefix}-${source_hash}" >> "${GITHUB_OUTPUT}"

```

Locations:

- `action.yml`

## Iteration Notes

### Iteration 1

**Fixes applied:** github-env-injection, prior-fix

**Notes:**

In action.yml, I changed the 'Configure Bundler cache' step to strip newlines before anything reaches $GITHUB_OUTPUT. Each value now goes through printf '%s' | tr -d '\n\r' right before the echo that writes it: bundle_path (built from $(pwd)), cache_prefix (built from RUNNER_OS, RUNNER_ARCH, RUBY_VERSION and PORTABLE_RUBY) and source_hash. This is the same change the previous harden made. Each command runs on its own line and the step's shell is 'bash -euo pipefail', so a failing command still stops the step. I made no other changes and did not run the action.

