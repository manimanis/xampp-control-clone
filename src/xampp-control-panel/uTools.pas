unit uTools;

interface

uses GnuGettext, Classes, Graphics, Windows, SysUtils,
  {$IFDEF FPC}JwaTlHelp32, uFpcCompat,{$ELSE}TlHelp32, JCLSecurity, JCLFileUtils,{$ENDIF}
  ShellAPI, Forms, Dialogs, IniFiles, Character, StrUtils, StdCtrls;

const
  cRunningColor = $00E5FAD1; // Soft emerald badge (#D1FAE5)
  cPartialColor = $00C7F3FE; // Soft amber badge (#FEF3C7)
  cStoppedColor = $00F0E8E2; // Soft slate badge (#E2E8F0)
  cErrorColor   = $00E2E2FE; // Soft red badge (#FEE2E2)

  cModernBgColor   = $00F9F6F4; // Cool light background (#F4F6F9)
  cModernCardColor = $00FFFFFF; // Clean white surface (#FFFFFF)
  cModernTextDark  = $003B291E; // Deep slate text (#1E293B)
  cModernTextMuted = $008B7464; // Muted slate text (#64748B)
  cModernAccent    = $00227CF9; // XAMPP orange accent (#F97C22)

  cDarkBgColor     = $002A170F; // Deep slate background (#0F172A)
  cDarkCardColor   = $003B291E; // Slate card surface (#1E293B)
  cDarkTextLight   = $00F9F5F1; // Crisp light text (#F1F5F9)
  cDarkTextMuted   = $00B8A394; // Muted light slate (#94A3B8)
  cDarkRunning     = $00466E10; // Rich emerald (#106E46)
  cDarkPartial     = $000F4892; // Rich amber (#92480F)
  cDarkStopped     = $00554133; // Dark slate (#334155)
  cDarkError       = $00262699; // Rich red (#992626)

  cCompileDate = {$IFDEF FPC}{$I %DATE%}{$ELSE}'Dec 17th 2026'{$ENDIF};
  cr = #13#10;

type
  tLogType = (ltDefault, ltInfo, ltError, ltDebug, ltDebugDetails);
  TButtonIconKind = (bikPlay, bikStop, bikConfig, bikLogs, bikDatabase, bikExport, bikImport, bikClose, bikGlobe, bikArchive);

  TWinVersion = record
    WinPlatForm: Byte; // VER_PLATFORM_WIN32_NT, VER_PLATFORM_WIN32_WINDOWS
    WinVersion: string;
    Major: Cardinal;
    Minor: Cardinal;
  end;

  tConfig = class
    Edition: string;
    EditorApp: string;
    BrowserApp: string;
    ShowDebug: boolean;
    DebugLevel: integer;
    Language: string;
    TomcatVisible: boolean;
    FileZillaVisible: boolean;
    Minimized: boolean;
    DarkMode: boolean;

    ASApache: boolean;
    ASMySQL: boolean;
    ASFileZilla: boolean;
    ASMercury: boolean;
    ASTomcat: boolean;

    EnableChecks: record
      Runtimes: boolean;
      CheckDefaultPorts: boolean;
    end;

    ModuleNames: record
      Apache: string;
      MySQL: string;
      FileZilla: string;
      Mercury: string;
      Tomcat: string;
    end;

    EnableModules: record
      Apache: boolean;
      MySQL: boolean;
      FileZilla: boolean;
      Mercury: boolean;
      Tomcat: boolean;
    end;

    EnableServices: record
      Apache: boolean;
      MySQL: boolean;
      FileZilla: boolean;
      Tomcat: boolean;
    end;

    ServiceNames: record
      Apache: string;
      MySQL: string;
      FileZilla: string;
      Tomcat: string;
    end;

    BinaryNames: record
      Apache: string;
      MySQL: string;
      FileZilla: string;
      FileZillaAdmin: string;
      Mercury: string;
      Tomcat: string;
    end;

    LogSettings: record
      Font: string;
      FontSize: integer;
    end;

    WindowSettings: record
      Left: integer;
      Top: integer;
      Width: integer;
      Height: integer;
    end;

    ServicePorts: record
      Apache:         integer; // 80
      ApacheSSL:      integer; // 443
      MySQL:          integer; // 3306
      FileZilla:      integer; // 21
      FileZillaAdmin: integer; // 14147
      Mercury1:       integer; // 25
      Mercury2:       integer; // 79
      Mercury3:       integer; // 105
      Mercury4:       integer; // 106
      Mercury5:       integer; // 110
      Mercury6:       integer; // 143
      Mercury7:       integer; // 2224
      Tomcat:         integer; // 8005
      TomcatHTTP:     integer; // 8080
      TomcatAJP:      integer; // 8009
    end;

    UserLogs: record
      Apache: tStringList;
      MySQL: tStringList;
      FileZilla: tStringList;
      Mercury: tStringList;
      Tomcat: tStringList;
    end;

    UserConfig: record
      Apache: tStringList;
      MySQL: tStringList;
      FileZilla: tStringList;
      Mercury: tStringList;
      Tomcat: tStringList;
    end;

    constructor Create;
    destructor Destroy; override;
  end;

var
  WinVersion: TWinVersion;
  BaseDir: string;
  Config: tConfig;
  IniFileName: string;
  GlobalProgramversion: string;
  Closing: Boolean;
  appInfo: TJclFileVersionInfo;

procedure LoadSettings;
procedure SaveSettings;
procedure GetSubDirectories(const directory : string; list : TStrings);
function FindMatchText(Strings: TStrings; const SubStr: string): Integer;
function GetWinDir: string;
function IsWindowsAdmin: boolean;
function RunProcess(FileName: string; ShowCmd: DWORD; wait: boolean; ProcID: PCardinal = nil): Longword;
function ExecuteFile(FileName, Params, DefaultDir: string; ShowCmd: integer): THandle;
function ShellExecute_AndWait(Operation, FileName, Parameter, Directory: string; Show: Word; bWait: Boolean): Longint;
function RunAsAdmin(FileName, parameters: string; ShowCmd: integer): Cardinal;
function Cardinal2IP(C: Cardinal): string;
function GetSystemLangShort: string;
function SystemErrorMessage(WinErrorCode: Cardinal): string;
function TerminateProcessByID(ProcessID: Cardinal): Boolean;
function RemoveWhiteSpace(const s: string): string;
function RemoveDuplicatePorts(s: string): string;
function CompareStrings(List: TStringList; Index1, Index2: Integer): Integer;
procedure ApplyModernTheme(AForm: TForm);
function GetThemeBgColor: TColor;
function GetThemeCardColor: TColor;
function GetThemeTextColor: TColor;
function GetThemeMutedColor: TColor;
function GetThemeRunningColor: TColor;
function GetThemePartialColor: TColor;
function GetThemeStoppedColor: TColor;
function GetThemeErrorColor: TColor;
procedure ScaleGlyphHiDPI(ABitmap: Graphics.TBitmap);
procedure SetBitBtnIcon(ABtn: TObject; Kind: TButtonIconKind);
procedure ClearScrollBoxCheckBoxes(AScrollBox: TScrollBox);
function AddScrollBoxCheckBox(AScrollBox: TScrollBox; const ACaption: string): TCheckBox;
procedure SetAllScrollBoxCheckBoxes(AScrollBox: TScrollBox; AChecked: Boolean);
function CountScrollBoxCheckBoxes(AScrollBox: TScrollBox; CheckedOnly: Boolean = False): Integer;
procedure GetCheckedScrollBoxItems(AScrollBox: TScrollBox; AList: TStrings);
function RunCommandCapture(const CmdLine: string; out OutputStr: string; out ExitCode: DWORD; const InputFile: string = ''; CaptureStdErr: Boolean = True): Boolean;

