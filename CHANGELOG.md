# Changelog

Todos los cambios notables en **Hoofy Reader** se documentan en este archivo siguiendo [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/).

## [0.3.2]
### Added
- **Barra de desplazamiento interactiva en el lector (*scrollbar scrubber*):** barra vertical en el borde derecho del área de lectura con pista sutil, pulgar resaltado al pasar/arrastrar e indicador flotante (`Pág. X / N` en PDF/Manga o `%` en EPUB/MOBI/MD) para saltar o arrastrar rápidamente a cualquier punto de libros largos (incluidos PDFs de 800+ páginas sin placeholders en blanco).
- **Confirmación y reinicio automático al actualizar:** al pulsar **Actualizar y reiniciar** se abre un modal claro indicando que Hoofy Reader verificará el SHA-256, instalará la nueva versión y se reiniciará automáticamente guardando tu sesión y posición actual (en Linux, macOS y Windows).

### Fixed
- **Scroll continuo de PDF con rueda del ratón:** enrutamiento explícito `PdfWheelScroll` + `scene.invalidate()` en precarga progresiva para renderizar páginas al vuelo y actualizar el indicador de página en vivo.
- **Instalador Windows (`install.ps1`):** script 100% ASCII sin BOM ni `[CmdletBinding()]`/`param` de nivel superior para compatibilidad total con `irm ... | iex` en Windows PowerShell 5.1 y PowerShell 7+.

## [0.3.1]
### Fixed
- **Instalador y auto-actualizador Linux:** el runtime autocontenido ahora se instala en `~/.local/lib/hoofy-reader` en lugar de `~/.local/share/hoofy-reader`, manteniendo completamente intactos `hoofy.db` y `exports/` durante instalaciones, actualizaciones atómicas y desinstalaciones.
- **Banner de actualización al arrancar:** invalida automáticamente los primeros frames de arranque para comprobar actualizaciones y mostrar el aviso sin requerir interacción previa con el ratón.

## [0.3.0]
### Added
- **PDF v0.3:** búsqueda multipágina, selección directa de texto para subrayar, enlaces internos/externos, apertura de PDFs protegidos con contraseña, modo tinta oscura con matiz preservado y apertura UTF-8 de rutas PDF en Windows.
- **EPUB / HTML v0.3:** soporte EPUB3 `nav.xhtml`, spans inline (negrita/cursiva/código/superíndice/enlaces) y popovers de notas al pie (`OpenFootnote` / `DismissFootnote`).
- **Formatos de texto:** apertura nativa de `.md`, `.markdown`, `.txt`, `.html`, `.htm` y `.fb2` con capítulos y TOC automáticos.
- **Búsqueda insensible a acentos** en libros, PDF, EPUB y formatos de texto.
- **Manga v0.3:** lectura de metadatos `ComicInfo.xml`, corrección de `.cbr`/`.cb7` anidados y poda de la caché LRU de páginas.
- **Biblioteca v0.3:** importación por lotes de carpetas y carpetas vigiladas, ordenación (`Recientes / Título / Autor / Añadidos / Progreso`), barras de progreso, reubicación de libros movidos y borrado con confirmación y cascada.
- **Estudio v0.3:** exportación de *Book Digest* a Markdown, envío de tarjetas a AnkiConnect y promoción de comentarios en subrayados de Obsidian a notas enlazadas.
- **Sync local-first v0.3:** sincronización LWW de biblioteca completa con tombstones de borrado que se conservan y fusionan en la carpeta de sync.
- **Escritorio v0.3:** instancia única con IPC `hoofy://`, lectura en voz alta TTS offline, interfaz bilingüe **ES / EN** y carga progresiva de portadas y páginas PDF.
- **Auto-actualización multiplataforma:** manifiesto `latest.json` publicado automáticamente en GitHub Releases con URLs y SHA-256 por plataforma; comprobación automática cada 24 h (no bloqueante), banner in-app, tarjeta en **Configuración → Sync y Datos**, acción en la paleta de comandos y CLI (`hoofy-reader --version`, `--check-update`, `--update`), con verificación estricta SHA-256, intercambio atómico con rollback y detección de gestores de paquetes (AUR, Homebrew, WinGet) para no sobrescribir instalaciones gestionadas.
- **Empaquetado v0.3:** manifiestos de AUR (`hoofy-reader-bin`), Homebrew Tap y WinGet en `packaging/`.
- **Soporte nativo para macOS (Metal / AppKit / CoreText) y Windows (Direct3D 12 / DirectWrite / Win32):**
  - Rutas nativas por OS (`~/Library/Application Support/hoofy-reader` en macOS, `%APPDATA%\hoofy-reader` y `%LOCALAPPDATA%\hoofy-reader\cache` en Windows, XDG en Linux).
  - Diálogos nativos de abrir/guardar (`osascript` en macOS, WinForms vía PowerShell en Windows, `zenity`/`kdialog` en Linux).
  - Descubrimiento de fuentes del sistema en los 3 OS (`NSFontManager` en macOS, `InstalledFontCollection` en Windows, `fc-list` en Linux) y registro tipográfico editorial nativo (`New York` / `Iowan Old Style` / `Charter` en macOS, `Georgia` / `Cambria` en Windows).
  - Etiquetas de atajos adaptadas (`Cmd` en macOS, `Ctrl` en Linux/Windows), soporte UTF-8 de rutas Windows (`_wfopen`) en exportación PDF anotada y extracción `.cbr`/`.cb7` compatible con `tar` integrado en Windows/macOS.
