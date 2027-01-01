<p align="center">
  <img src="assets/hoofy-banner.png" alt="Hoofy Reader — Atelier Editorial" width="100%" />
</p>

<p align="center">
  <a href="https://github.com/HendryAvila/hoofy-reader/releases/latest"><img src="https://img.shields.io/github/v/release/HendryAvila/hoofy-reader?style=flat-square&color=B84A27" alt="Latest Release" /></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-B84A27?style=flat-square" alt="License: MIT" /></a>
  <img src="https://img.shields.io/badge/Native_GPU-No_Electron-1F1C18?style=flat-square" alt="Native GPU, No Electron" />
  <img src="https://img.shields.io/badge/Language-Blood_0.0.22-1F1C18?style=flat-square" alt="Blood 0.0.22" />
  <img src="https://img.shields.io/badge/Platform-Windows_%C2%B7_macOS_%C2%B7_Linux-6C6457?style=flat-square" alt="Windows, macOS, Linux" />
</p>

<p align="center">
  <strong>English</strong> · <a href="README.es.md">Español</a> · <a href="https://hendryavila.github.io/hoofy-reader/">Website</a> · <a href="https://github.com/HendryAvila/hoofy-reader/releases/latest">Download</a>
</p>

# Hoofy Reader

**Hoofy Reader** is an open-source, **native GPU-accelerated desktop reading studio** (zero Electron) written in **[Blood](https://blood-lang.org)** — built for deep reading, highlighting, anchored notes, and knowledge synthesis across **PDF, EPUB, MOBI, Manga (CBZ/CBR/CB7), Markdown, HTML, TXT, and FB2**.

Designed with the **01 · Atelier Editorial** aesthetic — archival warm paper (`#F6F2E9`), serif editorial typography, live marginalia beside the text, 12 curated themes, bidirectional **Obsidian Live Sync** with `hoofy://` deep-links, **SM-2 spaced repetition / AnkiConnect**, offline OCR, and zero-polling live theme sync with **Omarchy Linux**.

> **100% local-first & offline.** Your books, highlights, visual snapshots, and notes belong entirely to you in SQLite and Markdown — no cloud lock-in, no monthly subscriptions.

---

## One-Command Install (Zero Dependencies)

No compiler, Blood toolchain, or runtime setup required. Official releases bundle PDFium (and `wgpu-native` on Linux) and verify every download with **SHA-256**.

### Windows 10 / 11 (PowerShell — no admin required)
```powershell
irm https://raw.githubusercontent.com/HendryAvila/hoofy-reader/master/install.ps1 | iex
```
- Installs `hoofy-reader.exe` + `pdfium.dll` in `%LOCALAPPDATA%\Programs\Hoofy Reader`, adds `hoofy-reader` to your user `PATH`, creates the Start Menu shortcut, and registers `hoofy://` for Obsidian deep-links.

### macOS (Apple Silicon) & Linux (`x86_64` / `arm64`)
```sh
curl -fsSL https://raw.githubusercontent.com/HendryAvila/hoofy-reader/master/install.sh | sh
```
Or via Homebrew (`macOS` / `Linux`):
```sh
brew install HendryAvila/tap/hoofy-reader
```
- **macOS:** Installs `Hoofy Reader.app` into `/Applications` (or `~/Applications`), wires `hoofy-reader` CLI, and registers `hoofy://`.
- **Linux:** Installs the self-contained runtime in `~/.local/lib/hoofy-reader`, symlinks `~/.local/bin/hoofy-reader`, adds the desktop launcher (GNOME, KDE, Hyprland, Omarchy), and registers `hoofy://`.

### Built-in Auto-Updates & Package Managers
Every release publishes `latest.json` + `SHA256SUMS.txt`. Hoofy Reader checks for updates every 24h in the background, shows an in-app update banner, and updates atomically with mandatory **SHA-256 verification** (while respecting AUR, Homebrew, and WinGet installations without overwriting managed files).
```sh
hoofy-reader --version
hoofy-reader --check-update
hoofy-reader --update
```
Native manifests for **AUR (`hoofy-reader-bin`)**, **Homebrew Tap**, and **WinGet** live in [`packaging/`](packaging/).

<details>
<summary>Uninstall in 1 command (preserves your library & notes)</summary>

```sh
# Linux / macOS
curl -fsSL https://raw.githubusercontent.com/HendryAvila/hoofy-reader/master/install.sh | sh -s -- --uninstall
```
```powershell
# Windows (PowerShell)
$env:HOOFY_UNINSTALL="1"; irm https://raw.githubusercontent.com/HendryAvila/hoofy-reader/master/install.ps1 | iex
```
</details>

---

## Screenshots

### Atelier Visual Library & Custom Shelves
<p align="center">
  <img src="assets/screenshots/library.png" alt="Hoofy Reader — Visual Library and Custom Shelves" width="100%" />
</p>

### Deep Reading, Anchored Marginalia & `#tags` (PDF Text Mode + Notes)
<p align="center">
  <img src="assets/screenshots/reader-notes.png" alt="Hoofy Reader — Reader with Anchored Notes and Tags" width="100%" />
</p>

### 12 Atelier Themes, Live Theme Studio & Omarchy Theme Sync
<p align="center">
  <img src="assets/screenshots/theme-studio-dark.png" alt="Hoofy Reader — Theme Studio and Dark Mode" width="100%" />
</p>

---

## Why Hoofy Reader?

Most desktop reading workflows are fragmented: lightweight EPUB readers struggle with technical PDFs, PDF viewers feel rigid and ignore deep note-taking, and modern highlight-to-Obsidian tools charge monthly subscriptions or run inside heavy Electron shells.

**Hoofy Reader** unifies everything into one fast, native GPU app:

| Format | Engine | Highlights |
|---|---|---|
| **PDF** (`.pdf`) | **PDFium** (thin C FFI, Apache-2.0) | HiDPI rendering, continuous mouse-wheel scroll, hue-preserving dark ink, auto margin crop, 2-column detection, clean Serif Text Mode, multi-page search, direct text selection, links, passwords, and annotated PDF export |
| **EPUB** (`.epub`) | **Pure Blood** (`pkg/zip` + OPF/NCX/nav.xhtml) | Continuous multi-chapter reflow, embedded images, EPUB3 `nav.xhtml`, inline spans (bold/italic/code/links), footnote popovers, adjustable font/width |
| **MOBI** (`.mobi`, `.prc`, `.azw`) | **Pure Blood** (PalmDB + LZ77 + EXTH) | PalmDOC LZ77 decompression, EXTH metadata & covers |
| **Manga** (`.cbz`, `.cbr`, `.cb7`, `.zip`, folders) | **Pure Blood** (`pkg/image` + safe extractor) | Natural sort, `ComicInfo.xml`, Single / Spread / Webtoon modes, RTL/LTR, **Panel Zoom** panel-by-panel, visual region notes & LRU page cache |
| **Markdown / Text / FB2** (`.md`, `.txt`, `.html`, `.fb2`) | **Pure Blood** (`pkg/doc`) | Auto chapter splitting, TOC generation, headings/lists/quotes/code & accent-insensitive search |

### Study, Knowledge Synthesis & Obsidian Live Sync
- **BLAKE3 content fingerprints:** Rename or relocate a book on disk and keep all highlights and notes attached.
- **Bidirectional Obsidian Live Sync + `hoofy://` deep-links:** Auto-syncs a clean Markdown note (YAML frontmatter + `> [!quote]` callouts) into your local vault; clicking any `hoofy://open/...` link jumps directly to the exact page and quote inside Hoofy Reader.
- **Visual Snapshot Notes + Offline OCR:** Drag over any PDF diagram or Manga speech bubble to embed a PNG crop in your note and run local `tesseract` / `manga_ocr` OCR in 1 click.
- **Book Digest (Squeeze Mode) & Portals:** Collapse an entire book into your highlighted passages with ±1 context (exportable to `.md`), or pin a reference figure/chapter in a split Portal pane while reading ahead.
- **Local X-Ray, Cross-Book `[[links]]`, SM-2 & AnkiConnect:** Track recurring concepts/characters offline, link notes across books with backlinks, review Cloze flashcards (`{{c1::...}}`) with built-in SM-2, or push directly to **AnkiConnect** / TSV.
- **Local-First Multi-Device Sync:** Deterministic LWW JSONL journal with delete tombstones — sync seamlessly across Linux, macOS, and Windows via **Syncthing, Git, or iCloud**.
- **Offline TTS, Single-Instance IPC & Bilingual UI (`EN / ES`):** Listen to chapters offline, open files/deep-links in the running window, and switch languages live.

---

## Native Cross-Platform Architecture

| Platform | GPU & Text Stack | Native OS Integration | Data Paths |
|---|---|---|---|
| **Windows 10/11** (`x86_64`) | **Direct3D 12** + DirectWrite + Win32/DComp | WinForms Open/Save · `InstalledFontCollection` | `%APPDATA%\hoofy-reader` · `%LOCALAPPDATA%\hoofy-reader\cache` |
| **macOS** (Apple Silicon) | **Metal** + AppKit + CoreText | Native Panels (`osascript`) · `NSFontManager` · `Cmd` | `~/Library/Application Support/hoofy-reader` |
| **Linux** (Wayland / X11) | `wgpu-native` (Vulkan) + HarfBuzz / FreeType | `zenity` / `kdialog` · `fc-list` · **Omarchy `inotify` Sync** | `~/.config/hoofy-reader` · `~/.local/share/hoofy-reader` |

```text
hoofy-reader/
├── app/desktop/        # Native GPU shell (pkg/ui + wgpu/Metal/D3D12), reactive state & pipeline
├── pkg/core/           # Domain entities, canonical anchors, BLAKE3, SM-2, i18n (EN/ES) & profiles
├── pkg/theme/          # Atelier Editorial tokens, TOML parser & Omarchy live sync
├── pkg/storage/        # SQLite (bsqlite), migrations, FTS5 global search, shelves & tombstones
├── pkg/export/         # Markdown, Obsidian live sync, Book Digest, JSON, AnkiConnect & LWW sync
├── pkg/doc/            # Document contracts, HTML/XHTML reflow, MD/TXT/FB2 & accent-insensitive search
├── pkg/doc.pdf/        # PDFium engine (thin C FFI, HiDPI render, smart crop, links & PDF annotations)
├── pkg/doc.epub/       # Pure-Blood EPUB2/EPUB3 engine
├── pkg/doc.mobi/       # Pure-Blood MOBI engine
├── pkg/doc.manga/      # Pure-Blood Manga engine (CBZ/CBR/CB7, ComicInfo.xml, Panel Zoom)
├── pkg/platform/       # OS paths, dialogs, offline dictionary, OCR, TTS, IPC & SHA-256 auto-updater
├── packaging/          # AUR (hoofy-reader-bin), Homebrew Tap & WinGet manifests
└── scripts/            # Toolchain wrappers, PDFium bootstrap, release packagers & installer tests
```

---

## Building from Source

Requires **[Blood `0.0.22`](https://github.com/anomalyco/blood/releases/tag/v0.0.22)** and Clang 19+ (or Xcode CLT on macOS; MSVC + LLVM Clang on Windows; on Linux also `wgpu-native v29` + Wayland/X11/FreeType/HarfBuzz/Fontconfig dev headers).

```sh
# 1. Fetch Blood UI snapshot & prebuilt PDFium (Apache-2.0)
./scripts/fetch-ui.sh
./scripts/fetch-pdfium.sh

# 2. Fetch Blood packages, typecheck, and run the full test suite (189 tests)
./scripts/dev-env.sh pkg fetch
./scripts/dev-env.sh check
./scripts/dev-env.sh test pkg/core pkg/theme pkg/storage pkg/export \
  pkg/doc pkg/doc.manga pkg/doc.epub pkg/doc.mobi pkg/doc.pdf pkg/platform app/desktop

# 3. Build optimized native release binary
./scripts/dev-env.sh build hoofy.desktop.main --release -o target/hoofy-reader
./scripts/package-release.sh 0.3.1 dist
```

---

## License

MIT — see [LICENSE](LICENSE). Contributions welcome ([CONTRIBUTING.md](CONTRIBUTING.md), [ROADMAP.md](ROADMAP.md), [CHANGELOG.md](CHANGELOG.md)).