implementation

uses uMain, ExtCtrls, ComCtrls, Controls, Buttons, CheckLst;

function SetWindowTheme(hwnd: HWND; pszSubAppName, pszSubIdList: PWideChar): HRESULT; stdcall; external 'uxtheme.dll';

var
  GDarkModeApplied: Boolean = False;

procedure EnableDarkModeForApp;
type
  TSetPreferredAppMode = function(appMode: Integer): Integer; stdcall;
var
  H: HMODULE;
  Fn: TSetPreferredAppMode;
begin
  H := GetModuleHandle('uxtheme.dll');
  if H = 0 then
    H := LoadLibrary('uxtheme.dll');
  if H <> 0 then
  begin
    @Fn := GetProcAddress(H, MakeIntResource(135)); // SetPreferredAppMode
    if Assigned(Fn) then
      Fn(1); // AllowDark
  end;
end;

procedure LoadSettings;
var
  mi: TMemIniFile;
begin
  mi := nil;
  try
    mi := TMemIniFile.Create(IniFileName);
    Config.Edition := mi.ReadString('Common', 'Edition', '');
    Config.EditorApp := mi.ReadString('Common', 'Editor', 'notepad.exe');
    Config.BrowserApp := mi.ReadString('Common', 'Browser', '');
    Config.ShowDebug := mi.ReadBool('Common', 'Debug', false);
    Config.DebugLevel := mi.ReadInteger('Common', 'Debuglevel', 0);
    Config.Language := mi.ReadString('Common', 'Language', '');
    Config.TomcatVisible := mi.ReadBool('Common', 'TomcatVisible', true);
    Config.FileZillaVisible := mi.ReadBool('Common', 'FileZillaVisible', true);
    Config.LogSettings.Font := mi.ReadString('LogSettings', 'Font', 'Arial');
    Config.LogSettings.FontSize := mi.ReadInteger('LogSettings', 'FontSize', 10);
    Config.Minimized := mi.ReadBool('Common', 'Minimized', false);
    Config.DarkMode := mi.ReadBool('Common', 'DarkMode', false);

    Config.WindowSettings.Left := mi.ReadInteger('WindowSettings', 'Left', -1);
    Config.WindowSettings.Top := mi.ReadInteger('WindowSettings', 'Top', -1);
    Config.WindowSettings.Width := mi.ReadInteger('WindowSettings', 'Width', -1);  // 941
    Config.WindowSettings.Height := mi.ReadInteger('WindowSettings', 'Height', -1); // 589

    Config.ASApache := mi.ReadBool('Autostart', 'Apache', false);
    Config.ASMySQL := mi.ReadBool('Autostart', 'MySQL', false);
    Config.ASFileZilla := mi.ReadBool('Autostart', 'FileZilla', false);
    Config.ASMercury := mi.ReadBool('Autostart', 'Mercury', false);
    Config.ASTomcat := mi.ReadBool('Autostart', 'Tomcat', false);

    Config.EnableChecks.Runtimes := mi.ReadBool('Checks', 'CheckRuntimes', true);
    Config.EnableChecks.CheckDefaultPorts := mi.ReadBool('Checks', 'CheckDefaultPorts', true);

    Config.ModuleNames.Apache := mi.ReadString('ModuleNames', 'Apache', 'Apache');
    Config.ModuleNames.MySQL := mi.ReadString('ModuleNames', 'MySQL', 'MySQL');
    Config.ModuleNames.FileZilla := mi.ReadString('ModuleNames', 'FileZilla', 'FileZilla');
    Config.ModuleNames.Mercury := mi.ReadString('ModuleNames', 'Mercury', 'Mercury');
    Config.ModuleNames.Tomcat := mi.ReadString('ModuleNames', 'Tomcat', 'Tomcat');

    Config.EnableModules.Apache := mi.ReadBool('EnableModules', 'Apache', true);
    Config.EnableModules.MySQL := mi.ReadBool('EnableModules', 'MySQL', true);
    Config.EnableModules.FileZilla := mi.ReadBool('EnableModules', 'FileZilla', true);
    Config.EnableModules.Mercury := mi.ReadBool('EnableModules', 'Mercury', true);
    Config.EnableModules.Tomcat := mi.ReadBool('EnableModules', 'Tomcat', true);

    Config.EnableServices.Apache := mi.ReadBool('EnableServices', 'Apache', true);
    Config.EnableServices.MySQL := mi.ReadBool('EnableServices', 'MySQL', true);
    Config.EnableServices.FileZilla := mi.ReadBool('EnableServices', 'FileZilla', true);
    Config.EnableServices.Tomcat := mi.ReadBool('EnableServices', 'Tomcat', true);

    Config.BinaryNames.Apache := mi.ReadString('BinaryNames', 'Apache', 'httpd.exe');
    Config.BinaryNames.MySQL := mi.ReadString('BinaryNames', 'MySQL', 'mysqld.exe');
    Config.BinaryNames.FileZilla := mi.ReadString('BinaryNames', 'FileZilla', 'filezilla-server.exe');
    Config.BinaryNames.FileZillaAdmin := mi.ReadString('BinaryNames', 'FileZillaAdmin', 'filezilla-server-gui.exe');
    Config.BinaryNames.Mercury := mi.ReadString('BinaryNames', 'Mercury', 'mercury.exe');
    Config.BinaryNames.Tomcat := mi.ReadString('BinaryNames', 'Tomcat', 'tomcat7.exe');

    Config.ServiceNames.Apache := mi.ReadString('ServiceNames', 'Apache', 'Apache2.4');
    Config.ServiceNames.MySQL := mi.ReadString('ServiceNames', 'MySQL', 'mysql');
    Config.ServiceNames.FileZilla := mi.ReadString('ServiceNames', 'FileZilla', 'FileZillaServer');
    Config.ServiceNames.Tomcat := mi.ReadString('ServiceNames', 'Tomcat', 'Tomcat7');

    Config.ServicePorts.Apache := mi.ReadInteger('ServicePorts', 'Apache', 80);
    Config.ServicePorts.ApacheSSL := mi.ReadInteger('ServicePorts', 'ApacheSSL', 443);
    Config.ServicePorts.MySQL := mi.ReadInteger('ServicePorts', 'MySQL', 3306);
    Config.ServicePorts.FileZilla := mi.ReadInteger('ServicePorts', 'FileZilla', 21);
    Config.ServicePorts.FileZillaAdmin := mi.ReadInteger('ServicePorts', 'FileZillaAdmin', 14147);
    Config.ServicePorts.Mercury1 := mi.ReadInteger('ServicePorts', 'Mercury1', 25);
    Config.ServicePorts.Mercury2 := mi.ReadInteger('ServicePorts', 'Mercury2', 79);
    Config.ServicePorts.Mercury3 := mi.ReadInteger('ServicePorts', 'Mercury3', 105);
    Config.ServicePorts.Mercury4 := mi.ReadInteger('ServicePorts', 'Mercury4', 106);
    Config.ServicePorts.Mercury5 := mi.ReadInteger('ServicePorts', 'Mercury5', 110);
    Config.ServicePorts.Mercury6 := mi.ReadInteger('ServicePorts', 'Mercury6', 143);
    Config.ServicePorts.Mercury7 := mi.ReadInteger('ServicePorts', 'Mercury7', 2224);
    Config.ServicePorts.TomcatHTTP := mi.ReadInteger('ServicePorts', 'TomcatHTTP', 8080);
    Config.ServicePorts.TomcatAJP := mi.ReadInteger('ServicePorts', 'TomcatAJP', 8009);
    Config.ServicePorts.Tomcat := mi.ReadInteger('ServicePorts', 'Tomcat', 8005);

    Config.UserConfig.Apache.DelimitedText := mi.ReadString('UserConfigs', 'Apache', '');
    Config.UserConfig.MySQL.DelimitedText := mi.ReadString('UserConfigs', 'MySQL', '');
    Config.UserConfig.FileZilla.DelimitedText := mi.ReadString('UserConfigs', 'FileZilla', '');
    Config.UserConfig.Mercury.DelimitedText := mi.ReadString('UserConfigs', 'Mercury', '');
    Config.UserConfig.Tomcat.DelimitedText := mi.ReadString('UserConfigs', 'Tomcat', '');

    Config.UserLogs.Apache.DelimitedText := mi.ReadString('UserLogs', 'Apache', '');
    Config.UserLogs.MySQL.DelimitedText := mi.ReadString('UserLogs', 'MySQL', '');
    Config.UserLogs.FileZilla.DelimitedText := mi.ReadString('UserLogs', 'FileZilla', '');
    Config.UserLogs.Mercury.DelimitedText := mi.ReadString('UserLogs', 'Mercury', '');
    Config.UserLogs.Tomcat.DelimitedText := mi.ReadString('UserLogs', 'Tomcat', '');
  except
    on e: exception do
    begin
      MessageDlg(_('Error') + ': ' + e.Message, mtError, [mbOK], 0);
    end;
  end;
  mi.Free;
