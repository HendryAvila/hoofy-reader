#!/usr/bin/env sh
# Installs Hoofy Reader into ~/.local/bin and ~/.local/share/applications for terminal + Omarchy launcher.
set -eu

ROOT="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
BIN="$ROOT/target/hoofy-reader"

if [ ! -x "$BIN" ]; then
    echo "Binary not found at $BIN — building first..."
    "$ROOT/scripts/dev-env.sh" build hoofy.desktop.main -o "$BIN"
fi

mkdir -p "$HOME/.local/bin" \
         "$HOME/.local/share/applications" \
         "$HOME/.local/share/icons/hicolor/scalable/apps"

ln -sf "$BIN" "$HOME/.local/bin/hoofy-reader"
cp "$ROOT/share/hoofy-reader.svg" "$HOME/.local/share/icons/hicolor/scalable/apps/hoofy-reader.svg"
sed "s|/home/hendry/.local/bin/hoofy-reader|$HOME/.local/bin/hoofy-reader|g" \
    "$ROOT/share/hoofy-reader.desktop" > "$HOME/.local/share/applications/hoofy-reader.desktop"

if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database "$HOME/.local/share/applications" 2>/dev/null || true
fi
if command -v xdg-mime >/dev/null 2>&1; then
    xdg-mime default hoofy-reader.desktop x-scheme-handler/hoofy 2>/dev/null || true
fi
if command -v gtk-update-icon-cache >/dev/null 2>&1; then
    gtk-update-icon-cache -f -t "$HOME/.local/share/icons/hicolor" 2>/dev/null || true
fi

echo "Installed:"
ls -la "$HOME/.local/bin/hoofy-reader" \
       "$HOME/.local/share/applications/hoofy-reader.desktop" \
       "$HOME/.local/share/icons/hicolor/scalable/apps/hoofy-reader.svg"
