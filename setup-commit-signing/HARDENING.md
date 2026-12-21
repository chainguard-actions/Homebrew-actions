<!-- markdownlint-disable -->

# Hardening Report: Homebrew--actions--setup-commit-signing/2026.12.21.1

> This file was generated automatically by the hardening agent.

**Policy SHA:** `374911c4be584df24e6da57af2d990570ef0f859`

**Test Policy SHA:** `843adf9e4b8f85d0c08b27b9d0b09dd094b54702`

**Harden Agent Version:** `2`

Action **Homebrew--actions--setup-commit-signing/2026.12.21.1** was hardened automatically. 1 finding(s) were identified and resolved across 1 iteration(s).

## Findings Fixed

### suspicious-run-content (severity: high)

eval-dynamic: the 'Enable SSH agent' step runs `eval $(ssh-agent)`, which matches the pattern eval\s+[\x60$]. It runs the output of a command substitution as shell code. This is the usual way to start ssh-agent, but it matches the eval-dynamic rule. Safer alternative: `ssh-agent -a "$SOCK"` with known variables, or parse the output instead of passing it to eval.

Locations:

- `action.yml:26`

## Iteration Notes

### Iteration 1

**Fixes applied:** suspicious-run-content

**Notes:**

In action.yml, the 'Enable SSH agent' step no longer runs `eval $(ssh-agent)`. It now runs `ssh-agent -s`, saves the output, and reads SSH_AUTH_SOCK and SSH_AGENT_PID out of it with sed. If either value is missing, the step reports an error and exits. It still exports both variables, prints 'Agent pid N' like before, and writes them to GITHUB_ENV the same way. If ssh-agent itself fails, the step still stops, because composite bash steps run with -e. Not tested here: I made the change but did not run the action.

