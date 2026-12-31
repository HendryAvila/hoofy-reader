# Hoja de Ruta — Hoofy Reader (`ROADMAP.md`)

Este documento rastrea la evolución pública de **Hoofy Reader** desde su fundación v0.1 hasta la versión 1.0 multiplataforma (Linux, macOS y Windows).

## Modelo de Ramas
- `master`: código estable y releases etiquetados.
- `develop`: rama de integración y pruebas continuas (protegida: requiere Pull Request).
- `feat/<nombre>`: cada funcionalidad se desarrolla en su propia rama desde `develop` y se integra mediante Pull Request verificado.

---

## v0.1 — Fundación Atelier Editorial (Completado)
- [x] Arquitectura hexagonal en Blood `0.0.22` (`pkg/core`, `pkg/theme`, `pkg/storage`, `pkg/export`, `pkg/doc*`, `pkg/platform`, `app/desktop`)
- [x] Motores híbridos: PDFium (PDF) + Blood puro (EPUB, MOBI, Manga CBZ/ZIP/carpetas)
- [x] Estética `01 · Atelier Editorial` con fuentes reales (`Noto Serif Display` + `Noto Serif`), 5 temas curados, temas `.toml` y **Omarchy Live Theme Sync**
- [x] Lectura continua multicapítulo en EPUB/MOBI e imágenes embebidas
- [x] Biblioteca visual con portadas reales y caché PNG
- [x] Selección por arrastre del ratón, 4 colores de subrayado, tarjeta editable de nota al lado y persistencia SQLite (`bsqlite`)
- [x] Exportación a Markdown, Obsidian (YAML + Callouts) y JSON

---

## v0.2 — Estudio de Lectura Completo (Completado vía PRs #1–#18 a `develop`)

### Oleada 1 — Fundamentos Esenciales de Lectura y Conocimiento
- [x] **Búsqueda en libro (`Ctrl+F`) y búsqueda global FTS5** (`feat/search-fts5`, PR #1)
- [x] **Subrayado exacto a nivel de frase + notas multilínea + `#etiquetas`** (`feat/inline-span-multiline-tags`, PR #2)
- [x] **Diccionario offline y traducción rápida al seleccionar palabras** (`feat/dictionary-translate`, PR #3)
- [x] **Persistencia fina de progreso, preferencias tipográficas y estadísticas de lectura** (`feat/progress-stats-prefs`, PR #4)
- [x] **Estanterías, estados de lectura (*Leyendo/Por leer/Terminados*) y agrupación de series** (`feat/shelves-series-library`, PR #5)

### Oleada 2 — Potencia Profesional para PDF y Manga
- [x] **PDF avanzado: recorte automático de márgenes blancos y modo 2 columnas / texto limpio** (`feat/pdf-smart-layout`, PR #6)
- [x] **Manga avanzado: Panel Zoom viñeta por viñeta, caché LRU y soporte `.cbr`/`.cb7`** (`feat/manga-panel-zoom-formats`, PR #7)
- [x] **Exportación de PDF con anotaciones estándar incrustadas (PDFium)** (`feat/pdf-annotated-export`, PR #8)

### Oleada 3 — Superpoderes Editoriales Diferenciadores
- [x] **Modo Vista Resumen (*Book Digest / Squeeze*)** (`feat/book-digest-squeeze`, PR #9)
- [x] **Sincronización viva bidireccional con Obsidian / Markdown + deep-links `hoofy://`** (`feat/obsidian-live-sync`, PR #10)
- [x] **Portales / Vista dividida de referencia para EPUB + PDF + Manga** (`feat/portals-split-view`, PR #11)
- [x] **Notas con recorte visual incrustado (*Snapshot Notes*) para PDF y Manga** (`feat/visual-snapshot-notes`, PR #12)

### Oleada 4 — Segundo Cerebro, Inmersión y Local-First
- [x] **Conexión de notas entre libros distintos (`[[enlaces]]` cross-book + Backlinks)** (`feat/cross-book-links`, PR #13)
- [x] **Glosario vivo privado (*Local X-Ray* de conceptos y personajes)** (`feat/local-xray-glossary`, PR #14)
- [x] **Repaso Espaciado integrado (SM-2) + Cloze + exportación a Anki** (`feat/spaced-repetition-anki`, PR #15)
- [x] **OCR offline en 1 clic sobre Manga y diagramas PDF (`tesseract`)** (`feat/offline-ocr`, PR #16)
- [x] **Sincronización *local-first* por carpeta (Syncthing/Git) y perfiles inteligentes** (`feat/local-first-sync`, PR #17)

---

## v0.3 — Integración de Escritorio, Búsqueda y Sincronización Local-First (Completado)

### PDF y EPUB de nueva generación
- [x] Búsqueda multipágina en PDF y selección directa de texto para subrayar
- [x] Enlaces PDF internos/externos y apertura de PDFs protegidos con contraseña
- [x] Modo tinta oscura que preserva el matiz y apertura UTF-8 de rutas PDF en Windows
- [x] Soporte EPUB3 `nav.xhtml`, spans inline y popovers de notas al pie
- [x] Búsqueda insensible a acentos en libros, PDF, EPUB y formatos de texto
- [x] Apertura nativa de `.md`, `.txt`, `.html` y `.fb2` con capítulos y TOC automáticos

### Manga, Biblioteca y Estudio
- [x] Manga: metadatos `ComicInfo.xml`, corrección de `.cbr`/`.cb7` anidados y poda de caché LRU
- [x] Importación por lotes de carpetas y carpetas vigiladas
- [x] Ordenación de biblioteca (`Recientes / Título / Autor / Añadidos / Progreso`), barras de progreso, reubicación y borrado con confirmación y cascada
- [x] Exportación de *Book Digest* a Markdown y envío de tarjetas a AnkiConnect
- [x] Sincronización LWW de biblioteca completa con tombstones de borrado y promoción de ediciones Obsidian

### Escritorio, Accesibilidad y Empaquetado
- [x] Instancia única con IPC `hoofy://` y carga progresiva de portadas/páginas PDF
- [x] Lectura en voz alta TTS offline e interfaz bilingüe **ES / EN**
- [x] Manifiestos de empaquetado AUR (`hoofy-reader-bin`), Homebrew Tap y WinGet en [`packaging/`](packaging/)

---

## v1.0 — Expansión Multiplataforma
- [x] Soporte nativo macOS (Metal / AppKit / `.app`) y Windows (Direct3D 12 / DirectWrite / `.exe`)
- [x] Instaladores de un solo comando para Linux, macOS (`install.sh`) y Windows (`install.ps1`) + pipeline automático multiplataforma en GitHub Actions (`release.yml`)
- [x] Paquetes nativos AUR (`hoofy-reader-bin`), Homebrew Tap y WinGet (manifiestos completados en [`packaging/`](packaging/))
- [ ] Plugins comunitarios y sincronización móvil compañera
