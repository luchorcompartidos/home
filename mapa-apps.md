# Mapa de mi caja de apps

```mermaid
flowchart LR
    subgraph CAJA["Caja de apps"]
        direction TB
        CV["CVAPP<br/><small>En uso</small>"]
        CIF["Cifrados PRO<br/><small>En uso</small>"]
        REC["Recordatorios (Android APK)<br/><small>En uso</small>"]
        ABM["ABM Registros<br/>Instalable como app (PWA)<br/><small>Prototipo</small>"]
        PANEL["Mi Panel<br/>Portal de apps y accesos<br/><small>Prototipo</small>"]
        SOFTRL["Softr.io Apps Launcher<br/><small>Idea</small>"]
        SUPER["Super (Góndola)<br/>Comparador de precios<br/><small>Prototipo</small>"]
        JOB["Job Post ATS Analizer<br/>Avisos, CV y postulaciones<br/><small>Prototipo</small>"]
        RND["Random<br/>Selecciones aleatorias con reglas y pesos<br/><small>Prototipo</small>"]
        FOTOS["FotosCompare<br/>Google Fotos vs. dispositivo: respaldos y duplicados<br/><small>Prototipo</small>"]
        DISK["DiskCompare (Android APK)<br/>Uso del almacenamiento, duplicados y comparación con la PC<br/><small>Prototipo</small>"]
        ANOTE["ANote... (Web + APK)<br/>Notas sincronizadas y compartidas<br/><small>En uso</small>"]
        TOQUE["TOQUE (BandaBuscaBanda)<br/>Bandas que buscan bandas: fechas, matches y reputación de locales<br/>Instalable como app (PWA)<br/><small>Prototipo</small>"]
        LST["LISTAS<br/>Listas con tarjetas (setlists, compras, ideas), compartidas<br/>Catálogos y link público por nombre<br/>Instalable como app (PWA)<br/><small>Prototipo</small>"]
        MUS["Museeker<br/>Descubrir artistas encadenando criterios<br/>% de coincidencia, Red de músicos y escuchar en Spotify/YouTube<br/>Instalable como app (PWA)<br/><small>Prototipo</small>"]
        CINE["Cinemateca<br/>Buscador de películas y series con filtros<br/><small>Prototipo</small>"]
        FONO["Fonoteca<br/>Links de música de varias plataformas, reunidos por artista<br/>Listas mixtas, reproducción encadenada y archivos sin conexión<br/>Instalable como app (PWA)<br/><small>Prototipo</small>"]
        PANT["Tiempo de Pantalla (Android APK)<br/>Botón y widget que rotan el tiempo de espera de la pantalla<br/><small>Prototipo</small>"]
        PLAN["Planillas (Web + APK + Windows)<br/>Hojas tipo Excel con vistas Reporte y Ficha<br/>Importa/exporta .xlsx y .csv; copiar/pegar con Excel<br/>Cuenta con Google o correo (la de ANote...), nube y compartir (invitación y link)<br/>Cambios de varios dispositivos fusionados por celda<br/>Alineación, inmovilizar filas/columnas y zoom<br/>Fórmulas en castellano (también BUSCARV, SUMAR.SI, fechas; tocando celdas) y formato de celda<br/>Rellenar arrastrando (series) y mover con referencias<br/>Bordes, fuente y tamaño; tipos de campo en la Ficha (número, fecha, Sí/No, lista)<br/>Varias hojas por archivo (opcional), con fórmulas entre hojas<br/>Planillas grandes: dibuja solo lo que se ve<br/>Deshacer / Rehacer general (también de las hojas)<br/>Hojas de Google en vivo (prueba): leer y escribir celda por celda<br/>En Windows: app instalable (PWA) con atajos de teclado<br/><small>Prototipo</small>"]
    end

    subgraph EXT["Servicios externos"]
        direction TB
        GS[("Google Sheets")]
        SOFTR(["Softr.io"])
        GAS(["Google Apps Script"])
        IA(["IA: Gemini / Claude"])
        GF(["Google Fotos (Takeout y Picker API)"])
        WIN(["PC con Windows (carpeta compartida SMB)"])
        FB[("Firebase notas-pro-2026")]
        FBT[("Firebase toque-e3b8d")]
        MUSAPI(["MusicBrainz, ListenBrainz, Wikidata y Deezer (APIs públicas, sin clave)"])
        GD[("Google Drive del usuario (carpeta oculta)")]
        PLATMUS(["YouTube, SoundCloud, Bandcamp y Spotify (reproductores oficiales y links)"])
    end

    ABM --> GS
    PANEL --> GS
    SUPER --> GS
    SOFTRL --> SOFTR
    JOB -. opcional .-> GAS
    GAS --> IA
    CV -. JSON .-> JOB
    CV -. opcional .-> GD
    FOTOS --> GF
    DISK -. WiFi .-> WIN
    ANOTE --> FB
    PLAN -. mismas cuentas .-> FB
    TOQUE --> FBT
    LST --> FB
    MUS --> MUSAPI
    CINE --> GS
    FONO --> PLATMUS
    FONO --> MUSAPI
    FONO --> FB
    FONO -. opcional .-> GAS

    classDef enuso fill:#c8e6c9,stroke:#2e7d32,color:#1b1b1b
    classDef prototipo fill:#fff3b0,stroke:#b38f00,color:#1b1b1b
    classDef idea fill:#eeeeee,stroke:#757575,color:#1b1b1b
    classDef servicio fill:#cfe3ff,stroke:#1e5aa8,color:#1b1b1b

    class CV,CIF,REC,ANOTE enuso
    class ABM,PANEL,SUPER,JOB,RND,FOTOS,DISK,TOQUE,LST,MUS,CINE,FONO,PANT prototipo
    class SOFTRL,PLAN idea
    class GS,SOFTR,GAS,IA,GF,WIN,FB,FBT,MUSAPI,GD,PLATMUS servicio
```

