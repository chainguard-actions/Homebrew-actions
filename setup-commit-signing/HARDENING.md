<!-- markdownlint-disable -->

# Hardening Report: Homebrew--actions--setup-commit-signing/2026.12.16.1

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **Homebrew--actions--setup-commit-signing/2026.12.16.1** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### suspicious-run-content (severity: high)

eval-dynamic: the 'Enable SSH agent' run block runs `eval $(ssh-agent)`, which matches the pattern `eval\s+[\x60$]`. The output of a command substitution is run as shell code. This is the usual way to start ssh-agent, but the check flags the construct itself. Safer option: parse the output explicitly, e.g. `ssh-agent -s` and extract SSH_AUTH_SOCK and SSH_AGENT_PID with a parser, or start the agent with a fixed socket (`ssh-agent -a "$SOCK"`) and set the variables directly.

Locations:

- `action.yml:25`

## Iteration Notes

### Iteration 1

**Fixes applied:** suspicious-run-content

**Notes:**

Replaced `eval $(ssh-agent)` with `ssh-agent -s`, capturing its output and pulling out SSH_AUTH_SOCK and SSH_AGENT_PID with sed (no eval). The two values are exported and written to GITHUB_ENV as before, and the 'Agent pid' message is still printed. Nothing was run to test this.

