[Setup]
AppId={{APP_ID}}
AppVersion={{APP_VERSION}}
AppName={{DISPLAY_NAME}}
AppPublisher={{PUBLISHER_NAME}}
AppPublisherURL={{PUBLISHER_URL}}
DefaultDirName={{INSTALL_DIR_NAME}}
DisableProgramGroupPage=yes
OutputDir=.
OutputBaseFilename={{OUTPUT_BASE_FILENAME}}
Compression=lzma
SolidCompression=yes
SetupIconFile={{SETUP_ICON_FILE}}
WizardStyle=modern
CloseApplications=yes
RestartApplications=no
; 每次安装都默认勾选桌面快捷方式，不沿用上次的选择
UsePreviousTasks=no
UninstallDisplayIcon={app}\\{{EXECUTABLE_NAME}}
PrivilegesRequired={{PRIVILEGES_REQUIRED}}
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible


[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"
Name: "chinesesimplified"; MessagesFile: "compiler:Languages\ChineseSimplified.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

[Files]
Source: "{{SOURCE_DIR}}\\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
; NOTE: Don't use "Flags: ignoreversion" on any shared system files

[Icons]
Name: "{autoprograms}\\{{DISPLAY_NAME}}"; Filename: "{app}\\{{EXECUTABLE_NAME}}"
Name: "{autodesktop}\\{{DISPLAY_NAME}}"; Filename: "{app}\\{{EXECUTABLE_NAME}}"; Tasks: desktopicon

[Registry]
Root: HKCU; Subkey: "Software\\Classes\\bilibili"; ValueType: string; ValueData: "URL:Bilibili Protocol"; Flags: uninsdeletekey
Root: HKCU; Subkey: "Software\\Classes\\bilibili"; ValueType: string; ValueName: "URL Protocol"; ValueData: ""
Root: HKCU; Subkey: "Software\\Classes\\bilibili\\DefaultIcon"; ValueType: string; ValueData: "{app}\\{{EXECUTABLE_NAME}},0"
Root: HKCU; Subkey: "Software\\Classes\\bilibili\\shell\\open\\command"; ValueType: string; ValueData: """{app}\\{{EXECUTABLE_NAME}}"" ""%1"""

[Code]
// 安装前校验架构：防止把 ARM64(WoA) 包装到 x64 / 32 位系统，
// 也防止 x64 包被装到不支持 AVX2 的老 CPU（x86-64-v3 内核会闪退）。
// ARM 包由 CI 在打包时把 OutputBaseFilename 设为含 aarch64 的名字来识别。
function IsProcessorFeaturePresent(ProcessorFeature: DWORD): BOOL;
  external 'IsProcessorFeaturePresent@kernel32.dll stdcall';

function IsKnownNoAvx2Cpu: Boolean;
var
  Cpu: String;
begin
  Result := False;
  if not RegQueryStringValue(HKEY_LOCAL_MACHINE,
    'HARDWARE\DESCRIPTION\System\CentralProcessor\0', 'ProcessorNameString', Cpu) then
    Exit;
  Cpu := UpperCase(Cpu);
  Result :=
    (Pos('CORE(TM)2', Cpu) > 0) or
    (Pos('PENTIUM', Cpu) > 0) or
    (Pos('CELERON', Cpu) > 0) or
    (Pos('ATOM', Cpu) > 0) or
    (Pos('I3 CPU', Cpu) > 0) or (Pos('I5 CPU', Cpu) > 0) or (Pos('I7 CPU', Cpu) > 0) or
    (Pos('I3-2', Cpu) > 0) or (Pos('I3-3', Cpu) > 0) or
    (Pos('I5-2', Cpu) > 0) or (Pos('I5-3', Cpu) > 0) or
    (Pos('I7-2', Cpu) > 0) or (Pos('I7-3', Cpu) > 0) or
    (Pos(' V2 ', Cpu) > 0) or
    (Pos('AMD FX', Cpu) > 0) or
    (Pos('PHENOM', Cpu) > 0) or
    (Pos('SEMPRON', Cpu) > 0) or
    (Pos('TURION', Cpu) > 0);
end;

function HasAvx2OrUnknown: Boolean;
var
  Ver: TWindowsVersion;
begin
  Result := True;
  try
    GetWindowsVersionEx(Ver);
    if (Ver.Major > 10) or ((Ver.Major = 10) and (Ver.Build >= 19041)) then
      Result := IsProcessorFeaturePresent(40)
    else
      Result := not IsKnownNoAvx2Cpu;
  except
    Result := True;
  end;
end;

function InitializeSetup: Boolean;
var
  Code: Integer;
  Msg: String;
begin
  if (Pos('aarch64', '{{OUTPUT_BASE_FILENAME}}') > 0) and (ProcessorArchitecture <> paARM64) then
  begin
    if ProcessorArchitecture = paX86 then
      Msg := '你下载的是 ARM64（WoA）专用安装包，当前系统为 32 位 Windows，无法安装。请下载 32 位（x86）版本。'
    else
      Msg := '你下载的是 ARM64（WoA）专用安装包，当前电脑为 x64 架构，无法安装。请下载 x64_AMD64 版本。';
  end
  else if ProcessorArchitecture = paX86 then
    Msg := '当前系统为 32 位 Windows，无法安装 64 位版本，请下载 32 位（x86）版本。'
  else if (Pos('aarch64', '{{OUTPUT_BASE_FILENAME}}') = 0) and (not HasAvx2OrUnknown) then
    Msg := '当前电脑 CPU 不支持 AVX2（x86-64-v3）指令集，无法运行此安装版。请下载 RAR 绿色版。';

  if Msg <> '' then
  begin
    if MsgBox(
      Msg + #13#10#13#10 +
      '下载地址：github.com/ucxn/Bili.Libre.Speed' + #13#10 +
      '或 Google 搜索【PiliPro】' + #13#10#13#10 +
      '是否立即用浏览器打开下载页？',
      mbError, MB_YESNO) = IDYES then
      ShellExec('open', 'https://github.com/ucxn/Bili.Libre.Speed/releases/latest', '', '', SW_SHOWNORMAL, ewNoWait, Code);
    Result := False;
    Exit;
  end;
  Result := True;
end;

// Restart Manager often fails to close the app (it keeps running in the
// tray), so end it and its WebView children before files are replaced.
procedure KillApp;
var
  Code: Integer;
begin
  Exec(ExpandConstant('{sys}\taskkill.exe'), '/F /T /IM "{{EXECUTABLE_NAME}}"', '', SW_HIDE, ewWaitUntilTerminated, Code);
end;

function PrepareToInstall(var NeedsRestart: Boolean): String;
begin
  KillApp;
  Result := '';
end;

function InitializeUninstall: Boolean;
begin
  KillApp;
  Result := True;
end;
