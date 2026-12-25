# DESARROLLO — Mi Panel

> Se carga solo en cada chat (lo importa `CLAUDE.md`). Por eso: **corto**, idealmente menos de una página.
> Solo lo vigente: ficha, etapa, pendientes y decisiones que siguen en pie. Lo terminado y el historial van a `CHANGELOG.md` (no se lee salvo necesidad).
> Lecciones que sirven para otras apps: `plantilla/GUIA-TECNICA.md`, no acá.
> Este repo es además el **repo home**: guarda las guías y plantillas comunes (`ESTANDAR-VERSIONES.md`, `mapa-apps.md`, carpeta `plantilla/`).

---

## 1. Ficha rápida
| Campo | Valor |
|---|---|
| App | Mi Panel (portal de accesos a la caja de apps) |
| Repo | luchorcompartidos/home |
| URL publicada | https://luchorcompartidos.github.io/home/ |
| Tipo | Web HTML (un solo archivo, `index.html`) |
| Estado | En uso |
| Última versión (Release) | v0.3.3 — 2026-12-21 |
| Se conecta con | Google Sheets (pestañas «Accesos» —también fuente de «Versiones», columna opcional «Repo»— y «Configuracion» publicadas como CSV); Releases de GitHub de las otras apps (avisos APK y botón «Versiones») |
| Dispositivos viejos (Android 5/6) | No aplica (sin APK) |
| Guías del repo home que aplican | ESTANDAR-VERSIONES.md |

## 2. Etapa actual
**Etapa 5 de la actualización por plataforma (todas las apps) — Mi Panel hecho en v0.3.0**
- Objetivo: con la app abierta, avisar cuando sale una Release; al abrirla después, que cargue sola la última.
- En curso: falta la prueba del usuario.

## 3. Pendientes (en orden: el primero es la próxima tarea)
1. Prueba del usuario (v0.3.3): agregar la columna «Repo» a «Accesos» (puede quedar vacía), completar las tarjetas que aparezcan en «Tarjetas sin repo identificado» (o «-» si no son apps) y cargar como filas (Activo = NO si no deben verse en el panel) las apps marcadas «Falta en la planilla».
2. Cuando ya no quede ninguna «Falta en la planilla»: borrar la lista de transición `VERSIONES_APPS` de `index.html`.
3. Prueba del usuario (v0.3.2 y v0.3.1): crear la clave de GitHub y pegarla en «Versiones» (en cada equipo); botón «Versiones» → tabla con la última Release de cada app; «Exportar .xlsx» actualiza antes y baja `Versiones_apps_AAAAMMDD_hh-mm_DddDDdeMmm.xlsx`, que abre en Excel, Google Sheets y Planillas.
4. Prueba del usuario (v0.3.0): con Mi Panel abierto, al salir una Release nueva aparece el aviso (al volver a la pestaña o a los 30 min); al abrirlo después carga solo la última (una vez por versión, si no se tocó nada en los primeros 8 s).
- Resto de la etapa 5 (otras apps): ver la tabla de `ESTANDAR-VERSIONES.md`.

## 4. Decisiones vigentes
- 2026-12-12 Mi Panel mantiene su aviso propio (`loadRels`, con botón «Ocultar» y el diálogo `#dlg` que usa el resto del portal) en lugar de pegar `plantilla/version-bloque.html`, pero con las mismas reglas: recarga sola al abrir (8 s, sin tocar, una vez por versión), texto de web instalada y consulta cada 30 min.

- 2026-12-21 Versiones de las apps (v0.3.1). Al abrir usa lo guardado y consulta GitHub si tiene más de 10 min; «Exportar .xlsx» siempre vuelve a consultar todo antes de generar el archivo (SheetJS desde jsDelivr, carga al exportar). Nombre: sufijo `_AAAAMMDD_hh-mm_DddDDdeMmm` sin tildes (ej. `_20261221_12-46_Lun21deDic`), con la hora local de los datos. Si alguna app no responde (límite de 60 consultas/hora de GitHub sin cuenta), se marca ⚠ y se pide confirmar antes de exportar.
- 2026-12-21 (v0.3.2) Clave de GitHub opcional (`mipanel_gh_token` en localStorage, la pega el usuario en «Versiones»): todas las consultas a GitHub de Mi Panel la usan (5.000/h); si es inválida se reintenta sin clave y se avisa. Sin dato muestra «sin dato» (no «sin versiones») y el motivo (límite y hora en que se libera).
- 2026-12-21 (v0.3.3) Fuente única de «Versiones» = pestaña «Accesos» (todas las filas; «Activo» solo decide si se ve en el panel). Repo: columna opcional «Repo» (usuario/repo; «-» = no es app) o deducido de la URL (`github-apk:`, `usuario.github.io/repo`, `github.com/usuario/repo`); Google Docs/Sheets/Drive/Forms se saltean solos. Lo no identificado va al recuadro «Tarjetas sin repo identificado». `VERSIONES_APPS` queda solo como transición («Falta en la planilla»). Exportar relee la planilla antes.
- 2026-12-25 Repos nuevos: los crea el flujo `crear-repo.yml` a pedido de Claude (renglón en `repos-nuevos.txt`), sin aprobación en cada creación y con token de administración, por decisión del usuario. El flujo solo crea y activa Pages; no se usa el token para otra cosa. Pasos en `ESTANDAR-VERSIONES.md`, «Alta de un repo nuevo».

## 5. Datos técnicos de esta app
- Archivos principales: `index.html` (la app; `index2.html` es otra variante sin número de versión).
- Configuración / servicios: `CONFIG.ACCESOS_CSV_URL` y `CONFIG.CONFIG_CSV_URL` en `index.html` (planilla publicada como CSV). La planilla se adjunta como .xlsx a cada Release (`release.yml`, `PLANILLA_URL`).
- Cómo se publica: push a `main` → GitHub Pages («Deploy from a branch»).
- Cómo se prueba: Chrome sin pantalla con Playwright, simulando la API de Releases (entorno de Claude: ver `GUIA-TECNICA.md`).
- Releases: según `ESTANDAR-VERSIONES.md` (`[major]` / `[minor]` / `[patch]` / `[skip release]` en el commit; cambios que no tocan la app van sin release).
