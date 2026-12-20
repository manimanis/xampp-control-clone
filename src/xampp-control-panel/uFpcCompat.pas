unit uFpcCompat;

{$IFDEF FPC}
{$MODE DELPHI}
{$ENDIF}

interface

uses
  Classes, SysUtils, Windows, Messages, Graphics, Controls, StdCtrls, Forms,
  LMessages;

type
  TRichEdit = class;

  TSelAttributes = class
  private
    FOwner: TRichEdit;
    FColor: TColor;
    procedure SetColor(const Value: TColor);
  public
    constructor Create(AOwner: TRichEdit);
    property Color: TColor read FColor write SetColor;
  end;

  TRichEdit = class(TCustomControl)
  private
    FRichHandle: HWND;
    FRichLib: HMODULE;
    FRichClass: WideString;
    FSelAttributes: TSelAttributes;
    FLines: TStringList;
    FCurrentLine: string;
    FReadOnly: Boolean;
    FScrollBars: TScrollStyle;
    FHideSelection: Boolean;
    FWordWrap: Boolean;
    procedure ApplyFont;
    procedure ApplyColor;
    function GetSelStart: Integer;
    procedure SetSelStart(const Value: Integer);
    procedure SetSelText(const Value: string);
    function GetLines: TStrings;
    procedure OnFontChanged(Sender: TObject);
  protected
    procedure CreateWnd; override;
    procedure DestroyWnd; override;
    procedure Resize; override;
    procedure WndProc(var Message: TLMessage); override;
    procedure SetColor(Value: TColor); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    function GetTextLen: Integer; override;
    procedure SelectAll;
    procedure CopyToClipboard;
    procedure SetAllTextColor(AColor: TColor);
    property SelAttributes: TSelAttributes read FSelAttributes;
    property SelStart: Integer read GetSelStart write SetSelStart;
    property SelText: string write SetSelText;
    property Lines: TStrings read GetLines;
  published
    property Align;
    property Anchors;
    property Color;
    property Enabled;
    property Font;
    property HideSelection: Boolean read FHideSelection write FHideSelection default True;
    property ParentColor;
    property ParentFont;
    property PopupMenu;
    property ReadOnly: Boolean read FReadOnly write FReadOnly default False;
    property ScrollBars: TScrollStyle read FScrollBars write FScrollBars default ssNone;
    property TabOrder;
    property TabStop default True;
    property Visible;
    property WordWrap: Boolean read FWordWrap write FWordWrap default True;
  end;

  TApplicationEvents = class(TComponent)
  private
    FOnException: TExceptionEvent;
    procedure SetOnException(const Value: TExceptionEvent);
  published
    property OnException: TExceptionEvent read FOnException write SetOnException;
  end;

  TJclFileVersionInfo = class
  private
    FMajor: string;
    FMinor: string;
    FRelease: string;
  public
    constructor Create(const FileName: string);
    property FileVersionMajor: string read FMajor;
    property FileVersionMinor: string read FMinor;
    property FileVersionRelease: string read FRelease;
  end;

  TJclStackInfoList = class
  public
    procedure AddToStrings(Strings: TStrings; IncludeModuleName: Boolean = False;
      IncludeAddressOffset: Boolean = False; IncludeStartProcLineOffset: Boolean = False;
      IncludeVAddress: Boolean = False);
  end;

function IsAdministrator: Boolean;
function JclLastExceptStackList: TJclStackInfoList;
function IsWindows64: Boolean;
function GetWindowsProductString: string;
function GetWindowsServicePackVersionString: string;
function RunningProcessesList(const List: TStrings; FullPath: Boolean = True): Boolean;

implementation

uses
  Registry, JwaTlHelp32;

const
  CFM_COLOR        = $40000000;
  SCF_SELECTION    = $0001;
  EM_SETBKGNDCOLOR = WM_USER + 67;
  EM_SETCHARFORMAT = WM_USER + 68;
  EM_SETEVENTMASK  = WM_USER + 69;
  EM_SETTABSTOPS   = $00CB;

