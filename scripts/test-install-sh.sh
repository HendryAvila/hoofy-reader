#!/usr/bin/env sh
# End-to-end self-test for install.sh (verifies Linux/macOS archive install, checksum verification,
# tamper rejection, launcher/CLI wiring, and clean --uninstall inside an isolated sandbox).
set -eu

ROOT="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

OS="$(uname -s)"
FAKE_HOME="$TMP/home"
mkdir -p "$FAKE_HOME"

if [ "$OS" = "Darwin" ]; then
    ARCHIVE_NAME="hoofy-reader-0.2.0-macos-arm64.tar.gz"
    STAGE="$TMP/stage"
    mkdir -p "$STAGE/Hoofy Reader.app/Contents/MacOS" "$STAGE/Hoofy Reader.app/Contents/Frameworks"
    printf '#!/bin/sh\necho "hoofy-ok"\n' > "$STAGE/Hoofy Reader.app/Contents/MacOS/hoofy-reader"
    chmod +x "$STAGE/Hoofy Reader.app/Contents/MacOS/hoofy-reader"
    printf 'fake-dylib' > "$STAGE/Hoofy Reader.app/Contents/Frameworks/libpdfium.dylib"
    printf 'MIT' > "$STAGE/LICENSE"
    tar -C "$STAGE" -czf "$TMP/$ARCHIVE_NAME" "Hoofy Reader.app" "LICENSE"
else
    ARCHIVE_NAME="hoofy-reader-0.2.0-linux-x86_64.tar.gz"
    STAGE="$TMP/hoofy-reader-0.2.0-linux-x86_64"
    mkdir -p "$STAGE/bin" "$STAGE/lib" "$STAGE/share"
    printf '#!/bin/sh\necho "hoofy-ok"\n' > "$STAGE/bin/hoofy-reader"
    chmod +x "$STAGE/bin/hoofy-reader"
    printf 'fake-pdfium' > "$STAGE/lib/libpdfium.so"
    printf 'fake-wgpu' > "$STAGE/lib/libwgpu_native.so"
    cp "$ROOT/share/hoofy-reader.desktop" "$STAGE/share/hoofy-reader.desktop"
    cp "$ROOT/share/hoofy-reader.svg" "$STAGE/share/hoofy-reader.svg"
    cp "$ROOT/LICENSE" "$STAGE/LICENSE"
    tar -C "$TMP" -czf "$TMP/$ARCHIVE_NAME" "hoofy-reader-0.2.0-linux-x86_64"
fi

if command -v sha256sum >/dev/null 2>&1; then
    (cd "$TMP" && sha256sum "$ARCHIVE_NAME" > SHA256SUMS.txt)
else
    (cd "$TMP" && shasum -a 256 "$ARCHIVE_NAME" > SHA256SUMS.txt)
fi

# 1. Tampered checksum MUST fail
printf '0000000000000000000000000000000000000000000000000000000000000000  %s\n' "$ARCHIVE_NAME" > "$TMP/BADSUMS.txt"
if HOME="$FAKE_HOME" XDG_DATA_HOME="$FAKE_HOME/.local/share" sh "$ROOT/install.sh" \
    --prefix "$FAKE_HOME/.local" --app-dir "$FAKE_HOME/Applications" \
    --local-archive "$TMP/$ARCHIVE_NAME" --local-checksums "$TMP/BADSUMS.txt" --no-path >/dev/null 2>&1; then
    echo "FAIL: tampered checksum was unexpectedly accepted" >&2
    exit 1
fi

# 2. Valid install MUST succeed, wire CLI + launcher, and preserve user hoofy.db
mkdir -p "$FAKE_HOME/.local/share/hoofy-reader"
printf 'keep-my-books' > "$FAKE_HOME/.local/share/hoofy-reader/hoofy.db"

HOME="$FAKE_HOME" XDG_DATA_HOME="$FAKE_HOME/.local/share" sh "$ROOT/install.sh" \
    --prefix "$FAKE_HOME/.local" --app-dir "$FAKE_HOME/Applications" \
    --local-archive "$TMP/$ARCHIVE_NAME" --local-checksums "$TMP/SHA256SUMS.txt" --no-path

if [ "$OS" = "Darwin" ]; then
    test -x "$FAKE_HOME/Applications/Hoofy Reader.app/Contents/MacOS/hoofy-reader"
    test "$("$FAKE_HOME/Applications/Hoofy Reader.app/Contents/MacOS/hoofy-reader")" = "hoofy-ok"
else
    test -L "$FAKE_HOME/.local/bin/hoofy-reader"
    test -x "$FAKE_HOME/.local/lib/hoofy-reader/bin/hoofy-reader"
    test -f "$FAKE_HOME/.local/lib/hoofy-reader/lib/libpdfium.so"
    test -f "$FAKE_HOME/.local/lib/hoofy-reader/lib/libwgpu_native.so"
    test -f "$FAKE_HOME/.local/share/hoofy-reader/hoofy.db"
    test -f "$FAKE_HOME/.local/share/applications/hoofy-reader.desktop"
    test -f "$FAKE_HOME/.local/share/icons/hicolor/scalable/apps/hoofy-reader.svg"
    test "$("$FAKE_HOME/.local/bin/hoofy-reader")" = "hoofy-ok"
fi

# 3. Clean --uninstall MUST remove everything installed while preserving user hoofy.db
HOME="$FAKE_HOME" XDG_DATA_HOME="$FAKE_HOME/.local/share" sh "$ROOT/install.sh" \
    --prefix "$FAKE_HOME/.local" --app-dir "$FAKE_HOME/Applications" --uninstall

if [ "$OS" = "Darwin" ]; then
    test ! -d "$FAKE_HOME/Applications/Hoofy Reader.app"
else
    test ! -e "$FAKE_HOME/.local/bin/hoofy-reader"
    test ! -d "$FAKE_HOME/.local/lib/hoofy-reader"
    test -f "$FAKE_HOME/.local/share/hoofy-reader/hoofy.db"
    test ! -f "$FAKE_HOME/.local/share/applications/hoofy-reader.desktop"
fi

echo "PASS: install.sh self-test ($OS)"
