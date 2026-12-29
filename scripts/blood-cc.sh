#!/usr/bin/env sh
# C compiler wrapper for Blood FFI builds: wires wgpu-native v29 (and optional PDFium)
# without requiring root installation into /usr/local.
set -eu

ROOT="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
WG="${HOOFY_WGPU_DIR:-}"
if [ -z "$WG" ]; then
    if [ -d "/mnt/hdd/toolchains/wgpu-29" ]; then
        WG="/mnt/hdd/toolchains/wgpu-29"
    elif [ -d "$HOME/.local/share/wgpu-native" ]; then
        WG="$HOME/.local/share/wgpu-native"
    fi
fi

PDFIUM_DIR="${HOOFY_PDFIUM_DIR:-$ROOT/vendor/pdfium}"

INC_FLAGS=""
LINK_FLAGS=""

if [ -n "$WG" ] && [ -d "$WG/include" ]; then
    INC_FLAGS="$INC_FLAGS -I$WG/include"
fi
if [ -n "$WG" ] && [ -d "$WG/lib" ]; then
    LINK_FLAGS="$LINK_FLAGS -L$WG/lib -Wl,-rpath,$WG/lib"
fi
if [ -d "$PDFIUM_DIR/include" ]; then
    INC_FLAGS="$INC_FLAGS -I$PDFIUM_DIR/include"
fi
if [ -d "$PDFIUM_DIR/lib" ]; then
    LINK_FLAGS="$LINK_FLAGS -L$PDFIUM_DIR/lib -Wl,-rpath,$PDFIUM_DIR/lib"
fi

case " $* " in
    *" -c "*)
        # shellcheck disable=SC2086
        exec clang $INC_FLAGS "$@"
        ;;
    *)
        # shellcheck disable=SC2086
        exec clang $INC_FLAGS "$@" $LINK_FLAGS
        ;;
esac
