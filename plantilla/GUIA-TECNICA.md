# GUÍA TÉCNICA — lecciones comunes a todas las apps

> No se lee entera. Buscar solo la sección del tema que se va a tocar (por el título).
> Al aprender algo que sirve para otras apps, sumarlo acá (una sección corta, con el caso de referencia), no en el DESARROLLO.md de la app.
> Movido desde la sección 6 de `plantilla/DESARROLLO.md` el 2026-12-10, sin cambios en el contenido.

## Entorno de Claude para probar
- Entorno de Claude para probar: En el entorno de Claude no hay red para `npm install`, pero sí `git clone` desde GitHub y hay `esbuild` y `typescript` en `/opt/npm-tools` (y `bun`): se pueden bajar las bibliotecas desde su repo de GitHub y armar un paquete de prueba con el código real (ejemplo: `pruebas/tablas/` del repo notas, con ProseMirror). En `/opt/npm-tools` también están `docx`, `jszip`, `pdf-lib`, `pdfjs-dist` y `xml`, y en el sistema `pdftoppm`, LibreOffice (`soffice --headless`), `python-docx` y `mammoth` de Python: sirven para generar los archivos que exporta una app y mirarlos de verdad (ejemplo: `pruebas/exportar/` del repo notas, con docx y jsPDF).

- Navegador integrado de Claude (prueba en la web publicada, 2026-12-11, caso ANote v0.7.10–v0.7.11): **no deja usar el portapapeles** (`clipboard-write` denegado, ni texto ni imágenes) y las teclas que manda la herramienta (Ctrl+C, Ctrl+X, Ctrl+V) llegan como `keydown` pero **no disparan** los eventos `copy`/`cut`/`paste`. Copiar y pegar se prueba en Chrome con puppeteer (banco local, permisos `clipboard-read`/`clipboard-write`); en el navegador integrado, solo lo demás. Ojo también: en las capturas, las coordenadas son las del recuadro de la captura (p. ej. 800×600), no los píxeles de la página.

## Firebase: reglas pegadas a mano
- Reglas de Firebase que se pegan a mano en la consola: poner una marca de versión (en las reglas, `match /reglasVer/{v} { allow get: if request.auth != null && v == 'N'; }`; en la app, una constante con N que se lee al entrar). Si responde "sin permiso", las publicadas son viejas: la app lo avisa con qué hacer, en lugar del genérico "sin permiso". Subir N en los dos lados con cada cambio de reglas (ejemplo: repo toque, desde la v0.0.13).

## Firebase: reglas publicadas solas
- Reglas de Firebase publicadas solas (sin pegarlas a mano ni gastar consumo de Claude en el navegador): copiar `plantilla/publicar-reglas.yml` a `.github/workflows/` y cambiar `PROYECTO`. Una sola vez, el usuario: Google Cloud → el proyecto → Cuentas de servicio → crear una con el rol **Administrador de reglas de Firebase** → Claves → clave JSON → secreto del repo `FIREBASE_REGLAS_SA` con todo el JSON (y borrar el archivo descargado) → Actions → Run workflow. Publica con cada push que cambie `firestore.rules`; si tienen errores, no publica. El token se pide directo con la clave (no usar `google-github-actions/auth` con `token_format: access_token`: exige habilitar la API IAM Service Account Credentials y un rol extra) (ejemplo: repo toque, v0.1.9 / v0.1.10).

## Web instalable (PWA)
- Web instalable (PWA) sobre GitHub Pages: registrar el service worker como `sw.js?v=<app-version>` (la versión sale de `<meta name="app-version">`): cada Release cambia la URL y se instala solo, sin tocar `sw.js`; la página, primero de la red (así nunca queda vieja y el aviso de versión nueva sigue andando) y la copia solo sin conexión; los datos (Firebase, APIs) fuera del service worker; ícono `maskable` aparte (dibujo dentro del 80 % central) (ejemplo: repo toque, desde la v0.1.5, con `pruebas/prueba-pwa.py`, que usa un servidor local porque el service worker no anda con páginas simuladas).

