#!/usr/bin/env sh
# Cross-platform C compiler wrapper for Blood FFI builds (Linux & macOS):
# - Linux: wires wgpu-native v29 + PDFium + portable $ORIGIN rpaths
# - macOS: wires PDFium + portable @executable_path rpaths (UI uses native Metal)
set -eu

ROOT="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
OS="$(uname -s)"
PDFIUM_DIR="${HOOFY_PDFIUM_DIR:-$ROOT/vendor/pdfium}"

INC_FLAGS=""
PRE_LINK_FLAGS=""
LINK_FLAGS=""

if [ "$OS" = "Linux" ]; then
    PRE_LINK_FLAGS="-Wl,-rpath,\$ORIGIN/../lib -Wl,-rpath,\$ORIGIN"
    WG="${HOOFY_WGPU_DIR:-}"
    if [ -z "$WG" ]; then
        if [ -d "/mnt/hdd/toolchains/wgpu-29" ]; then
            WG="/mnt/hdd/toolchains/wgpu-29"
        elif [ -d "$HOME/.local/share/wgpu-native" ]; then
            WG="$HOME/.local/share/wgpu-native"
        elif [ -d "$HOME/.local/wgpu-native" ]; then
            WG="$HOME/.local/wgpu-native"
        fi
    fi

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
elif [ "$OS" = "Darwin" ]; then
    PRE_LINK_FLAGS="-Wl,-rpath,@executable_path/../Frameworks -Wl,-rpath,@executable_path/../lib -Wl,-rpath,@executable_path"
    if [ -d "$PDFIUM_DIR/include" ]; then
        INC_FLAGS="$INC_FLAGS -I$PDFIUM_DIR/include"
    fi
    if [ -d "$PDFIUM_DIR/lib" ]; then
        LINK_FLAGS="$LINK_FLAGS -L$PDFIUM_DIR/lib -Wl,-rpath,$PDFIUM_DIR/lib"
    fi
else
    if [ -d "$PDFIUM_DIR/include" ]; then
        INC_FLAGS="$INC_FLAGS -I$PDFIUM_DIR/include"
    fi
    if [ -d "$PDFIUM_DIR/lib" ]; then
        LINK_FLAGS="$LINK_FLAGS -L$PDFIUM_DIR/lib"
    fi
fi

CC_BIN="${HOOFY_REAL_CC:-clang}"

case " $* " in
    *" -c "*)
        # shellcheck disable=SC2086
        exec "$CC_BIN" $INC_FLAGS "$@"
        ;;
    *)
        # shellcheck disable=SC2086
        exec "$CC_BIN" $INC_FLAGS $PRE_LINK_FLAGS "$@" $LINK_FLAGS
        ;;
esac
