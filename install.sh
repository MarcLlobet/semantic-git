#!/usr/bin/env bash
# semantic-git installer.
#
#   curl -fsSL https://raw.githubusercontent.com/MarcLlobet/semantic-git/main/install.sh | bash
#   ./install.sh [--uninstall]
#
# Environment:
#   PREFIX                 Install prefix (default: $HOME/.local)
#   SEMANTIC_GIT_VERSION   Release tag to download when not run from a checkout
#                          (default: main)
set -euo pipefail

REPO="MarcLlobet/semantic-git"
PREFIX="${PREFIX:-$HOME/.local}"
BIN_DIR="$PREFIX/bin"
SHARE_DIR="$PREFIX/share/semantic-git"

uninstall() {
  if [ -d "$SHARE_DIR/bin" ]; then
    for f in "$SHARE_DIR"/bin/git-*; do
      link="$BIN_DIR/$(basename "$f")"
      [ -L "$link" ] && rm -f "$link"
    done
  fi
  rm -rf "$SHARE_DIR"
  echo "Removed semantic-git from $PREFIX"
}

if [ "${1:-}" = "--uninstall" ]; then
  uninstall
  exit 0
fi

# Locate the source: this checkout, or a downloaded tarball.
SRC=""
if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "${BASH_SOURCE[0]}" ]; then
  candidate="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  [ -d "$candidate/bin" ] && [ -d "$candidate/lib" ] && SRC="$candidate"
fi

if [ -z "$SRC" ]; then
  ref="${SEMANTIC_GIT_VERSION:-main}"
  case "$ref" in main) url="https://github.com/$REPO/archive/refs/heads/main.tar.gz" ;;
  *) url="https://github.com/$REPO/archive/refs/tags/${ref}.tar.gz" ;; esac
  tmp="$(mktemp -d)"
  trap 'rm -rf "$tmp"' EXIT
  echo "Downloading $url"
  curl -fsSL "$url" | tar -xz -C "$tmp" --strip-components=1
  SRC="$tmp"
fi

rm -rf "$SHARE_DIR"
mkdir -p "$SHARE_DIR" "$BIN_DIR"
cp -R "$SRC/bin" "$SRC/lib" "$SHARE_DIR/"

for f in "$SHARE_DIR"/bin/git-*; do
  ln -sf "$f" "$BIN_DIR/$(basename "$f")"
done

echo "Installed semantic-git to $SHARE_DIR"
echo "Linked commands into $BIN_DIR"

case ":$PATH:" in
  *":$BIN_DIR:"*) echo "Try it: git feat -h" ;;
  *) echo "Add $BIN_DIR to your PATH, e.g.:  export PATH=\"$BIN_DIR:\$PATH\"" ;;
esac