type
  TCharFormat2W = record
    cbSize: UINT;
    dwMask: DWORD;
    dwEffects: DWORD;
    yHeight: Longint;
    yOffset: Longint;
    crTextColor: COLORREF;
    bCharSet: Byte;
    bPitchAndFamily: Byte;
    szFaceName: array[0..31] of WideChar;
    wWeight: Word;
    sSpacing: Smallint;
    crBackColor: COLORREF;
    lcid: LCID;
    dwReserved: DWORD;
    sStyle: Smallint;
    wKerning: Word;
    bUnderlineType: Byte;
    bAnimation: Byte;
    bRevAuthor: Byte;
    bReserved1: Byte;
  end;

var
  GStackInfoList: TJclStackInfoList = nil;

function IsUserAnAdmin: BOOL; stdcall; external 'shell32.dll' name 'IsUserAnAdmin';

function IsAdministrator: Boolean;
begin
  Result := IsUserAnAdmin;
end;

function IsWindows64: Boolean;
type
  TIsWow64Process = function(hProcess: THandle; var Wow64Process: BOOL): BOOL; stdcall;
var
  fnIsWow64Process: TIsWow64Process;
  bIsWow64: BOOL;
begin
  Result := False;
  {$IFDEF WIN64}
  Result := True;
  {$ELSE}
  fnIsWow64Process := TIsWow64Process(GetProcAddress(GetModuleHandle('kernel32.dll'), 'IsWow64Process'));
  if Assigned(fnIsWow64Process) then
  begin
    bIsWow64 := False;
    if fnIsWow64Process(GetCurrentProcess, bIsWow64) then
      Result := bIsWow64;
  end;
  {$ENDIF}
end;

function GetWindowsProductString: string;
var
  Reg: TRegistry;
begin
  Result := 'Windows';
  Reg := TRegistry.Create(KEY_READ);
  try
    Reg.RootKey := HKEY_LOCAL_MACHINE;
    if Reg.OpenKeyReadOnly('SOFTWARE\Microsoft\Windows NT\CurrentVersion') then
    begin
      if Reg.ValueExists('ProductName') then
        Result := Reg.ReadString('ProductName');
      Reg.CloseKey;
    end;
  finally
    Reg.Free;
  end;
end;

function GetWindowsServicePackVersionString: string;
var
  OVI: TOSVersionInfo;
begin
  Result := '';
  FillChar(OVI, SizeOf(OVI), 0);
  OVI.dwOSVersionInfoSize := SizeOf(OVI);
  if GetVersionEx(OVI) then
    Result := Trim(OVI.szCSDVersion);
end;

function RunningProcessesList(const List: TStrings; FullPath: Boolean = True): Boolean;
var
  Snap: THandle;
  PE: TProcessEntry32;
begin
  Result := False;
  if List = nil then
    Exit;
  Snap := CreateToolhelp32Snapshot(TH32CS_SNAPPROCESS, 0);
  if Snap = INVALID_HANDLE_VALUE then
    Exit;
  try
    FillChar(PE, SizeOf(PE), 0);
    PE.dwSize := SizeOf(PE);
    if Process32First(Snap, PE) then
    begin
      Result := True;
      repeat
        List.AddObject(PE.szExeFile, Pointer(PtrUInt(PE.th32ProcessID)));
      until not Process32Next(Snap, PE);
    end;
  finally
    CloseHandle(Snap);
  end;
end;

function JclLastExceptStackList: TJclStackInfoList;
begin
  if GStackInfoList = nil then
    GStackInfoList := TJclStackInfoList.Create;
  Result := GStackInfoList;
end;

{ TJclStackInfoList }

procedure TJclStackInfoList.AddToStrings(Strings: TStrings; IncludeModuleName,
  IncludeAddressOffset, IncludeStartProcLineOffset, IncludeVAddress: Boolean);
begin
  if Strings <> nil then
    Strings.Add('(Stack trace not available in FPC build)');
end;

{ TSelAttributes }

constructor TSelAttributes.Create(AOwner: TRichEdit);
begin
  inherited Create;
  FOwner := AOwner;
  FColor := clWindowText;
end;