end;

procedure SaveSettings;
var
  mi: TMemIniFile;
begin
  mi := nil;
  try
    mi := TMemIniFile.Create(IniFileName);
    mi.WriteString('Common', 'Edition', Config.Edition);
    mi.WriteString('Common', 'Editor', Config.EditorApp);
    mi.WriteString('Common', 'Browser', Config.BrowserApp);
    mi.WriteBool('Common', 'Debug', Config.ShowDebug);
    mi.WriteInteger('Common', 'Debuglevel', Config.DebugLevel);
    mi.WriteString('Common', 'Language', Config.Language);
    mi.WriteBool('Common', 'TomcatVisible', Config.TomcatVisible);
    mi.WriteBool('Common', 'FileZillaVisible', Config.FileZillaVisible);
    mi.WriteBool('Common', 'Minimized', Config.Minimized);
    mi.WriteBool('Common', 'DarkMode', Config.DarkMode);

    mi.WriteString('LogSettings', 'Font', Config.LogSettings.Font);
    mi.WriteInteger('LogSettings', 'FontSize', Config.LogSettings.FontSize);

    mi.WriteInteger('WindowSettings', 'Left', Config.WindowSettings.Left);
    mi.WriteInteger('WindowSettings', 'Top', Config.WindowSettings.Top);
    mi.WriteInteger('WindowSettings', 'Width', Config.WindowSettings.Width);
    mi.WriteInteger('WindowSettings', 'Height', Config.WindowSettings.Height);

    mi.WriteBool('Autostart', 'Apache', Config.ASApache);
    mi.WriteBool('Autostart', 'MySQL', Config.ASMySQL);
    mi.WriteBool('Autostart', 'FileZilla', Config.ASFileZilla);
    mi.WriteBool('Autostart', 'Mercury', Config.ASMercury);
    mi.WriteBool('Autostart', 'Tomcat', Config.ASTomcat);

    mi.WriteBool('Checks', 'CheckRuntimes', Config.EnableChecks.Runtimes);
    mi.WriteBool('Checks', 'CheckDefaultPorts', Config.EnableChecks.CheckDefaultPorts);

    mi.WriteString('ModuleNames', 'Apache', Config.ModuleNames.Apache);
    mi.WriteString('ModuleNames', 'MySQL', Config.ModuleNames.MySQL);
    mi.WriteString('ModuleNames', 'FileZilla', Config.ModuleNames.FileZilla);
    mi.WriteString('ModuleNames', 'Mercury', Config.ModuleNames.Mercury);
    mi.WriteString('ModuleNames', 'Tomcat', Config.ModuleNames.Tomcat);

    mi.WriteBool('EnableModules', 'Apache', Config.EnableModules.Apache);
    mi.WriteBool('EnableModules', 'MySQL', Config.EnableModules.MySQL);
    mi.WriteBool('EnableModules', 'FileZilla', Config.EnableModules.FileZilla);
    mi.WriteBool('EnableModules', 'Mercury', Config.EnableModules.Mercury);
    mi.WriteBool('EnableModules', 'Tomcat', Config.EnableModules.Tomcat);

    mi.WriteBool('EnableServices', 'Apache', Config.EnableServices.Apache);
    mi.WriteBool('EnableServices', 'MySQL', Config.EnableServices.MySQL);
    mi.WriteBool('EnableServices', 'FileZilla', Config.EnableServices.FileZilla);
    mi.WriteBool('EnableServices', 'Tomcat', Config.EnableServices.Tomcat);

    mi.WriteString('BinaryNames', 'Apache', Config.BinaryNames.Apache);
    mi.WriteString('BinaryNames', 'MySQL', Config.BinaryNames.MySQL);
    mi.WriteString('BinaryNames', 'FileZilla', Config.BinaryNames.FileZilla);
    mi.WriteString('BinaryNames', 'FileZillaAdmin', Config.BinaryNames.FileZillaAdmin);
    mi.WriteString('BinaryNames', 'Mercury', Config.BinaryNames.Mercury);
    mi.WriteString('BinaryNames', 'Tomcat', Config.BinaryNames.Tomcat);

    mi.WriteString('ServiceNames', 'Apache', Config.ServiceNames.Apache);
    mi.WriteString('ServiceNames', 'MySQL', Config.ServiceNames.MySQL);
    mi.WriteString('ServiceNames', 'FileZilla', Config.ServiceNames.FileZilla);
    mi.WriteString('ServiceNames', 'Tomcat', Config.ServiceNames.Tomcat);

    mi.WriteInteger('ServicePorts', 'Apache', Config.ServicePorts.Apache);
    mi.WriteInteger('ServicePorts', 'ApacheSSL', Config.ServicePorts.ApacheSSL);
    mi.WriteInteger('ServicePorts', 'MySQL', Config.ServicePorts.MySQL);
    mi.WriteInteger('ServicePorts', 'FileZilla', Config.ServicePorts.FileZilla);
    mi.WriteInteger('ServicePorts', 'FileZillaAdmin', Config.ServicePorts.FileZillaAdmin);
    mi.WriteInteger('ServicePorts', 'Mercury1', Config.ServicePorts.Mercury1);
    mi.WriteInteger('ServicePorts', 'Mercury2', Config.ServicePorts.Mercury2);
    mi.WriteInteger('ServicePorts', 'Mercury3', Config.ServicePorts.Mercury3);
    mi.WriteInteger('ServicePorts', 'Mercury4', Config.ServicePorts.Mercury4);
    mi.WriteInteger('ServicePorts', 'Mercury5', Config.ServicePorts.Mercury5);
    mi.WriteInteger('ServicePorts', 'Mercury6', Config.ServicePorts.Mercury6);
    mi.WriteInteger('ServicePorts', 'Mercury7', Config.ServicePorts.Mercury7);
    mi.WriteInteger('ServicePorts', 'TomcatHTTP', Config.ServicePorts.TomcatHTTP);
    mi.WriteInteger('ServicePorts', 'TomcatAJP', Config.ServicePorts.TomcatAJP);
    mi.WriteInteger('ServicePorts', 'Tomcat', Config.ServicePorts.Tomcat);

    mi.WriteString('UserConfigs', 'Apache', Config.UserConfig.Apache.DelimitedText);
    mi.WriteString('UserConfigs', 'MySQL', Config.UserConfig.MySQL.DelimitedText);
    mi.WriteString('UserConfigs', 'FileZilla', Config.UserConfig.FileZilla.DelimitedText);
    mi.WriteString('UserConfigs', 'Mercury', Config.UserConfig.Mercury.DelimitedText);
    mi.WriteString('UserConfigs', 'Tomcat', Config.UserConfig.Tomcat.DelimitedText);

    mi.WriteString('UserLogs', 'Apache', Config.UserLogs.Apache.DelimitedText);
    mi.WriteString('UserLogs', 'MySQL', Config.UserLogs.MySQL.DelimitedText);
    mi.WriteString('UserLogs', 'FileZilla', Config.UserLogs.FileZilla.DelimitedText);
    mi.WriteString('UserLogs', 'Mercury', Config.UserLogs.Mercury.DelimitedText);
    mi.WriteString('UserLogs', 'Tomcat', Config.UserLogs.Tomcat.DelimitedText);

    mi.UpdateFile;
  except
    on e: exception do
    begin
      MessageDlg(_('Error') + ': ' + e.Message, mtError, [mbOK], 0);
    end;
  end;
  mi.Free;
