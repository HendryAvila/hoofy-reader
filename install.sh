#!/usr/bin/env sh
# Hoofy Reader — One-command installer for Linux and macOS.
#
# Install latest release:
#   curl -fsSL https://raw.githubusercontent.com/HendryAvila/hoofy-reader/master/install.sh | sh
#
# Uninstall:
#   curl -fsSL https://raw.githubusercontent.com/HendryAvila/hoofy-reader/master/install.sh | sh -s -- --uninstall
set -eu

REPO="${HOOFY_REPO:-HendryAvila/hoofy-reader}"
VERSION="${HOOFY_VERSION:-latest}"
PREFIX="${HOOFY_PREFIX:-$HOME/.local}"
APP_DIR="${HOOFY_APP_DIR:-}"
LOCAL_ARCHIVE="${HOOFY_LOCAL_ARCHIVE:-}"
LOCAL_CHECKSUMS="${HOOFY_LOCAL_CHECKSUMS:-}"
UNINSTALL=0
NO_PATH=0

usage() {
    cat <<'EOF'
Hoofy Reader Installer (Linux & macOS)

Usage:
  install.sh [options]

Options:
  --version <vX.Y.Z|latest>  Release version to install (default: latest)
  --repo <owner/repo>        GitHub repository (default: HendryAvila/hoofy-reader)
  --prefix <dir>             Linux install prefix (default: ~/.local)
  --app-dir <dir>            macOS Applications directory (default: /Applications or ~/Applications)
  --local-archive <file>     Install from a local release .tar.gz archive
  --local-checksums <file>   Verify local archive against a SHA256SUMS.txt file
  --no-path                  Do not modify shell profile PATH
  --uninstall                Remove Hoofy Reader from this machine
  -h, --help                 Show this help
EOF
}

while [ $# -gt 0 ]; do
    case "$1" in
        --version) VERSION="$2"; shift 2 ;;
        --repo) REPO="$2"; shift 2 ;;
        --prefix) PREFIX="$2"; shift 2 ;;
        --app-dir) APP_DIR="$2"; shift 2 ;;
        --local-archive) LOCAL_ARCHIVE="$2"; shift 2 ;;
        --local-checksums) LOCAL_CHECKSUMS="$2"; shift 2 ;;
        --no-path) NO_PATH=1; shift ;;
        --uninstall) UNINSTALL=1; shift ;;
        -h|--help) usage; exit 0 ;;
        *) echo "hoofy-reader: unknown option: $1" >&2; usage >&2; exit 2 ;;
    esac
done

say() { printf '%s\n' "$*"; }
err() { printf 'error: %s\n' "$*" >&2; exit 1; }

need_cmd() {
    command -v "$1" >/dev/null 2>&1 || err "required command '$1' not found"
}

sha256_file() {
    if command -v sha256sum >/dev/null 2>&1; then
        sha256sum "$1" | awk '{print $1}'
    elif command -v shasum >/dev/null 2>&1; then
        shasum -a 256 "$1" | awk '{print $1}'
    elif command -v openssl >/dev/null 2>&1; then
        openssl dgst -sha256 "$1" | awk '{print $NF}'
    else
        err "no SHA-256 tool found (install sha256sum, shasum, or openssl)"
    fi
}

verify_checksum() {
    file="$1"
    sums="$2"
    asset_name="$3"
    [ -f "$sums" ] || return 0
    expected="$(awk -v name="$asset_name" '$2 == name || $2 == ("*" name) { print $1; exit }' "$sums")"
    if [ -z "$expected" ]; then
        err "checksum for $asset_name not found in $sums"
    fi
    actual="$(sha256_file "$file")"
    if [ "$actual" != "$expected" ]; then
        err "SHA-256 mismatch for $asset_name (expected $expected, got $actual)"
    fi
    say "Verified SHA-256 checksum ($asset_name)"
}

ensure_path_in_profile() {
    bin_dir="$1"
    [ "$NO_PATH" -eq 0 ] || return 0
    case ":${PATH:-}:" in
        *":$bin_dir:"*) return 0 ;;
    esac

    line="export PATH=\"$bin_dir:\$PATH\""
    updated=""
    for rc in "$HOME/.zshrc" "$HOME/.bashrc" "$HOME/.profile"; do
        if [ -f "$rc" ]; then
            if ! grep -Fq "$bin_dir" "$rc" 2>/dev/null; then
                printf '\n# Hoofy Reader\n%s\n' "$line" >> "$rc"
                updated="$rc"
            fi
        fi
    done
    if [ -z "$updated" ]; then
        printf '\n# Hoofy Reader\n%s\n' "$line" >> "$HOME/.profile"
        updated="$HOME/.profile"
    fi
    say "Added $bin_dir to PATH in $updated (open a new shell or run: $line)"
}

