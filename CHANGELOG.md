# Changelog

Todos los cambios notables en **Hoofy Reader** se documentan en este archivo siguiendo [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/).

## [Unreleased]
### Added
- Repositorio open source (licencia MIT), logo y banner oficial Atelier Editorial, `ROADMAP.md`, `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md`, `SECURITY.md` y plantillas de GitHub.
- Flujo Git Flow con ramas `master`, `develop` (protegida) y ramas `feat/*` integradas vía Pull Requests.

### Fixed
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
