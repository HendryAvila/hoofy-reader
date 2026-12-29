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

## v0.2 — Estudio de Lectura Completo (En progreso vía PRs a `develop`)

### Oleada 1 — Fundamentos Esenciales de Lectura y Conocimiento
- [ ] **Búsqueda en libro (`Ctrl+F`) y búsqueda global FTS5** (`feat/search-fts5`)
- [ ] **Subrayado exacto a nivel de frase + notas multilínea + `#etiquetas`** (`feat/inline-span-multiline-tags`)
- [ ] **Diccionario offline y traducción rápida al seleccionar palabras** (`feat/dictionary-translate`)
- [ ] **Persistencia fina de progreso, preferencias tipográficas y estadísticas de lectura** (`feat/progress-stats-prefs`)
- [ ] **Estanterías, estados de lectura (*Leyendo/Por leer/Terminados*) y agrupación de series** (`feat/shelves-series-library`)

### Oleada 2 — Potencia Profesional para PDF y Manga
- [ ] **PDF avanzado: recorte automático de márgenes blancos y modo 2 columnas / texto limpio** (`feat/pdf-smart-layout`)
- [ ] **Manga avanzado: Panel Zoom viñeta por viñeta, caché LRU y soporte `.cbr`/`.cb7`** (`feat/manga-panel-zoom-formats`)
- [ ] **Exportación de PDF con anotaciones estándar incrustadas (PDFium)** (`feat/pdf-annotated-export`)

### Oleada 3 — Superpoderes Editoriales Diferenciadores
- [ ] **Portales / Vista dividida de referencia para EPUB + PDF + Manga** (`feat/portals-split-view`)
- [ ] **Modo Vista Resumen (*Book Digest / Squeeze*)** (`feat/book-digest-squeeze`)
- [ ] **Sincronización viva bidireccional con Obsidian / Markdown + deep-links `hoofy://`** (`feat/obsidian-live-sync`)
- [ ] **Notas con recorte visual incrustado (*Snapshot Notes*) para PDF y Manga** (`feat/visual-snapshot-notes`)

### Oleada 4 — Segundo Cerebro, Inmersión y Local-First
- [ ] **Conexión de notas entre libros distintos (`[[enlaces]]` cross-book + Backlinks)** (`feat/cross-book-links`)
- [ ] **Glosario vivo privado (*Local X-Ray* de conceptos y personajes)** (`feat/local-xray-glossary`)
- [ ] **Repaso Espaciado integrado (SM-2) + Cloze + exportación a Anki** (`feat/spaced-repetition-anki`)
- [ ] **OCR offline en 1 clic sobre Manga y diagramas PDF (`tesseract`)** (`feat/offline-ocr`)
- [ ] **Sincronización *local-first* por carpeta (Syncthing/Git) y perfiles inteligentes** (`feat/local-first-sync`)

---

## v1.0 — Expansión Multiplataforma
- [ ] Empaquetado nativo macOS (`.app` / Metal) y Windows (`.exe` / Direct3D 12)
- [ ] Instalador AUR (`hoofy-reader-bin` / `hoofy-reader-git`) y AppImage Linux
- [ ] Plugins comunitarios y sincronización móvil compañera
