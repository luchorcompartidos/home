# DESARROLLO — [Nombre de la app]

> Archivo para retomar el trabajo en un chat nuevo.
> Uso: *"Seguimos con [app], etapa [X.Y]. Leé `DESARROLLO.md` del repo luchorcompartidos/[repo]."*
> Mantenerlo corto (idealmente menos de 1 página). Lo viejo va resumido en "Historial".
> Si crece mucho (más de ~30 KB, caro de leer en cada chat nuevo), pasar el detalle (decisiones completas, pruebas paso a paso, datos técnicos, historial completo) a un `DESARROLLO-TECNICO.md` y dejar acá solo el resumen, con la indicación de buscar en ese archivo solo el tema que se va a tocar (ejemplos: repo notas, desde la v0.5.3; repo planillas, desde la v0.0.24, con el detalle en secciones A a E: pruebas paso a paso, decisiones, pendientes, datos técnicos e historial; repo toque, desde la v0.0.10, con secciones A a D). Al cerrar cada etapa, el detalle nuevo va a `DESARROLLO-TECNICO.md` y acá solo el resumen.
> Apps con APK: si la fila "Dispositivos viejos" falta o dice "Sin definir", preguntarle al usuario una sola vez y anotar la respuesta.
> Apps con **Sí** en "Dispositivos viejos": al cerrar cada etapa, revisar si lo hecho deja algo nuevo para `plantilla/APK-DISPOSITIVOS-VIEJOS.md` del repo home (un problema, un arreglo, una versión de biblioteca, una prueba en las tablets) y, si corresponde, actualizarla (sección del tema + Historial) y subirla. No hace falta que el usuario lo pida.

---

