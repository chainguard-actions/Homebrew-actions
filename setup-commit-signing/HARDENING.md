<!-- markdownlint-disable -->

# Hardening Report: Homebrew--actions--setup-commit-signing/2026.12.28.1

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **Homebrew--actions--setup-commit-signing/2026.12.28.1** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### suspicious-run-content (severity: high)

eval-dynamic: the 'Enable SSH agent' step runs `eval $(ssh-agent)`, which matches the pattern `eval\s+[\x60$]`. eval runs the output of a command substitution as shell code. Here it is the standard ssh-agent setup idiom. A safer form is to parse SSH_AUTH_SOCK and SSH_AGENT_PID out of the `ssh-agent -s` output explicitly, or to start ssh-agent with `-a <socket>`.

Locations:

- `action.yml:25`

## Iteration Notes

### Iteration 1

**Fixes applied:** suspicious-run-content

**Notes:**

Replaced `eval $(ssh-agent)` with `ssh-agent -s`; the step now reads SSH_AUTH_SOCK and SSH_AGENT_PID out of the output with sed and fails if either one is missing. It still writes both values to GITHUB_ENV as before, so later steps get the same agent setup.