resolve_latest_tag() {
    need_cmd curl
    # Follow redirect on /releases/latest to avoid GitHub API rate limits
    eff_url="$(curl -fsSL -o /dev/null -w '%{url_effective}' "https://github.com/${REPO}/releases/latest")" || \
        err "could not resolve latest release from https://github.com/${REPO}/releases/latest"
    tag="${eff_url##*/}"
    case "$tag" in
        releases|latest|"")
            err "no published releases found yet at https://github.com/${REPO}/releases"
            ;;
    esac
    printf '%s' "$tag"
}

OS="$(uname -s)"
RAW_ARCH="$(uname -m)"
case "$RAW_ARCH" in
    x86_64|amd64) ARCH="x86_64" ;;
    aarch64|arm64) ARCH="arm64" ;;
    *) err "unsupported CPU architecture: $RAW_ARCH" ;;
esac

case "$OS" in
    Linux)  OS_TAG="linux" ;;
    Darwin) OS_TAG="macos" ;;
    *)      err "unsupported OS '$OS' — on Windows run: irm https://raw.githubusercontent.com/${REPO}/master/install.ps1 | iex" ;;
esac

# --- Uninstall mode ---
if [ "$UNINSTALL" -eq 1 ]; then
    if [ "$OS_TAG" = "macos" ]; then
        for cand in "${APP_DIR:-/Applications}/Hoofy Reader.app" "$HOME/Applications/Hoofy Reader.app"; do
            if [ -d "$cand" ]; then
                rm -rf "$cand"
                say "Removed $cand"
            fi
        done
        for link in "/usr/local/bin/hoofy-reader" "/opt/homebrew/bin/hoofy-reader" "$PREFIX/bin/hoofy-reader"; do
            if [ -L "$link" ] || [ -f "$link" ]; then
                rm -f "$link" 2>/dev/null || true
                say "Removed $link"
            fi
        done
    else
        DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
        rm -rf "$PREFIX/lib/hoofy-reader"
        rm -f "$PREFIX/bin/hoofy-reader" \
              "$DATA_HOME/applications/hoofy-reader.desktop" \
              "$DATA_HOME/icons/hicolor/scalable/apps/hoofy-reader.svg"
        if command -v update-desktop-database >/dev/null 2>&1; then
            update-desktop-database "$DATA_HOME/applications" 2>/dev/null || true
        fi
        say "Removed Hoofy Reader from $PREFIX"
    fi
    say "Hoofy Reader uninstalled. Your library and notes remain untouched in your user data directory."
    exit 0
fi

if [ "$OS_TAG" = "macos" ] && [ "$ARCH" = "x86_64" ]; then
    err "macOS Intel (x86_64) prebuilt binaries are not yet published (Apple Silicon arm64 is supported). See README.md for details."
fi

need_cmd tar

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

if [ -n "$LOCAL_ARCHIVE" ]; then
    [ -f "$LOCAL_ARCHIVE" ] || err "local archive not found: $LOCAL_ARCHIVE"
    ARCHIVE_FILE="$LOCAL_ARCHIVE"
    ASSET_NAME="$(basename "$LOCAL_ARCHIVE")"
    if [ -n "$LOCAL_CHECKSUMS" ]; then
        verify_checksum "$ARCHIVE_FILE" "$LOCAL_CHECKSUMS" "$ASSET_NAME"
    fi
else
    need_cmd curl
    if [ "$VERSION" = "latest" ]; then
        TAG="$(resolve_latest_tag)"
    else
        case "$VERSION" in
            v*) TAG="$VERSION" ;;
            *)  TAG="v$VERSION" ;;
        esac
    fi
    VER_NUM="${TAG#v}"
    ASSET_NAME="hoofy-reader-${VER_NUM}-${OS_TAG}-${ARCH}.tar.gz"
    BASE_URL="https://github.com/${REPO}/releases/download/${TAG}"
    ARCHIVE_FILE="$TMP/$ASSET_NAME"
    SUMS_FILE="$TMP/SHA256SUMS.txt"

    say "Downloading Hoofy Reader ${TAG} (${OS_TAG}/${ARCH})..."
    curl -fL --progress-bar "${BASE_URL}/${ASSET_NAME}" -o "$ARCHIVE_FILE" || \
        err "failed to download ${BASE_URL}/${ASSET_NAME}"

    if curl -fsSL "${BASE_URL}/SHA256SUMS.txt" -o "$SUMS_FILE" 2>/dev/null; then
        verify_checksum "$ARCHIVE_FILE" "$SUMS_FILE" "$ASSET_NAME"
    fi
fi

EXTRACT_DIR="$TMP/extract"
mkdir -p "$EXTRACT_DIR"
tar -xzf "$ARCHIVE_FILE" -C "$EXTRACT_DIR"