**Referencias:** verde = En uso · amarillo = Prototipo · gris = Idea · azul = servicio externo

| App | Estado | Se conecta con | Repo |
|---|---|---|---|
| CVAPP | En uso (v0.24.5) | Google Drive del usuario, opcional (carpeta oculta `drive.appdata`, con el proyecto de Google Cloud de multigdrive): versiones y datos personales en todos los equipos desde la v0.24.5; PDF con el texto en orden de lectura (ATS, copiar y pegar) desde la v0.23.0; «Guardar CV → PDF» con la fuente real del CV, título = nombre del archivo e «Importar PDF» (Completa / Sólo Texto) desde la v0.23.1; «Guardar CV» baja además un .zip (archivo + Datos + Configuración en .json) desde la v0.23.2; formato ATS con fechas enteras y Word con las mismas hojas que el PDF y la fuente incrustada desde la v0.24.1, y con titular sin barras verticales y un dato de contacto por renglón desde la v0.24.2; en 2 columnas, la barra lateral larga sigue en la hoja siguiente desde la v0.24.3; «Mis versiones» (hasta 10 CV en el navegador, sin datos personales, con comparar y copiar) y «Mis datos personales» en un archivo del usuario desde la v0.24.4 | [lucho](https://github.com/luchorcompartidos/lucho) (publicada en [lucho/CVAPP](https://luchorcompartidos.github.io/lucho/CVAPP)) |
| Cifrados PRO | En uso | — | [cifrado](https://github.com/luchorcompartidos/cifrado) |
| Recordatorios (Android APK) | En uso | — | [recordatorios](https://github.com/luchorcompartidos/recordatorios) |
| ABM Registros | Prototipo (v0.5.4) | Google Sheets; PWA instalable (manifest, íconos, service worker con copia para abrir sin conexión, ⚙️ → Instalar la app) desde la v0.5.4 | [abm](https://github.com/luchorcompartidos/abm) |
| Mi Panel (Portal de apps y accesos) | Prototipo | Google Sheets | [home](https://github.com/luchorcompartidos/home) |
| Softr.io Apps Launcher | Idea | Softr.io | [softrapps](https://github.com/luchorcompartidos/softrapps) |
| Super (Góndola) | Prototipo | Google Sheets | [super](https://github.com/luchorcompartidos/super) |
| Job Post ATS Analizer | Prototipo | IA opcional (Gemini o Claude, vía Apps Script); importa el JSON de CVAPP | [jobpost](https://github.com/luchorcompartidos/jobpost) |
| Random | Prototipo | — | [random](https://github.com/luchorcompartidos/random) |
| FotosCompare | Prototipo | Google Fotos (Takeout y Picker API, con el proyecto de Google Cloud de multigdrive) | [fotoscompare](https://github.com/luchorcompartidos/fotoscompare) |
| DiskCompare (Android APK) | Prototipo | Carpeta compartida de Windows por WiFi (SMB, solo lectura) | [diskcompare](https://github.com/luchorcompartidos/diskcompare) |
| ANote... (Web + Android APK) | En uso | Firebase (proyecto notas-pro-2026) | [notas](https://github.com/luchorcompartidos/notas) |
| TOQUE (BandaBuscaBanda) | Prototipo (v0.5.2) | Firebase (proyecto propio toque-e3b8d): ingreso con Google y con email (con confirmación del correo) y alta de la banda en Firestore desde la v0.0.3; títulos de los links de música por oEmbed (YouTube/Spotify) desde la v0.0.4; lista nueva de Equipo desde la v0.0.5; Buscar y Músicos con bandas reales (equipo protegido por zona) desde la v0.0.6; Me interesa y Matches reales desde la v0.0.7; Fechas y postulaciones reales (lugar dentro de la fecha) desde la v0.0.8; locales y reseñas reales (edición con copias y Restaurar para administradores) desde la v0.0.9; fechas vinculadas a un local de la lista (y pasaje de las viejas) desde la v0.0.10; importación de bandas por CSV con links para reclamarlas, invitaciones, Política de privacidad y Borrar mi cuenta desde la v0.0.11; Administración en la app (reseñas reportadas, ocultar locales, sumar/quitar administradores, editar bandas precargadas) y Reportar reseñas desde la v0.0.12; Configuraciones (tickets y lista de Equipo) y aviso de reglas de Firebase desactualizadas desde la v0.0.13; zonas nuevas (CABA, Buenos Aires, La Plata, Rosario, Funes) y 1er filtro "Busco en" por zona (selección múltiple, recordada por cuenta, vínculo en la cabecera) desde la v0.0.14; lista de Equipo con textos más largos y Ocultar banda / Ocultarme para administradores desde la v0.0.15; zonas administrables con alcance de localidades y aviso configurable a la banda oculta desde la v0.0.16; botón Atrás de Android que vuelve a la pantalla anterior desde la v0.0.17; editar una fecha (con marca "Cambió" para las bandas anotadas) y Locales en Administración desde la v0.0.18; géneros que busca cada banda en sus fechas (por defecto en Mi banda, editables en cada fecha) desde la v0.0.19; Mis fechas (número en Fechas y caja con los compromisos vigentes), Calendario con colores por estado y Cancelar la fecha desde la v0.1.0; Fotos de la banda (hasta 4, achicadas en el navegador y guardadas en Firestore, sin Storage) y foto Principal para publicaciones desde la v0.1.1; Crear publicación para Instagram (5 formatos, 3 diseños con la marca, fotos Principal o del dispositivo, Compartir / Descargar / Copiar texto) desde la v0.1.2; puntuación según el tipo de local con ranking por tipo, Quitar publicación bloqueada con bandas confirmadas y sub-zonas (barrios) de la banda desde la v0.1.3; Así nos ven (vista previa de la ficha como la ven las demás) desde la v0.1.4; PWA instalable (manifest, íconos, service worker con copia para abrir sin conexión, Instalar la app y atajos) desde la v0.1.5; backline del lugar (equipo que ofrece cada local) desde la v0.1.6; barrio y dirección del local (con link al mapa) y tipos de local administrables desde la v0.1.7; reglas de Firestore publicadas solas con GitHub Actions desde la v0.1.9; "Busco en" / "Viendo" (TODO para ver bandas de otras zonas con [zona]), nombre corto de zona y géneros Tributo / Covers desde la v0.1.11; BACKLINE/Técnica del local (Agregar equipos con lista nueva) con resguardo y Restaurar originales de la administración, y fechas de todas las zonas con TODO (solo para ver) desde la v0.2.0; ingreso Invitad@ sin registro (cuenta anónima, solo ver bandas sin equipo ni contactos privados, su música, fechas y locales) desde la v0.2.1; menú del ícono de TOQUE y Tu cuenta → Ajustes desde la v0.2.2; filtros de Buscar (Género, Zona, Más filtros) que filtran de verdad con Busco en / Viendo y cabecera centrada desde la v0.2.3; Última actualización del backline (local y Administración), foto Principal en Tu cuenta y Equipo reordenado desde la v0.2.4; catálogo único de equipos (Banda / Local) desde la v0.2.5; Reportes, Planillas (importar / exportar catálogos y locales) y Respaldos de la administración, y dirección validada con OpenStreetMap guardada en el local desde la v0.4.0; plantillas de texto (Compartir y posteo) editables por la administración desde la v0.4.1; link propio de cada fecha (abre TOQUE directo en la fecha, también después del ingreso) desde la v0.4.2; tags del posteo definibles en la plantilla y diccionario de variables con ejemplos desde la v0.4.3; Tributo a / Homenaje a al lado del nombre en las fechas, BIO de la banda y links directos a Fechas / Calendario (botón 🔗 Compartir) desde la v0.4.4; Nota de la fecha con saltos de renglón y contador, y géneros propios omitidos por fecha para cada banda de la grilla desde la v0.4.5; Radar (pantalla de inicio con las fechas cerca: Tu Barrio / Tu Localidad, por Hoy · Mañana · Esta semana · Semana que viene · Próximas semanas; Ajustes y Personalizar Radar), Localidad / Municipio de los locales (la completa OpenStreetMap), catálogo de Localidades / Municipios desde Georef y Completar Localidad en Planillas desde la v0.5.0; la demo sigue con datos de ejemplo en el navegador, sin nube Desde la v0.5.2, Partido y Localidad de la Prov. de Buenos Aires y Barrios de CABA se eligen de una nómina normalizada (Georef, `datos/localidades-pba.json`). | [toque](https://github.com/bandasapps/toque) (organización bandasapps; app en https://bandasapps.github.io/toque) |
| Planillas (nombre a definir; Web + APK + Windows) | Prototipo (v0.0.32) | Importa/exporta Excel (.xlsx) y CSV; Firebase (notas-pro-2026, mismas cuentas que ANote...: inicio con correo desde la v0.0.9, nube desde la v0.0.10, compartir por invitación desde la v0.0.11 y por link con pedido de acceso desde la v0.0.12; reglas en un bloque propio junto a las de ANote...); App Links desde la v0.0.13 (`assetlinks.json` en luchorcompartidos.github.io, junto al de ANote...); sincronización por celda con Yjs desde la v0.0.14 (como ANote...); alineación, inmovilizar filas/columnas (también en el .xlsx) y zoom desde la v0.0.15; Reporte con anchos de columna, «Ajustar texto», valor completo y encabezado de varias filas, y tipo de dato en la Ficha, desde la v0.0.16; «Inmovilizar la fila 1 y la columna A» juntas (también desde A1) desde la v0.0.17; fórmulas (motor propio, nombres en castellano, ida y vuelta con el .xlsx en inglés), formatos de número/fecha/moneda y panel «Formato de celda» desde la v0.0.18; Deshacer / Rehacer general (↶ ↷, Ctrl+Z / Ctrl+Y; solo lo propio) desde la v0.0.19; inicio con Google (web y APK, `@capacitor-firebase/authentication` como ANote...) desde la v0.0.20; Windows como PWA (instalar como app desde Edge/Chrome, atajos del ícono y de teclado, ventana ancha; sin `.exe`) desde la v0.0.21; más fórmulas (SUMAR.SI, CONTAR.SI, PROMEDIO.SI y .CONJUNTO, BUSCARV, BUSCARX, COINCIDIR, INDICE, HOY, AHORA, FECHA, DIA, MES, AÑO, CONCAT, UNIRCADENAS) desde la v0.0.22; tocar celdas para armar la fórmula, cuadradito para rellenar con series, Ctrl+D / Ctrl+R y cortar/pegar que corre las referencias desde la v0.0.23; bordes, fuente y tamaño de letra editables y tipo de cada campo en la Ficha (número, fecha con calendario, Sí/No, lista de opciones; al .xlsx como validación de datos) desde la v0.0.24; combinar celdas y ordenar filas desde la v0.0.25; Reporte con su propio Inmovilizar (aparte de la Grilla) y candado Movilizar / Volver a inmovilizar desde la v0.0.26; varias hojas por archivo, opcional (pestañas abajo, sincronizadas con Yjs) desde la v0.0.27; fórmulas que usan otra hoja (=Hoja2!A1), duplicar y mover hojas y .xlsx con todas las hojas (pregunta al importar) desde la v0.0.28; la Grilla dibuja solo las filas que se ven (planillas de miles de filas) desde la v0.0.29; también solo las columnas que se ven, y el Reporte solo las filas que se ven, desde la v0.0.30; Deshacer de las hojas (agregar, duplicar, renombrar, mover y borrar) desde la v0.0.31; hojas de Google en vivo, prueba chica (abrir una hoja de Google Sheets con el selector de Google y permiso `drive.file`, leer y escribir celda por celda con la API de Sheets, consulta cada 8 s; primera pestaña y valores) desde la v0.0.32 | [planillas](https://github.com/luchorcompartidos/planillas) |
| LISTAS | Prototipo (v0.0.2) | Firebase (notas-pro-2026, mismas cuentas que ANote...; reglas en un bloque propio al final de `firestore.rules` del repo notas); PWA instalable; catálogos y link público por nombre (…/listas/<nombre>, sin cuenta) | [listas](https://github.com/luchorcompartidos/listas) (app en https://luchorcompartidos.github.io/listas/) |
| Museeker | Prototipo (v0.0.7) | MusicBrainz, ListenBrainz, Wikidata y Deezer (APIs públicas, sin clave); Spotify y YouTube solo para escuchar; PWA instalable; criterios Artistas, Género, Idioma, Procedencia, Red de músicos y Texto libre, con selección múltiple de países/regiones e idiomas/familias, orden arrastrable y % de coincidencia desde la v0.0.7 | [museeker](https://github.com/luchorcompartidos/museeker) (app en https://luchorcompartidos.github.io/museeker/) |
| Cinemateca | Prototipo (v0.0.5) | TMDB (con Apps Script propio, que guarda la clave) y Google Sheets (planilla publicada como CSV, solo lectura); antes en el repo NuevaPagina | [cinemateca](https://github.com/luchorcompartidos/cinemateca) (app en https://luchorcompartidos.github.io/cinemateca/) |
| Fonoteca | Prototipo (v0.0.5) | YouTube, SoundCloud y Bandcamp (suenan en sus reproductores oficiales), Spotify y otros (se abren en su sitio); archivos de audio propios para escuchar sin conexión; Deezer, Apple Music, MusicBrainz y Wikidata (datos, sin clave); Firebase opcional (notas-pro-2026, mismas cuentas que ANote...; reglas en un bloque propio en el repo notas); ayudante opcional en Apps Script para buscar en YouTube y leer Bandcamp; PWA instalable que recibe links desde «Compartir» | [fonoteca](https://github.com/luchorcompartidos/fonoteca) (app en https://luchorcompartidos.github.io/fonoteca/) |
| Tiempo de Pantalla (Android APK) | Prototipo (primera versión, sin Release todavía) | — | [pantalla](https://github.com/luchorcompartidos/pantalla) |
