<!-- markdownlint-disable -->

# Hardening Report: Homebrew--actions--setup-commit-signing/2026.12.07.1

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **Homebrew--actions--setup-commit-signing/2026.12.07.1** was hardened automatically. 3 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### suspicious-run-content (severity: high)

eval-dynamic: the 'Enable SSH agent' step runs `eval $(ssh-agent)`, which matches the pattern `eval\s+[\x60$]`. It executes the output of a command substitution as shell code. This is the usual way to start ssh-agent and is probably harmless here. A safer form is to parse the SSH_AUTH_SOCK and SSH_AGENT_PID values out of the ssh-agent output (or start it with `ssh-agent -a <socket>`), not eval the output.

Locations:

- `action.yml:25`

### eval-dynamic (severity: high)

Carried forward from this version's previous harden, which fixed it; fix it again unless the code no longer has the problem. suspicious-run-content (eval-dynamic): the 'Enable SSH agent' step runs `eval $(ssh-agent)`, which matches the pattern `eval\s+[\x60$]`. This is the usual way to start ssh-agent, but it runs whatever the command prints as shell code. A safer version starts the agent with a fixed socket, `ssh-agent -a "$SOCK"`, or reads SSH_AUTH_SOCK and SSH_AGENT_PID from the output with a parser instead of eval.

Locations:

- `action.yml:25`

### prior-fix (severity: high)

Carried forward from this version's previous harden, which fixed it; fix it again unless the code no longer has the problem. The previous harden changed action.yml without recording a finding for it, and this analysis reported nothing there. Re-apply its security changes unless the code no longer needs them. The previous patch:
```diff
diff --git a/setup-commit-signing/action.yml b/setup-commit-signing/action.yml
index 997b033..79d79b8 100644
--- a/setup-commit-signing/action.yml
+++ b/setup-commit-signing/action.yml
@@ -23,7 +23,15 @@ runs:
 
     - name: Enable SSH agent
       run: | # zizmor: ignore[github-env]
-        eval $(ssh-agent)
+        agent_output="$(ssh-agent -s)"
+        SSH_AUTH_SOCK="$(printf '%s\n' "$agent_output" | sed -n 's/^SSH_AUTH_SOCK=\([^;]*\);.*/\1/p' | head -n1 | tr -d '\n\r')"
+        SSH_AGENT_PID="$(printf '%s\n' "$agent_output" | sed -n 's/^SSH_AGENT_PID=\([0-9]*\);.*/\1/p' | head -n1 | tr -d '\n\r')"
+        if [ -z "$SSH_AUTH_SOCK" ] || [ -z "$SSH_AGENT_PID" ]; then
+          echo "::error::Failed to parse ssh-agent output"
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

**Fixes applied:** suspicious-run-content, eval-dynamic, prior-fix

**Notes:**

Replaced `eval $(ssh-agent)` in the 'Enable SSH agent' step with the previous harden's version: the step now runs `ssh-agent -s`, pulls SSH_AUTH_SOCK and SSH_AGENT_PID out of its output with sed, removes newlines, fails if either value is empty, then writes both to GITHUB_ENV as before. Not tested yet; the code is the same as the previous harden.

