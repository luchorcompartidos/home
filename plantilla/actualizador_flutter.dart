// Actualizador (estándar caja de apps) — referencia para apps Flutter: Windows (.exe), Android (APK) y web.
// Copiar a lib/actualizador.dart y cambiar REPO y APP. Estado: plantilla de referencia, se prueba en la
// primera app que la use (Reproductor o multigdrive) y se corrige acá lo que salga.
//
// Dependencias (pubspec.yaml): http, url_launcher, package_info_plus, path_provider.
//
// Qué hace:
//  - Consulta las Releases de GitHub al abrir, al volver a la app (resumed) y cada 30 min
//    (mínimo 10 min entre consultas: la API sin cuenta deja 60 por hora por IP).
//    Si la API no responde, lee el número de la redirección de github.com/<repo>/releases/latest.
//  - Si hay una versión más alta que la instalada, avisa (onNueva) con la versión y el link del Release.
//  - actualizar():
//      Windows: se actualiza igual que como se instaló (el Release trae los dos: "<APP>-setup.exe" y "<APP>-windows.zip").
//               - Instalada con el setup (en su carpeta está unins000.exe): baja el setup nuevo y lo corre en silencio
//                 (sin asistente ni permiso de administrador si el setup es "solo para este usuario"), y vuelve a abrir la app.
//               - Portable: baja el .zip, espera a que la app se cierre, reemplaza los archivos y la vuelve a abrir.
//               En los dos casos deja un script de PowerShell que hace el trabajo y cierra la app.
//               Setup: plantilla/instalador-windows.iss (Inno Setup).
//      Android: abre el link fijo releases/latest/download/<APP>.apk (el navegador lo baja; Android pide confirmar).
//               Para bajar e instalar dentro de la app, ver «APK nativo (Kotlin)» en ESTANDAR-VERSIONES.md.
//      Web:     recarga la página con ?v=<hora> (evita la copia vieja de la caché).
//    Si algo falla, abre la página del Release para bajarlo a mano.
//
// Uso (por ejemplo en el State de la pantalla principal):
//   final act = Actualizador(onNueva: (n) => setState(() => nueva = n));
//   @override void initState() { super.initState(); act.iniciar(); }
//   @override void dispose() { act.detener(); super.dispose(); }
//   // y en la interfaz, si nueva != null: banda "Hay una versión nueva (${nueva!.tag})" + botón "Actualizar" → act.actualizar(nueva!)

import 'dart:async';
import 'dart:convert';
import 'dart:io' show File, Platform, Process, ProcessStartMode, exit, pid;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

const String REPO = '__REPO__'; // usuario/repo, ej. luchorcompartidos/reproductor
const String APP = '__APP__';   // nombre base de los archivos del Release, ej. reproductor

class VersionNueva {
  final String tag;              // vX.Y.Z
  final String paginaRelease;    // https://github.com/<repo>/releases/tag/vX.Y.Z
  final Map<String, String> assets; // nombre → URL de descarga
  VersionNueva(this.tag, this.paginaRelease, this.assets);
}

List<int> _semv(String t) {
  final p = t.replaceFirst(RegExp(r'^v'), '').split(RegExp(r'[.+-]'));
  return List.generate(3, (i) => i < p.length ? (int.tryParse(p[i]) ?? 0) : 0);
}

/// > 0 si a es más nueva que b
int compararVersiones(String a, String b) {
  final x = _semv(a), y = _semv(b);
  for (var i = 0; i < 3; i++) {
    if (x[i] != y[i]) return x[i] - y[i];
  }
  return 0;
}

class Actualizador {
  final void Function(VersionNueva nueva) onNueva;
  Timer? _timer;
  AppLifecycleListener? _ciclo;
  DateTime _ultima = DateTime.fromMillisecondsSinceEpoch(0);
  String? _avisada;
  String instalada = '';

  Actualizador({required this.onNueva});

  Future<void> iniciar() async {
    instalada = 'v${(await PackageInfo.fromPlatform()).version}';
    await consultar(forzar: true);
    _timer = Timer.periodic(const Duration(minutes: 30), (_) => consultar());
    _ciclo = AppLifecycleListener(onResume: () => consultar());
  }

  void detener() {
    _timer?.cancel();
    _ciclo?.dispose();
  }

