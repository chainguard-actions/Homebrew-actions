#!/usr/bin/env bash
# Sets up a fake Homebrew environment for testing the action under act.
# Usage: setup-fake-brew.sh [preinstalled-formula ...]
set -euo pipefail

ROOT="${RUNNER_TEMP:-/tmp}/fakebrew"
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ruby_dir="$ROOT/repo/Library/Homebrew/vendor/portable-ruby/current/bin"

rm -rf "$ROOT"
mkdir -p "$ROOT/bin" "$ROOT/prefix" "$ROOT/cache/api" "$ruby_dir"
cp "$here/fake-brew" "$ROOT/bin/brew"
chmod +x "$ROOT/bin/brew"
echo "placeholder" > "$ROOT/prefix/.keep"
: > "$ROOT/calls.log"
: > "$ROOT/installed.txt"
for f in "$@"; do
  echo "$f" >> "$ROOT/installed.txt"
done

# Real Ruby is needed to run version-hash.rb (stands in for portable Ruby).
if ! command -v ruby >/dev/null 2>&1; then
  SUDO=""
  if [ "$(id -u)" != "0" ]; then SUDO="sudo"; fi
  $SUDO apt-get update -qq
  DEBIAN_FRONTEND=noninteractive $SUDO apt-get install -y -qq ruby >/dev/null
fi
real_ruby="$(command -v ruby)"
cat > "$ruby_dir/ruby" <<EOF
#!/bin/sh
exec "$real_ruby" "\$@"
EOF
chmod +x "$ruby_dir/ruby"

# Fake Homebrew formula API cache.
payload='[{"name":"hello","versions":{"stable":"2.12"},"revision":0},{"name":"jq","versions":{"stable":"1.7.1"},"revision":1}]'
"$real_ruby" -rjson -e 'puts JSON.generate({"payload" => ARGV[0]})' "$payload" \
  > "$ROOT/cache/api/formula.jws.json"

# The action calls "$GITHUB_ACTION_PATH/../deprecate-master.sh"; provide a no-op
# stub only if the harness does not already provide one.
parent="$(dirname "${GITHUB_WORKSPACE:-$PWD}")"
if [ ! -e "$parent/deprecate-master.sh" ]; then
  stub='#!/bin/sh
exit 0'
  if ! { printf '%s\n' "$stub" > "$parent/deprecate-master.sh"; } 2>/dev/null; then
    printf '%s\n' "$stub" | sudo tee "$parent/deprecate-master.sh" >/dev/null
  fi
  chmod +x "$parent/deprecate-master.sh" 2>/dev/null || sudo chmod +x "$parent/deprecate-master.sh"
fi

echo "$ROOT/bin" >> "$GITHUB_PATH"
echo "FAKE_BREW_ROOT=$ROOT" >> "$GITHUB_ENV"
echo "suffix=$(date +%s)${RANDOM}" >> "$GITHUB_OUTPUT"
