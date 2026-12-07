<!-- markdownlint-disable -->

# Hardening Report: Homebrew--actions--setup-commit-signing/2026.12.07.1

> This file was generated automatically by the hardening agent.

**Policy SHA:** `d636be7e43ef829af6e853da6b3c7566db9f72fe`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **Homebrew--actions--setup-commit-signing/2026.12.07.1** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### eval-dynamic (severity: high)

suspicious-run-content (eval-dynamic): the 'Enable SSH agent' step runs `eval $(ssh-agent)`, which matches the pattern `eval\s+[\x60$]`. This is the usual way to start ssh-agent, but it runs whatever the command prints as shell code. A safer version starts the agent with a fixed socket, `ssh-agent -a "$SOCK"`, or reads SSH_AUTH_SOCK and SSH_AGENT_PID from the output with a parser instead of eval.

Locations:

- `action.yml:25`

## Iteration Notes

### Iteration 1

**Fixes applied:** eval-dynamic

**Notes:**

The 'Enable SSH agent' step no longer runs `eval $(ssh-agent)`. It now runs `ssh-agent -s` and saves the output in a variable. It then pulls out SSH_AUTH_SOCK and SSH_AGENT_PID with fixed sed patterns and strips newlines. If either value is missing, the step fails. Both values are exported and written to GITHUB_ENV the same way as before. If ssh-agent itself fails, the step still stops (errexit), as it did upstream. Nothing was run to test this.

