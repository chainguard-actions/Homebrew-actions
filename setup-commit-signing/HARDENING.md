<!-- markdownlint-disable -->

# Hardening Report: Homebrew--actions--setup-commit-signing/2026.12.14.1

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **Homebrew--actions--setup-commit-signing/2026.12.14.1** was hardened automatically. 3 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### suspicious-run-content (severity: high)

eval-dynamic: the 'Enable SSH agent' step runs `eval $(ssh-agent)`, which matches the pattern `eval\s+[\x60$]`. Using eval on command substitution makes the shell run whatever the command prints. Safer option: parse the output of `ssh-agent -s` explicitly, or start the agent with a fixed socket (`ssh-agent -a "$SOCK"`) and set SSH_AUTH_SOCK yourself.

Locations:

- `action.yml:26`

### eval-dynamic (severity: high)

Carried forward from this version's previous harden, which fixed it; fix it again unless the code no longer has the problem. suspicious-run-content (c) eval-dynamic: the 'Enable SSH agent' step runs `eval $(ssh-agent)`, which matches the pattern `eval\s+[\x60$]`. This step uses eval on command substitution to build and run shell commands. Here the output comes from ssh-agent, which is normally harmless, but the check fails on this pattern. A safer way is to parse the output yourself, for example by reading SSH_AUTH_SOCK and SSH_AGENT_PID from the ssh-agent output with grep or sed, or by running `ssh-agent -a "$sock"` with a socket path you choose.

Locations:

- `action.yml:26`

### prior-fix (severity: high)

Carried forward from this version's previous harden, which fixed it; fix it again unless the code no longer has the problem. The previous harden changed action.yml without recording a finding for it, and this analysis reported nothing there. Re-apply its security changes unless the code no longer needs them. The previous patch:
```diff
diff --git a/setup-commit-signing/action.yml b/setup-commit-signing/action.yml
index 997b033..5b9723a 100644
--- a/setup-commit-signing/action.yml
+++ b/setup-commit-signing/action.yml
@@ -23,7 +23,11 @@ runs:
 
     - name: Enable SSH agent
       run: | # zizmor: ignore[github-env]
-        eval $(ssh-agent)
+        agent_out="$(ssh-agent -s)"
+        SSH_AUTH_SOCK="$(printf '%s\n' "$agent_out" | sed -n 's/^SSH_AUTH_SOCK=\([^;]*\);.*/\1/p')"
+        SSH_AGENT_PID="$(printf '%s\n' "$agent_out" | sed -n 's/^SSH_AGENT_PID=\([^;]*\);.*/\1/p')"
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

Replaced `eval $(ssh-agent)` in the 'Enable SSH agent' step with explicit parsing of `ssh-agent -s` output (sed extracts SSH_AUTH_SOCK and SSH_AGENT_PID), exports them and echoes the agent pid as before; GITHUB_ENV writes unchanged. Re-applies the previous harden's patch.

