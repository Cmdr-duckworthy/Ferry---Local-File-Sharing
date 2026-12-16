; Ferry's Windows installer (Inno Setup 6).
;   iscc /DAppVersion=0.6.2 packaging\ferry.iss
; Expects dist\ferry-windows-x64.exe and dist\ferry-windows-arm64.exe from
; scripts/build.sh and writes dist\FerrySetup.exe.
;
; It installs for the current user only (no administrator prompt), so the
; built-in updater can run the next installer quietly. Ferry itself adds the
; right-click "Share with Ferry" entry and "Open Ferry when I sign in", so the
; installer only removes them again when Ferry is uninstalled.

#ifndef AppVersion
  #define AppVersion "0.0.0"
#endif

[Setup]
; Never change AppId: it is how a new installer finds the old install.
AppId={{AC050E61-B493-48D0-A490-D963E47B305F}
AppName=Ferry
AppVersion={#AppVersion}
AppVerName=Ferry {#AppVersion}
AppPublisher=S1xinch
AppPublisherURL=https://github.com/S1xinch/Ferry---Local-File-Sharing
AppSupportURL=https://github.com/S1xinch/Ferry---Local-File-Sharing/issues
AppUpdatesURL=https://github.com/S1xinch/Ferry---Local-File-Sharing/releases
VersionInfoVersion={#AppVersion}
DefaultDirName={autopf}\Ferry
DefaultGroupName=Ferry
DisableProgramGroupPage=yes
UsePreviousAppDir=yes
PrivilegesRequired=lowest
OutputDir=..\dist
OutputBaseFilename=FerrySetup
SetupIconFile=icons\icon.ico
UninstallDisplayIcon={app}\Ferry.exe
UninstallDisplayName=Ferry
WizardStyle=modern
Compression=lzma2
SolidCompression=yes
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
CloseApplications=force
RestartApplications=no

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
; One installer for both kinds of PC: ARM laptops get the ARM build.
Source: "..\dist\ferry-windows-arm64.exe"; DestDir: "{app}"; DestName: "Ferry.exe"; Check: IsArm64; Flags: ignoreversion
Source: "..\dist\ferry-windows-x64.exe"; DestDir: "{app}"; DestName: "Ferry.exe"; Check: not IsArm64; Flags: ignoreversion

[Icons]
Name: "{autoprograms}\Ferry"; Filename: "{app}\Ferry.exe"
Name: "{autodesktop}\Ferry"; Filename: "{app}\Ferry.exe"; Tasks: desktopicon

[Registry]
; Written by Ferry, not by the installer: only cleaned up on uninstall.
Root: HKCU; Subkey: "Software\Classes\Directory\shell\Ferry"; Flags: dontcreatekey uninsdeletekey
Root: HKCU; Subkey: "Software\Microsoft\Windows\CurrentVersion\Run"; ValueName: "Ferry"; Flags: dontcreatekey uninsdeletevalue

[Run]
Filename: "{app}\Ferry.exe"; Description: "{cm:LaunchProgram,Ferry}"; Flags: nowait postinstall skipifsilent
; A quiet install is Ferry updating itself: open it again afterwards.
Filename: "{app}\Ferry.exe"; Flags: nowait; Check: WizardSilent

[UninstallDelete]
Type: files; Name: "{app}\Ferry.exe.old"
Type: files; Name: "{app}\Ferry.exe.new"

[UninstallRun]
; Ferry keeps running in the tray when its window is closed.
Filename: "{sys}\taskkill.exe"; Parameters: "/f /im Ferry.exe"; Flags: runhidden; RunOnceId: "StopFerry"
