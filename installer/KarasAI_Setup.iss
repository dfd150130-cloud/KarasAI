#define MyAppName "KarasAI"
#define MyAppVersion "1.0.0"
#define MyAppPublisher "KarasAI"
#define MyAppURL "https://github.com/dfd150130-cloud/KarasAI"
#define MyAppExeName "KarasAI.exe"

[Setup]
AppId={{B8177E27-2A66-4F9B-9B9D-6B94D0D610A1}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
AppPublisherURL={#MyAppURL}
AppSupportURL={#MyAppURL}
AppUpdatesURL={#MyAppURL}
DefaultDirName={localappdata}\Programs\KarasAI
DefaultGroupName={#MyAppName}
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
ArchitecturesAllowed=x64
ArchitecturesInstallIn64BitMode=x64
OutputDir=Output
OutputBaseFilename=KarasAI_Setup
SetupIconFile=KarasAI_icon.ico
WizardStyle=modern
UninstallDisplayIcon={app}\{#MyAppExeName}
Compression=lzma2
SolidCompression=yes
CloseApplications=yes
RestartIfNeededByRun=no
Uninstallable=yes
UninstallFilesDir={app}\uninstall

[Languages]
Name: "russian"; MessagesFile: "compiler:Languages\Russian.isl"

[Tasks]
Name: "desktopicon"; Description: "Создать ярлык на рабочем столе"; GroupDescription: "Дополнительные ярлыки:"; Flags: unchecked

[Files]
Source: "download_install.ps1"; Flags: dontcopy
Source: "KarasAI_icon.ico"; Flags: dontcopy

[Icons]
Name: "{autoprograms}\KarasAI"; Filename: "{app}\{#MyAppExeName}"; WorkingDir: "{app}"; IconFilename: "{app}\{#MyAppExeName}"
Name: "{autodesktop}\KarasAI"; Filename: "{app}\{#MyAppExeName}"; WorkingDir: "{app}"; IconFilename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "Запустить KarasAI"; WorkingDir: "{app}"; Flags: postinstall nowait skipifsilent

[UninstallDelete]
Type: filesandordirs; Name: "{app}"

[Code]
function PrepareToInstall(var NeedsRestart: Boolean): String;
var
  PowerShellPath, ScriptPath, Params: String;
  ResultCode: Integer;
begin
  Result := '';
  ExtractTemporaryFile('download_install.ps1');

  PowerShellPath := ExpandConstant('{sys}\WindowsPowerShell\v1.0\powershell.exe');
  ScriptPath := ExpandConstant('{tmp}\download_install.ps1');
  Params := '-NoProfile -NonInteractive -ExecutionPolicy Bypass -File "' +
    ScriptPath + '" -InstallDir "' + ExpandConstant('{app}') + '"';

  WizardForm.StatusLabel.Caption := 'Загружаю KarasAI из GitHub Releases. Это может занять несколько минут...';
  WizardForm.ProgressGauge.Style := npbstMarquee;

  if not Exec(PowerShellPath, Params, '', SW_HIDE, ewWaitUntilTerminated, ResultCode) then
  begin
    Result := 'Не удалось запустить PowerShell для загрузки KarasAI.';
    exit;
  end;

  if ResultCode <> 0 then
  begin
    Result := 'Не удалось скачать или распаковать KarasAI.' + #13#10 +
      'Проверь подключение к интернету и наличие опубликованного релиза ' +
      'с файлом KarasAI_Windows.zip на GitHub.';
  end;
end;
