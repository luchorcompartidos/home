# Estándar de versiones — caja de apps

Aplica a todas las apps (CVAPP, Cifrados PRO, ABM, Mi Panel, Softr.io Apps Launcher, CompareIt, TOQUE y las demás web).
Única excepción: Recordatorios (APK), donde el número ya va compilado en la app (versionName).
Ahí se suma la misma lógica en Kotlin (`Version.kt`): Changelog y aviso de versión nueva leyendo las
Releases; desde el aviso se descarga e instala (ver «APK nativo (Kotlin)» más abajo). Su flujo es `compilar.yml`;
sin etiqueta compila de prueba (APK en Artifacts) en lugar de solo avisar. El Changelog es **solo** el de las
Releases: no mantener además un historial escrito a mano en la app (en Recordatorios quedó con otra numeración,
1.0–2.4, y confundía; se quitó en v1.2.5).

## Numeración (SemVer, siempre tres números)

| Tipo  | Ejemplo           | Cuándo                                   |
|-------|-------------------|------------------------------------------|
| Major | v0.9.2 → v1.0.0   | Cambios que rompen o rediseños           |
| Minor | v0.3.1 → v0.4.0   | Funcionalidad nueva compatible           |
| Patch | v0.3.0 → v0.3.1   | Correcciones y ajustes chicos            |
| Sin release | —           | El push publica pero no crea tag ni Release |

Las versiones viejas de dos números (v0.1, v0.2) quedan como están; el orden se calcula bien.
El tipo se indica en el mensaje del commit: `[major]`, `[minor]`, `[patch]` o `[skip release]`.

**Opcional, para apps cuyo flujo compila algo pesado (por ejemplo un APK):** en el `on: push:` del flujo, agregar
`paths-ignore: ['**.md']`, así un push que solo cambia documentos (DESARROLLO.md, README.md) no corre el flujo
(no compila ni puede fallar por problemas pasajeros, como el 429 de Maven). Para correrlo igual: *Run workflow*.
Caso de referencia: `ci.yml` de luchorcompartidos/notas (ANote..., v0.3.4).

**Recomendado, para apps que publican la web con `actions/deploy-pages`:** dar al paquete un nombre por intento
(`name: github-pages-${{ github.run_attempt }}` en `upload-pages-artifact` y el mismo `artifact_name` en `deploy-pages`)
y un segundo intento automático (`continue-on-error: true` en el primero, `sleep 30` y otro `deploy-pages` con
`if: steps.deploy.outcome == 'failure'`). Así el error pasajero "No artifacts named github-pages" se resuelve solo, y
*Re-run failed jobs* ya no falla con "Multiple artifacts named github-pages". Casos de referencia: `ci.yml` de
luchorcompartidos/planillas (v0.0.2) y de luchorcompartidos/notas (ANote..., v0.4.1).

**Recomendado, para apps que compilan un APK con Gradle:** reintentar la compilación hasta 3 veces, con espera
creciente (60 s y después 150 s: `for i in 1 2 3; do ./gradlew "$TASK" … && exit 0; espera=$((i == 1 ? 60 : 150)); …
sleep "$espera"; done; exit 1`). Así el 429 pasajero de Maven Central ("Too Many Requests") se resuelve solo, sin
*Re-run failed jobs*. Contra: un error real de compilación tarda unos minutos más en avisar. Con 60 s fijos llegaron a
fallar los 3 intentos (ANote... v0.7.4: falla al bajar dependencias, no del código; volvió a compilar con un push nuevo).
Casos de referencia: `ci.yml` de luchorcompartidos/planillas (v0.0.3) y de luchorcompartidos/notas (ANote..., v0.6.0;
espera creciente desde la v0.7.4).

## Las tres piezas

1. **Número escrito en el HTML**: `<meta name="app-version" content="vX.Y.Z">` en el `<head>`.
   Antes de cada entrega se leen los tags del repo, se calcula el mismo número que calculará
   el flujo y se escribe ahí. Se ve sin conexión, en Apps Script y con copias viejas en caché.
   El flujo `release.yml` avisa si el número del HTML no coincide con la Release creada, y si el del HTML
   es más alto que el calculado usa el del HTML (útil para la primera Release de una app con numeración propia).
