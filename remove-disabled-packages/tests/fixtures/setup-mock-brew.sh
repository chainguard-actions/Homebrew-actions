#!/usr/bin/env bash
# Shared setup for remove-disabled-packages tests:
#  - creates a fake tap git repository at /tmp/rdp/tap
#  - installs a mock `brew` (answers --repository / info from canned JSON)
#  - makes sure a Ruby >= 3.1 is on PATH (downloads Homebrew portable Ruby if needed)
set -euo pipefail

WORK=/tmp/rdp
rm -rf "$WORK"
mkdir -p "$WORK/bin" "$WORK/tap" "$WORK/brew-repo/Library/Homebrew/vendor"
: > "$WORK/brew.log"
echo '{"formulae":[]}' > "$WORK/formulae.json"
echo '{"casks":[]}' > "$WORK/casks.json"

ruby_ok() {
  command -v "$1" >/dev/null 2>&1 &&
    "$1" -e 'exit(Gem::Version.new(RUBY_VERSION) >= Gem::Version.new("3.1") ? 0 : 1)' >/dev/null 2>&1
}

# --- Portable Ruby -----------------------------------------------------------
case "$(uname -m)" in
  aarch64|arm64) ARCH=arm64_linux ;;
  *) ARCH=x86_64_linux ;;
esac

RUBY_BIN=""
AUTH=()
if [ -n "${GITHUB_TOKEN:-}" ]; then
  AUTH=(-H "Authorization: Bearer ${GITHUB_TOKEN}")
fi
URL="$(curl -fsSL "${AUTH[@]}" https://api.github.com/repos/Homebrew/homebrew-portable-ruby/releases/latest 2>/dev/null |
  grep -o "\"browser_download_url\": *\"[^\"]*${ARCH}\.bottle\.tar\.gz\"" | head -n1 |
  sed -E 's/.*"(https[^"]*)"/\1/' || true)"
if [ -n "$URL" ]; then
  echo "Downloading portable Ruby: $URL"
  if curl -fsSL -o "$WORK/portable-ruby.tar.gz" "$URL"; then
    tar -xzf "$WORK/portable-ruby.tar.gz" -C "$WORK/brew-repo/Library/Homebrew/vendor"
    RUBY_EXE="$(find "$WORK/brew-repo/Library/Homebrew/vendor" -path '*/bin/ruby' -type f | head -n1)"
    if [ -n "$RUBY_EXE" ]; then
      VERSION_DIR="$(dirname "$(dirname "$RUBY_EXE")")"
      ln -sfn "$VERSION_DIR" "$(dirname "$VERSION_DIR")/current"
      if ruby_ok "$RUBY_EXE"; then
        RUBY_BIN="$(dirname "$RUBY_EXE")"
      fi
    fi
  fi
fi

if [ -z "$RUBY_BIN" ]; then
  if ruby_ok ruby; then
    RUBY_BIN="$(dirname "$(command -v ruby)")"
  else
    echo "Trying apt-get for ruby"
    (sudo -n true 2>/dev/null && SUDO=sudo || SUDO=""; $SUDO apt-get update -qq && $SUDO apt-get install -y -qq ruby) || true
    if ruby_ok ruby; then
      RUBY_BIN="$(dirname "$(command -v ruby)")"
    else
      echo "FAIL: could not provide Ruby >= 3.1"
      exit 1
    fi
  fi
fi
echo "Using Ruby from $RUBY_BIN: $("$RUBY_BIN/ruby" -v)"

# --- Mock brew ---------------------------------------------------------------
cat > "$WORK/bin/brew" <<EOF
#!/bin/sh
printf '%s\n' "\$*" >> "$WORK/brew.log"
case "\$1" in
  --repository|--repo)
    if [ -n "\$2" ]; then echo "$WORK/tap"; else echo "$WORK/brew-repo"; fi ;;
  --prefix) echo "$WORK/brew-repo" ;;
  info)
    case " \$* " in
      *" --formula "*) cat "$WORK/formulae.json" ;;
      *" --cask "*) cat "$WORK/casks.json" ;;
    esac ;;
esac
exit 0
EOF
chmod +x "$WORK/bin/brew"

# Later GITHUB_PATH entries take precedence: mock brew first in PATH.
echo "$RUBY_BIN" >> "$GITHUB_PATH"
echo "$WORK/bin" >> "$GITHUB_PATH"

# Tap name as computed by main.rb from GITHUB_REPOSITORY.
owner="${GITHUB_REPOSITORY%%/*}"
name="${GITHUB_REPOSITORY#*/}"
owner="$(echo "$owner" | tr '[:upper:]' '[:lower:]')"
name="$(echo "$name" | tr '[:upper:]' '[:lower:]')"
name="${name#homebrew-}"
echo "$owner/$name" > "$WORK/tapname"
echo "Tap name: $(cat "$WORK/tapname")"
