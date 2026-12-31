#!/usr/bin/env sh
# Runs Blood commands with the project's toolchain and C/wgpu/PDFium wrapper (Linux & macOS).
set -eu

ROOT="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"

BLOOD_CMD="${BLOOD_BIN:-}"
if [ -z "$BLOOD_CMD" ]; then
    if command -v blood >/dev/null 2>&1; then
        BLOOD_CMD="$(command -v blood)"
    elif [ -x "/mnt/hdd/toolchains/blood-0.0.22/blood" ]; then
        BLOOD_CMD="/mnt/hdd/toolchains/blood-0.0.22/blood"
    elif [ -x "$HOME/.blood/bin/blood" ]; then
        BLOOD_CMD="$HOME/.blood/bin/blood"
    elif [ -x "/opt/homebrew/bin/blood" ]; then
        BLOOD_CMD="/opt/homebrew/bin/blood"
    else
        echo "error: blood 0.0.22 not found (set BLOOD_BIN or add blood to PATH)" >&2
        exit 1
    fi
fi

export BLOOD_CC="$ROOT/scripts/blood-cc.sh"
exec "$BLOOD_CMD" "$@"
