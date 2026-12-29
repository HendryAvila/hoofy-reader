#!/usr/bin/env sh
# Downloads prebuilt Apache-2.0 PDFium binaries from bblanchon/pdfium-binaries into vendor/pdfium/.
set -eu

ROOT="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
DEST="${HOOFY_PDFIUM_DIR:-$ROOT/vendor/pdfium}"

if [ -f "$DEST/include/fpdfview.h" ] && { [ -f "$DEST/lib/libpdfium.so" ] || [ -f "$DEST/lib/libpdfium.dylib" ] || [ -f "$DEST/lib/pdfium.dll.lib" ]; }; then
    echo "PDFium already present at $DEST"
    exit 0
fi

OS="$(uname -s)"
ARCH="$(uname -m)"

case "$OS:$ARCH" in
    Linux:x86_64)   ASSET="pdfium-linux-x64.tgz" ;;
    Linux:aarch64)  ASSET="pdfium-linux-arm64.tgz" ;;
    Darwin:arm64)   ASSET="pdfium-mac-arm64.tgz" ;;
    Darwin:x86_64)  ASSET="pdfium-mac-x64.tgz" ;;
    MINGW*:x86_64|MSYS*:x86_64|CYGWIN*:x86_64) ASSET="pdfium-win-x64.tgz" ;;
    *)
        echo "Unsupported platform: $OS:$ARCH" >&2
        exit 1
        ;;
esac

URL="https://github.com/bblanchon/pdfium-binaries/releases/latest/download/${ASSET}"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "Fetching $URL ..."
curl -fsSL "$URL" -o "$TMP/$ASSET"
mkdir -p "$DEST"
tar -xzf "$TMP/$ASSET" -C "$DEST"
echo "Installed PDFium into $DEST"
ls -la "$DEST/lib" "$DEST/include" | head -n 30