2. **Fecha y Changelog desde GitHub**: al tocar el número, la app consulta las Releases
   (`api.github.com/repos/<usuario>/<repo>/releases`) y muestra la fecha del archivo más
   reciente de esa versión y el Changelog. Sin conexión usa la última copia guardada (localStorage).
3. **Aviso de versión nueva**: si GitHub tiene una versión más alta que la del archivo,
   se muestra "Hay una versión nueva (vX.Y.Z), recargá" con botón Recargar.
   **Cuándo consultar:** no solo al cargar. Una app que queda abierta (pestaña fija, web instalada y sobre todo un APK,
   que Android trae de segundo plano sin recargar) no se entera nunca si se consulta una sola vez al arrancar: consultar
   también al volver a la app (`visibilitychange`; en Capacitor además `App` `resume`) y cada 30 min, con un mínimo de
   10 min entre consultas (la API de GitHub sin cuenta deja 60 por hora por IP). **APK (Capacitor):** la versión nueva
   se puede bajar dentro de la app y dejarla lista para instalar con un toque (Android siempre pide confirmar), con un
   plugin propio. Caso de referencia: luchorcompartidos/notas (ANote..., v0.7.5: `src/actualizar.js` y
   `android-extra/java/ActualizadorPlugin.java`; detalle de Android 5/6 en `plantilla/APK-DISPOSITIVOS-VIEJOS.md`, sección 8).
   **APK nativo (Kotlin):** caso de referencia luchorcompartidos/recordatorios (v1.2.5, `Version.kt`): `Actualizador`
   baja el .apk con `DownloadManager` (progreso en la bandeja) y al terminar abre el instalador de Android
   (permiso `REQUEST_INSTALL_PACKAGES`; la primera vez Android pide «Permitir de esta fuente»); con la app cerrada deja
   una notificación «Tocá para instalar». Además revisa dos veces por día con una alarma inexacta y notifica una sola
   vez por versión, así el aviso llega aunque no se abra la app.
   **Si la API no responde** (límite de 60 por hora por IP: en datos móviles muchos comparten IP), leer el número desde
   la redirección de `https://github.com/<usuario>/<repo>/releases/latest` (sin seguirla: el `Location` termina en
   `/tag/vX.Y.Z`); así el número más reciente no queda viejo en la caché.
   **Link fijo a la última versión (APK):** subir en cada Release, además de `<app>-X.Y.Z.apk`, una copia `<app>.apk`:
   `https://github.com/<usuario>/<repo>/releases/latest/download/<app>.apk` baja siempre la última (Mi Panel sigue
   tomando el primer .apk de la última Release; los dos son iguales).

## Actualización según la plataforma (vigente desde 2026-12-12)

Objetivo, en todas las apps: **mientras la app está abierta**, avisar cuando hay una versión nueva; **al abrirla después de
una actualización**, que cargue (o instale) la última. Si no se puede hacer solo, el aviso lleva al Release de esa plataforma.

| Plataforma | Mientras está abierta | Al abrirla después de una actualización | Pieza de `plantilla/` |
|---|---|---|---|
| Web (pestaña) | Aviso «Hay una versión nueva → Recargar» (al abrir, al volver y cada 30 min) | Recarga sola una vez por versión si llegó una copia vieja y todavía no se tocó nada (primeros 8 s) | `version-bloque.html` (y `sw.js` si es instalable) |
| Web instalada (PWA) | Igual; el texto dice «tocá Recargar (o cerrá y volvé a abrir la app)» | `sw.js`: todo lo propio, primero de la red (revalidando la caché HTTP); copia solo sin conexión | `version-bloque.html` + `sw.js` |
| APK (Capacitor / Kotlin) | Aviso al abrir, al volver y cada 30 min; baja el .apk y abre el instalador (Android siempre pide confirmar) | No puede instalarse sola: el aviso aparece al abrir; si falla, link fijo `releases/latest/download/<app>.apk` | ANote... (`src/actualizar.js`), Recordatorios (`Version.kt`) |
| APK (Flutter) | Aviso; abre el link fijo del .apk | Igual que arriba | `actualizador_flutter.dart` |
| Windows `.exe` (Flutter) | Aviso; «Actualizar» se hace igual que como se instaló: **instalada con el setup** (hay `unins000.exe` en su carpeta) → baja `<app>-setup.exe` y lo corre en silencio; **portable** → baja `<app>-windows.zip` y reemplaza los archivos. En los dos casos cierra la app y la vuelve a abrir sola | El aviso aparece al abrir; si falla, abre el Release | `actualizador_flutter.dart` + `instalador-windows.iss` (primera app: Reproductor v0.1.1, falta la prueba del usuario) |

