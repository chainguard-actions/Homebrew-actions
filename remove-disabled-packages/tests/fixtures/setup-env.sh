#!/usr/bin/env bash
# Shared setup for remove-disabled-packages tests.
# - Creates a fake tap git repository at $RUNNER_TEMP/tap
# - Installs a fake `brew` on PATH that answers `--repository` and `info`
#   from canned JSON files (FORMULA_JSON / CASK_JSON)
# - Ensures a Ruby >= 3.1 is available
# - Exports env for subsequent steps via GITHUB_ENV / GITHUB_PATH
set -euo pipefail

BASE="${RUNNER_TEMP:-/tmp}/rdp-test"
rm -rf "$BASE"
mkdir -p "$BASE/bin" "$BASE/tap" "$BASE/fake-brew-repo"

TAP_DIRECTORY="$BASE/tap"
FORMULA_JSON="$BASE/formulae.json"
CASK_JSON="$BASE/casks.json"
BREW_LOG="$BASE/brew.log"
echo '{"formulae":[]}' > "$FORMULA_JSON"
echo '{"casks":[]}' > "$CASK_JSON"
: > "$BREW_LOG"

cat > "$BASE/bin/brew" <<'EOF'
#!/bin/sh
echo "$*" >> "${BREW_LOG:-/dev/null}"
case "$1" in
  --repository|--repo)
    if [ -n "$2" ]; then
      printf '%s\n' "$TAP_DIRECTORY"
    else
      printf '%s\n' "$FAKE_BREW_REPO"
    fi
    ;;
  --prefix|--cellar|--cache)
    printf '%s\n' "$FAKE_BREW_REPO"
    ;;
  info)
    case " $* " in
      *' --formula '*) cat "$FORMULA_JSON" ;;
      *' --cask '*) cat "$CASK_JSON" ;;
    esac
    ;;
esac
exit 0
EOF
chmod +x "$BASE/bin/brew"

# Tap name derived the same way main.rb does (only used to build fixtures).
OWNER="${GITHUB_REPOSITORY%%/*}"
NAME="${GITHUB_REPOSITORY#*/}"
TAP_NAME="$(echo "$OWNER" | tr '[:upper:]' '[:lower:]')/$(echo "$NAME" | tr '[:upper:]' '[:lower:]' | sed 's/^homebrew-//')"

GIT_IDENT=(
  GIT_AUTHOR_NAME=BrewTestBot
  GIT_AUTHOR_EMAIL=brew-test-bot@brew.sh
  GIT_COMMITTER_NAME=BrewTestBot
  GIT_COMMITTER_EMAIL=brew-test-bot@brew.sh
)

# Ensure Ruby >= 3.1 (main.rb uses hash shorthand syntax).
ruby_ok() {
  command -v ruby >/dev/null 2>&1 && \
    ruby -e 'exit(Gem::Version.new(RUBY_VERSION) >= Gem::Version.new("3.1") ? 0 : 1)' 2>/dev/null
}
if ! ruby_ok; then
  echo "System Ruby missing or too old; fetching Homebrew portable Ruby"
  case "$(uname -m)" in
    x86_64) ARCH=x86_64_linux ;;
    aarch64|arm64) ARCH=arm64_linux ;;
    *) ARCH=x86_64_linux ;;
  esac
  AUTH=()
  if [ -n "${GH_TOKEN:-}" ]; then AUTH=(-H "Authorization: Bearer $GH_TOKEN"); fi
  URL="$(curl -fsSL "${AUTH[@]}" https://api.github.com/repos/Homebrew/homebrew-portable-ruby/releases/latest \
    | grep -o '"browser_download_url": *"[^"]*'"$ARCH"'[^"]*\.tar\.gz"' \
    | head -n1 | sed 's/.*"\(https[^"]*\)"/\1/')" || URL=""
  if [ -n "$URL" ]; then
    mkdir -p "$BASE/ruby"
    curl -fsSL "$URL" -o "$BASE/ruby.tar.gz"
    tar -xzf "$BASE/ruby.tar.gz" -C "$BASE/ruby"
    RUBY_BIN="$(dirname "$(find "$BASE/ruby" -type f -path '*/bin/ruby' | head -n1)")"
    echo "$RUBY_BIN" >> "$GITHUB_PATH"
    export PATH="$RUBY_BIN:$PATH"
  fi
  if ! ruby_ok; then
    SUDO=""
    if [ "$(id -u)" != "0" ] && command -v sudo >/dev/null 2>&1; then SUDO=sudo; fi
    $SUDO apt-get update -qq || true
    $SUDO apt-get install -y -qq ruby || true
  fi
fi
ruby --version || true

echo "$BASE/bin" >> "$GITHUB_PATH"
{
  echo "TAP_DIRECTORY=$TAP_DIRECTORY"
  echo "FORMULA_JSON=$FORMULA_JSON"
  echo "CASK_JSON=$CASK_JSON"
  echo "BREW_LOG=$BREW_LOG"
  echo "FAKE_BREW_REPO=$BASE/fake-brew-repo"
  echo "TAP_NAME=$TAP_NAME"
  for kv in "${GIT_IDENT[@]}"; do echo "$kv"; done
  echo "DATE_13_MONTHS_AGO=$(date -d '13 months ago' +%F)"
  echo "DATE_14_MONTHS_AGO=$(date -d '14 months ago' +%F)"
  echo "DATE_2_MONTHS_AGO=$(date -d '2 months ago' +%F)"
} >> "$GITHUB_ENV"
