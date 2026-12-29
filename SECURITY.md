# Política de Seguridad — Hoofy Reader

## Reporte de Vulnerabilidades

Si descubres una vulnerabilidad de seguridad en **Hoofy Reader** (por ejemplo, en el parseo de archivos PDF/EPUB/MOBI/CBZ/CBR, manejo de rutas/descompresión ZIP, ejecución de subprocesos externos para OCR/extracción, o manejo de deep-links `hoofy://`):

1. **No** publiques un issue público con el exploit.
2. Utiliza la pestaña **Security → Report a vulnerability** (GitHub Private Vulnerability Reporting) en este repositorio o contacta directamente al mantenedor.
3. Incluye pasos reproducibles mínimos, archivo de muestra (si aplica) y versión/commit afectado.

## Límites de Seguridad de Diseño

- **Sin telemetría ni nube obligatoria:** Hoofy Reader opera 100% de forma local.
- **Descompresión segura:** Los extractores de EPUB/CBZ/CBR/CB7 validan rutas para prevenir *Zip Slip* (`..` y rutas absolutas).
- **Subprocesos aislados:** Herramientas locales opcionales (`tesseract`, `bsdtar`, `7z`, `unrar`, `zenity`) se invocan con argumentos directos (`argv`), nunca concatenando strings en una shell (`sh -c`).
- **Aislamiento de capacidades Blood:** Cada paquete declara explícitamente sus efectos (`std.sys.Fs`, `sql.Db`, `std.sys.Process`, etc.) en el sistema de tipos.
