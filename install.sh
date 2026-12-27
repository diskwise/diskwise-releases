#!/bin/sh
# Installs diskwise for macOS from the public releases repo.
#   curl -fsSL <url-of-this-script> | sh
# Optional: DISKWISE_VERSION=v0.1.0 (default: latest), DISKWISE_DIR=<folder> (default: ~/.local/bin).
# No sudo. Nothing is changed except the one binary in the install folder.
set -eu

REPO="diskwise/diskwise-releases"
BASE="${DISKWISE_BASE:-https://github.com/$REPO/releases}"
DEST="${DISKWISE_DIR:-$HOME/.local/bin}"

die() { echo "diskwise install: $*" >&2; exit 1; }

# Use the macOS curl, not whichever curl is first on PATH. Anaconda and Homebrew builds ship their own
# certificate list and fail behind antivirus or company TLS certificates that the system keychain trusts.
if [ -x /usr/bin/curl ]; then CURL=/usr/bin/curl; else CURL=curl; fi
fetch() { # fetch <url> <output file>; retries a few times on network hiccups
  "$CURL" -fsSL --retry 3 --retry-delay 2 --connect-timeout 15 -o "$2" "$1"
}

[ "$(uname -s)" = "Darwin" ] || die "this build is for macOS only (Linux and Windows are not available yet)"
case "$(uname -m)" in
  arm64)  TARGET="aarch64-apple-darwin" ;;
  x86_64) TARGET="x86_64-apple-darwin" ;;
  *) die "unsupported chip: $(uname -m)" ;;
esac

# An Intel shell under Rosetta on an Apple Silicon Mac reports x86_64; prefer the native build.
if [ "$TARGET" = "x86_64-apple-darwin" ] && [ "$(sysctl -n hw.optional.arm64 2>/dev/null || echo 0)" = "1" ]; then
  TARGET="aarch64-apple-darwin"
fi

VERSION="${DISKWISE_VERSION:-}"
if [ -z "$VERSION" ]; then
  # /releases/latest redirects to /releases/tag/<version>
  VERSION="$("$CURL" -fsSLI --retry 3 --retry-delay 2 --connect-timeout 15 -o /dev/null -w '%{url_effective}' "$BASE/latest" | sed 's|.*/||')"
  case "$VERSION" in v[0-9]*) ;; *) die "could not find the latest version" ;; esac
fi

NAME="diskwise-$VERSION-$TARGET"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "Downloading diskwise $VERSION for $TARGET ..."
fetch "$BASE/download/$VERSION/$NAME.tar.gz" "$TMP/$NAME.tar.gz" || die "download failed. Check your connection or VPN and run the command again. If it keeps failing, download the .tar.gz from $BASE/tag/$VERSION and unpack it by hand."
fetch "$BASE/download/$VERSION/$NAME.tar.gz.sha256" "$TMP/$NAME.tar.gz.sha256" || die "checksum download failed"

echo "Checking the checksum ..."
( cd "$TMP" && shasum -a 256 -c "$NAME.tar.gz.sha256" >/dev/null ) || die "checksum does not match; nothing was installed"

tar -xzf "$TMP/$NAME.tar.gz" -C "$TMP"
mkdir -p "$DEST"
cp "$TMP/$NAME/diskwise" "$DEST/diskwise.new"
chmod 755 "$DEST/diskwise.new"
mv -f "$DEST/diskwise.new" "$DEST/diskwise"

echo "Installed: $DEST/diskwise"
case ":$PATH:" in
  *":$DEST:"*) echo "Run: diskwise ui" ;;
  *) echo "Add it to your PATH (zsh):"
     echo "  echo 'export PATH=\"$DEST:\$PATH\"' >> ~/.zshrc && source ~/.zshrc"
     echo "Then run: diskwise ui" ;;
esac