- **Release con archivos por plataforma**: `<app>-X.Y.Z.apk` + copia `<app>.apk`; para Windows, **los dos**:
  `<app>-setup.exe` (instalador, la forma recomendada) y `<app>-windows.zip` (portable). Sin esos nombres, el aviso solo abre el Release.
- **Windows: qué es cada archivo.** Una app Flutter de Windows no es un `.exe` suelto: es la carpeta
  `build/windows/x64/runner/Release` (el `.exe`, `flutter_windows.dll`, las `.dll` de los complementos y `data/`); el `.exe` solo
  no arranca. El `.zip` es esa carpeta tal cual (portable: se descomprime y se usa). El setup copia esa misma carpeta, crea los
  accesos y la entrada para desinstalar. **Setup "solo para este usuario"** (`PrivilegesRequired=lowest`, en
  `%LOCALAPPDATA%\Programs`): no pide permiso de administrador, así la actualización silenciosa no frena. `AppId` fijo por app:
  cada setup nuevo reemplaza al anterior. Plantilla: `plantilla/instalador-windows.iss` (Inno Setup, compila en Actions con `iscc`).
- **Web con `.js`/`.css` aparte y sin service worker**: la recarga con `?v=` trae la página nueva, pero los archivos
  sueltos pueden salir de la caché del navegador (GitHub Pages guarda 10 min): enlazarlos con `?v=<app-version>` o sumar `sw.js`.
- **Apps Script**: no recarga sola; el aviso pide actualizar el script.
- **App con aviso propio que comparte código web + APK (Capacitor)**: no pegar `version-bloque.html` (sumaría un segundo
  aviso y en el APK pediría «recargá», que ahí no sirve); llevar sus reglas al aviso propio: recarga sola solo en la web
  (primeros 8 s, sin tocar, una vez por versión), texto de la web instalada y recarga con `?v=`. Caso de referencia: ANote... v0.8.0.
- **Web armada con Vite (archivos con hash en `assets/`)**: en el `sw.js`, `assets/` puede ir primero de la caché (cambian de
  nombre en cada versión); el resto (página, manifest, íconos), primero de la red. Caso de referencia: `vite.config.js` de ANote...

### Relevamiento por app (etapas: una o dos apps por chat; actualizar esta tabla al terminar cada una)

