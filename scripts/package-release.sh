#!/usr/bin/env sh
# Packages a self-contained Hoofy Reader release archive for Linux or macOS.
# Usage: ./scripts/package-release.sh <version> [out_dir] [--build]
set -eu

ROOT="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
VERSION="${1:-0.2.0}"
VERSION="${VERSION#v}"
OUT_DIR="${2:-$ROOT/dist}"
DO_BUILD=0
for arg in "$@"; do
    if [ "$arg" = "--build" ]; then DO_BUILD=1; fi
done

OS="$(uname -s)"
RAW_ARCH="$(uname -m)"
case "$RAW_ARCH" in
    x86_64|amd64) ARCH="x86_64" ;;
    aarch64|arm64) ARCH="arm64" ;;
    *) echo "error: unsupported architecture: $RAW_ARCH" >&2; exit 1 ;;
esac

BIN="$ROOT/target/hoofy-reader"
if [ "$DO_BUILD" -eq 1 ] || [ ! -x "$BIN" ]; then
    mkdir -p "$ROOT/target"
    "$ROOT/scripts/dev-env.sh" build hoofy.desktop.main --release -o "$BIN"
fi

mkdir -p "$OUT_DIR"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

PDFIUM_DIR="${HOOFY_PDFIUM_DIR:-$ROOT/vendor/pdfium}"

if [ "$OS" = "Linux" ]; then
    ARCHIVE_NAME="hoofy-reader-${VERSION}-linux-${ARCH}.tar.gz"
    STAGE="$TMP/hoofy-reader-${VERSION}-linux-${ARCH}"
    mkdir -p "$STAGE/bin" "$STAGE/lib" "$STAGE/share"

    cp "$BIN" "$STAGE/bin/hoofy-reader"
    chmod +x "$STAGE/bin/hoofy-reader"

    if [ ! -f "$PDFIUM_DIR/lib/libpdfium.so" ]; then
        echo "error: libpdfium.so not found at $PDFIUM_DIR/lib/libpdfium.so" >&2
        exit 1
    fi
    cp "$PDFIUM_DIR/lib/libpdfium.so" "$STAGE/lib/libpdfium.so"

    WG="${HOOFY_WGPU_DIR:-}"
    if [ -z "$WG" ]; then
        for cand in "/mnt/hdd/toolchains/wgpu-29" "$HOME/.local/share/wgpu-native" "$HOME/.local/wgpu-native" "/usr/local"; do
            if [ -f "$cand/lib/libwgpu_native.so" ]; then
                WG="$cand"
                break
            fi
        done
    fi
    if [ -n "$WG" ] && [ -f "$WG/lib/libwgpu_native.so" ]; then
        cp "$WG/lib/libwgpu_native.so" "$STAGE/lib/libwgpu_native.so"
    else
        echo "error: libwgpu_native.so not found (set HOOFY_WGPU_DIR)" >&2
        exit 1
    fi

    if command -v patchelf >/dev/null 2>&1; then
        patchelf --set-rpath '$ORIGIN/../lib:$ORIGIN' "$STAGE/bin/hoofy-reader"
    fi

    cp "$ROOT/share/hoofy-reader.desktop" "$STAGE/share/hoofy-reader.desktop"
    cp "$ROOT/share/hoofy-reader.svg" "$STAGE/share/hoofy-reader.svg"
    cp "$ROOT/LICENSE" "$STAGE/LICENSE"

    tar -C "$TMP" -czf "$OUT_DIR/$ARCHIVE_NAME" "hoofy-reader-${VERSION}-linux-${ARCH}"

elif [ "$OS" = "Darwin" ]; then
    ARCHIVE_NAME="hoofy-reader-${VERSION}-macos-${ARCH}.tar.gz"
    STAGE="$TMP/stage"
    APP="$STAGE/Hoofy Reader.app"
    mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Frameworks" "$APP/Contents/Resources"

    cp "$BIN" "$APP/Contents/MacOS/hoofy-reader"
    chmod +x "$APP/Contents/MacOS/hoofy-reader"

    if [ ! -f "$PDFIUM_DIR/lib/libpdfium.dylib" ]; then
        echo "error: libpdfium.dylib not found at $PDFIUM_DIR/lib/libpdfium.dylib" >&2
        exit 1
    fi
    cp "$PDFIUM_DIR/lib/libpdfium.dylib" "$APP/Contents/Frameworks/libpdfium.dylib"

    # Rewrite dylib install_name and binary load command to portable @executable_path/../Frameworks
    install_name_tool -id "@rpath/libpdfium.dylib" "$APP/Contents/Frameworks/libpdfium.dylib"
    OLD_REF="$(otool -L "$APP/Contents/MacOS/hoofy-reader" | awk '/libpdfium\.dylib/{print $1; exit}')"
    if [ -n "$OLD_REF" ] && [ "$OLD_REF" != "@executable_path/../Frameworks/libpdfium.dylib" ]; then
        install_name_tool -change "$OLD_REF" "@executable_path/../Frameworks/libpdfium.dylib" "$APP/Contents/MacOS/hoofy-reader"
    fi
    install_name_tool -add_rpath "@executable_path/../Frameworks" "$APP/Contents/MacOS/hoofy-reader" 2>/dev/null || true

    # Generate native .icns icon from assets/hoofy-logo.png
    if [ -f "$ROOT/assets/hoofy-logo.png" ] && command -v sips >/dev/null 2>&1 && command -v iconutil >/dev/null 2>&1; then
        ICONSET="$TMP/hoofy-reader.iconset"
        mkdir -p "$ICONSET"
        for sz in 16 32 128 256 512; do
            sips -z "$sz" "$sz" "$ROOT/assets/hoofy-logo.png" --out "$ICONSET/icon_${sz}x${sz}.png" >/dev/null
            sz2=$((sz * 2))
            sips -z "$sz2" "$sz2" "$ROOT/assets/hoofy-logo.png" --out "$ICONSET/icon_${sz}x${sz}@2x.png" >/dev/null
        done
        iconutil -c icns "$ICONSET" -o "$APP/Contents/Resources/hoofy-reader.icns"
    fi

    sed "s/@VERSION@/${VERSION}/g" "$ROOT/share/macos/Info.plist" > "$APP/Contents/Info.plist"
    cp "$ROOT/LICENSE" "$STAGE/LICENSE"

    # Ad-hoc sign bundle so Apple Silicon runs the app cleanly
    codesign --force --deep --sign - "$APP"

    tar -C "$STAGE" -czf "$OUT_DIR/$ARCHIVE_NAME" "Hoofy Reader.app" "LICENSE"
else
    echo "error: use scripts/package-release.ps1 on Windows ($OS)" >&2
    exit 1
fi

echo "Packaged: $OUT_DIR/$ARCHIVE_NAME"
if command -v sha256sum >/dev/null 2>&1; then
    (cd "$OUT_DIR" && sha256sum "$ARCHIVE_NAME")
elif command -v shasum >/dev/null 2>&1; then
    (cd "$OUT_DIR" && shasum -a 256 "$ARCHIVE_NAME")
fi