end;

function TerminateProcessByID(ProcessID: Cardinal): Boolean;
var
  hProcess : THandle;
begin
  Result := False;
  hProcess := 0;
  try
    try
      hProcess := OpenProcess(PROCESS_TERMINATE,False,ProcessID);
      if hProcess > 0 then
        Result := Windows.TerminateProcess(hProcess,0);
    finally
      if hProcess <> 0 then
        CloseHandle(hProcess);
    end;
  except
    fMain.AddLog('Tools', Format('EXCEPTION: Problem terminating PID %d',[ProcessID]), ltError);
  end;
end;

function FindMatchText(Strings: TStrings; const SubStr: string): Integer;
begin
  for Result := 0 to Strings.Count-1 do
    if ContainsText(Strings[Result], SubStr) then
      exit;
  Result := -1;
end;

function GetWinDir: string;
var
  Buffer: array[0..MAX_PATH] of Char;
begin
  try
    GetWindowsDirectory(Buffer, MAX_PATH - 1);
    SetLength(Result, StrLen(Buffer));
    Result := Buffer;
  except
    fMain.AddLog('Tools', 'EXCEPTION: Problem getting Windows directory', ltError);
    Result := '';
  end;
end;

procedure GetSubDirectories(const directory : string; list : TStrings);
var
  sr : TSearchRec;
begin
  try
    if FindFirst(IncludeTrailingPathDelimiter(directory) + '*.*', faDirectory, sr) < 0 then
      Exit
    else
    repeat
      if ((sr.Attr and faDirectory <> 0) AND (sr.Name <> '.') AND (sr.Name <> '..')) then
        List.Add(IncludeTrailingPathDelimiter(directory) + sr.Name) ;
    until FindNext(sr) <> 0;
  finally
    SysUtils.FindClose(sr) ;
  end;
end;

// Taken from: http://stackoverflow.com/questions/5078895/how-to-remove-space-tabs-or-any-whitespace-from-stringlist
function RemoveWhiteSpace(const s: string): string;
var
  i, j: integer;
begin
  SetLength(Result, Length(s));
  j := 0;
  for i := 1 to Length(s) do
  begin
    if not TCharacter.IsWhiteSpace(s[i]) then
    begin
      inc(j);
      Result[j] := s[i];
    end;
  end;
  SetLength(Result, j);
end;

function RemoveDuplicatePorts(s: string): string;
var
  StringList: TStringList;
begin
  if (pos(',',s)<>0) then
  begin
    StringList := TStringList.Create();
    StringList.Duplicates := dupIgnore;
    StringList.Delimiter := ',';
    StringList.Sorted := True;
    StringList.DelimitedText := s;
    StringList.Sorted := False;
    StringList.CustomSort(CompareStrings);
    Result := Trim(StringReplace(StringList.CommaText,',',', ',[rfReplaceAll]));
    StringList.Free();
  end
  else
    Result := s;
end;

function CompareStrings(List: TStringList; Index1, Index2: Integer): Integer;
var
  XInt1, XInt2: integer;
begin
  try
    XInt1 := strToInt(List[Index1]);
    XInt2 := strToInt(List[Index2]);
  except
    XInt1 := 0;
    XInt2 := 0;
  end;
  if XInt1 > XInt2 then
    Result := 1
  else if XInt1 < XInt2 then
    Result := -1
  else
    Result := 0;
end;

function IsWindowsAdmin: boolean;
begin
  Result := IsAdministrator()
end;

function GetThemeBgColor: TColor;
begin
  if (Config <> nil) and Config.DarkMode then
    Result := cDarkBgColor
  else
    Result := cModernBgColor;
end;

function GetThemeCardColor: TColor;
begin
  if (Config <> nil) and Config.DarkMode then
    Result := cDarkCardColor
  else
    Result := cModernCardColor;
end;

function GetThemeTextColor: TColor;
begin
  if (Config <> nil) and Config.DarkMode then
    Result := cDarkTextLight
  else
    Result := cModernTextDark;
end;

function GetThemeMutedColor: TColor;
begin
  if (Config <> nil) and Config.DarkMode then
    Result := cDarkTextMuted
  else
    Result := cModernTextMuted;
end;

function GetThemeRunningColor: TColor;
begin
  if (Config <> nil) and Config.DarkMode then
    Result := cDarkRunning
  else
    Result := cRunningColor;
end;

function GetThemePartialColor: TColor;
begin
  if (Config <> nil) and Config.DarkMode then
    Result := cDarkPartial
  else
    Result := cPartialColor;
end;

function GetThemeStoppedColor: TColor;
begin
  if (Config <> nil) and Config.DarkMode then
    Result := cDarkStopped
  else
    Result := cStoppedColor;
end;

function GetThemeErrorColor: TColor;
begin
  if (Config <> nil) and Config.DarkMode then
    Result := cDarkError
  else
    Result := cErrorColor;
end;

procedure ScaleGlyphHiDPI(ABitmap: Graphics.TBitmap);
var
  TargetSize: Integer;
  Scaled: Graphics.TBitmap;
  OldMode: Integer;
begin
  if (ABitmap = nil) or ABitmap.Empty then
    Exit;
  if Screen.PixelsPerInch <= 96 then
    Exit;
  if ABitmap.Width > 20 then
    Exit; // Already scaled
  TargetSize := MulDiv(ABitmap.Width, Screen.PixelsPerInch, 96);
  if TargetSize <= ABitmap.Width then
    Exit;
  Scaled := Graphics.TBitmap.Create;
  try
    Scaled.PixelFormat := ABitmap.PixelFormat;
    Scaled.SetSize(TargetSize, MulDiv(ABitmap.Height, Screen.PixelsPerInch, 96));
    if ABitmap.Transparent then
    begin
      Scaled.Transparent := True;
      Scaled.TransparentColor := ABitmap.TransparentColor;
    end;
    OldMode := SetStretchBltMode(Scaled.Canvas.Handle, HALFTONE);
    SetBrushOrgEx(Scaled.Canvas.Handle, 0, 0, nil);
    StretchBlt(Scaled.Canvas.Handle, 0, 0, Scaled.Width, Scaled.Height,
      ABitmap.Canvas.Handle, 0, 0, ABitmap.Width, ABitmap.Height, SRCCOPY);
    SetStretchBltMode(Scaled.Canvas.Handle, OldMode);
    ABitmap.Assign(Scaled);
  finally
    Scaled.Free;
  end;
