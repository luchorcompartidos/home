# DESARROLLO — [Nombre de la app]

> Se carga solo en cada chat (lo importa `CLAUDE.md`). Por eso: **corto**, idealmente menos de una página.
> Solo lo vigente: ficha, etapa, pendientes y decisiones que siguen en pie. Lo terminado y el historial van a `CHANGELOG.md` (no se lee salvo necesidad).
> Si hace falta detalle largo de un tema (pruebas paso a paso, datos técnicos), va a `DESARROLLO-TECNICO.md`, por secciones, y se busca solo la del tema que se va a tocar (ejemplos: repos notas, planillas y toque).
> Lecciones que sirven para otras apps: `plantilla/GUIA-TECNICA.md` del repo home, no acá.
> Apps con APK: si la fila "Dispositivos viejos" falta o dice "Sin definir", preguntarle al usuario una sola vez y anotar la respuesta.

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
| Dispositivos viejos (Android 5/6) | [Sí / No / Sin definir / No aplica (sin APK)] |
| Guías del repo home que aplican | [ESTANDAR-VERSIONES.md, secciones de GUIA-TECNICA.md que use la app, APK-DISPOSITIVOS-VIEJOS.md solo si arriba dice Sí] |

## 2. Etapa actual
**Etapa [X.Y] — [nombre corto]**
- Objetivo: [qué se busca lograr]
- En curso: [lo que quedó a medio hacer, si hay algo]

## 3. Pendientes (en orden: el primero es la próxima tarea)
1. [Paso concreto siguiente] — listo cuando: [criterio]
2. [Paso concreto]
- Dudas abiertas / bugs conocidos: [si hay]

## 4. Decisiones vigentes
- [AAAA-MM-DD] [Decisión] — [motivo en pocas palabras]

## 5. Datos técnicos de esta app
- Archivos principales: [index.html, app.js, …]
- Configuración / servicios: [IDs, hojas, proyectos (sin claves ni contraseñas)]
- Cómo se publica: [push a main → GitHub Pages / GitHub Actions compila APK / …]
- Cómo se prueba: [node, navegador, en el equipo…] (entorno de Claude: ver `GUIA-TECNICA.md` del repo home)
- Releases: según `ESTANDAR-VERSIONES.md` del repo home (`[major]` / `[minor]` / `[patch]` / `[skip release]` en el commit; cambios que no tocan la app van sin release)