if [ "$OS_TAG" = "macos" ]; then
    SRC_APP="$EXTRACT_DIR/Hoofy Reader.app"
    [ -d "$SRC_APP" ] || err "archive did not contain 'Hoofy Reader.app'"

    if [ -z "$APP_DIR" ]; then
        if [ -w "/Applications" ]; then
            APP_DIR="/Applications"
        else
            APP_DIR="$HOME/Applications"
        fi
    fi
    mkdir -p "$APP_DIR"
    DEST_APP="$APP_DIR/Hoofy Reader.app"
    rm -rf "$DEST_APP"
    cp -R "$SRC_APP" "$DEST_APP"

    # Remove quarantine attribute so Spotlight/Finder launches cleanly
    xattr -dr com.apple.quarantine "$DEST_APP" 2>/dev/null || true

    # Wire CLI command `hoofy-reader`
    if [ -d "/opt/homebrew/bin" ] && [ -w "/opt/homebrew/bin" ]; then
        BIN_DIR="/opt/homebrew/bin"
    elif [ -d "/usr/local/bin" ] && [ -w "/usr/local/bin" ]; then
        BIN_DIR="/usr/local/bin"
    else
        BIN_DIR="$PREFIX/bin"
        mkdir -p "$BIN_DIR"
    fi
    ln -sf "$DEST_APP/Contents/MacOS/hoofy-reader" "$BIN_DIR/hoofy-reader"
    ensure_path_in_profile "$BIN_DIR"

    # Register hoofy:// URL scheme and document associations with LaunchServices
    LSREG="/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister"
    if [ -x "$LSREG" ]; then
        "$LSREG" -f "$DEST_APP" >/dev/null 2>&1 || true
    fi

    say ""
    say "Hoofy Reader installed successfully!"
    say "  App bundle : $DEST_APP"
    say "  CLI command: $BIN_DIR/hoofy-reader"
    say ""
    say "Launch from Spotlight ('Hoofy Reader') or run: hoofy-reader"
else
    # Linux installation into $PREFIX/lib/hoofy-reader + $PREFIX/bin/hoofy-reader
    # (kept strictly separate from $XDG_DATA_HOME/hoofy-reader where hoofy.db lives)
    SRC_ROOT="$(find "$EXTRACT_DIR" -mindepth 1 -maxdepth 1 -type d | head -n 1)"
    [ -n "$SRC_ROOT" ] && [ -x "$SRC_ROOT/bin/hoofy-reader" ] || err "archive did not contain bin/hoofy-reader"

    INSTALL_ROOT="$PREFIX/lib/hoofy-reader"
    BIN_DIR="$PREFIX/bin"
    DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
    APPS_DIR="$DATA_HOME/applications"
    ICONS_DIR="$DATA_HOME/icons/hicolor/scalable/apps"

    mkdir -p "$PREFIX/lib" "$BIN_DIR" "$APPS_DIR" "$ICONS_DIR"
    rm -rf "$INSTALL_ROOT"
    mkdir -p "$INSTALL_ROOT"
    cp -R "$SRC_ROOT/." "$INSTALL_ROOT/"
    chmod +x "$INSTALL_ROOT/bin/hoofy-reader"

    ln -sf "$INSTALL_ROOT/bin/hoofy-reader" "$BIN_DIR/hoofy-reader"

    if [ -f "$INSTALL_ROOT/share/hoofy-reader.svg" ]; then
        cp "$INSTALL_ROOT/share/hoofy-reader.svg" "$ICONS_DIR/hoofy-reader.svg"
    fi
    if [ -f "$INSTALL_ROOT/share/hoofy-reader.desktop" ]; then
        sed "s|^Exec=.*|Exec=$BIN_DIR/hoofy-reader %U|g" \
            "$INSTALL_ROOT/share/hoofy-reader.desktop" > "$APPS_DIR/hoofy-reader.desktop"
    fi

    if command -v update-desktop-database >/dev/null 2>&1; then
        update-desktop-database "$APPS_DIR" 2>/dev/null || true
    fi
    if command -v xdg-mime >/dev/null 2>&1; then
        xdg-mime default hoofy-reader.desktop x-scheme-handler/hoofy 2>/dev/null || true
    fi
    if command -v gtk-update-icon-cache >/dev/null 2>&1; then
        gtk-update-icon-cache -f -t "$DATA_HOME/icons/hicolor" 2>/dev/null || true
    fi

    ensure_path_in_profile "$BIN_DIR"

    say ""
    say "Hoofy Reader installed successfully!"
    say "  Binary   : $BIN_DIR/hoofy-reader"
    say "  Runtime  : $INSTALL_ROOT"
    say "  Launcher : $APPS_DIR/hoofy-reader.desktop"
    say ""
    say "Run 'hoofy-reader' in your terminal or open 'Hoofy Reader' from your app launcher."
fi
