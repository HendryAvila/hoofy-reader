# Changelog

Todos los cambios notables en **Hoofy Reader** se documentan en este archivo siguiendo [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/).

## [0.2.0] — 2026-12-29
### Added
- **Repositorio Open Source (MIT)** con logo y banner oficial Atelier Editorial, `ROADMAP.md`, `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md`, `SECURITY.md`, plantillas de GitHub, CI (`verify.yml`) y ramas protegidas (`master` / `develop`).
- **Búsqueda en libro (`Ctrl+F`) y búsqueda global SQLite FTS5 (`Ctrl+Shift+F`)** en todos los libros, subrayados y notas.
- **Subrayado exacto a nivel de frase**, notas multilínea (`+ Línea`) y extracción/filtrado por `#etiquetas`.
- **Diccionario offline de 4 capas y traducción EN↔ES** (glosario usuario TSV, StarDict `.ifo/.idx/.dict` en Blood puro, diccionario editorial integrado y respaldo `dict`/`trans`).
- **Estadísticas de lectura, rachas diarias, ETA en barra superior** y persistencia completa de tipografía y sesiones en SQLite.
- **Estanterías personalizadas, estados de lectura** (*Por leer / Leyendo / Terminado*) y **agrupación automática de series**.
- **PDF avanzado**: recorte automático de márgenes blancos, detección 1/2 columnas y **Modo Texto limpio** en Noto Serif.
- **Manga avanzado**: **Panel Zoom viñeta por viñeta** (RTL/LTR), caché LRU de páginas y soporte seguro `.cbr`/`.cb7`.
- **Exportación de PDF anotado estándar** mediante PDFium (`FPDF_ANNOT_HIGHLIGHT` y `FPDF_ANNOT_TEXT`).
- **Modo Vista Resumen (*Book Digest / Squeeze*)** con contexto ±1 y porcentaje de compresión.
- **Portales de referencia divididos** para fijar figuras, capítulos o citas en paralelo mientras lees.
- **Sincronización viva bidireccional con Obsidian** y protocolo de deep-links **`hoofy://open/<book_id>/<anchor>`**.
- **Notas con recorte visual PNG (*Snapshot Notes*)** embebido en tarjetas y Markdown para PDF/Manga.
- **Enlaces entre libros (`[[enlaces]]` cross-book) y panel de Retroenlaces (*Backlinks*)**.
- **Glosario vivo privado (*Local X-Ray*)** con detección automática de conceptos/personajes frecuentes y saltos por aparición.
- **Repaso Espaciado integrado (SM-2) + tarjetas Cloze (`{{c1::...}}`)** y exportación a **Anki TSV**.
- **OCR offline en 1 clic** sobre viñetas de Manga y diagramas PDF (`tesseract` / `manga_ocr`).
- **Sincronización *local-first* por carpeta** (journal LWW JSONL compatible con Syncthing/Git) y **Perfiles Inteligentes** por género/formato y horario.

### Fixed
- **PDF y Manga responsivos con scroll continuo de ratón**: las páginas PDF ahora se expanden automáticamente al ancho/alto real de la ventana (modo `Ajustar ancho` / `Ajustar página`, renderizado HiDPI a 1440 px) y permiten desplazarse de forma fluida por todas las páginas con la rueda del ratón usando caché GPU LRU; también se limpian títulos basura de escáner/fax en metadatos PDF.
- Cambio de color de subrayados sobre bloques previamente resaltados (`Amarillo`, `Azul`, `Verde`, `Rosa`) y botón `Quitar`.
- Selección de texto por arrastre con el ratón + tarjeta editable de nota al margen superior auto-enfocada.
- Eliminados los atajos de teclado con letras sueltas que interferían al escribir notas.

## [0.1.0] — 2026-12-29
### Added
- Lanzamiento inicial en Blood `0.0.22` con interfaz nativa GPU (`pkg/ui` + `wgpu`) y estética `01 · Atelier Editorial`.
- Soporte multiformato para PDF (PDFium), EPUB, MOBI y Manga (CBZ/ZIP/carpetas).
- Biblioteca visual con portadas reales y caché local PNG.
- Lectura continua multicapítulo en EPUB/MOBI con fuentes reales `Noto Serif Display` y `Noto Serif`.
- Subrayados, notas ancladas con huella BLAKE3 en SQLite (`bsqlite`) y exportación a Markdown, Obsidian y JSON.
- 5 temas Atelier curados, soporte de temas `.toml` de usuario y sincronización en vivo con Omarchy Linux.