## 1. Ficha rápida
| Campo | Valor |
|---|---|
| App | [Nombre] |
| Repo | luchorcompartidos/[repo] |
| URL publicada | [https://luchorcompartidos.github.io/[repo]/ o "—"] |
| Tipo | [Web HTML / Android APK / Web + Android / …] |
| Estado | [Idea / Prototipo / En uso] |
| Última versión (Release) | [vX.Y.Z] — [AAAA-MM-DD] |
| Se conecta con | [Google Sheets / Firebase / Softr.io / ninguno] |
| Dispositivos viejos (Android 5/6) | [Sí / No / Sin definir / No aplica (sin APK)] — Sí: aplicar `plantilla/APK-DISPOSITIVOS-VIEJOS.md` del repo home en cada cambio y, al cerrar cada etapa, revisar si lo hecho deja algo nuevo para esa guía (un problema, un arreglo, una versión de biblioteca, una prueba en las tablets) y, si corresponde, actualizarla (sección del tema + Historial) y subirla al repo home |

## 2. Etapa actual
**Etapa [X.Y] — [nombre corto de la etapa]**
- Objetivo de la etapa: [qué se busca lograr]
- Hecho hasta ahora: [1–3 viñetas]
- En curso: [lo que quedó a medio hacer, si hay algo]

## 3. Próximos pasos
1. [Paso concreto siguiente]
2. [Paso concreto]
3. [Paso concreto]

## 4. Decisiones tomadas
- [AAAA-MM-DD] [Decisión] — [motivo en pocas palabras]
- [AAAA-MM-DD] [Decisión] — [motivo]

## 5. Pendientes / dudas abiertas
- [ ] [Algo que falta definir o resolver]
- [ ] [Bug conocido o mejora pedida]

## 6. Datos técnicos clave
- Archivos principales: [index.html, app.js, …]
- Configuración / servicios: [IDs, hojas, proyectos (sin claves ni contraseñas)]
- Cómo se publica: [push a main → GitHub Pages / GitHub Actions compila APK / …]
- Cómo se prueba: [node, navegador, en el equipo…]. En el entorno de Claude no hay red para `npm install`, pero sí `git clone` desde GitHub y hay `esbuild` y `typescript` en `/opt/npm-tools` (y `bun`): se pueden bajar las bibliotecas desde su repo de GitHub y armar un paquete de prueba con el código real (ejemplo: `pruebas/tablas/` del repo notas, con ProseMirror). En `/opt/npm-tools` también están `docx`, `jszip`, `pdf-lib`, `pdfjs-dist` y `xml`, y en el sistema `pdftoppm`, LibreOffice (`soffice --headless`), `python-docx` y `mammoth` de Python: sirven para generar los archivos que exporta una app y mirarlos de verdad (ejemplo: `pruebas/exportar/` del repo notas, con docx y jsPDF).
- Reglas de Firebase que se pegan a mano en la consola: poner una marca de versión (en las reglas, `match /reglasVer/{v} { allow get: if request.auth != null && v == 'N'; }`; en la app, una constante con N que se lee al entrar). Si responde "sin permiso", las publicadas son viejas: la app lo avisa con qué hacer, en lugar del genérico "sin permiso". Subir N en los dos lados con cada cambio de reglas (ejemplo: repo toque, desde la v0.0.13).
- Reglas de Firebase publicadas solas (sin pegarlas a mano ni gastar consumo de Claude en el navegador): copiar `plantilla/publicar-reglas.yml` a `.github/workflows/` y cambiar `PROYECTO`. Una sola vez, el usuario: Google Cloud → el proyecto → Cuentas de servicio → crear una con el rol **Administrador de reglas de Firebase** → Claves → clave JSON → secreto del repo `FIREBASE_REGLAS_SA` con todo el JSON (y borrar el archivo descargado) → Actions → Run workflow. Publica con cada push que cambie `firestore.rules`; si tienen errores, no publica. El token se pide directo con la clave (no usar `google-github-actions/auth` con `token_format: access_token`: exige habilitar la API IAM Service Account Credentials y un rol extra) (ejemplo: repo toque, v0.1.9 / v0.1.10).
- Web instalable (PWA) sobre GitHub Pages: registrar el service worker como `sw.js?v=<app-version>` (la versión sale de `<meta name="app-version">`): cada Release cambia la URL y se instala solo, sin tocar `sw.js`; la página, primero de la red (así nunca queda vieja y el aviso de versión nueva sigue andando) y la copia solo sin conexión; los datos (Firebase, APIs) fuera del service worker; ícono `maskable` aparte (dibujo dentro del 80 % central) (ejemplo: repo toque, desde la v0.1.5, con `pruebas/prueba-pwa.py`, que usa un servidor local porque el service worker no anda con páginas simuladas).
- Listas que un administrador va a poder editar desde la app (zonas, categorías, tipos): no fijar los valores en las reglas de Firebase; validar solo la forma (texto de 1 a N caracteres, lista con tope). Si no, cada cambio de la lista obliga a volver a publicar las reglas (ejemplo: zonas del repo toque, desde la v0.0.14). Al cambiar valores que ya están guardados, pasar los viejos al leer (tabla de equivalencias) y dejar visibles los que no tienen equivalente, pidiendo que se elija uno nuevo.
- Marcas que solo pone un administrador sobre datos de otro (ocultar, bloquear, destacar): guardarlas en un documento aparte (ej. `ocultas/{id}`), no como campo del documento que el dueño guarda entero (lo pisaría o lo borraría). Las reglas de Firestore no filtran listados documento por documento: si se "oculta" en la app, por la API se sigue leyendo; anotarlo como pendiente (ejemplo: bandas ocultas del repo toque, desde la v0.0.15).
- "Hoy" y fechas AAAA-MM-DD en JavaScript: armarlas con el día **local** (`getFullYear()` / `getMonth()` / `getDate()`), no con `new Date().toISOString().slice(0,10)`, que da el día de UTC: en la Argentina, desde las 21 h ya es "mañana" (caso TOQUE v0.5.0: las fechas de hoy salían de la lista a la noche).
- Datos públicos de referencia (localidades, partidos, barrios, catálogos): si la app los necesita normalizados, bajarlos con un flujo de GitHub Actions y guardarlos en el repo como un JSON chico que la app lee de su mismo origen (anda sin conexión con el service worker y no depende de que la API responda). Desde el entorno de Claude no hay salida a esas APIs, pero desde Actions sí; tener un plan B con las descargas completas del portal de datos (caso TOQUE v0.5.2: la API Georef daba 521 y se usaron `infra.datos.gob.ar/georef/*.json`; flujo `localidades-pba.yml`). Para elegir valores normalizados, un buscador con lista (escribir → elegir; lo que no está no se acepta) en lugar de un `<datalist>`, que deja escribir cualquier cosa.
- PDF desde la web con «Imprimir / Guardar como PDF» de Chrome: el texto queda guardado en el orden en que Chrome pinta, y pinta los elementos con `position: relative/absolute` (y los que tienen `transform` u `opacity` < 1) **después** del resto. Si los ítems son `relative` (por botones de edición flotantes) y los títulos no, el PDF se ve bien pero al copiar o para un ATS salen todos los títulos juntos y los contenidos después. Arreglo: en la copia que se imprime, quitar los controles ocultos que flotan y pasar a `static` los `relative` sin desplazamiento. Probar con `pdftotext -raw` (orden guardado), no solo mirando el PDF (caso CVAPP, repo lucho, v0.23.0: `flattenForPrint`; ahí también cómo armar el PDF en el entorno de Claude con Playwright + Chrome y Tailwind compilado local).
- PDF descargado directo (sin el diálogo de impresión, que el navegador no deja saltear): con pdf-lib, fondo como imagen PNG a 3x y el texto encima con la **misma** fuente de la página (TTF de Fontsource = Google Fonts, en el grosor que elige el navegador) incrustada como TrueType WinAnsi armada a mano (sin fontkit), en el orden visual; así se ve igual que «Imprimir». Título del PDF = nombre del archivo (en «Imprimir», cambiar `document.title` en `beforeprint` y volverlo en `afterprint`). Los colores de Tailwind 4 vienen en `oklch()`: convertirlos con un canvas de 1 píxel. Para reabrir el PDF en la app, guardar los datos en una propiedad propia del documento (`/CVAPPData`) y leerla con pdf.js (`getMetadata().info.Custom`) (caso CVAPP, repo lucho, v0.23.1; pruebas en `pruebas/pdf/`).
- Releases: según `ESTANDAR-VERSIONES.md` del repo home (`[major]` / `[minor]` / `[patch]` / `[skip release]` en el commit; cambios que no tocan la app van sin release)

## 7. Historial (resumido)
- [vX.Y] [AAAA-MM-DD] — [qué cambió, una línea]
- [vX.Y] [AAAA-MM-DD] — [qué cambió, una línea]

---
*Al cerrar cada sesión: actualizar secciones 1, 2, 3 y 7, y subir el archivo al repo. Si "Dispositivos viejos" es **Sí**, revisar también `plantilla/APK-DISPOSITIVOS-VIEJOS.md` (repo home) y actualizarla si corresponde.*