| App | Plataformas | Estado |
|---|---|---|
| LISTAS | Web + PWA | ✅ v0.1.0 (prueba de referencia) |
| ANote... (notas) | Web + PWA + APK | ✅ v0.8.0 (falta la prueba del usuario). Web: reglas del bloque dentro de su aviso propio (`src/actualizar.js`, compartido con el APK); `sw.js` generado por `vite.config.js` con la regla de `plantilla/sw.js` (`assets/` con hash, primero caché). APK: ya consultaba al abrir, al volver y cada 30 min (v0.7.5) |
| Planillas | Web + PWA + APK | ✅ v0.3.0 (falta la prueba del usuario). Igual que ANote... v0.8.0: `src/actualizar.js` (copia) con las reglas del bloque en su aviso propio (además, no recarga sola si se está escribiendo); `sw.js` de `vite.config.js` con la regla de `plantilla/sw.js`; APK con el plugin `Actualizador` (copia de `ActualizadorPlugin.java`), consulta al abrir, al volver y cada 30 min, baja solo con Wi-Fi (se elige en el diálogo de la versión); Release con copia `planillas.apk` |
| TOQUE | Web + PWA | ✅ v0.6.0 (falta la prueba del usuario). Bloque nuevo; `sw.js` con la regla de `plantilla/sw.js`, más lo propio: solo atiende `/toque/`, página «Sin conexión», fuentes de Google y Firebase primero de la caché (`fonts.googleapis.com` se revisa antes que `FUERA`) |
| ABM Registros | Web + PWA (+ Apps Script) | ✅ v0.6.0 (falta la prueba del usuario). Bloque nuevo (reemplaza el que estaba dentro del script; el botón conserva su clase `.ver`); `sw.js` de la plantilla (caché `abm-`, SheetJS en `CDN`). Apps Script es solo la API de sincronización (no sirve la página): el caso «actualizá el script» no se da, pero el bloque lo cubre |
| Recordatorios | APK (Kotlin) | ✅ v1.3.0 (falta la prueba del usuario). Ya consultaba al abrir y al volver (`onResume`, mínimo 10 min); se sumó la consulta cada 30 min con la lista a la vista (`Handler` en `MainActivity`, se corta en `onPause`). Repo migrado a `CLAUDE.md` |
| DiskCompare | APK (Flutter, 2 APK por arquitectura) | ✅ v0.1.0 (falta la prueba del usuario). Más que la fila «APK (Flutter)»: descarga e instalación dentro de la app con un canal nativo propio (`tool/android/Updater.kt`, sin paquetes, Android 5+), avance en la tarjeta del inicio y cartel abajo si se está en otra pantalla; consulta al abrir, al volver y cada 30 min (mínimo 10), vía `releases/latest` si la API no responde; Release con copias `diskcompare-arm64-v8a.apk` y `diskcompare-android5-6-armeabi-v7a.apk`. Repo migrado a `CLAUDE.md` |
| DiskAlert | APK (Kotlin, Android 5+) | ✅ v0.0.17 (falta la prueba del usuario). Antes solo «Buscar versión nueva» a mano que abría el navegador. `Actualizador.kt` nuevo (sin núcleo): consulta al abrir, al volver (mínimo 10 min) y cada 30 min con la app a la vista desde la pantalla base; diálogo una vez por versión; descarga con DownloadManager e instalador (Android 5/6 por `file://` desde Descargas); notificación si la app no está a la vista |
| WAMedia | APK (Kotlin, Android 11+) | ✅ v0.0.4 (falta la prueba del usuario). No tenía nada (solo link a Releases). Mismo `Actualizador.kt` que DiskAlert; botón «Buscar versión nueva» |
| Tiempo de Pantalla (pantalla) | APK (Kotlin, Android 8+) | Incluido desde la primera versión (v0.0.1, falta publicarla). Mismo `Actualizador.kt` que WAMedia; `Version.kt`: al tocar el número, fecha de la Release y Changelog |
| Actions (WhatsApp) | APK | Pendiente: el 2026-12-12 el repo `luchorcompartidos/actions` no aparecía (no existe o la app de Claude en GitHub no tiene acceso) |
| Reproductor | APK + web + Windows (Flutter) | ✅ v0.1.1 (falta la prueba del usuario; probar desde v0.1.1, no v0.1.0). Primera app con `actualizador_flutter.dart` (`lib/actualizador.dart`): consulta al abrir, al volver y cada 30 min; Android abre `reproductor.apk`, Windows actualiza con el setup en silencio o reemplaza la portable y se vuelve a abrir, web recarga. Release con copias `reproductor.apk`, `reproductor-setup.exe` y `reproductor-windows.zip`. La plantilla se corrigió al usarla (versión pasada al crearlo, descargas que fallan no cierran la app, plan B con los nombres del estándar; en v0.1.1: `.ps1` con BOM y plan B si el setup falla). Web: sin recarga sola ni `sw.js` todavía. Repo migrado a `CLAUDE.md` |
| multigdrive | Windows + web + APK (Flutter) | ✅ v0.4.0 (falta la prueba del usuario). `actualizador_flutter.dart` tal cual (`lib/actualizador.dart`), igual que Reproductor; Release con copias `multigdrive.apk`, `multigdrive-setup.exe` y `multigdrive-windows.zip`; setup sin la opción «para todos los usuarios» (mismo AppId). Web, más que Reproductor: `flutter_bootstrap.js` y `main.dart.js` con `?v=<versión>` (sed en `ci.yml` después de `flutter build web`) y recarga sola al abrir (8 s sin tocar, una vez por versión) |
| Mi Panel (home) | Web | ✅ v0.3.0 (falta la prueba del usuario). Aviso propio (`loadRels`, con «Ocultar» y el `#dlg` que usa el portal) llevado a las reglas del bloque: recarga sola al abrir (8 s, sin tocar, una vez por versión), texto de web instalada y consulta cada 30 min. Sin `.js`/`.css` aparte |
| CVAPP (lucho) | Web | ✅ v0.24.0 (falta la prueba del usuario). Bloque nuevo tal cual en los 4 HTML (CVAPP, CVAPP2, CV1, index). Sin `.js`/`.css` aparte (solo CDN) |
| Cifrado PRO (cifrado) | Web | ✅ v0.38.0 (falta la prueba del usuario). Bloque nuevo tal cual (`LOG_FN = "abrirChangelog"`, su Changelog propio). Sin `.js`/`.css` aparte ni service worker |
| Super (Góndola) | Web + PWA | ✅ v0.11.0 (falta la prueba del usuario). Bloque nuevo; `sw.js` con la regla de `plantilla/sw.js` (lo propio primero de la red, registrado con `?v=`), más lo propio: catálogo SEPA primero de la copia y actualiza en segundo plano; tipografías, ZXing y catálogo en una caché aparte que no se borra en cada versión |
| JobPost | Web (+ Apps Script solo para la IA) | ✅ v0.2.0 (falta la prueba del usuario). Bloque nuevo tal cual (`LOG_FN` vacío). Sin `.js`/`.css` aparte ni service worker |
| Random | Web | ✅ v0.1.0 (falta la prueba del usuario). Bloque nuevo tal cual (`LOG_FN` vacío). Sin `.js`/`.css` aparte ni service worker |
| FotosCompare | Web + PWA | ✅ v0.2.4 (falta la prueba del usuario). Bloque nuevo tal cual (`LOG_FN` vacío; v0.2.0); instalable desde v0.2.4 con `sw.js` de la plantilla tal cual (caché `fotoscompare-`) y menú «📲 Instalar la app» (`beforeinstallprompt` o instrucciones); prueba `pruebas/prueba-pwa.py`. Sin `.js`/`.css` aparte. Repo migrado a `CLAUDE.md` |
| Softr Launcher (softrapps) | Web | ✅ v0.2.0 (falta la prueba del usuario). Bloque nuevo tal cual (`LOG_FN` vacío). Sin `.js`/`.css` aparte ni service worker. Repo migrado a `CLAUDE.md` |
| Cinemateca | Web | ✅ v0.0.1 (falta la prueba del usuario). Bloque nuevo tal cual (`LOG_FN` vacío), con colores propios. Sin `.js`/`.css` aparte ni service worker |
| Fonoteca | Web + PWA | ✅ v0.0.5 (falta la prueba del usuario). Bloque nuevo tal cual (`LOG_FN` vacío); `sw.js` de la plantilla (caché `fonoteca-`), con los módulos `.js` y la letra propia en `SHELL` |

