#!/bin/bash
# Fake brew used by the remove-disabled-packages tests.
# It answers the two calls main.rb makes (`brew --repository <repo>` and
# `brew info --json=v2 ...`) from canned state under /tmp/fakebrew, and
# delegates every other invocation (e.g. those made by setup-ruby) to a real
# brew if one is installed.
STATE=/tmp/fakebrew
self_dir="$(cd "$(dirname "$0")" && pwd)"
echo "$*" >> "$STATE/brew.log"

case "$1" in
  --repository)
    if [ $# -ge 2 ]; then
      echo "$STATE/tap"
      exit 0
    fi
    ;;
  info)
    case " $* " in
      *" --formula "*) cat "$STATE/formulae.json"; exit 0 ;;
      *" --cask "*) cat "$STATE/casks.json"; exit 0 ;;
    esac
    ;;
esac

OLDIFS="$IFS"
IFS=:
for d in $PATH; do
  [ -z "$d" ] && continue
  [ "$d" = "$self_dir" ] && continue
  if [ -x "$d/brew" ] && [ "$(cd "$d" 2>/dev/null && pwd)" != "$self_dir" ]; then
    IFS="$OLDIFS"
    exec "$d/brew" "$@"
  fi
done
IFS="$OLDIFS"
for c in /home/linuxbrew/.linuxbrew/bin/brew /opt/homebrew/bin/brew; do
  if [ -x "$c" ]; then
    exec "$c" "$@"
  fi
done
echo "fake brew: no real brew available for: $*" >&2
exit 0
