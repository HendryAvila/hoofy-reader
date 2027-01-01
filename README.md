<p align="center">
  <img src="assets/hoofy-banner.png" alt="Hoofy Reader — Atelier Editorial" width="100%" />
</p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-B84A27?style=flat-square" alt="License: MIT" /></a>
  <img src="https://img.shields.io/badge/Language-Blood%200.0.22-1F1C18?style=flat-square" alt="Blood 0.0.22" />
  <img src="https://img.shields.io/badge/UI-GPU%20wgpu%20%2F%20pkg%2Fui-B84A27?style=flat-square" alt="GPU Accelerated" />
  <img src="https://img.shields.io/badge/Formats-PDF%20%C2%B7%20EPUB%20%C2%B7%20MOBI%20%C2%B7%20Manga-E3B219?style=flat-square" alt="Formats" />
  <img src="https://img.shields.io/badge/Platform-Linux%20%C2%B7%20macOS%20%C2%B7%20Windows-6C6457?style=flat-square" alt="Platform: Linux, macOS, Windows" />
</p>

# Hoofy Reader

**Hoofy Reader** es un lector de escritorio **open source**, nativo y acelerado por GPU, escrito en **[Blood (`0.0.22`)](https://blood-lang.org)**, diseñado como un estudio completo de lectura, subrayado, anotaciones ancladas y síntesis de conocimiento para **PDF, EPUB, MOBI, Manga, Markdown, texto plano, HTML y FB2**.

Su estética nace del sistema **01 · Atelier Editorial**: papel cálido de archivo (`#F6F2E9`), tipografía editorial serif (`Noto Serif Display` + `Noto Serif`), marginalia viva junto al texto, temas curados y sincronización automática en vivo con el tema activo de **Omarchy Linux**.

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
Cada release oficial publica `latest.json` junto a `SHA256SUMS.txt`. Hoofy Reader comprueba actualizaciones cada 24 horas en segundo plano y muestra un banner dentro de la app (además de una tarjeta en **Configuración → Sync y Datos** y en la paleta de comandos):
- **Instalaciones standalone (`install.sh` / `install.ps1`):** descarga la nueva versión, valida su hash **SHA-256** contra `latest.json` y realiza el reemplazo atómico con rollback automático.
- **Gestores de paquetes (AUR, Homebrew, WinGet):** detecta el origen de la instalación, avisa de la nueva versión y te muestra el comando exacto de actualización (`yay -Syu`, `brew upgrade`, `winget upgrade`) sin sobrescribir archivos del sistema.
- **CLI:**
```sh
hoofy-reader --version
hoofy-reader --check-update
hoofy-reader --update
```

### Paquetes nativos (AUR, Homebrew y WinGet)
Manifiestos listos para empaquetar y publicar en [`packaging/`](packaging/): `hoofy-reader-bin` (AUR), Homebrew Tap y WinGet.

### Desinstalar (1 comando)
```sh
# Linux / macOS
curl -fsSL https://raw.githubusercontent.com/HendryAvila/hoofy-reader/master/install.sh | sh -s -- --uninstall
```
```powershell
# Windows (PowerShell)
$env:HOOFY_UNINSTALL="1"; irm https://raw.githubusercontent.com/HendryAvila/hoofy-reader/master/install.ps1 | iex
```
*(Desinstalar conserva intacta tu biblioteca, subrayados y notas.)*

---

## Por qué existe Hoofy Reader

El ecosistema actual de lectura en escritorio está fragmentado:
- Los lectores ligeros de EPUB no manejan bien PDFs ni notas profundas.
- Los lectores de PDF técnicos tienen interfaces rígidas y no sirven para libros o manga.
- Las herramientas modernas de subrayado y síntesis cobran suscripciones mensuales, encierran tus libros en la nube o son exclusivas de macOS.

**Hoofy Reader** unifica todo en una sola aplicación **nativa, rápida, offline y local-first**, donde tus libros, subrayados, recortes y notas te pertenecen al 100% en SQLite y Markdown.

---

## Características Principales

### Novedades v0.3
- **PDF avanzado:** búsqueda multipágina, selección directa de texto para subrayar, enlaces internos/externos, apertura de PDFs protegidos con contraseña, modo tinta oscura que preserva el matiz y apertura UTF-8 de rutas PDF en Windows.
- **EPUB / HTML / texto:** soporte EPUB3 `nav.xhtml`, spans inline (negrita/cursiva/código/superíndice/enlaces), popovers de notas al pie y apertura nativa de `.md`, `.txt`, `.html` y `.fb2` con capítulos y TOC automáticos.
- **Búsqueda insensible a acentos** en libros, PDF, EPUB y formatos de texto.
- **Manga:** lectura de `ComicInfo.xml`, corrección de `.cbr`/`.cb7` anidados y poda de caché LRU de páginas.
- **Biblioteca:** importación por lotes de carpetas y carpetas vigiladas, ordenación (`Recientes / Título / Autor / Añadidos / Progreso`), barras de progreso, reubicación de archivos movidos y borrado con confirmación y cascada.
- **Estudio y sync:** exportación de *Book Digest* a Markdown, envío de tarjetas a **AnkiConnect**, sincronización LWW de biblioteca completa con tombstones de borrado y promoción de comentarios en subrayados de Obsidian a notas enlazadas.
- **Escritorio:** instancia única con IPC `hoofy://`, lectura en voz alta TTS offline, interfaz bilingüe **ES / EN**, carga progresiva de portadas y páginas PDF, auto-actualizador integrado con verificación SHA-256 (`--check-update` / `--update` + banner in-app) y manifiestos de empaquetado AUR, Homebrew y WinGet en [`packaging/`](packaging/).

### Lectura Adaptable Multiformato
| Formato | Motor | Capacidades |
|---|---|---|
| **PDF** (`.pdf`) | **PDFium** (C FFI delgado, Apache-2.0) | Renderizado HiDPI RGBA, modo tinta oscura con matiz preservado, recorte automático de márgenes, modo 2 columnas / texto limpio, búsqueda multipágina, selección directa de texto, enlaces y contraseñas, exportación con anotaciones PDF incrustadas |
| **EPUB** (`.epub`) | **Blood puro** (`pkg/zip` + OPF/NCX/nav.xhtml/XHTML) | Lectura vertical continua multicapítulo sin cortes, imágenes y diagramas embebidos, portada real, spans inline, popovers de notas al pie, EPUB3 `nav.xhtml`, tipografía (`Serif / Sans / Mono`), tamaño y ancho ajustables |
| **MOBI** (`.mobi`, `.prc`, `.azw`) | **Blood puro** (PalmDB + LZ77 + EXTH) | Descompresión PalmDOC LZ77, metadatos y portadas EXTH, lectura continua compartida |
| **Manga** (`.cbz`, `.cbr`, `.cb7`, `.zip`, carpetas) | **Blood puro** (`pkg/image` + extractor seguro) | Ordenación natural, `ComicInfo.xml`, `.cbr`/`.cb7` anidados, modos *Página única*, *Doble página (spread)*, *Webtoon vertical*, dirección **RTL / LTR**, **Panel Zoom** viñeta por viñeta y caché LRU de páginas |
| **Texto / Markdown** (`.md`, `.markdown`, `.txt`, `.html`, `.htm`, `.fb2`) | **Blood puro** (`pkg/doc`) | Capítulos y TOC automáticos, Markdown (encabezados, listas, citas, código), texto plano, HTML con spans inline/tablas/imágenes y FB2 con metadatos de autor |

### Subrayado, Notas Ancladas y Estudio Profundo
- **Huella BLAKE3 resistente a renombres:** Si mueves o renombras un libro en disco, tus notas y subrayados permanecen vinculados.
- **Selección con ratón + Nota al lado:** Arrastra sobre cualquier frase para subrayar en 4 colores semánticos (**Amarillo, Azul, Verde, Rosa**) o abrir una **tarjeta de nota editable justo al margen** vinculada exactamente al texto y página/capítulo.
- **Subrayado exacto de frase + Notas multilínea con `#etiquetas`:** Soporte completo de Markdown, filtros por color y etiqueta, y edición inline.
- **Portales (Vista dividida de referencia):** Fija una figura, diagrama o capítulo en un panel paralelo mientras sigues leyendo otra sección del libro.
- **Modo Vista Resumen (*Book Digest*):** Colapsa el libro entero para repasar únicamente tus pasajes subrayados y notas con contexto.
- **Recortes visuales en notas (*Snapshot Notes*) + OCR offline:** Arrastra sobre un diagrama PDF o globo de manga para incrustar el recorte en la nota y extraer texto localmente con `tesseract`.
- **Glosario vivo (*Local X-Ray*), Enlaces entre libros (`[[links]]`) y Repaso Espaciado (SM-2 / Anki):** Conecta ideas entre libros distintos, rastrea conceptos/personajes offline y repasa tarjetas diariamente o expórtalas a Anki.
- **Búsqueda rápida (`Ctrl+F`) y búsqueda global FTS5** sobre libros, citas y notas.
- **Diccionario offline y traducción rápida** al seleccionar palabras.

### Exportación, Obsidian Live Sync y Local-First
- **Exportación en un clic:** Markdown estándar (`.md`), **Obsidian** (YAML frontmatter + Callouts `> [!quote]`), JSON estructurado, Anki (`.tsv`) y **PDF con anotaciones estándar**.
- **Sync vivo con Obsidian + Deep-links `hoofy://`:** Mantiene un `.md` sincronizado automáticamente en tu vault local con enlaces que abren Hoofy directamente en la cita exacta.
- **Sync *local-first* sin nube:** Log determinista JSONL mergeable por libro compatible con **Syncthing, Git o iCloud** para compartir estado entre Linux, macOS y Windows.

### Estética Maleable, 12 Temas, Theme Studio y Omarchy Sync
- **12 temas curados Atelier (6 claros y 6 oscuros):** `Atelier Paper`, `Atelier Sepia`, `Atelier Porcelain`, `Atelier Sage`, `Atelier Sakura`, `Atelier Dune`, `Atelier Ink Dark`, `Atelier Midnight OLED`, `Atelier Walnut`, `Atelier Nord`, `Atelier Moss` y `Atelier Velvet` (en [`themes/`](themes/)).
- **Theme Studio integrado (`Configuración` / `Ctrl+,` / `Cmd+,`):** Edita cualquier color en vivo (Hex + RGB + presets), cambia la fuente de la interfaz y lectura, y guarda tus propios temas `.toml`.
- **Omarchy Live Theme Sync (Linux):** Detecta `~/.local/state/omarchy/current/theme/colors.toml` vía `inotify` (`pkg/watch`, cero polling) y actualiza el tema al instante.

---

## Soporte Nativo Multiplataforma

| Plataforma | Motor GPU y Texto | Diálogos y Fuentes | Rutas de Datos |
|---|---|---|---|
| **Linux** (Wayland / X11) | `wgpu-native` (Vulkan) + HarfBuzz / FreeType | `zenity` / `kdialog` · `fc-list` · Omarchy Sync | `~/.config/hoofy-reader` · `~/.local/share/hoofy-reader` |
| **macOS** (Apple Silicon) | **Metal** + AppKit + CoreText (cero deps externas) | Paneles nativos (`osascript`) · `NSFontManager` · `Cmd` | `~/Library/Application Support/hoofy-reader` |
| **Windows 10/11** (`x86_64`) | **Direct3D 12** + DirectWrite + Win32/DComp (cero DLLs UI) | WinForms Open/Save · `InstalledFontCollection` | `%APPDATA%\hoofy-reader` · `%LOCALAPPDATA%\hoofy-reader\cache` |

---

## Arquitectura Hexagonal en Blood `0.0.22`

```text
hoofy-reader/
├── app/desktop/        # Shell GPU nativo (pkg/ui + wgpu), estado reactivo y controlador
├── pkg/core/           # Entidades de dominio, anclas canónicas, BLAKE3, SM-2 y perfiles
├── pkg/theme/          # Tokens Atelier Editorial, parser TOML y Omarchy live sync
├── pkg/storage/        # SQLite (bsqlite), migraciones, FTS5, estanterías, sesiones y links
├── pkg/export/         # Exportadores Markdown, Obsidian, JSON, Anki y sincronización viva
├── pkg/doc/            # Contratos de documento, motor reflow HTML/XHTML y búsqueda
├── pkg/doc.pdf/        # Motor PDFium (C FFI delgado, render HiDPI, crop y anotaciones PDF)
├── pkg/doc.epub/       # Motor EPUB 100% Blood puro (OPF/NCX/XHTML/portadas/activos)
├── pkg/doc.mobi/       # Motor MOBI 100% Blood puro (PalmDB + LZ77 + EXTH)
├── pkg/doc.manga/      # Motor Manga (CBZ/CBR/CB7/carpetas, spreads RTL y Panel Zoom)
├── pkg/platform/       # Rutas XDG, diálogos nativos, diccionario, OCR y sync local-first
├── themes/             # Paletas Atelier Editorial en TOML
└── scripts/            # Toolchain wrappers, descarga de PDFium e instalador local
```

---

## Compilación desde código fuente

### Linux y macOS
Requisitos: **Blood `0.0.22`**, Clang 19+ (o Xcode CLT 16.3+ en macOS), y en Linux `wgpu-native v29` + headers Wayland/X11/FreeType/HarfBuzz/Fontconfig.
```sh
# 1. Descargar snapshot de pkg/ui (Blood 0.0.22) y PDFium precompilado (Apache-2.0)
./scripts/fetch-ui.sh
./scripts/fetch-pdfium.sh

# 2. Verificar tipos y ejecutar toda la suite de tests
./scripts/dev-env.sh check
./scripts/dev-env.sh test pkg/core pkg/theme pkg/storage pkg/export \
  pkg/doc pkg/doc.manga pkg/doc.epub pkg/doc.mobi pkg/doc.pdf pkg/platform app/desktop

# 3. Compilar binario nativo optimizado (o empaquetar release)
./scripts/dev-env.sh build hoofy.desktop.main --release -o target/hoofy-reader
./scripts/package-release.sh 0.3.0 dist

# 4. (Linux) Instalar localmente desde el repo
./scripts/install-local.sh
```

### Windows 10 / 11 (PowerShell)
Requisitos: **Blood `0.0.22`** (`blood.exe`), LLVM Clang + `lld-link`, Visual Studio C++ Build Tools + Windows 10/11 SDK.
```powershell
# 1. Descargar snapshot de pkg/ui y PDFium para Windows
.\scripts\fetch-ui.ps1
.\scripts\fetch-pdfium.ps1

# 2. Verificar y ejecutar tests
.\scripts\dev-env.ps1 check
.\scripts\dev-env.ps1 test pkg/core pkg/theme pkg/storage pkg/export pkg/doc pkg/doc.manga pkg/doc.epub pkg/doc.mobi pkg/doc.pdf pkg/platform app/desktop

# 3. Compilar y empaquetar .zip autocontenido
.\scripts\package-release.ps1 -Version 0.3.0 -OutDir dist -Build
```

### Uso desde terminal
```sh
hoofy-reader                              # Abre tu último libro o la biblioteca
hoofy-reader /ruta/a/libro.epub           # Abre directamente PDF/EPUB/MOBI/CBZ/MD/TXT/HTML/FB2
hoofy-reader "hoofy://open/<id>/<anchor>" # Deep-link directo a una cita o nota
```

---

## Atajos de Teclado

| Atajo | Acción |
|---|---|
| `Ctrl+F` | Buscar dentro del libro abierto |
| `Ctrl+Shift+F` | Búsqueda global (libros, citas y notas FTS5) |
| `Ctrl+K` | Paleta de Comandos (temas, Omarchy, exportar, vistas) |
| `Ctrl+O` | Abrir archivo (PDF, EPUB, MOBI, CBZ/CBR/CB7, MD, TXT, HTML, FB2) |
| `Ctrl+E` | Abrir estudio de exportación |
| `Ctrl+B` | Guardar marcador en la ubicación actual |
| `Ctrl+G` | Ir a una página concreta |
| `Ctrl+Shift+Z` | Alternar Modo Zen |
| `←` / `→` | Página anterior / siguiente (en PDF y Manga) |
| `Alt+←` / `Alt+→` | Atrás / adelante en el historial de navegación |
| `Esc` | Cerrar modal / cancelar nota / limpiar selección / salir de Zen |

---

## Documentación y Comunidad

- [Hoja de Ruta (`ROADMAP.md`)](ROADMAP.md)
- [Guía de Contribución (`CONTRIBUTING.md`)](CONTRIBUTING.md)
- [Historial de Cambios (`CHANGELOG.md`)](CHANGELOG.md)
- [Código de Conducta (`CODE_OF_CONDUCT.md`)](CODE_OF_CONDUCT.md)
- [Política de Seguridad (`SECURITY.md`)](SECURITY.md)

## Licencia

Distribuido bajo licencia **MIT**. Consulta [LICENSE](LICENSE) para más detalles.
PDFium se enlaza dinámicamente bajo su licencia **Apache-2.0**.