## Plantillas (carpeta `plantilla/`)

- `release.yml` y `reemplazar-version.yml`: flujos genéricos. Reemplazar `__APP_FILE__`, `__ADJUNTOS__`,
  `__PLANILLA_URL__` (vacío si no hay planilla), `__PLANILLA_NOMBRE__` `__CON_PLANILLA__` (true/false) y `__DISPARAR_FLUJO__` (flujo de publicación a lanzar
  tras la Release, ej. `pages.yml`, si Pages se publica solo al crear Releases; vacío = ninguno),
  y copiarlos a `.github/workflows/`.
- `sw.js`: service worker genérico para web instalable (cambiar `PREFIJO` y `SHELL`).
- `actualizador_flutter.dart`: aviso y actualización para apps Flutter (Windows, APK y web); cambiar `REPO` y `APP` y pasar la versión instalada al crearlo (`Actualizador(instalada: …)`). Caso de referencia: Reproductor v0.1.1. En la web, pedir `flutter_bootstrap.js` y `main.dart.js` con `?v=<versión>` (si no, «Recargar» puede traer la copia vieja de la caché, 10 min en GitHub Pages) y sumar la recarga sola al abrir: caso de referencia multigdrive v0.4.0 (`ci.yml` y `_recargaSola` en `lib/main.dart`).
- `instalador-windows.iss`: setup de Windows con Inno Setup (solo para este usuario, actualizable en silencio); cambiar los cuatro `#define`.
- `version-bloque.html`: bloque autónomo (estilos + aviso + diálogo + script). Para pasar una app al bloque nuevo:
  reemplazar todo entre `<!-- ===== Versión (estándar caja de apps)` y `<!-- ===== fin bloque Versión ===== -->`. Se pega antes de `</body>`,
  cambiando `__REPO__` y `__LOG_FN__` (nombre de la función de Changelog propia de la app, o vacío para
  usar el de GitHub); en el encabezado va `<button id="verBtn" class="vs-ver" type="button">v—</button>`.

