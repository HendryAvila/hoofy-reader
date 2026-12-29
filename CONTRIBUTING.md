# Contribuir a Hoofy Reader

¡Gracias por tu interés en contribuir a **Hoofy Reader**! Este proyecto es open source (MIT) y está construido con **Blood `0.0.22`**.

## Flujo de Ramas (Git Flow Estricto)

1. **`master`**: rama de producción estable. Solo recibe merges desde `develop` mediante Pull Request verificado al cerrar un hito/release.
2. **`develop`**: rama principal de desarrollo y pruebas. **Está protegida**: no se permiten pushes directos; todo cambio debe entrar mediante un Pull Request aprobado.
3. **Ramas de feature / fix**:
   - Crea siempre tu rama desde `develop`:
     ```sh
     git checkout develop
     git pull origin develop
     git checkout -b feat/mi-funcionalidad
     ```
   - Prefijos recomendados: `feat/`, `fix/`, `docs/`, `refactor/`, `test/`.
   - Abre un Pull Request hacia **`develop`** usando la plantilla del repositorio.

## Entorno de Desarrollo

```sh
# 1. Descargar PDFium precompilado
./scripts/fetch-pdfium.sh

# 2. Verificar tipos y contratos en todo el workspace
./scripts/dev-env.sh check

# 3. Ejecutar pruebas automatizadas
./scripts/dev-env.sh test pkg/core pkg/theme pkg/storage pkg/export \
  pkg/doc pkg/doc.manga pkg/doc.epub pkg/doc.mobi pkg/doc.pdf pkg/platform app/desktop

# 4. Compilar binario nativo
./scripts/dev-env.sh build hoofy.desktop.main -o target/hoofy-reader
```

## Convenciones de Código (Blood `0.0.22` & `pkg/ui`)

- **Arquitectura hexagonal:** Mantén la lógica de dominio y persistencia fuera de `app/desktop/src/view.blood`; los paquetes en `pkg/*` deben poder probarse de forma determinista con `std.sys.MemFs` y `sql.sqlite.Memory`.
- **Tipografía `pkg/ui`:** Usa siempre `ui.Font.sized(pt, face)` o `ui.Font.aligned(pt, face, align)` y pasa estilos explícitos a cada `v.text` / `v.text_box` (`Style.font` y `Style.color` no se heredan).
- **Estética Atelier Editorial:** Usa divisores limpios de `1 px` (`v.rect`) y barras de acento de `3 px` en lugar de bordes de 4 lados innecesarios.
- **Atajos de teclado:** Nunca registres letras sueltas sin modificador (`Ctrl`/`Alt`) en `v.key` global si pueden interferir con campos de texto.
- **Pruebas:** Todo cambio de dominio, almacenamiento o flujo de UI debe incluir pruebas headless reproducibles.

## Formato de Commits

Seguimos [Conventional Commits](https://www.conventionalcommits.org/):
- `feat(search): add in-book search and SQLite FTS5 global index`
- `fix(highlights): replace existing block highlight color cleanly`
- `docs(readme): add logo banner and installation instructions`

## Checklist antes de abrir un Pull Request
- [ ] Rama creada desde `develop` y dirigida a `develop`.
- [ ] `./scripts/dev-env.sh check` termina con 0 errores.
- [ ] Todos los tests relevantes pasan sin fallos ni regresiones.
- [ ] Cambios visuales revisados (idealmente con captura headless o de escritorio).
- [ ] `ROADMAP.md` / `CHANGELOG.md` actualizados si aplica.