- **Instalación en un solo comando por sistema operativo:**
  - [`install.sh`](install.sh) para Linux (`x86_64` / `arm64`) y macOS (`arm64` — bundle `Hoofy Reader.app`, CLI `hoofy-reader`, esquema `hoofy://`, lanzador de escritorio y `--uninstall`).
  - [`install.ps1`](install.ps1) para Windows 10/11 (sin admin — `hoofy-reader.exe` + `pdfium.dll`, `PATH` de usuario, acceso directo en Menú Inicio, protocolo `hoofy://`, registro en Apps & Features y `-Uninstall`).
  - Pruebas automáticas de instaladores (`scripts/test-install-sh.sh` y `scripts/test-install-ps1.ps1`), empaquetadores (`scripts/package-release.sh` y `scripts/package-release.ps1`), scripts de bootstrap multiplataforma (`scripts/fetch-ui.{sh,ps1}`, `scripts/fetch-pdfium.{sh,ps1}`, `scripts/dev-env.ps1`), icono Windows (`share/hoofy-reader.ico`), manifiesto macOS (`share/macos/Info.plist`) y pipeline multiplataforma en GitHub Actions (`.github/workflows/release.yml`).

## [0.2.0] — 2026-12-29
### Added
- **Repositorio Open Source (MIT)** con logo y banner oficial Atelier Editorial, `ROADMAP.md`, `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md`, `SECURITY.md`, plantillas de GitHub, CI (`verify.yml`) y ramas protegidas (`master` / `develop`).
- **Búsqueda en libro (`Ctrl+F`) y búsqueda global SQLite FTS5 (`Ctrl+Shift+F`)** en todos los libros, subrayados y notas.
- **Subrayado exacto a nivel de frase**, notas multilínea (`+ Línea`) y extracción/filtrado por `#etiquetas`.
- **Diccionario offline de 4 capas y traducción EN↔ES** (glosario usuario TSV, StarDict `.ifo/.idx/.dict` en Blood puro, diccionario editorial integrado y respaldo `dict`/`trans`).
- **Estadísticas de lectura, rachas diarias, ETA en barra superior** y persistencia completa de tipografía y sesiones en SQLite.
- **Estanterías personalizadas, estados de lectura** (*Por leer / Leyendo / Terminado*) y **agrupación automática de series**: agrupa cada libro en una o varias estanterías con nombre (p. ej. «Inteligencia artificial»); los libros agrupados dejan de aparecer en «Libros sueltos» y pueden duplicarse en varias estanterías. Cada estantería muestra una vista previa de sus portadas, se expande al entrar y permite añadir libros sueltos o de otras estanterías (con modal o arrastrando la tarjeta); se crean, renombran, reordenan (↑/↓), colorean (ciclo de paleta con punto de identidad), eliminan con **Deshacer** y se renombran también desde el propio panel abierto.
- **Ámbito de búsqueda en la biblioteca**: selector «Ámbito: Sueltos / Estantería / Todos ✓» para buscar y filtrar libros sueltos, los de la estantería abierta o toda la biblioteca, con aviso visible y portada de estantería en las tarjetas.
- **Editar metadatos del libro**: botón ✎ en cada tarjeta para corregir título, autor, serie, volumen y estado de lectura; los títulos derivados de archivo normalizan espacios/separadores duplicados.
- **Arrastre con auto-scroll y bandeja flotante de estanterías**: al acercar el puntero a los bordes superior/inferior la biblioteca se desplaza automáticamente; además una bandeja flotante «ARRASTRA A:» y el drop sobre el panel abierto permiten soltar el libro en cualquier estantería incluso si la lista está desplazada (la rueda también sigue desplazando durante el arrastre).
- **Notas visuales en vivo**: rectángulo de selección en tiempo real al arrastrar sobre Manga/PDF, indicador «● N notas en esta página» y botón «+ Nota» también en los controles de PDF.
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

### Changed
- **Rendimiento de biblioteca y búsqueda**: índices de pertenencia a estanterías precomputados (sin clonar libros por fotograma), refresco de organización separado de estadísticas/revisión, índice FTS5 actualizado por libro (sin reconstrucción completa en cada apertura/guardado/borrado), migración legacy de estanterías sin escrituras en arranques normales y vista de biblioteca/lector dividida por dominio en archivos más pequeños.
- **Persistencia y borrado seguros**: altas/ediciones/borrados de libros y notas usan transacciones y limpian tablas relacionadas (incluido el índice FTS5); los fallos de guardado/borrado en SQLite se muestran como errores sin dejar el estado de la UI desincronizado.

### Fixed
- **Bugs de notas visuales en Manga**: el anclaje usa la página real (izquierda/derecha, RTL/LTR, Webtoon) y remapea el rectángulo cuando Panel Zoom recorta la viñeta; el snapshot usa la página renderizada correspondiente.
- **Feedback global de estado y errores**: toast inferior derecho con estilo de error/éxito visible en Biblioteca y Lector, con botón para descartar.
- **Highlights PDF/Manga** (`PdfText` y `Region`) dibujados sobre la página con capa canvas; las notas en Manga ya no quedan invisibles.
- **Flechas ←/→ en Manga/PDF** funcionan con el panel de notas abierto, salvo mientras se escribe en una nota o búsqueda.
- **Abrir un manga ya no fuerza el tema oscuro**: «Manga: lienzo oscuro automático» ahora está desactivado por defecto; se puede activar explícitamente en Configuración → Lectura.
- **Notas en Manga**: nuevo botón «+ Nota» en la barra de Manga para escribir una nota anclada a la página actual, y el arrastre sobre la página ahora recorta el rectángulo exacto que dibujas como nota visual (snapshot) con su imagen incrustada.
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