- Si la app ya muestra su propio texto de versión, marcar ese elemento con `data-vs-open` (abre el diálogo sin
  cambiarle el texto). Dentro de Apps Script el aviso pide actualizar el script en lugar de recargar.
- CompareIt: después de cambiar `index.html` hay que regenerar `apps-script/App.gs` (esquema + copia del HTML en base64).

## Alta de un repo nuevo (checklist)

1. Claude agrega un renglón `nombre | descripción` a `repos-nuevos.txt` de este repo y lo sube a main con `[skip release]`
   (solo repos que el usuario pidió en ese chat). El flujo `crear-repo.yml` crea el repo público, con un README inicial para
   que exista `main`, y activa Pages (`main` / raíz). Usa el secreto `REPOS_TOKEN` (token fine-grained del usuario, vence:
   si el flujo dice "Token rechazado", hay que renovarlo). No borra ni cambia repos existentes; no agregarle esas órdenes.
   **Plan B, a mano:** `https://github.com/new?owner=luchorcompartidos&name=<repo>&visibility=public` y, después de la primera
   subida, Settings → Pages → "Deploy from a branch" → `main` / `(root)`.
2. Si la app de Claude en GitHub está con "Only select repositories", sumar el repo nuevo
   (GitHub → Settings → Applications → Claude → Configure); si no, GitHub rechaza la subida. Con "All repositories" este
   paso no hace falta. Primer caso real del flujo: luchorcompartidos/sinonimos (2026-12-25).
3. Claude clona el repo nuevo y sube la primera versión sobre ese README (`index.html` con
   `<meta name="app-version" content="v0.0.1">`, `release.yml` y `reemplazar-version.yml` de `plantilla/`, `CLAUDE.md`,
   `DESARROLLO.md`, `CHANGELOG.md` y `README.md`).
4. La primera Release toma el número escrito en el HTML (ej. v0.0.1); sin número, arranca en v0.1.0.
   Caso de referencia: luchorcompartidos/toque (v0.0.1).

**Repo pasado a una organización** (ej. TOQUE → `bandasapps/toque`, 2026-12): la app de Claude en GitHub tiene que estar
instalada también en esa organización (si no, Claude puede leer pero no subir); actualizar `REPO` del bloque de versión y
los links (README, DESARROLLO.md, mapa-apps.md). GitHub redirige el nombre viejo, pero conviene que el chat arranque con el
repo nuevo. **Ojo con la lista de Releases después del pase**: en TOQUE, el Release v0.1.7 (el primero creado ya en
bandasapps) quedó bien creado (`releases/tag/v0.1.7`, `releases/latest`, la portada dice "Releases 27 · v0.1.7 Latest"),
pero la lista `releases` (web y API) siguió mostrando 26, desde la v0.1.6. No era la página guardada: es el índice de GitHub.
Recrearlo con **Reemplazar versión** (se puede pasar un SHA en `rama` para dejarlo en el mismo commit) no lo arregló.
Si pasa: controlar `releases/tag/vX.Y.Z` y el contador de la portada; si están bien, no recrear más, esperar a la próxima
Release y, si sigue, avisar al soporte de GitHub. Claude no puede crear ni editar Releases por la API: solo por los flujos.

## Implementación de referencia

`index.html` de este repo (Mi Panel), bloque `Versión (estándar caja de apps)`,
y `.github/workflows/release.yml` (cálculo de versión y control del número en el HTML).
Para otra app: copiar el bloque, cambiar `REPO`, `RELS_KEY` y `APP_FILE`.
