#!/usr/bin/env bash
# Creates a fake `brew` (and `bundle`) under /tmp/fakebrew and adds it to GITHUB_PATH.
# Usage: setup-fake-brew.sh [preinstalled|missing]
#   preinstalled: Homebrew Ruby formula already present at $(brew --prefix ruby)/bin/ruby
#   missing:      Ruby formula absent; `brew install ruby` creates it
set -euo pipefail
MODE="${1:-preinstalled}"
ROOT=/tmp/fakebrew
rm -rf "$ROOT"
mkdir -p "$ROOT/bin"
: > "$ROOT/brew.log"
: > "$ROOT/bundle.log"

make_ruby() {
  # $1 = destination, $2 = version
  mkdir -p "$(dirname "$1")"
  cat > "$1" <<EOF
#!/bin/sh
if [ "\$1" = "-e" ]; then printf '%s' "$2"; exit 0; fi
echo "ruby $2 (fake)"
EOF
  chmod +x "$1"
}

cat > "$ROOT/bin/brew" <<'EOF'
#!/usr/bin/env bash
ROOT=/tmp/fakebrew
echo "brew $*" >> "$ROOT/brew.log"
case "${1:-}" in
  --prefix)
    if [ -n "${2:-}" ]; then echo "$ROOT/opt/$2"; else echo "$ROOT"; fi ;;
  --repository)
    echo "$ROOT/repo" ;;
  install)
    mkdir -p "$ROOT/opt/$2/bin"
    cp "$ROOT/templates/ruby-formula" "$ROOT/opt/$2/bin/ruby"
    chmod +x "$ROOT/opt/$2/bin/ruby" ;;
  vendor-install)
    d="$ROOT/repo/Library/Homebrew/vendor/portable-ruby/current/bin"
    mkdir -p "$d"
    cp "$ROOT/templates/ruby-portable" "$d/ruby"
    chmod +x "$d/ruby" ;;
esac
exit 0
EOF
chmod +x "$ROOT/bin/brew"

cat > "$ROOT/bin/bundle" <<'EOF'
#!/usr/bin/env bash
echo "bundle $* in $(pwd)" >> /tmp/fakebrew/bundle.log
case "${1:-}" in
  check) exit 1 ;;
esac
exit 0
EOF
chmod +x "$ROOT/bin/bundle"

make_ruby "$ROOT/templates/ruby-formula" "3.3.0"
make_ruby "$ROOT/templates/ruby-portable" "3.4.0"

if [ "$MODE" = "preinstalled" ]; then
  make_ruby "$ROOT/opt/ruby/bin/ruby" "3.3.0"
fi

echo "$ROOT/bin" >> "$GITHUB_PATH"
echo "Fake brew set up in $ROOT (mode: $MODE)"
