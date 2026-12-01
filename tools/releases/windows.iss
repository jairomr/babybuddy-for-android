#ifndef AppVersion
  #define AppVersion "0.0.0"
#endif
[Setup]
AppId={{0868F751-3524-4728-BB43-1531C0B2F035}
AppName=Maria Morgana
AppVersion={#AppVersion}
DefaultDirName={localappdata}\Programs\Maria Morgana
DefaultGroupName=Maria Morgana
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir=..\..\dist
OutputBaseFilename=Maria-Morgana-{#AppVersion}-Windows-Setup
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
UninstallDisplayIcon={app}\babybuddy_mobile.exe
SetupIconFile=..\..\mobile\windows\runner\resources\app_icon.ico
[Files]
Source: "..\..\mobile\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
[Icons]
Name: "{group}\Maria Morgana"; Filename: "{app}\babybuddy_mobile.exe"
[Run]
Filename: "{app}\babybuddy_mobile.exe"; Description: "Open Maria Morgana"; Flags: nowait postinstall skipifsilent