procedure TSelAttributes.SetColor(const Value: TColor);
var
  cf: TCharFormat2W;
begin
  FColor := Value;
  if FOwner <> nil then
  begin
    FOwner.HandleNeeded;
    if FOwner.FRichHandle <> 0 then
    begin
      FillChar(cf, SizeOf(cf), 0);
      cf.cbSize := SizeOf(cf);
      cf.dwMask := CFM_COLOR;
      cf.crTextColor := ColorToRGB(Value);
      SendMessageW(FOwner.FRichHandle, EM_SETCHARFORMAT, SCF_SELECTION, LPARAM(@cf));
    end;
  end;
end;

{ TRichEdit }

constructor TRichEdit.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FSelAttributes := TSelAttributes.Create(Self);
  FLines := TStringList.Create;
  FCurrentLine := '';
  FHideSelection := True;
  FWordWrap := True;
  TabStop := True;
  Font.OnChange := OnFontChanged;
  FRichLib := LoadLibrary('msftedit.dll');
  if FRichLib <> 0 then
    FRichClass := 'RICHEDIT50W'
  else
  begin
    FRichLib := LoadLibrary('riched20.dll');
    FRichClass := 'RichEdit20W';
  end;
end;

destructor TRichEdit.Destroy;
begin
  if FRichLib <> 0 then
    FreeLibrary(FRichLib);
  FLines.Free;
  FSelAttributes.Free;
  inherited Destroy;
end;

procedure TRichEdit.CreateWnd;
var
  Style: DWORD;
  TabStopVal: DWORD;
begin
  inherited CreateWnd;
  if (Handle <> 0) and (FRichHandle = 0) then
  begin
    Style := WS_CHILD or WS_VISIBLE or ES_MULTILINE or ES_AUTOVSCROLL or WS_VSCROLL;
    if not FWordWrap then
      Style := Style or ES_AUTOHSCROLL or WS_HSCROLL;
    if FReadOnly then
      Style := Style or ES_READONLY;
    FRichHandle := CreateWindowExW(WS_EX_CLIENTEDGE, PWideChar(FRichClass), nil,
      Style, 0, 0, ClientWidth, ClientHeight, Handle, 0, HInstance, nil);
    TabStopVal := 64;
    SendMessageW(FRichHandle, EM_SETTABSTOPS, 1, LPARAM(@TabStopVal));
    ApplyFont;
    ApplyColor;
  end;
end;

procedure TRichEdit.DestroyWnd;
begin
  if FRichHandle <> 0 then
  begin
    DestroyWindow(FRichHandle);
    FRichHandle := 0;
  end;
  inherited DestroyWnd;
end;

procedure TRichEdit.Resize;
begin
  inherited Resize;
  if FRichHandle <> 0 then
    MoveWindow(FRichHandle, 0, 0, ClientWidth, ClientHeight, True);
end;

procedure TRichEdit.WndProc(var Message: TLMessage);
begin
  if (Message.Msg = EM_SCROLLCARET) and (FRichHandle <> 0) then
  begin
    Message.Result := SendMessageW(FRichHandle, EM_SCROLLCARET, Message.WParam, Message.LParam);
    Exit;
  end;
  inherited WndProc(Message);
end;

procedure TRichEdit.ApplyFont;
begin
  if FRichHandle <> 0 then
    SendMessageW(FRichHandle, WM_SETFONT, WPARAM(Font.Handle), 1);
end;

procedure TRichEdit.ApplyColor;
begin
  if FRichHandle <> 0 then
    SendMessageW(FRichHandle, EM_SETBKGNDCOLOR, 0, ColorToRGB(Color));
end;

procedure TRichEdit.OnFontChanged(Sender: TObject);
begin
  ApplyFont;
end;

procedure TRichEdit.SetColor(Value: TColor);
begin
  inherited SetColor(Value);
  ApplyColor;
end;

function TRichEdit.GetTextLen: Integer;
begin
  HandleNeeded;
  if FRichHandle <> 0 then
    Result := SendMessageW(FRichHandle, WM_GETTEXTLENGTH, 0, 0)
  else
    Result := 0;
