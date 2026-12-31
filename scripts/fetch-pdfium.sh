#!/usr/bin/env sh
# Downloads prebuilt Apache-2.0 PDFium binaries from bblanchon/pdfium-binaries
# into vendor/pdfium/ and mirrors them into pkg/doc.pdf/vendor/pdfium/ for Blood FFI.
set -eu

ROOT="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
DEST="${HOOFY_PDFIUM_DIR:-$ROOT/vendor/pdfium}"
PKG_PDFIUM="$ROOT/pkg/doc.pdf/vendor/pdfium"

mirror_into_pkg() {
    # Blood's native link security check rejects symbolic link components in include_dirs/lib_dirs,
    # so mirror include/ and lib/ as real directories inside pkg/doc.pdf/vendor/pdfium/.
    if [ -L "$PKG_PDFIUM" ]; then
        rm -f "$PKG_PDFIUM"
    fi
    mkdir -p "$PKG_PDFIUM/include" "$PKG_PDFIUM/lib"
    cp -R "$DEST/include/." "$PKG_PDFIUM/include/"
    cp -R "$DEST/lib/." "$PKG_PDFIUM/lib/"
}

if [ -f "$DEST/include/fpdfview.h" ] && { [ -f "$DEST/lib/libpdfium.so" ] || [ -f "$DEST/lib/libpdfium.dylib" ] || [ -f "$DEST/lib/pdfium.lib" ] || [ -f "$DEST/lib/pdfium.dll.lib" ]; }; then
    if [ -f "$DEST/lib/pdfium.dll.lib" ] && [ ! -f "$DEST/lib/pdfium.lib" ]; then
        cp "$DEST/lib/pdfium.dll.lib" "$DEST/lib/pdfium.lib"
    fi
    mirror_into_pkg
    echo "PDFium already present at $DEST"
    exit 0
fi

OS="$(uname -s)"
ARCH="$(uname -m)"

case "$OS:$ARCH" in
    Linux:x86_64)   ASSET="pdfium-linux-x64.tgz" ;;
    Linux:aarch64|Linux:arm64) ASSET="pdfium-linux-arm64.tgz" ;;
    Darwin:arm64)   ASSET="pdfium-mac-arm64.tgz" ;;
    Darwin:x86_64)  ASSET="pdfium-mac-x64.tgz" ;;
    MINGW*:x86_64|MSYS*:x86_64|CYGWIN*:x86_64) ASSET="pdfium-win-x64.tgz" ;;
    MINGW*:aarch64|MSYS*:aarch64|CYGWIN*:aarch64|MINGW*:arm64|MSYS*:arm64) ASSET="pdfium-win-arm64.tgz" ;;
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

if [ -f "$DEST/lib/pdfium.dll.lib" ] && [ ! -f "$DEST/lib/pdfium.lib" ]; then
    cp "$DEST/lib/pdfium.dll.lib" "$DEST/lib/pdfium.lib"
fi

mirror_into_pkg
echo "Installed PDFium into $DEST"
ls -la "$DEST/lib" "$DEST/include" | head -n 30
