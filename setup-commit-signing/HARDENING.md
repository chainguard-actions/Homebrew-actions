<!-- markdownlint-disable -->

# Hardening Report: Homebrew--actions--setup-commit-signing/2026.12.14.1

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **Homebrew--actions--setup-commit-signing/2026.12.14.1** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### eval-dynamic (severity: high)

suspicious-run-content (c) eval-dynamic: the 'Enable SSH agent' step runs `eval $(ssh-agent)`, which matches the pattern `eval\s+[\x60$]`. This step uses eval on command substitution to build and run shell commands. Here the output comes from ssh-agent, which is normally harmless, but the check fails on this pattern. A safer way is to parse the output yourself, for example by reading SSH_AUTH_SOCK and SSH_AGENT_PID from the ssh-agent output with grep or sed, or by running `ssh-agent -a "$sock"` with a socket path you choose.

Locations:

- `action.yml:26`

## Iteration Notes

### Iteration 1

**Fixes applied:** eval-dynamic

**Notes:**

Replaced `eval $(ssh-agent)` with `ssh-agent -s` output captured into a variable and SSH_AUTH_SOCK / SSH_AGENT_PID parsed via sed, then exported and written to GITHUB_ENV as before. Kept upstream's 'Agent pid' message.

