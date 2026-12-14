#!/bin/bash
# Common setup: fake brew on PATH, an empty git tap, git identity, ruby.
set -euo pipefail

STATE=/tmp/fakebrew
rm -rf "$STATE"
mkdir -p "$STATE/bin" "$STATE/tap"
cp "$GITHUB_WORKSPACE/tests/fixtures/fake-brew.sh" "$STATE/bin/brew"
chmod +x "$STATE/bin/brew"
: > "$STATE/brew.log"
echo '{"formulae":[]}' > "$STATE/formulae.json"
echo '{"casks":[]}' > "$STATE/casks.json"
echo "$STATE/bin" >> "$GITHUB_PATH"

git config --global user.email "test@example.com"
git config --global user.name "Test User"
git config --global init.defaultBranch main
git config --global --add safe.directory "$STATE/tap"
git -C "$STATE/tap" init --quiet

# Compute the tap name exactly as main.rb does from GITHUB_REPOSITORY.
owner="${GITHUB_REPOSITORY%%/*}"
name="${GITHUB_REPOSITORY#*/}"
owner="$(echo "$owner" | tr '[:upper:]' '[:lower:]')"
name="$(echo "$name" | tr '[:upper:]' '[:lower:]')"
name="${name#homebrew-}"
echo "FAKE_TAP=$owner/$name" >> "$GITHUB_ENV"
echo "TAP_DIR=$STATE/tap" >> "$GITHUB_ENV"
echo "OLD_DATE=$(date -d '13 months ago' +%F)" >> "$GITHUB_ENV"
echo "OLDER_DATE=$(date -d '15 months ago' +%F)" >> "$GITHUB_ENV"
echo "RECENT_DATE=$(date -d '2 months ago' +%F)" >> "$GITHUB_ENV"

# main.rb uses Ruby >= 3.1 syntax (shorthand hash args). The action's own
# setup-ruby step cannot be resolved under act, and the distro Ruby on the
# runner image may be 3.0, so install a modern Ruby and put it first on PATH.
ruby_ok() {
  "$1" -e 'exit((RUBY_VERSION.split(".").map(&:to_i) <=> [3, 1]) >= 0 ? 0 : 1)' >/dev/null 2>&1
}

if command -v ruby >/dev/null 2>&1 && ruby_ok ruby; then
  echo "Existing ruby is new enough: $(ruby --version)"
  exit 0
fi

RUBY_HOME="$STATE/ruby"
mkdir -p "$RUBY_HOME"
case "$(uname -m)" in
  aarch64|arm64) PR_ARCH=arm64_linux ;;
  *) PR_ARCH=x86_64_linux ;;
esac

AUTH=()
if [ -n "${GITHUB_TOKEN:-}" ]; then AUTH=(-H "Authorization: Bearer $GITHUB_TOKEN"); fi

found_ruby=""
try_bottle() {
  local url="$1"
  echo "Trying portable ruby: $url"
  rm -rf "$RUBY_HOME"/* /tmp/portable-ruby.tar.gz
  if curl -fsSL --retry 3 -o /tmp/portable-ruby.tar.gz "$url" \
     && tar -xzf /tmp/portable-ruby.tar.gz -C "$RUBY_HOME"; then
    local rb
    rb="$(find "$RUBY_HOME" -type f -path '*/bin/ruby' | head -n1)"
    if [ -n "$rb" ] && ruby_ok "$rb"; then
      found_ruby="$rb"
      return 0
    fi
  fi
  return 1
}

# 1. Latest Homebrew portable-ruby release (asset discovered via API).
API_URL="$(curl -fsSL "${AUTH[@]}" https://api.github.com/repos/Homebrew/homebrew-portable-ruby/releases/latest 2>/dev/null \
  | grep -o '"browser_download_url": *"[^"]*'"$PR_ARCH"'\.bottle\.tar\.gz"' \
  | head -n1 | sed 's/.*"\(https[^"]*\)"/\1/' || true)"
if [ -n "$API_URL" ]; then try_bottle "$API_URL" || true; fi

# 2. Known portable-ruby versions.
if [ -z "$found_ruby" ]; then
  for v in 3.4.5 3.4.4 3.4.3 3.4.2 3.4.1 3.3.8 3.3.7 3.3.6 3.3.5 3.3.4 3.3.3 3.3.2 3.3.1 3.3.0; do
    try_bottle "https://github.com/Homebrew/homebrew-portable-ruby/releases/download/$v/portable-ruby-$v.$PR_ARCH.bottle.tar.gz" && break || true
  done
fi

# 3. ruby/ruby-builder toolcache builds (same as ruby/setup-ruby uses).
if [ -z "$found_ruby" ]; then
  . /etc/os-release 2>/dev/null || true
  OSV="${VERSION_ID:-22.04}"
  for v in 3.3.6 3.3.5 3.2.6 3.2.5; do
    dest="/opt/hostedtoolcache/Ruby/$v"
    SUDO=""
    if command -v sudo >/dev/null 2>&1 && [ "$(id -u)" != "0" ]; then SUDO=sudo; fi
    $SUDO mkdir -p "$dest" && $SUDO chmod 777 "$dest" || continue
    if curl -fsSL --retry 3 -o /tmp/rb.tar.gz \
        "https://github.com/ruby/ruby-builder/releases/download/toolcache/ruby-$v-ubuntu-$OSV.tar.gz" \
       && tar -xzf /tmp/rb.tar.gz -C "$dest"; then
      rb="$(find "$dest" -type f -path '*/bin/ruby' | head -n1)"
      if [ -n "$rb" ] && ruby_ok "$rb"; then found_ruby="$rb"; break; fi
    fi
  done
fi

if [ -z "$found_ruby" ]; then
  echo "FAIL: could not install Ruby >= 3.1"
  exit 1
fi

RUBY_BIN_DIR="$(dirname "$found_ruby")"
echo "$RUBY_BIN_DIR" >> "$GITHUB_PATH"
"$found_ruby" --version