end;

procedure SetBitBtnIcon(ABtn: TObject; Kind: TButtonIconKind);
var
  Btn: TBitBtn;
  Bmp: Graphics.TBitmap;
  S, M: Integer;
  TransColor: TColor;
  Pts: array[0..2] of TPoint;
  function Sc(V: Integer): Integer;
  begin
    Result := MulDiv(V, S, 16);
  end;
begin
  if not (ABtn is TBitBtn) then
    Exit;
  Btn := TBitBtn(ABtn);
  S := MulDiv(16, Screen.PixelsPerInch, 96);
  if S < 16 then
    S := 16;
  TransColor := $00FE00FE; // Magenta key color

  Bmp := Graphics.TBitmap.Create;
  try
    Bmp.PixelFormat := pf24bit;
    Bmp.SetSize(S, S);
    Bmp.Transparent := True;
    Bmp.TransparentColor := TransColor;
    Bmp.Canvas.Brush.Color := TransColor;
    Bmp.Canvas.FillRect(Classes.Rect(0, 0, S, S));

    case Kind of
      bikPlay:
        begin
          Bmp.Canvas.Brush.Color := $004A9E16; // Green (#169E4A)
          Bmp.Canvas.Pen.Color := $00387A10;
          Pts[0] := Classes.Point(Sc(4), Sc(2));
          Pts[1] := Classes.Point(Sc(13), Sc(8));
          Pts[2] := Classes.Point(Sc(4), Sc(14));
          Bmp.Canvas.Polygon(Pts);
        end;
      bikStop:
        begin
          Bmp.Canvas.Brush.Color := $002626DC; // Red (#DC2626)
          Bmp.Canvas.Pen.Color := $001B1BA8;
          Bmp.Canvas.RoundRect(Sc(3), Sc(3), Sc(13), Sc(13), Sc(2), Sc(2));
        end;
      bikConfig:
        begin
          // Clean sliders icon
          Bmp.Canvas.Pen.Color := $00695547;
          Bmp.Canvas.Pen.Width := 1;
          Bmp.Canvas.MoveTo(Sc(2), Sc(4)); Bmp.Canvas.LineTo(Sc(14), Sc(4));
          Bmp.Canvas.MoveTo(Sc(2), Sc(8)); Bmp.Canvas.LineTo(Sc(14), Sc(8));
          Bmp.Canvas.MoveTo(Sc(2), Sc(12)); Bmp.Canvas.LineTo(Sc(14), Sc(12));
          Bmp.Canvas.Brush.Color := $00F97C22;
          Bmp.Canvas.Pen.Color := $00C2580C;
          Bmp.Canvas.Ellipse(Sc(9), Sc(2), Sc(13), Sc(6));
          Bmp.Canvas.Ellipse(Sc(4), Sc(6), Sc(8), Sc(10));
          Bmp.Canvas.Ellipse(Sc(8), Sc(10), Sc(12), Sc(14));
        end;
      bikLogs:
        begin
          // Document with lines
          Bmp.Canvas.Brush.Color := $00FAF8F6;
          Bmp.Canvas.Pen.Color := $00695547;
          Bmp.Canvas.Rectangle(Sc(3), Sc(1), Sc(13), Sc(15));
          Bmp.Canvas.MoveTo(Sc(5), Sc(5)); Bmp.Canvas.LineTo(Sc(11), Sc(5));
          Bmp.Canvas.MoveTo(Sc(5), Sc(8)); Bmp.Canvas.LineTo(Sc(11), Sc(8));
          Bmp.Canvas.MoveTo(Sc(5), Sc(11)); Bmp.Canvas.LineTo(Sc(9), Sc(11));
        end;
      bikDatabase:
        begin
          // Database cylinder (orange/blue)
          Bmp.Canvas.Brush.Color := $00227CF9;
          Bmp.Canvas.Pen.Color := $001252B0;
          Bmp.Canvas.Rectangle(Sc(3), Sc(4), Sc(13), Sc(13));
          Bmp.Canvas.Ellipse(Sc(3), Sc(10), Sc(13), Sc(15));
          Bmp.Canvas.Brush.Color := $0060A5FA;
          Bmp.Canvas.Ellipse(Sc(3), Sc(2), Sc(13), Sc(7));
        end;
      bikExport:
        begin
          // Box + upward arrow
          Bmp.Canvas.Pen.Color := $00C78402;
          Bmp.Canvas.Brush.Color := $00FEF3C7;
          Bmp.Canvas.Rectangle(Sc(2), Sc(9), Sc(14), Sc(14));
          Bmp.Canvas.Brush.Color := $00C78402;
          Pts[0] := Classes.Point(Sc(8), Sc(1));
          Pts[1] := Classes.Point(Sc(12), Sc(6));
          Pts[2] := Classes.Point(Sc(4), Sc(6));
          Bmp.Canvas.Polygon(Pts);
          Bmp.Canvas.FillRect(Classes.Rect(Sc(7), Sc(5), Sc(9), Sc(11)));
        end;
      bikImport:
        begin
          // Box + downward arrow
          Bmp.Canvas.Pen.Color := $0088940D;
          Bmp.Canvas.Brush.Color := $00E5FAD1;
          Bmp.Canvas.Rectangle(Sc(2), Sc(9), Sc(14), Sc(14));
          Bmp.Canvas.Brush.Color := $0088940D;
          Pts[0] := Classes.Point(Sc(8), Sc(10));
          Pts[1] := Classes.Point(Sc(12), Sc(5));
          Pts[2] := Classes.Point(Sc(4), Sc(5));
          Bmp.Canvas.Polygon(Pts);
          Bmp.Canvas.FillRect(Classes.Rect(Sc(7), Sc(1), Sc(9), Sc(6)));
        end;
      bikClose:
        begin
          Bmp.Canvas.Pen.Color := $002626DC;
          Bmp.Canvas.Pen.Width := 2;
          Bmp.Canvas.MoveTo(Sc(4), Sc(4)); Bmp.Canvas.LineTo(Sc(12), Sc(12));
          Bmp.Canvas.MoveTo(Sc(12), Sc(4)); Bmp.Canvas.LineTo(Sc(4), Sc(12));
        end;
      bikGlobe:
        begin
          Bmp.Canvas.Brush.Color := $00F8BD38;
          Bmp.Canvas.Pen.Color := $00B06B14;
          Bmp.Canvas.Ellipse(Sc(2), Sc(2), Sc(14), Sc(14));
          Bmp.Canvas.Brush.Style := bsClear;
          Bmp.Canvas.Ellipse(Sc(5), Sc(2), Sc(11), Sc(14));
          Bmp.Canvas.MoveTo(Sc(2), Sc(8)); Bmp.Canvas.LineTo(Sc(14), Sc(8));
          Bmp.Canvas.Brush.Style := bsSolid;
        end;
      bikArchive:
        begin
          // Crisp amber ZIP archive box icon
          Bmp.Canvas.Brush.Color := $003CE0FB; // Amber-300 (#FBE03C)
          Bmp.Canvas.Pen.Color := $000677D9; // Amber-600 (#D97706)
          Bmp.Canvas.Rectangle(Sc(2), Sc(2), Sc(14), Sc(14));
          Bmp.Canvas.Brush.Color := $000677D9;
          Bmp.Canvas.FillRect(Classes.Rect(Sc(2), Sc(2), Sc(14), Sc(5)));
          Bmp.Canvas.FillRect(Classes.Rect(Sc(7), Sc(5), Sc(9), Sc(12)));
          Bmp.Canvas.Brush.Color := $00FAF8F6;
          Bmp.Canvas.FillRect(Classes.Rect(Sc(6), Sc(7), Sc(10), Sc(9)));
        end;
    end;

    M := Btn.Tag;
    if M <> Ord(Kind) + 100 then
    begin
      Btn.Tag := Ord(Kind) + 100;
      Btn.Glyph.Assign(Bmp);
    end;
  finally
    Bmp.Free;
  end;
