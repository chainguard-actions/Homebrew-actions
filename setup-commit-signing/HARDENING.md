<!-- markdownlint-disable -->

# Hardening Report: Homebrew--actions--setup-commit-signing/2026.11.30.1

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **Homebrew--actions--setup-commit-signing/2026.11.30.1** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### suspicious-run-content (severity: high)

eval-dynamic: the 'Enable SSH agent' step runs `eval $(ssh-agent)`, which matches the eval-dynamic pattern `eval\s+[\x60$]`. This is the standard ssh-agent startup idiom and the command is a fixed literal, not built from input. Even so, it executes command output through eval. A safer form is `eval "$(ssh-agent -s)"`, or parse SSH_AUTH_SOCK/SSH_AGENT_PID explicitly, or run `ssh-agent -a "$SOCK"` with a known socket path.

Locations:

- `action.yml:25`

## Iteration Notes

### Iteration 1

**Fixes applied:** suspicious-run-content

**Notes:**

The 'Enable SSH agent' step in action.yml no longer uses eval. It now runs `ssh-agent -s` (Bourne-shell output format), reads SSH_AUTH_SOCK and SSH_AGENT_PID out of that output with sed, and stops with an error if either value is missing. It then exports both values and prints the 'Agent pid' line that eval used to print. The values are still written to GITHUB_ENV the same way as before, so later steps see them as before. I haven't run the action to test this change.

