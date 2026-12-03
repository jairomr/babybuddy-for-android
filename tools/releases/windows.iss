#ifndef AppVersion
  #define AppVersion "0.0.0"
#endif
[Setup]
AppId={{0868F751-3524-4728-BB43-1531C0B2F035}
AppName=Baby Buddy
AppVersion={#AppVersion}
DefaultDirName={localappdata}\Programs\Baby Buddy
DefaultGroupName=Baby Buddy
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir=..\..\dist
OutputBaseFilename=Baby-Buddy-{#AppVersion}-Windows-Setup
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
UninstallDisplayIcon={app}\babybuddy_mobile.exe
SetupIconFile=..\..\mobile\windows\runner\resources\app_icon.ico
[Files]
Source: "..\..\mobile\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
[Icons]
Name: "{group}\Baby Buddy"; Filename: "{app}\babybuddy_mobile.exe"
[Run]
Filename: "{app}\babybuddy_mobile.exe"; Description: "Open Baby Buddy"; Flags: nowait postinstall skipifsilent
