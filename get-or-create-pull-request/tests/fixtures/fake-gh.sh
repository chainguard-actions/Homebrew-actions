#!/bin/bash
# Fake gh CLI used by the tests. Behaviour is driven by files in $FAKE_GH_DIR:
#   api_response_<N>.json  response for the N-th "gh api" call (falls back to api_response.json)
#   create_stdout          stdout printed by "gh pr create"
#   create_exit            exit status of "gh pr create" (default 0)
# Every call is logged to $FAKE_GH_DIR/calls.log (one arg per line).
dir="${FAKE_GH_DIR:?FAKE_GH_DIR not set}"
log="$dir/calls.log"
{
  echo "=== CALL"
  echo "GH_TOKEN=${GH_TOKEN:-}"
  echo "GH_REPO=${GH_REPO:-}"
  printf 'ARG:%s\n' "$@"
} >> "$log"

case "$1" in
  api)
    n=$(cat "$dir/api_count" 2>/dev/null || echo 0)
    n=$((n + 1))
    echo "$n" > "$dir/api_count"
    if [ -f "$dir/api_response_$n.json" ]; then
      cat "$dir/api_response_$n.json"
    else
      cat "$dir/api_response.json"
    fi
    ;;
  pr)
    echo "create" >> "$dir/create_calls"
    if [ -f "$dir/create_stdout" ]; then
      cat "$dir/create_stdout"
    fi
    exit "$(cat "$dir/create_exit" 2>/dev/null || echo 0)"
    ;;
  *)
    echo "fake gh: unsupported command $*" >&2
    exit 99
    ;;
esac