## Listas editables por un administrador
- Listas que un administrador va a poder editar desde la app (zonas, categorías, tipos): no fijar los valores en las reglas de Firebase; validar solo la forma (texto de 1 a N caracteres, lista con tope). Si no, cada cambio de la lista obliga a volver a publicar las reglas (ejemplo: zonas del repo toque, desde la v0.0.14). Al cambiar valores que ya están guardados, pasar los viejos al leer (tabla de equivalencias) y dejar visibles los que no tienen equivalente, pidiendo que se elija uno nuevo.

## Marcas de administrador sobre datos de otro
- Marcas que solo pone un administrador sobre datos de otro (ocultar, bloquear, destacar): guardarlas en un documento aparte (ej. `ocultas/{id}`), no como campo del documento que el dueño guarda entero (lo pisaría o lo borraría). Las reglas de Firestore no filtran listados documento por documento: si se "oculta" en la app, por la API se sigue leyendo; anotarlo como pendiente (ejemplo: bandas ocultas del repo toque, desde la v0.0.15).

## Fechas "hoy" en JavaScript
- "Hoy" y fechas AAAA-MM-DD en JavaScript: armarlas con el día **local** (`getFullYear()` / `getMonth()` / `getDate()`), no con `new Date().toISOString().slice(0,10)`, que da el día de UTC: en la Argentina, desde las 21 h ya es "mañana" (caso TOQUE v0.5.0: las fechas de hoy salían de la lista a la noche).

## Datos públicos de referencia
- Datos públicos de referencia (localidades, partidos, barrios, catálogos): si la app los necesita normalizados, bajarlos con un flujo de GitHub Actions y guardarlos en el repo como un JSON chico que la app lee de su mismo origen (anda sin conexión con el service worker y no depende de que la API responda). Desde el entorno de Claude no hay salida a esas APIs, pero desde Actions sí; tener un plan B con las descargas completas del portal de datos (caso TOQUE v0.5.2: la API Georef daba 521 y se usaron `infra.datos.gob.ar/georef/*.json`; flujo `localidades-pba.yml`). Para elegir valores normalizados, un buscador con lista (escribir → elegir; lo que no está no se acepta) en lugar de un `<datalist>`, que deja escribir cualquier cosa.

## PDF con «Imprimir» de Chrome
- PDF desde la web con «Imprimir / Guardar como PDF» de Chrome: el texto queda guardado en el orden en que Chrome pinta, y pinta los elementos con `position: relative/absolute` (y los que tienen `transform` u `opacity` < 1) **después** del resto. Si los ítems son `relative` (por botones de edición flotantes) y los títulos no, el PDF se ve bien pero al copiar o para un ATS salen todos los títulos juntos y los contenidos después. Arreglo: en la copia que se imprime, quitar los controles ocultos que flotan y pasar a `static` los `relative` sin desplazamiento. Probar con `pdftotext -raw` (orden guardado), no solo mirando el PDF (caso CVAPP, repo lucho, v0.23.0: `flattenForPrint`; ahí también cómo armar el PDF en el entorno de Claude con Playwright + Chrome y Tailwind compilado local).

## PDF descargado directo
- PDF descargado directo (sin el diálogo de impresión, que el navegador no deja saltear): con pdf-lib, fondo como imagen PNG a 3x y el texto encima con la **misma** fuente de la página (TTF de Fontsource = Google Fonts, en el grosor que elige el navegador) incrustada como TrueType WinAnsi armada a mano (sin fontkit), en el orden visual; así se ve igual que «Imprimir». Título del PDF = nombre del archivo (en «Imprimir», cambiar `document.title` en `beforeprint` y volverlo en `afterprint`). Los colores de Tailwind 4 vienen en `oklch()`: convertirlos con un canvas de 1 píxel. Para reabrir el PDF en la app, guardar los datos en una propiedad propia del documento (`/CVAPPData`) y leerla con pdf.js (`getMetadata().info.Custom`) (caso CVAPP, repo lucho, v0.23.1; pruebas en `pruebas/pdf/`).
