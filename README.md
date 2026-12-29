<p align="center">
  <img src="assets/hoofy-banner.png" alt="Hoofy Reader — Atelier Editorial" width="100%" />
</p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-B84A27?style=flat-square" alt="License: MIT" /></a>
  <img src="https://img.shields.io/badge/Language-Blood%200.0.22-1F1C18?style=flat-square" alt="Blood 0.0.22" />
  <img src="https://img.shields.io/badge/UI-GPU%20wgpu%20%2F%20pkg%2Fui-B84A27?style=flat-square" alt="GPU Accelerated" />
  <img src="https://img.shields.io/badge/Formats-PDF%20%C2%B7%20EPUB%20%C2%B7%20MOBI%20%C2%B7%20Manga-E3B219?style=flat-square" alt="Formats" />
  <img src="https://img.shields.io/badge/Platform-Linux%20(Wayland%2FX11)%20%E2%86%92%20macOS%20%26%20Windows-6C6457?style=flat-square" alt="Platform" />
</p>

# Hoofy Reader

**Hoofy Reader** es un lector de escritorio **open source**, nativo y acelerado por GPU, escrito en **[Blood (`0.0.22`)](https://blood-lang.org)**, diseñado como un estudio completo de lectura, subrayado, anotaciones ancladas y síntesis de conocimiento para **PDF, EPUB, MOBI y Manga**.

Su estética nace del sistema **01 · Atelier Editorial**: papel cálido de archivo (`#F6F2E9`), tipografía editorial serif (`Noto Serif Display` + `Noto Serif`), marginalia viva junto al texto, temas curados y sincronización automática en vivo con el tema activo de **Omarchy Linux**.

---

## Por qué existe Hoofy Reader

El ecosistema actual de lectura en escritorio está fragmentado:
- Los lectores ligeros de EPUB no manejan bien PDFs ni notas profundas.
- Los lectores de PDF técnicos tienen interfaces rígidas y no sirven para libros o manga.
- Las herramientas modernas de subrayado y síntesis cobran suscripciones mensuales, encierran tus libros en la nube o son exclusivas de macOS.

**Hoofy Reader** unifica todo en una sola aplicación **nativa, rápida, offline y local-first**, donde tus libros, subrayados, recortes y notas te pertenecen al 100% en SQLite y Markdown.

---

## Características Principales

### Lectura Adaptable Multiformato
| Formato | Motor | Capacidades |
|---|---|---|
| **PDF** (`.pdf`) | **PDFium** (C FFI delgado, Apache-2.0) | Renderizado HiDPI RGBA, modo tinta oscura, recorte automático de márgenes, modo 2 columnas / texto limpio, extracción de texto (`TextQuad`), exportación con anotaciones PDF incrustadas |
| **EPUB** (`.epub`) | **Blood puro** (`pkg/zip` + OPF/NCX/XHTML) | Lectura vertical continua multicapítulo sin cortes, imágenes y diagramas embebidos, portada real, tipografía (`Serif / Sans / Mono`), tamaño y ancho ajustables |
| **MOBI** (`.mobi`, `.prc`, `.azw`) | **Blood puro** (PalmDB + LZ77 + EXTH) | Descompresión PalmDOC LZ77, metadatos y portadas EXTH, lectura continua compartida |
| **Manga** (`.cbz`, `.cbr`, `.cb7`, `.zip`, carpetas) | **Blood puro** (`pkg/image` + extractor seguro) | Ordenación natural, modos *Página única*, *Doble página (spread)*, *Webtoon vertical*, dirección **RTL / LTR**, **Panel Zoom** viñeta por viñeta y caché LRU de páginas |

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

### Estética Maleable y Omarchy Sync
- **5 temas curados Atelier:** `Atelier Paper`, `Atelier Sepia`, `Atelier Ink Dark`, `Atelier Midnight OLED` y `Atelier Walnut` (en [`themes/`](themes/)).
- **Temas personalizados:** Crea cualquier `.toml` en `~/.config/hoofy-reader/themes/`.
- **Omarchy Live Theme Sync:** Detecta `~/.local/state/omarchy/current/theme/colors.toml` vía `inotify` (`pkg/watch`, cero polling) y actualiza el tema al instante.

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

## Instalación y Compilación (Linux)

### Requisitos
- Toolchain **Blood `0.0.22`** (`blood` en `PATH` o `BLOOD_BIN`)
- Librerías gráficas Linux (`wgpu-native v29`, `clang`, Wayland/X11, `freetype2`, `harfbuzz`, `fontconfig`)
- Opcionales para funciones avanzadas: `tesseract` (OCR offline), `bsdtar`/`7z`/`unrar` (archivos `.cbr`/`.cb7`), `zenity`/`kdialog` (selector nativo de archivos)

### Compilar y ejecutar
```sh
# 1. Descargar PDFium precompilado (Apache-2.0)
./scripts/fetch-pdfium.sh

# 2. Verificar tipos y ejecutar toda la suite de tests
./scripts/dev-env.sh check
./scripts/dev-env.sh test pkg/core pkg/theme pkg/storage pkg/export \
  pkg/doc pkg/doc.manga pkg/doc.epub pkg/doc.mobi pkg/doc.pdf pkg/platform app/desktop

# 3. Compilar binario nativo optimizado
./scripts/dev-env.sh build hoofy.desktop.main -o target/hoofy-reader

# 4. Instalar comando `hoofy-reader` y lanzador de escritorio (Omarchy / XDG)
./scripts/install-local.sh
```

### Uso desde terminal
```sh
hoofy-reader                              # Abre tu último libro o la biblioteca
hoofy-reader /ruta/a/libro.epub           # Abre directamente un EPUB/PDF/MOBI/CBZ
hoofy-reader "hoofy://open/<id>/<anchor>" # Deep-link directo a una cita o nota
```

---

## Atajos de Teclado

| Atajo | Acción |
|---|---|
| `Ctrl+F` | Buscar dentro del libro abierto |
| `Ctrl+Shift+F` | Búsqueda global (libros, citas y notas FTS5) |
| `Ctrl+K` | Paleta de Comandos (temas, Omarchy, exportar, vistas) |
| `Ctrl+O` | Abrir archivo (PDF, EPUB, MOBI, CBZ/CBR/CB7) |
| `Ctrl+E` | Abrir estudio de exportación |
| `Ctrl+B` | Guardar marcador en la ubicación actual |
| `Ctrl+Shift+Z` | Alternar Modo Zen |
| `←` / `→` | Página anterior / siguiente (en PDF y Manga) |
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
