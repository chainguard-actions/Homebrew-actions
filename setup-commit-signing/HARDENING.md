<!-- markdownlint-disable -->

# Hardening Report: Homebrew--actions--setup-commit-signing/2026.11.30.1

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **Homebrew--actions--setup-commit-signing/2026.11.30.1** was hardened automatically. 2 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### suspicious-run-content (severity: high)

eval-dynamic: the 'Enable SSH agent' step runs `eval $(ssh-agent)`, which matches the pattern `eval\s+[\x60$]`. The output of ssh-agent is normally trusted, but this check is based on the pattern itself. A safer way: start the agent with a known socket and set the variables yourself, e.g. `ssh-agent -a "$RUNNER_TEMP/ssh-agent.sock"`, then `SSH_AUTH_SOCK="$RUNNER_TEMP/ssh-agent.sock"`. You can also read SSH_AUTH_SOCK and SSH_AGENT_PID out of the ssh-agent output with a fixed parser instead of eval.

Locations:

- `action.yml:25`

### prior-fix (severity: high)

Carried forward from this version's previous harden, which fixed it; fix it again unless the code no longer has the problem. The previous harden changed action.yml without recording a finding for it, and this analysis reported nothing there. Re-apply its security changes unless the code no longer needs them. The previous patch:
```diff
diff --git a/setup-commit-signing/action.yml b/setup-commit-signing/action.yml
index 997b033..4ea4112 100644
--- a/setup-commit-signing/action.yml
+++ b/setup-commit-signing/action.yml
@@ -23,7 +23,15 @@ runs:
 
     - name: Enable SSH agent
       run: | # zizmor: ignore[github-env]
-        eval $(ssh-agent)
+        agent_output="$(ssh-agent -s)"
+        SSH_AUTH_SOCK="$(printf '%s\n' "$agent_output" | sed -n 's/^SSH_AUTH_SOCK=\([^;]*\);.*/\1/p')"
+        SSH_AGENT_PID="$(printf '%s\n' "$agent_output" | sed -n 's/^SSH_AGENT_PID=\([0-9]*\);.*/\1/p')"
+        if [ -z "$SSH_AUTH_SOCK" ] || [ -z "$SSH_AGENT_PID" ]; then
+          echo "::error::Failed to parse ssh-agent output" >&2
+          exit 1
+        fi
+        export SSH_AUTH_SOCK SSH_AGENT_PID
+        echo "Agent pid ${SSH_AGENT_PID}"
 
         echo "SSH_AUTH_SOCK=${SSH_AUTH_SOCK}" >> ${GITHUB_ENV}
         echo "SSH_AGENT_PID=${SSH_AGENT_PID}" >> ${GITHUB_ENV}

```

Locations:

- `action.yml`

## Iteration Notes

### Iteration 1

**Fixes applied:** suspicious-run-content, prior-fix

**Notes:**

In action.yml, I removed `eval $(ssh-agent)` from the 'Enable SSH agent' step. The step now runs `ssh-agent -s`, pulls SSH_AUTH_SOCK and SSH_AGENT_PID out of its output with fixed sed patterns, exports them, and prints the agent pid as `eval` did before. If either value is missing, the step reports an error and stops. This is the same change the previous harden made. The step still writes both values to GITHUB_ENV as upstream did. I made no other changes and did not run the action to test it.