  Future<VersionNueva?> consultar({bool forzar = false}) async {
    if (!forzar && DateTime.now().difference(_ultima) < const Duration(minutes: 10)) return null;
    _ultima = DateTime.now();
    VersionNueva? v;
    try {
      final r = await http.get(Uri.parse('https://api.github.com/repos/$REPO/releases/latest'),
          headers: {'Accept': 'application/vnd.github+json'}).timeout(const Duration(seconds: 15));
      if (r.statusCode == 200) {
        final j = jsonDecode(r.body) as Map<String, dynamic>;
        final assets = <String, String>{
          for (final a in (j['assets'] as List? ?? const []))
            (a['name'] as String): (a['browser_download_url'] as String)
        };
        v = VersionNueva(j['tag_name'] as String, j['html_url'] as String, assets);
      }
    } catch (_) {}
    if (v == null && !kIsWeb) {
      // Plan B (no en web: el navegador no deja leer la redirección): Location termina en /tag/vX.Y.Z
      try {
        final req = http.Request('GET', Uri.parse('https://github.com/$REPO/releases/latest'))..followRedirects = false;
        final res = await http.Client().send(req).timeout(const Duration(seconds: 15));
        final loc = res.headers['location'] ?? '';
        final m = RegExp(r'/tag/(v[\d.]+)$').firstMatch(loc);
        if (m != null) v = VersionNueva(m.group(1)!, loc, const {});
      } catch (_) {}
    }
    if (v != null && instalada.isNotEmpty && compararVersiones(v.tag, instalada) > 0) {
      if (_avisada != v.tag || forzar) {
        _avisada = v.tag;
        onNueva(v);
      }
      return v;
    }
    return null;
  }

  Future<void> _abrir(String url, {bool mismaVentana = false}) =>
      launchUrl(Uri.parse(url),
          mode: mismaVentana ? LaunchMode.platformDefault : LaunchMode.externalApplication,
          webOnlyWindowName: mismaVentana ? '_self' : null);

  Future<void> actualizar(VersionNueva v) async {
    try {
      if (kIsWeb) {
        final u = Uri.base.replace(queryParameters: {...Uri.base.queryParameters, 'v': '${DateTime.now().millisecondsSinceEpoch}'});
        await _abrir(u.toString(), mismaVentana: true);
        return;
      }
      if (Platform.isAndroid) {
        await _abrir('https://github.com/$REPO/releases/latest/download/$APP.apk');
        return;
      }
      if (Platform.isWindows) {
        final setup = v.assets['$APP-setup.exe'];
        final zip = v.assets['$APP-windows.zip'];
        final tmp = (await getTemporaryDirectory()).path;
        final exe = Platform.resolvedExecutable;
        final carpeta = File(exe).parent.path;
        // Se actualiza igual que como se instaló: si en la carpeta está el desinstalador de Inno Setup,
        // la instaló el setup → setup nuevo (silencioso). Si no, es la portable → .zip.
        final instaladaConSetup = File('$carpeta\\unins000.exe').existsSync();
        String? script;
        if (setup != null && (instaladaConSetup || zip == null)) {
          final f = File('$tmp\\$APP-setup.exe');
          await f.writeAsBytes((await http.get(Uri.parse(setup))).bodyBytes);
          // Instalada con setup: sin ventanas (/VERYSILENT) y se vuelve a abrir sola.
          // Portable sin .zip en el Release: setup normal (con asistente), para que el usuario elija.
          final args = instaladaConSetup
              ? "'/VERYSILENT','/SUPPRESSMSGBOXES','/NORESTART','/SP-'"
              : "'/SP-'";
          script = """
try { Wait-Process -Id $pid -Timeout 60 -ErrorAction SilentlyContinue } catch {}
\$p = Start-Process -FilePath "${f.path}" -ArgumentList $args -Wait -PassThru
if (\$p.ExitCode -eq 0) { Start-Process -FilePath "$exe" }
""";
        } else if (zip != null) {
          final f = File('$tmp\\$APP-windows.zip');
          await f.writeAsBytes((await http.get(Uri.parse(zip))).bodyBytes);
          // Espera a que esta app se cierre, descomprime encima de la carpeta y la vuelve a abrir.
          // Si el zip trae una carpeta raíz, se copia su contenido.
          script = """
\$ErrorActionPreference = "Stop"
try { Wait-Process -Id $pid -Timeout 60 -ErrorAction SilentlyContinue } catch {}
\$dst = "$carpeta"
\$tmp = Join-Path \$env:TEMP "$APP-nueva"
if (Test-Path \$tmp) { Remove-Item \$tmp -Recurse -Force }
Expand-Archive -Path "${f.path}" -DestinationPath \$tmp -Force
\$src = \$tmp
\$hijos = Get-ChildItem \$tmp
if (\$hijos.Count -eq 1 -and \$hijos[0].PSIsContainer) { \$src = \$hijos[0].FullName }
Copy-Item -Path (Join-Path \$src "*") -Destination \$dst -Recurse -Force
Start-Process -FilePath "$exe"
""";
        }
        if (script != null) {
          final ps1 = File('$tmp\\$APP-actualizar.ps1');
          await ps1.writeAsString(script);
          await Process.start('powershell',
              ['-NoProfile', '-ExecutionPolicy', 'Bypass', '-WindowStyle', 'Hidden', '-File', ps1.path],
              mode: ProcessStartMode.detached);
          exit(0);
        }
      }
      await _abrir(v.paginaRelease);
    } catch (_) {
      await _abrir(v.paginaRelease); // si algo falla: la página del Release para bajarlo a mano
    }
  }
}
