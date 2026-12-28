; Installateur Windows de Goriya SaaS (Inno Setup 6)
; Prérequis : flutter build windows --release
#define AppName "Goriya SaaS"
#define AppVersion "1.0.0"
#define AppExe "entreprise_desktop.exe"
#define BuildDir "..\build\windows\x64\runner\Release"
#ifndef CrtDir
  #define CrtDir "C:\Program Files (x86)\Microsoft Visual Studio\2022\BuildTools\VC\Redist\MSVC\14.44.35112\x64\Microsoft.VC143.CRT"
#endif

[Setup]
AppId={{7C1B9E52-4A3D-4F0B-9C61-2E8D5A7F3B14}
AppName={#AppName}
AppVersion={#AppVersion}
AppPublisher=Goriya
DefaultDirName={autopf}\{#AppName}
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir=..\..\dist
OutputBaseFilename=GoriyaSaaS-Setup-{#AppVersion}
SetupIconFile=..\windows\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\{#AppExe}
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
; Signature de l'installateur et du désinstallateur (voir build.ps1)
#ifdef Sign
SignTool=goriya
SignedUninstaller=yes
#endif

[Languages]
Name: "french"; MessagesFile: "compiler:Languages\French.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

[Files]
Source: "{#BuildDir}\*"; DestDir: "{app}"; Flags: recursesubdirs ignoreversion; Excludes: "*.pdb,*.lib,*.exp,*.WebView2"
; Runtime Visual C++ embarqué à côté de l'application
Source: "{#CrtDir}\msvcp140.dll"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#CrtDir}\vcruntime140.dll"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#CrtDir}\vcruntime140_1.dll"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{autoprograms}\{#AppName}"; Filename: "{app}\{#AppExe}"
Name: "{autodesktop}\{#AppName}"; Filename: "{app}\{#AppExe}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#AppExe}"; Description: "{cm:LaunchProgram,{#AppName}}"; Flags: nowait postinstall skipifsilent

[Code]
// L'application s'appuie sur Microsoft Edge WebView2 (présent d'office sur Windows 11)
function WebView2Installed: Boolean;
var
  Version: String;
  Key: String;
begin
  Key := 'Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}';
  Result :=
    (RegQueryStringValue(HKLM, 'SOFTWARE\WOW6432Node\' + Key, 'pv', Version) or
     RegQueryStringValue(HKCU, 'SOFTWARE\' + Key, 'pv', Version)) and
    (Version <> '') and (Version <> '0.0.0.0');
end;

function InitializeSetup: Boolean;
begin
  Result := True;
  if not WebView2Installed then
    SuppressibleMsgBox('Microsoft Edge WebView2 Runtime n''est pas installé sur ce PC.' + #13#10 +
      'Installez-le depuis https://developer.microsoft.com/microsoft-edge/webview2/ pour que Goriya SaaS puisse s''afficher.',
      mbInformation, MB_OK, IDOK);
end;
