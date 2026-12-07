#!/usr/bin/env bash
# Sets up a fake Homebrew installation under /tmp/fakebrew so the composite
# action can run inside act's Linux container without a real Homebrew.
# Usage: setup-fake-brew.sh [preinstalled-formula ...]
set -euo pipefail

FB=/tmp/fakebrew
FIXTURES="$(cd "$(dirname "$0")" && pwd)"

rm -rf "$FB"
mkdir -p "$FB/bin" "$FB/prefix/bin" "$FB/cache/api" \
  "$FB/repo/Library/Homebrew/vendor/portable-ruby/current/bin"
: > "$FB/installed"
: > "$FB/calls.log"
echo "placeholder" > "$FB/prefix/bin/.keep"
for f in "$@"; do echo "$f" >> "$FB/installed"; done

cp "$FIXTURES/formula.jws.json" "$FB/cache/api/formula.jws.json"

# Real ruby is needed to run the action's version-hash.rb.
if ! command -v ruby >/dev/null 2>&1; then
  SUDO=""
  if [ "$(id -u)" != "0" ] && command -v sudo >/dev/null 2>&1; then SUDO="sudo"; fi
  $SUDO apt-get update -qq
  DEBIAN_FRONTEND=noninteractive $SUDO apt-get install -y -qq ruby >/dev/null
fi
REAL_RUBY="$(command -v ruby)"
cat > "$FB/repo/Library/Homebrew/vendor/portable-ruby/current/bin/ruby" <<EOF
#!/bin/sh
exec "$REAL_RUBY" "\$@"
EOF
chmod +x "$FB/repo/Library/Homebrew/vendor/portable-ruby/current/bin/ruby"

cat > "$FB/bin/brew" <<'EOF'
#!/usr/bin/env bash
FB=/tmp/fakebrew
echo "brew $*" >> "$FB/calls.log"
brewfile_brews() {
  grep -E '^[[:space:]]*brew[[:space:]]+"' Brewfile | sed -E 's/^[[:space:]]*brew[[:space:]]+"([^"]+)".*/\1/'
}
case "${1:-}" in
  --prefix) echo "$FB/prefix" ;;
  --repository) echo "$FB/repo" ;;
  --cache) echo "$FB/cache" ;;
  list) cat "$FB/installed" ;;
  install)
    shift
    for a in "$@"; do
      case "$a" in -*) ;; *) echo "$a" >> "$FB/installed" ;; esac
    done
    ;;
  upgrade) ;;
  test-bot) : > "$FB/installed" ;;
  bundle)
    case "${2:-}" in
      list) brewfile_brews ;;
      check) exit 1 ;;
      *) brewfile_brews >> "$FB/installed" ;;
    esac
    ;;
  *) echo "fake brew: unsupported command: $*" >&2; exit 1 ;;
esac
EOF
chmod +x "$FB/bin/brew"
echo "$FB/bin" >> "$GITHUB_PATH"

# The action calls "$GITHUB_ACTION_PATH/../deprecate-master.sh", which lives in
# the parent Homebrew/actions repository. Provide a no-op if it is missing.
for dir in "$GITHUB_WORKSPACE/.." "$GITHUB_WORKSPACE"; do
  if [ ! -e "$dir/deprecate-master.sh" ]; then
    printf '#!/bin/sh\necho "deprecate-master stub: $*"\n' > "$dir/deprecate-master.sh" 2>/dev/null || true
    chmod +x "$dir/deprecate-master.sh" 2>/dev/null || true
  fi
done
echo "fake brew ready"