end;

procedure StyleContainerControls(Parent: TWinControl);
var
  i: Integer;
  Ctrl: TControl;
  Bg, Card, Txt: TColor;
begin
  Bg := GetThemeBgColor;
  Card := GetThemeCardColor;
  Txt := GetThemeTextColor;
  for i := 0 to Parent.ControlCount - 1 do
  begin
    Ctrl := Parent.Controls[i];
    if Ctrl is TGroupBox then
    begin
      TGroupBox(Ctrl).Font.Name := 'Segoe UI';
      TGroupBox(Ctrl).Font.Color := Txt;
      TGroupBox(Ctrl).Color := Card;
      if ((Config <> nil) and Config.DarkMode) or GDarkModeApplied then
      begin
        TGroupBox(Ctrl).HandleNeeded;
        if (Config <> nil) and Config.DarkMode then
          SetWindowTheme(TGroupBox(Ctrl).Handle, ' ', ' ')
        else
          SetWindowTheme(TGroupBox(Ctrl).Handle, nil, nil);
      end;
      StyleContainerControls(TWinControl(Ctrl));
    end
    else if Ctrl is TPanel then
    begin
      TPanel(Ctrl).Font.Name := 'Segoe UI';
      TPanel(Ctrl).Font.Color := Txt;
      TPanel(Ctrl).ParentBackground := False;
      TPanel(Ctrl).BevelOuter := bvNone;
      StyleContainerControls(TWinControl(Ctrl));
    end
    else if Ctrl is TLabel then
    begin
      TLabel(Ctrl).Font.Name := 'Segoe UI';
      if (TLabel(Ctrl).Font.Color = clBlue) or (TLabel(Ctrl).Font.Color = $00F8BD38) then
      begin
        if (Config <> nil) and Config.DarkMode then
          TLabel(Ctrl).Font.Color := $00F8BD38
        else
          TLabel(Ctrl).Font.Color := clBlue;
      end
      else
        TLabel(Ctrl).Font.Color := Txt;
    end
    else if Ctrl is TCheckBox then
    begin
      TCheckBox(Ctrl).Font.Name := 'Segoe UI';
      TCheckBox(Ctrl).Font.Color := Txt;
      TCheckBox(Ctrl).Color := Parent.Color;
      if ((Config <> nil) and Config.DarkMode) or GDarkModeApplied then
      begin
        TCheckBox(Ctrl).HandleNeeded;
        if (Config <> nil) and Config.DarkMode then
          SetWindowTheme(TCheckBox(Ctrl).Handle, ' ', ' ')
        else
          SetWindowTheme(TCheckBox(Ctrl).Handle, nil, nil);
      end;
    end
    else if Ctrl is TRadioButton then
    begin
      TRadioButton(Ctrl).Font.Name := 'Segoe UI';
      TRadioButton(Ctrl).Font.Color := Txt;
      TRadioButton(Ctrl).Color := Parent.Color;
      if ((Config <> nil) and Config.DarkMode) or GDarkModeApplied then
      begin
        TRadioButton(Ctrl).HandleNeeded;
        if (Config <> nil) and Config.DarkMode then
          SetWindowTheme(TRadioButton(Ctrl).Handle, ' ', ' ')
        else
          SetWindowTheme(TRadioButton(Ctrl).Handle, nil, nil);
      end;
    end
    else if Ctrl is TEdit then
    begin
      TEdit(Ctrl).Font.Name := 'Segoe UI';
      TEdit(Ctrl).Color := Card;
      TEdit(Ctrl).Font.Color := Txt;
    end
    else if Ctrl is TMemo then
    begin
      TMemo(Ctrl).Font.Name := 'Segoe UI';
      TMemo(Ctrl).Color := Card;
      TMemo(Ctrl).Font.Color := Txt;
    end
    else if Ctrl is TCheckListBox then
    begin
      TCheckListBox(Ctrl).Font.Name := 'Segoe UI';
      TCheckListBox(Ctrl).Color := Card;
      TCheckListBox(Ctrl).Font.Color := Txt;
    end
    else if Ctrl is TListView then
    begin
      TListView(Ctrl).Font.Name := 'Segoe UI';
      TListView(Ctrl).Color := Card;
      TListView(Ctrl).Font.Color := Txt;
    end
    else if Ctrl is TBitBtn then
    begin
      TBitBtn(Ctrl).Font.Name := 'Segoe UI';
      if (Config <> nil) and Config.DarkMode then
      begin
        TBitBtn(Ctrl).HandleNeeded;
        SetWindowTheme(TBitBtn(Ctrl).Handle, 'DarkMode_Explorer', nil);
        TBitBtn(Ctrl).Font.Color := Txt;
      end
      else
      begin
        if GDarkModeApplied then
        begin
          TBitBtn(Ctrl).HandleNeeded;
          SetWindowTheme(TBitBtn(Ctrl).Handle, nil, nil);
        end;
        TBitBtn(Ctrl).Font.Color := cModernTextDark;
      end;
      if not TBitBtn(Ctrl).Glyph.Empty then
        ScaleGlyphHiDPI(TBitBtn(Ctrl).Glyph);
    end
    else if Ctrl is TButton then
    begin
      TButton(Ctrl).Font.Name := 'Segoe UI';
      if (Config <> nil) and Config.DarkMode then
      begin
        TButton(Ctrl).HandleNeeded;
        SetWindowTheme(TButton(Ctrl).Handle, 'DarkMode_Explorer', nil);
        TButton(Ctrl).Font.Color := Txt;
      end
      else
      begin
        if GDarkModeApplied then
        begin
          TButton(Ctrl).HandleNeeded;
          SetWindowTheme(TButton(Ctrl).Handle, nil, nil);
        end;
        TButton(Ctrl).Font.Color := cModernTextDark;
      end;
    end
    else if Ctrl is TPageControl then
    begin
      TPageControl(Ctrl).Font.Name := 'Segoe UI';
      StyleContainerControls(TWinControl(Ctrl));
    end
    else if Ctrl is TTabSheet then
    begin
      TTabSheet(Ctrl).Color := Card;
      StyleContainerControls(TWinControl(Ctrl));
    end
    else if Ctrl is TWinControl then
    begin
      StyleContainerControls(TWinControl(Ctrl));
    end;
  end;
  if Parent is TForm then
    TForm(Parent).Color := Bg;
end;

procedure ApplyModernTheme(AForm: TForm);
begin
  if AForm = nil then
    Exit;
  if (Config <> nil) and Config.DarkMode then
    EnableDarkModeForApp;
  if (Config <> nil) and (Config.Language = 'ar') then
    AForm.BiDiMode := bdRightToLeft
  else
    AForm.BiDiMode := bdLeftToRight;
  AForm.Color := GetThemeBgColor;
  AForm.Font.Name := 'Segoe UI';
  AForm.Font.Color := GetThemeTextColor;
  StyleContainerControls(AForm);
  if (Config <> nil) and Config.DarkMode then
    GDarkModeApplied := True;
end;

function SystemErrorMessage(WinErrorCode: Cardinal): string;
var
  P: PChar;
begin
  if FormatMessage(Format_Message_Allocate_Buffer + Format_Message_From_System, nil, WinErrorCode, 0, @P, 0, nil) <> 0 then
  begin
    Result := trim(P);
    LocalFree(integer(P));
  end
  else
  begin
    Result := '';
  end;