end;

function TRichEdit.GetSelStart: Integer;
var
  StartPos, EndPos: DWORD;
begin
  Result := 0;
  if FRichHandle <> 0 then
  begin
    SendMessageW(FRichHandle, EM_GETSEL, WPARAM(@StartPos), LPARAM(@EndPos));
    Result := StartPos;
  end;
end;

procedure TRichEdit.SetSelStart(const Value: Integer);
begin
  HandleNeeded;
  if FRichHandle <> 0 then
    SendMessageW(FRichHandle, EM_SETSEL, Value, Value);
end;

procedure TRichEdit.SetSelText(const Value: string);
var
  S: string;
  W: WideString;
  p: Integer;
begin
  HandleNeeded;
  if FRichHandle <> 0 then
  begin
    S := StringReplace(Value, #13#10, #13, [rfReplaceAll]);
    S := StringReplace(S, #13, #13#10, [rfReplaceAll]);
    W := UTF8Decode(S);
    SendMessageW(FRichHandle, EM_REPLACESEL, 0, LPARAM(PWideChar(W)));
  end;

  // Keep FLines synchronized for WriteLogToFile
  S := Value;
  while S <> '' do
  begin
    p := Pos(#13, S);
    if p > 0 then
    begin
      FCurrentLine := FCurrentLine + Copy(S, 1, p - 1);
      FLines.Add(FCurrentLine);
      FCurrentLine := '';
      Delete(S, 1, p);
      if (Length(S) > 0) and (S[1] = #10) then
        Delete(S, 1, 1);
    end
    else
    begin
      FCurrentLine := FCurrentLine + S;
      S := '';
    end;
  end;
end;

function TRichEdit.GetLines: TStrings;
begin
  Result := FLines;
end;

procedure TRichEdit.SelectAll;
begin
  if FRichHandle <> 0 then
    SendMessageW(FRichHandle, EM_SETSEL, 0, -1);
end;

procedure TRichEdit.CopyToClipboard;
begin
  if FRichHandle <> 0 then
    SendMessageW(FRichHandle, WM_COPY, 0, 0);
end;

procedure TRichEdit.SetAllTextColor(AColor: TColor);
var
  cf: TCharFormat2W;
begin
  if FRichHandle <> 0 then
  begin
    FillChar(cf, SizeOf(cf), 0);
    cf.cbSize := SizeOf(cf);
    cf.dwMask := CFM_COLOR;
    cf.crTextColor := ColorToRGB(AColor);
    SendMessageW(FRichHandle, EM_SETCHARFORMAT, 4 {SCF_ALL}, LPARAM(@cf));
  end;
end;

{ TApplicationEvents }

procedure TApplicationEvents.SetOnException(const Value: TExceptionEvent);
begin
  FOnException := Value;
  if not (csDesigning in ComponentState) then
    Application.OnException := Value;
end;

{ TJclFileVersionInfo }

constructor TJclFileVersionInfo.Create(const FileName: string);
var
  InfoSize, Handle: DWORD;
  Buffer: Pointer;
  FixedPtr: PVSFixedFileInfo;
  FixedLen: UINT;
begin
  FMajor := '3';
  FMinor := '4';
  FRelease := '0';
  InfoSize := GetFileVersionInfoSize(PChar(FileName), Handle);
  if InfoSize > 0 then
  begin
    GetMem(Buffer, InfoSize);
    try
      if GetFileVersionInfo(PChar(FileName), 0, InfoSize, Buffer) then
      begin
        if VerQueryValue(Buffer, '\', Pointer(FixedPtr), FixedLen) and (FixedLen >= SizeOf(TVSFixedFileInfo)) then
        begin
          FMajor := IntToStr(HiWord(FixedPtr^.dwFileVersionMS));
          FMinor := IntToStr(LoWord(FixedPtr^.dwFileVersionMS));
          FRelease := IntToStr(HiWord(FixedPtr^.dwFileVersionLS));
        end;
      end;
    finally
      FreeMem(Buffer);
    end;
  end;
end;

finalization
  GStackInfoList.Free;

end.
