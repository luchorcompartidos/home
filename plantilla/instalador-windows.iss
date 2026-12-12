; Instalador de Windows (estándar caja de apps) — Inno Setup 6.
; Copiar a windows-instalador/instalador.iss en el repo de la app y cambiar los cuatro #define.
; Se compila en GitHub Actions (trabajo de Windows, después de `flutter build windows --release`):
;   - run: choco install innosetup -y --no-progress     (si el runner no lo trae)
;     shell: pwsh
;   - run: iscc /DAppVersion=${{ env.VERSION }} windows-instalador\instalador.iss
;     shell: pwsh
; Resultado: dist\<APP>-setup.exe, que se sube al Release junto con <APP>-windows.zip (la carpeta portable).
;
; Por qué así:
;  - "Solo para este usuario" (PrivilegesRequired=lowest, carpeta en %LOCALAPPDATA%\Programs): no pide permiso de
;    administrador, ni al instalar ni al actualizar. Así la app se puede actualizar sola en silencio (/VERYSILENT).
;  - AppId fijo: cada setup nuevo reemplaza la instalación anterior (no instala otra copia).
;  - Deja unins000.exe en la carpeta: el actualizador lo usa para saber que la app se instaló con el setup.

#define AppNombre "__NOMBRE__"          ; ej. "Reproductor"
#define AppArchivo "__APP__"            ; nombre base de los archivos, ej. "reproductor"
#define AppExe "__EXE__"                ; .exe que genera Flutter, ej. "reproductor.exe"
#define AppGuid "__GUID__"              ; GUID propio por app, sin llaves, generado UNA sola vez (no cambiarlo nunca)
#ifndef AppVersion
  #define AppVersion "0.0.0"
#endif

[Setup]
AppId={{{#AppGuid}}
AppName={#AppNombre}
AppVersion={#AppVersion}
AppPublisher=luchorcompartidos
DefaultDirName={localappdata}\Programs\{#AppNombre}
DefaultGroupName={#AppNombre}
DisableProgramGroupPage=yes
DisableDirPage=yes
PrivilegesRequired=lowest
OutputDir=..\dist
OutputBaseFilename={#AppArchivo}-setup
Compression=lzma2
SolidCompression=yes
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
UninstallDisplayIcon={app}\{#AppExe}
CloseApplications=yes
WizardStyle=modern

[Languages]
Name: "es"; MessagesFile: "compiler:Languages\Spanish.isl"

[Tasks]
Name: "escritorio"; Description: "Crear acceso en el escritorio"; GroupDescription: "Accesos:"

[Files]
; La carpeta completa que deja Flutter (el .exe solo no arranca: necesita las .dll y data\)
Source: "..\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\{#AppNombre}"; Filename: "{app}\{#AppExe}"
Name: "{autodesktop}\{#AppNombre}"; Filename: "{app}\{#AppExe}"; Tasks: escritorio

[Run]
; Al terminar una instalación con asistente, ofrece abrir la app. En la actualización silenciosa
; no corre (la vuelve a abrir el actualizador).
Filename: "{app}\{#AppExe}"; Description: "Abrir {#AppNombre}"; Flags: nowait postinstall skipifsilent