end;

function RunProcess(FileName: string; ShowCmd: DWORD; wait: boolean; ProcID: PCardinal = nil): Longword;
var
  StartupInfo: TStartupInfo;
  ProcessInfo: TProcessInformation;
begin
  Result := 0;
  FillChar(StartupInfo, SizeOf(StartupInfo), #0);
  StartupInfo.cb := SizeOf(StartupInfo);
  StartupInfo.dwFlags := STARTF_USESHOWWINDOW or STARTF_FORCEONFEEDBACK;
  StartupInfo.wShowWindow := ShowCmd;
  try
    try
    if not CreateProcess(nil, @FileName[1], nil, nil, false, CREATE_NEW_CONSOLE or NORMAL_PRIORITY_CLASS, nil, nil, StartupInfo, ProcessInfo) then
      GetExitCodeProcess(ProcessInfo.hProcess, Result)
    else
    begin
      if wait = false then
      begin
        if ProcID <> nil then
          ProcID^ := ProcessInfo.dwProcessId;
        GetExitCodeProcess(ProcessInfo.hProcess, Result);
        if Result = 259 then // No Information Return Code
          Result := 0;
        exit;
      end;
      WaitForSingleObject(ProcessInfo.hProcess, INFINITE);
      GetExitCodeProcess(ProcessInfo.hProcess, Result);
    end;
    except
      fMain.AddLog('Tools', Format('EXCEPTION: Problem launching process %s',[FileName]), ltError);
    end;
  finally
    if ProcessInfo.hProcess <> 0 then
      CloseHandle(ProcessInfo.hProcess);
    if ProcessInfo.hThread <> 0 then
      CloseHandle(ProcessInfo.hThread);
    if Result = 259 then // No Information Return Code
      Result := 0;
  end;
end;

function ExecuteFile(FileName, Params, DefaultDir: string; ShowCmd: integer): THandle;
var
  zFileName, zParams, zDir: array [0 .. 255] of Char;
begin
  if DefaultDir = '' then
    DefaultDir := BaseDir;
  try
    Result := ShellExecute(Application.MainForm.Handle, 'open', StrPCopy(zFileName, FileName), StrPCopy(zParams, Params),
      StrPCopy(zDir, DefaultDir), ShowCmd);
  except
    fMain.AddLog('Tools', Format('EXCEPTION: Problem executing file %s',[FileName]), ltError);
    Result := 0;
  end;
end;

function ShellExecute_AndWait(Operation, FileName, Parameter, Directory: string; Show: Word; bWait: Boolean): Longint;
var
  bOK: Boolean;
  Info: TShellExecuteInfo;
  Ret: Cardinal;
{
  ****** Parameters ******
  Operation:

  edit       Launches an editor and opens the document for editing.
  explore    Explores the folder specified by lpFile.
  find       Initiates a search starting from the specified directory.
  open       Opens the file, folder specified by the lpFile parameter.
  print      Prints the document file specified by lpFile.
  properties Displays the file or folder's properties.

  FileName:

  Specifies the name of the file or object on which
  ShellExecuteEx will perform the action specified by the lpVerb parameter.

  Parameter:

  String that contains the application parameters.
  The parameters must be separated by spaces.

  Directory:

  specifies the name of the working directory.
  If this member is not specified, the current directory is used as the working directory.

  Show:

  Flags that specify how an application is to be shown when it is opened.
  It can be one of the SW_ values

  bWait:

  If true, the function waits for the process to terminate
}
begin
  FillChar(Info, SizeOf(Info), Chr(0));
  Info.cbSize := SizeOf(Info);
  Info.fMask := SEE_MASK_NOCLOSEPROCESS;
  Info.lpVerb := PChar(Operation);
  Info.lpFile := PChar(FileName);
  Info.lpParameters := PChar(Parameter);
  Info.lpDirectory := PChar(Directory);
  Info.nShow := Show;
  try
    bOK := Boolean(ShellExecuteEx({$IFDEF FPC}LPSHELLEXECUTEINFO(@Info){$ELSE}@Info{$ENDIF}));
    if bOK then
    begin
      if bWait then
      begin
        repeat
          Ret := WaitForSingleObject(Info.hProcess, 500);
          Application.ProcessMessages;
        until ((Ret <> WAIT_TIMEOUT) or (Closing = True));
        bOK := GetExitCodeProcess(Info.hProcess, DWORD(Result));
      end
      else
        GetExitCodeProcess(Info.hProcess, DWORD(Result));
    end;
    if not bOK then Result := -1;
    CloseHandle(Info.hProcess);
  except
    fMain.AddLog('Tools', Format('EXCEPTION: Problem shell executing %s',[FileName]), ltError);
    if Info.hProcess > 0 then
      CloseHandle(Info.hProcess);
    Result := -1;
  end;
  if (Closing = True) then
    Result := 0;
end;

function RunAsAdmin(FileName, parameters: string; ShowCmd: integer): Cardinal;
var
  Info: TShellExecuteInfo;
  pInfo: {$IFDEF FPC}LPSHELLEXECUTEINFO{$ELSE}PShellExecuteInfo{$ENDIF};
begin
  pInfo := @Info;
  with Info do
  begin
    cbSize := SizeOf(Info);
    fMask := SEE_MASK_NOCLOSEPROCESS;
    wnd := Application.Handle;

    // 6 = Vista or Higher
    if (WinVersion.Major<6) and IsWindowsAdmin then begin
      lpVerb := nil;
    end else begin
      lpVerb := PChar('runas');
    end;

    lpFile := PChar(FileName);
    lpParameters := PChar(parameters + #0);
    lpDirectory := NIL;
    nShow := ShowCmd;
    hInstApp := 0;
  end;
  try
    if not ShellExecuteEx(pInfo) then
    begin
      Result := GetLastError;
      exit;
    end;
    { Wait to finish }
    repeat
      Result := WaitForSingleObject(Info.hProcess, 500);
      Application.ProcessMessages;
    until ((Result <> WAIT_TIMEOUT) or (Closing = True));
    CloseHandle(Info.hProcess);
  except
    fMain.AddLog('Tools', Format('EXCEPTION: Problem running as admin %s',[FileName]), ltError);
    if Info.hProcess > 0 then
      CloseHandle(Info.hProcess);
    Result := 1;
  end;
  if (Closing = True) then
    Result := 0;
end;

function Cardinal2IP(C: Cardinal): string;
begin
  Result := inttostr((C and $000000FF)) + '.' + inttostr((C and $0000FF00) shr 08) + '.' + inttostr((C and $00FF0000) shr 16) + '.' +
    inttostr((C and $FF000000) shr 24);
end;

function GetSystemLangShort: string;
var
  bla: array [0 .. 1023] of Char;
  s: string;
begin
  GetLocaleInfo(GetSystemDefaultLCID, LOCALE_SENGLANGUAGE, @bla, SizeOf(bla));
  s := uppercase(bla);
  if s = 'GERMAN' then
    Result := 'de'
  else if s = 'ENGLISH' then
    Result := 'en'
  else if s = 'FRENCH' then
    Result := 'fr'
  else if s = 'ITALIAN' then
    Result := 'it'
  else
    Result := 'en';
end;

{ tConfig }

constructor tConfig.Create;
begin
  UserLogs.Apache := tStringList.Create;
  UserLogs.MySQL := tStringList.Create;
  UserLogs.FileZilla := tStringList.Create;
  UserLogs.Mercury := tStringList.Create;
  UserLogs.Tomcat := tStringList.Create;

  UserConfig.Apache := tStringList.Create;
  UserConfig.MySQL := tStringList.Create;
  UserConfig.FileZilla := tStringList.Create;
  UserConfig.Mercury := tStringList.Create;
  UserConfig.Tomcat := tStringList.Create;

  UserLogs.Apache.Delimiter := '|';
  UserLogs.MySQL.Delimiter := '|';
  UserLogs.FileZilla.Delimiter := '|';
  UserLogs.Mercury.Delimiter := '|';
  UserLogs.Tomcat.Delimiter := '|';

  UserConfig.Apache.Delimiter := '|';
  UserConfig.MySQL.Delimiter := '|';
  UserConfig.FileZilla.Delimiter := '|';
  UserConfig.Mercury.Delimiter := '|';
  UserConfig.Tomcat.Delimiter := '|';
end;

destructor tConfig.Destroy;
begin
  FreeAndNil(UserLogs.Apache);
  FreeAndNil(UserLogs.MySQL);
  FreeAndNil(UserLogs.FileZilla);
  FreeAndNil(UserLogs.Mercury);
  FreeAndNil(UserLogs.Tomcat);

  FreeAndNil(UserConfig.Apache);
  FreeAndNil(UserConfig.MySQL);
  FreeAndNil(UserConfig.FileZilla);
  FreeAndNil(UserConfig.Mercury);
  FreeAndNil(UserConfig.Tomcat);
  inherited;
end;

procedure ClearScrollBoxCheckBoxes(AScrollBox: TScrollBox);
begin
  while AScrollBox.ControlCount > 0 do
    AScrollBox.Controls[0].Free;
end;

function AddScrollBoxCheckBox(AScrollBox: TScrollBox; const ACaption: string): TCheckBox;
var
  Idx: Integer;
begin
  Idx := AScrollBox.ControlCount;
  Result := TCheckBox.Create(AScrollBox);
  Result.Parent := AScrollBox;
  Result.Caption := ACaption;
  Result.Left := 8;
  Result.Top := 6 + Idx * 24;
  Result.AutoSize := True;
  Result.ParentColor := False;
  Result.Color := GetThemeCardColor;
  Result.Font.Color := GetThemeTextColor;
  if Config.DarkMode then
  begin
    SetWindowTheme(Result.Handle, ' ', ' ');
    Result.Font.Color := GetThemeTextColor;
  end;
end;

procedure SetAllScrollBoxCheckBoxes(AScrollBox: TScrollBox; AChecked: Boolean);
var
  i: Integer;
begin
  for i := 0 to AScrollBox.ControlCount - 1 do
    if AScrollBox.Controls[i] is TCheckBox then
      TCheckBox(AScrollBox.Controls[i]).Checked := AChecked;
end;

function CountScrollBoxCheckBoxes(AScrollBox: TScrollBox; CheckedOnly: Boolean = False): Integer;
var
  i: Integer;
begin
  Result := 0;
  for i := 0 to AScrollBox.ControlCount - 1 do
    if AScrollBox.Controls[i] is TCheckBox then
      if (not CheckedOnly) or TCheckBox(AScrollBox.Controls[i]).Checked then
        Inc(Result);
end;

procedure GetCheckedScrollBoxItems(AScrollBox: TScrollBox; AList: TStrings);
var
  i: Integer;
begin
  AList.Clear;
  for i := 0 to AScrollBox.ControlCount - 1 do
    if (AScrollBox.Controls[i] is TCheckBox) and TCheckBox(AScrollBox.Controls[i]).Checked then
      AList.Add(TCheckBox(AScrollBox.Controls[i]).Caption);
end;

function RunCommandCapture(const CmdLine: string; out OutputStr: string; out ExitCode: DWORD; const InputFile: string = ''; CaptureStdErr: Boolean = True): Boolean;
var
  SA: TSecurityAttributes;
  ReadPipe, WritePipe, InFileHandle: THandle;
  SI: TStartupInfo;
  PI: TProcessInformation;
  Buffer: array[0..4095] of AnsiChar;
  BytesRead, Avail: DWORD;
  Cmd: string;
  Chunk: AnsiString;
begin
  Result := False;
  OutputStr := '';
  ExitCode := 1;
  InFileHandle := INVALID_HANDLE_VALUE;

  SA.nLength := SizeOf(TSecurityAttributes);
  SA.bInheritHandle := True;
  SA.lpSecurityDescriptor := nil;

  if InputFile <> '' then
  begin
    InFileHandle := CreateFile(PChar(InputFile), GENERIC_READ, FILE_SHARE_READ, @SA, OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL, 0);
    if InFileHandle = INVALID_HANDLE_VALUE then
      Exit;
  end;

  if not CreatePipe(ReadPipe, WritePipe, @SA, 0) then
  begin
    if InFileHandle <> INVALID_HANDLE_VALUE then
      CloseHandle(InFileHandle);
    Exit;
  end;
  try
    SetHandleInformation(ReadPipe, HANDLE_FLAG_INHERIT, 0);

    FillChar(SI, SizeOf(SI), 0);
    SI.cb := SizeOf(SI);
    SI.dwFlags := STARTF_USESHOWWINDOW or STARTF_USESTDHANDLES;
    SI.wShowWindow := SW_HIDE;
    SI.hStdOutput := WritePipe;
    if CaptureStdErr then
      SI.hStdError := WritePipe
    else
      SI.hStdError := GetStdHandle(STD_ERROR_HANDLE);
    if InFileHandle <> INVALID_HANDLE_VALUE then
      SI.hStdInput := InFileHandle;

    FillChar(PI, SizeOf(PI), 0);
    Cmd := CmdLine;
    UniqueString(Cmd);

    if CreateProcess(nil, PChar(Cmd), nil, nil, True, CREATE_NO_WINDOW, nil, PChar(BaseDir), SI, PI) then
    begin
      CloseHandle(WritePipe);
      WritePipe := 0;

      repeat
        Avail := 0;
        if PeekNamedPipe(ReadPipe, nil, 0, nil, @Avail, nil) and (Avail > 0) then
        begin
          if ReadFile(ReadPipe, Buffer, SizeOf(Buffer) - 1, BytesRead, nil) and (BytesRead > 0) then
          begin
            SetString(Chunk, Buffer, BytesRead);
            OutputStr := OutputStr + string(Chunk);
          end;
        end
        else
        begin
          if WaitForSingleObject(PI.hProcess, 30) <> WAIT_TIMEOUT then
          begin
            while PeekNamedPipe(ReadPipe, nil, 0, nil, @Avail, nil) and (Avail > 0) do
            begin
              if ReadFile(ReadPipe, Buffer, SizeOf(Buffer) - 1, BytesRead, nil) and (BytesRead > 0) then
              begin
                SetString(Chunk, Buffer, BytesRead);
                OutputStr := OutputStr + string(Chunk);
              end
              else
                Break;
            end;
            Break;
          end;
          Application.ProcessMessages;
        end;
      until False;

      GetExitCodeProcess(PI.hProcess, ExitCode);
      CloseHandle(PI.hProcess);
      CloseHandle(PI.hThread);
      Result := True;
    end;
  finally
    if InFileHandle <> INVALID_HANDLE_VALUE then
      CloseHandle(InFileHandle);
    if WritePipe <> 0 then
      CloseHandle(WritePipe);
    CloseHandle(ReadPipe);
  end;
end;

initialization

Config := tConfig.Create;
Closing := False;
appInfo := TJclFileVersionInfo.Create(Application.ExeName);
GlobalProgramversion := appInfo.FileVersionMajor + '.' + appInfo.FileVersionMinor + '.' + appInfo.FileVersionRelease;
appInfo.Free;

finalization

Config.Free;

end.
