<p align="center">
  <img src="assets/hoofy-banner.png" alt="Hoofy Reader — Atelier Editorial" width="100%" />
</p>

<p align="center">
  <a href="https://github.com/HendryAvila/hoofy-reader/releases/latest"><img src="https://img.shields.io/github/v/release/HendryAvila/hoofy-reader?style=flat-square&color=B84A27" alt="Último Release" /></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-B84A27?style=flat-square" alt="License: MIT" /></a>
  <img src="https://img.shields.io/badge/GPU_Nativo-Sin_Electron-1F1C18?style=flat-square" alt="GPU Nativo sin Electron" />
  <img src="https://img.shields.io/badge/Language-Blood_0.0.22-1F1C18?style=flat-square" alt="Blood 0.0.22" />
  <img src="https://img.shields.io/badge/Platform-Windows_%C2%B7_macOS_%C2%B7_Linux-6C6457?style=flat-square" alt="Windows, macOS, Linux" />
</p>

<p align="center">
  <a href="README.md">English</a> · <strong>Español</strong> · <a href="https://hendryavila.github.io/hoofy-reader/">Sitio Web</a> · <a href="https://github.com/HendryAvila/hoofy-reader/releases/latest">Descargar</a>
</p>

# Hoofy Reader

**Hoofy Reader** es un lector de escritorio **open source**, nativo y acelerado por GPU (sin Electron), escrito en **[Blood (`0.0.22`)](https://blood-lang.org)**, diseñado como un estudio completo de lectura, subrayado, anotaciones ancladas y síntesis de conocimiento para **PDF, EPUB, MOBI, Manga, Markdown, texto plano, HTML y FB2**.

Su estética nace del sistema **01 · Atelier Editorial**: papel cálido de archivo (`#F6F2E9`), tipografía editorial serif (`Noto Serif Display` + `Noto Serif`), marginalia viva junto al texto, 12 temas curados, sincronización viva bidireccional con **Obsidian** (`hoofy://`), **SM-2 / AnkiConnect** y sincronización automática en vivo con el tema activo de **Omarchy Linux**.

---

## Instalación en un solo comando (Linux, macOS y Windows)

No necesitás instalar Blood, compiladores ni dependencias manuales: los binarios oficiales incluyen PDFium (y `wgpu-native` en Linux) y se verifican automáticamente por SHA-256.

### Windows 10 / 11 (PowerShell — sin permisos de administrador)
```powershell
irm https://raw.githubusercontent.com/HendryAvila/hoofy-reader/master/install.ps1 | iex
```
- Instala `hoofy-reader.exe` + `pdfium.dll` en `%LOCALAPPDATA%\Programs\Hoofy Reader`, agrega `hoofy-reader` a tu `PATH` de usuario, crea el acceso directo en el **Menú Inicio** y registra el protocolo `hoofy://` para Obsidian.

### macOS (Apple Silicon) y Linux (`x86_64` / `arm64`)
```sh
curl -fsSL https://raw.githubusercontent.com/HendryAvila/hoofy-reader/master/install.sh | sh
```
- **macOS:** Instala `Hoofy Reader.app` en `/Applications` (o `~/Applications`), registra `hoofy://` y el comando `hoofy-reader` en tu terminal.
- **Linux:** Instala el bundle autocontenido en `~/.local/lib/hoofy-reader`, enlaza `~/.local/bin/hoofy-reader`, agrega el lanzador de escritorio (GNOME, KDE, Hyprland, Omarchy) y registra `hoofy://`.

### Actualizaciones automáticas
Cada release oficial publica `latest.json` junto a `SHA256SUMS.txt`. Hoofy Reader comprueba actualizaciones cada 24 horas en segundo plano, muestra un banner dentro de la app y actualiza atómicamente verificando **SHA-256** (respetando instalaciones de AUR, Homebrew y WinGet):
```sh
hoofy-reader --version
hoofy-reader --check-update
hoofy-reader --update
```

---

## Capturas

### Biblioteca Visual y Estanterías Personalizadas
<p align="center">
  <img src="assets/screenshots/library.png" alt="Hoofy Reader — Biblioteca visual" width="100%" />
</p>

### Lectura Profunda, Notas Ancladas y `#etiquetas`
<p align="center">
  <img src="assets/screenshots/reader-notes.png" alt="Hoofy Reader — Lector con notas ancladas" width="100%" />
</p>

### 12 Temas Atelier, Theme Studio en Vivo y Omarchy Sync
<p align="center">
  <img src="assets/screenshots/theme-studio-dark.png" alt="Hoofy Reader — Theme Studio oscuro" width="100%" />
</p>

---

## Características Principales

- **Multiformato nativo:** PDF (PDFium con búsqueda multipágina, selección directa, enlaces, contraseñas, recorte automático, Modo Texto y tinta oscura con matiz preservado), EPUB2/EPUB3 (`nav.xhtml`, spans inline, notas al pie), MOBI, Manga (`.cbz/.cbr/.cb7`, `ComicInfo.xml`, Panel Zoom viñeta por viñeta) y Markdown/TXT/HTML/FB2.
- **Subrayado y marginalia viva:** Huella BLAKE3 resistente a renombres, 4 colores semánticos, notas multilínea con `#etiquetas`, recortes visuales PNG + OCR offline (`tesseract` / `manga_ocr`), Book Digest exportable y Portales divididos.
- **Obsidian Live Sync + Local-First:** Sincronización bidireccional con vault local + deep-links `hoofy://`, repaso espaciado SM-2 + AnkiConnect, Glosario Local X-Ray, `[[enlaces]]` entre libros y sync multi-equipo JSONL con tombstones compatible con Syncthing/Git/iCloud.
- **Escritorio nativo:** Instancia única IPC, TTS offline, interfaz bilingüe **ES / EN**, auto-actualizador SHA-256 y manifiestos AUR, Homebrew y WinGet en [`packaging/`](packaging/).

## Licencia

MIT — ver [LICENSE](LICENSE), [CHANGELOG.md](CHANGELOG.md) y [ROADMAP.md](ROADMAP.md).
