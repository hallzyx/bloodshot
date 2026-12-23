; Build with Inno Setup 7.1.1 x64. The version comes from the linked PE.
#define AppExe "..\dist\Bloodshot.exe"
#define AppVer GetStringFileInfo(AppExe, "ProductVersion")
#if AppVer == ""
  #error Missing ProductVersion. Build Bloodshot first.
#endif
#if GetStringFileInfo("..\dist\BloodshotCamera.dll", "ProductVersion") != AppVer
  #error Camera and desktop versions differ.
#endif

[Setup]
AppId=hallzyx.Bloodshot
AppName=Bloodshot
AppVersion={#AppVer}
AppVerName=Bloodshot {#AppVer}
AppPublisher=ARROZ TEK
AppPublisherURL=https://github.com/hallzyx/bloodshot
AppSupportURL=https://github.com/hallzyx/bloodshot/issues
AppUpdatesURL=https://github.com/hallzyx/bloodshot/releases
VersionInfoVersion={#AppVer}.0
VersionInfoProductName=Bloodshot
VersionInfoCompany=ARROZ TEK
VersionInfoDescription=Instalador de Bloodshot
SetupArchitecture=x64
ArchitecturesAllowed=x64os
MinVersion=10.0.19041
PrivilegesRequired=lowest
DefaultDirName={localappdata}\Programs\Bloodshot
DisableWelcomePage=no
DisableDirPage=yes
DisableProgramGroupPage=yes
DisableReadyPage=no
AllowNoIcons=no
UninstallDisplayIcon={app}\Bloodshot.exe
UninstallDisplayName=Bloodshot
SetupIconFile=bloodshot.ico
WizardStyle=modern dynamic
Compression=lzma2
SolidCompression=yes
CloseApplications=yes
RestartApplications=no
OutputDir=..\build
OutputBaseFilename=Bloodshot-Setup-{#AppVer}-x64

[Languages]
Name: "es"; MessagesFile: "compiler:Languages\Spanish.isl"

[Messages]
WelcomeLabel1=Instalar [name/ver] de ARROZ TEK
WelcomeLabel2=Bloodshot te permite dibujar con la mano sobre tu cámara. El vídeo se procesa en tu equipo.%n%nCierra Bloodshot y las aplicaciones de videollamada antes de continuar. El asistente instalará la aplicación solo para tu usuario.%n%nLa cámara empieza apagada. Para usarla en una reunión, pulsa «Registrar cámara virtual» en Bloodshot.

[Tasks]
Name: "desktopicon"; Description: "Crear un acceso directo en el escritorio"; GroupDescription: "Accesos directos"; Flags: unchecked

[Files]
Source: "{#AppExe}"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\dist\BloodshotCamera.dll"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\dist\onnxruntime.dll"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\dist\palm_detection_mediapipe.onnx"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\dist\handpose_estimation_mediapipe.onnx"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\dist\notices\*"; DestDir: "{app}\notices"; Flags: ignoreversion
Source: "..\dist\LICENSE"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\dist\README.md"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\dist\docs\studio.png"; DestDir: "{app}\docs"; Flags: ignoreversion
Source: "..\dist\docs\code-signing.md"; DestDir: "{app}\docs"; Flags: ignoreversion

[Icons]
Name: "{userprograms}\Bloodshot"; Filename: "{app}\Bloodshot.exe"; WorkingDir: "{app}"
Name: "{userdesktop}\Bloodshot"; Filename: "{app}\Bloodshot.exe"; WorkingDir: "{app}"; Tasks: desktopicon

[Run]
Filename: "{app}\Bloodshot.exe"; Description: "Abrir Bloodshot"; Flags: nowait postinstall skipifsilent

[Code]
const
  ClassPath = 'Software\Classes\CLSID\{A5B4D501-87BD-46B2-9F0F-1BDE9F0C1985}';
  CameraPath = 'Software\Classes\CLSID\{860BB310-5D01-11D0-BD3B-00A0C911CE86}\Instance\{A5B4D501-87BD-46B2-9F0F-1BDE9F0C1985}';

function IsProcessorFeaturePresent(Feature: Cardinal): Boolean;
  external 'IsProcessorFeaturePresent@kernel32.dll stdcall';

function InitializeSetup(): Boolean;
var
  ErrorCode: Integer;
begin
  Result := False;
  { PF_AVX2_INSTRUCTIONS_AVAILABLE on Windows 10 2004 and newer }
  if not IsProcessorFeaturePresent(40) then begin
    SuppressibleMsgBox('Esta versión de Bloodshot requiere un procesador x64 con AVX2.', mbError, MB_OK, IDOK);
    exit;
  end;
  if not FileExists(ExpandConstant('{sys}\mfplat.dll')) or
     not FileExists(ExpandConstant('{sys}\mfreadwrite.dll')) then begin
    SuppressibleMsgBox('Falta Media Foundation. En Windows N, instala el paquete de características multimedia y vuelve a abrir el instalador.', mbError, MB_OK, IDOK);
    exit;
  end;
  if not FileExists(ExpandConstant('{sys}\msvcp140.dll')) or
     not FileExists(ExpandConstant('{sys}\msvcp140_1.dll')) or
     not FileExists(ExpandConstant('{sys}\vcruntime140.dll')) or
     not FileExists(ExpandConstant('{sys}\vcruntime140_1.dll')) then begin
    if SuppressibleMsgBox('Bloodshot necesita Microsoft Visual C++ x64. Instálalo y vuelve a abrir este asistente.' + #13#10 + '¿Abrir la descarga oficial de Microsoft?', mbConfirmation, MB_YESNO, IDNO) = IDYES then
      ShellExec('open', 'https://aka.ms/vs/17/release/vc_redist.x64.exe', '', '', SW_SHOWNORMAL, ewNoWait, ErrorCode);
    exit;
  end;
  Result := True;
end;

function PrepareToInstall(var NeedsRestart: Boolean): String;
var
  Installed, Incoming: Int64;
begin
  Result := '';
  if not StrToVersion('{#AppVer}.0', Incoming) then begin
    Result := 'No se pudo leer la versión de Bloodshot.';
    exit;
  end;
  if GetPackedVersion(ExpandConstant('{app}\Bloodshot.exe'), Installed) and
     (ComparePackedVersion(Installed, Incoming) > 0) then
    Result := 'Ya tienes una versión más reciente de Bloodshot. Se conservará la versión instalada.';
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
var
  Path: String;
begin
  if CurUninstallStep = usUninstall then begin
    RegDeleteKeyIncludingSubkeys(HKCU64, 'Software\Bloodshot\Studio');
    if RegQueryStringValue(HKCU64, ClassPath + '\InprocServer32', '', Path) and
       (CompareText(Path, ExpandConstant('{app}\BloodshotCamera.dll')) = 0) then begin
      RegDeleteKeyIncludingSubkeys(HKCU64, CameraPath);
      RegDeleteKeyIncludingSubkeys(HKCU64, ClassPath);
    end;
  end;
end;
