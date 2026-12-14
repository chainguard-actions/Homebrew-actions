#!/usr/bin/env bash
# Sets up a deterministic mock Homebrew installation under /tmp/mockbrew so the
# cache-homebrew-prefix action can be exercised under act without a real brew.
set -euo pipefail

MOCK=/tmp/mockbrew
SUDO=""
if [ "$(id -u)" != "0" ] && command -v sudo >/dev/null 2>&1; then
  SUDO="sudo"
fi

rm -rf "$MOCK"
mkdir -p "$MOCK/bin" "$MOCK/prefix/bin" \
  "$MOCK/repo/Library/Homebrew/vendor/portable-ruby/current/bin" \
  "$MOCK/cache/api/internal"
: > "$MOCK/brew.log"
: > "$MOCK/installed"

# Real ruby is needed to run the action's version-hash.rb.
if ! command -v ruby >/dev/null 2>&1; then
  export DEBIAN_FRONTEND=noninteractive
  $SUDO apt-get update -qq
  $SUDO apt-get install -y -qq ruby >/dev/null
fi
ln -sf "$(command -v ruby)" "$MOCK/repo/Library/Homebrew/vendor/portable-ruby/current/bin/ruby"

# Mock Homebrew internal API cache.
cat > "$MOCK/cache/api/internal/packages.test.jws.json" <<'EOF'
{"payload":"{\"formulae\":{\"hello\":{\"stable_version\":\"2.12.1\",\"revision\":0},\"jq\":{\"stable_version\":\"1.7.1\",\"revision\":1},\"wget\":{\"stable_version\":\"1.25.0\",\"revision\":0}}}"}
EOF

cat > "$MOCK/bin/brew" <<'EOF'
#!/usr/bin/env bash
MOCK=/tmp/mockbrew
echo "$*" >> "$MOCK/brew.log"
brewfile_brews() {
  grep -E '^[[:space:]]*brew[[:space:]]+"' "$1" | sed -E 's/^[[:space:]]*brew[[:space:]]+"([^"]+)".*/\1/'
}
case "${1:-}" in
  --prefix) echo "$MOCK/prefix" ;;
  --repository) echo "$MOCK/repo" ;;
  --cache) echo "$MOCK/cache" ;;
  list) cat "$MOCK/installed" ;;
  install|upgrade)
    shift
    for a in "$@"; do
      case "$a" in -*) ;; *) touch "$MOCK/prefix/bin/$a" ;; esac
    done
    ;;
  test-bot) : > "$MOCK/installed" ;;
  bundle)
    file=Brewfile
    prev=""
    for a in "$@"; do
      [ "$prev" = "--file" ] && file="$a"
      prev="$a"
    done
    case "${2:-}" in
      list) brewfile_brews "$file" ;;
      check) exit 1 ;;
      *)
        for p in $(brewfile_brews "$file"); do touch "$MOCK/prefix/bin/$p"; done
        ;;
    esac
    ;;
  *) ;;
esac
exit 0
EOF
chmod +x "$MOCK/bin/brew"
echo "$MOCK/bin" >> "$GITHUB_PATH"

# The action calls "$GITHUB_ACTION_PATH/../deprecate-master.sh"; it ships in the
# parent Homebrew/actions repo. Provide a no-op stand-in only if it is missing.
DEP="$GITHUB_WORKSPACE/../deprecate-master.sh"
if [ ! -e "$DEP" ]; then
  printf '#!/bin/sh\nexit 0\n' > /tmp/deprecate-master.sh
  chmod +x /tmp/deprecate-master.sh
  cp /tmp/deprecate-master.sh "$DEP" 2>/dev/null || $SUDO cp /tmp/deprecate-master.sh "$DEP"
  chmod +x "$DEP" 2>/dev/null || $SUDO chmod +x "$DEP"
fi
echo "mock brew ready"
