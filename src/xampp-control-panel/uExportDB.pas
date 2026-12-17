unit uExportDB;

interface

uses
  GnuGettext, Windows, Messages, SysUtils, Variants, Classes, Graphics,
  Controls, Forms, Dialogs, StdCtrls, Buttons, CheckLst, uTools;

type
  TfExportDB = class(TForm)
    lblInfo: TLabel;
    clbDatabases: TCheckListBox;
    bRefresh: TButton;
    bSelectAll: TButton;
    bSelectNone: TButton;
    lblUser: TLabel;
    eUser: TEdit;
    lblPass: TLabel;
    ePass: TEdit;
    lblStatus: TLabel;
    bExport: TBitBtn;
    bImport: TBitBtn;
    bCancel: TBitBtn;
    SaveDialog: TSaveDialog;
    OpenDialog: TOpenDialog;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormKeyPress(Sender: TObject; var Key: Char);
    procedure bRefreshClick(Sender: TObject);
    procedure bSelectAllClick(Sender: TObject);
    procedure bSelectNoneClick(Sender: TObject);
    procedure bExportClick(Sender: TObject);
    procedure bImportClick(Sender: TObject);
    procedure bCancelClick(Sender: TObject);
  private
    function RunCommandCapture(const CmdLine: string; out OutputStr: string; out ExitCode: DWORD; const InputFile: string = ''; CaptureStdErr: Boolean = True): Boolean;
    procedure LoadDatabases;
  public
    procedure ImportDatabaseDialog;
    procedure ShowExport;
    procedure ShowImport;
  end;

var
  fExportDB: TfExportDB;

implementation

uses uMain;

{$IFDEF FPC}{$R *.lfm}{$ELSE}{$R *.dfm}{$ENDIF}

procedure TfExportDB.FormCreate(Sender: TObject);
begin
  TranslateComponent(Self);
  ApplyModernTheme(Self);
  clbDatabases.Color := cModernCardColor;
  clbDatabases.Font.Name := 'Segoe UI';
  SetBitBtnIcon(bExport, bikExport);
  SetBitBtnIcon(bImport, bikImport);
  SetBitBtnIcon(bCancel, bikClose);
end;

procedure TfExportDB.ShowExport;
begin
  Caption := _('Export DB');
  lblInfo.Caption := _('Select the database(s) to export:');
  bSelectAll.Visible := True;
  bSelectNone.Visible := True;
  bExport.Visible := True;
  bExport.Default := True;
  bImport.Visible := False;
  bImport.Default := False;
  ShowModal;
end;

procedure TfExportDB.ShowImport;
begin
  Caption := _('Import DB');
  lblInfo.Caption := _('Select target database (optional) and import a .sql file:');
  bSelectAll.Visible := False;
  bSelectNone.Visible := False;
  bExport.Visible := False;
  bExport.Default := False;
  bImport.Left := bExport.Left - 18;
  bImport.Width := bExport.Width + 18;
  bImport.Visible := True;
  bImport.Default := True;
  ShowModal;
end;

procedure TfExportDB.FormShow(Sender: TObject);
begin
  ApplyModernTheme(Self);
  clbDatabases.Color := GetThemeCardColor;
  clbDatabases.Font.Color := GetThemeTextColor;
  LoadDatabases;
end;

procedure TfExportDB.FormKeyPress(Sender: TObject; var Key: Char);
begin
  if Key = #27 then
  begin
    Key := #0;
    Close;
  end;
end;

function TfExportDB.RunCommandCapture(const CmdLine: string; out OutputStr: string; out ExitCode: DWORD; const InputFile: string = ''; CaptureStdErr: Boolean = True): Boolean;
var
  SA: TSecurityAttributes;
  ReadPipe, WritePipe, InFileHandle: THandle;
  SI: TStartupInfo;
  PI: TProcessInformation;
  Buffer: array[0..4095] of AnsiChar;
  BytesRead: DWORD;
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

      while ReadFile(ReadPipe, Buffer, SizeOf(Buffer) - 1, BytesRead, nil) and (BytesRead > 0) do
      begin
        SetString(Chunk, Buffer, BytesRead);
        OutputStr := OutputStr + string(Chunk);
      end;

      WaitForSingleObject(PI.hProcess, INFINITE);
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

procedure TfExportDB.LoadDatabases;
var
  MysqlExe, Cmd, OutStr, Line: string;
  ExitCode: DWORD;
  SL: TStringList;
  i: Integer;
begin
  clbDatabases.Items.Clear;
  lblStatus.Caption := '';
  lblStatus.Font.Color := cModernTextMuted;
  bExport.Enabled := False;
  bImport.Enabled := False;

  if not fMain.IsMySQLRunning then
  begin
    lblStatus.Font.Color := clRed;
    lblStatus.Caption := _('MySQL must be running to export or import databases.');
    Exit;
  end;

  MysqlExe := BaseDir + 'mysql\bin\mysql.exe';
  if not FileExists(MysqlExe) then
  begin
    lblStatus.Font.Color := clRed;
    lblStatus.Caption := _('mysql.exe not found.');
    Exit;
  end;

  Cmd := '"' + MysqlExe + '" -u "' + Trim(eUser.Text) + '" --port=' + IntToStr(Config.ServicePorts.MySQL);
  if ePass.Text <> '' then
    Cmd := Cmd + ' --password="' + ePass.Text + '"';
  Cmd := Cmd + ' -N -B -e "SHOW DATABASES;"';

  if RunCommandCapture(Cmd, OutStr, ExitCode, '', False) and (ExitCode = 0) then
  begin
    SL := TStringList.Create;
    try
      SL.Text := OutStr;
      for i := 0 to SL.Count - 1 do
      begin
        Line := Trim(SL[i]);
        if (Line <> '') and
           (Pos('WARNING:', UpperCase(Line)) <> 1) and
           (Pos('ERROR ', UpperCase(Line)) <> 1) and
           (Line <> 'information_schema') and
           (Line <> 'performance_schema') and
           (Line <> 'mysql') and
           (Line <> 'sys') then
          clbDatabases.Items.Add(Line);
      end;
    finally
      SL.Free;
    end;

    if clbDatabases.Items.Count = 0 then
      lblStatus.Caption := _('No user databases found.')
    else
      lblStatus.Caption := Format(_('%d database(s) available'), [clbDatabases.Items.Count]);
    bExport.Enabled := clbDatabases.Items.Count > 0;
    bImport.Enabled := True;
  end
  else
  begin
    lblStatus.Font.Color := clRed;
    lblStatus.Caption := _('Unable to connect to MySQL. Make sure MySQL is running.');
  end;
end;

procedure TfExportDB.bRefreshClick(Sender: TObject);
begin
  LoadDatabases;
end;

procedure TfExportDB.bSelectAllClick(Sender: TObject);
var
  i: Integer;
begin
  for i := 0 to clbDatabases.Items.Count - 1 do
    clbDatabases.Checked[i] := True;
end;

procedure TfExportDB.bSelectNoneClick(Sender: TObject);
var
  i: Integer;
begin
  for i := 0 to clbDatabases.Items.Count - 1 do
    clbDatabases.Checked[i] := False;
end;

procedure TfExportDB.bExportClick(Sender: TObject);
var
  i: Integer;
  SelectedDBs, DumpExe, Cmd, OutStr, DefaultDir: string;
  ExitCode: DWORD;
  CountSel: Integer;
begin
  if not fMain.IsMySQLRunning then
  begin
    MessageDlg(_('MySQL must be running to export or import databases.'), mtWarning, [mbOk], 0);
    Exit;
  end;
  SelectedDBs := '';
  CountSel := 0;
  for i := 0 to clbDatabases.Items.Count - 1 do
  begin
    if clbDatabases.Checked[i] then
    begin
      SelectedDBs := SelectedDBs + ' "' + clbDatabases.Items[i] + '"';
      Inc(CountSel);
    end;
  end;

  if CountSel = 0 then
  begin
    MessageDlg(_('Please select at least one database to export.'), mtWarning, [mbOk], 0);
    Exit;
  end;

  DumpExe := BaseDir + 'mysql\bin\mysqldump.exe';
  if not FileExists(DumpExe) then
  begin
    MessageDlg(_('mysqldump.exe not found.'), mtError, [mbOk], 0);
    Exit;
  end;

  DefaultDir := BaseDir + 'dbdump';
  if DirectoryExists(DefaultDir) then
    SaveDialog.InitialDir := DefaultDir
  else
    SaveDialog.InitialDir := BaseDir;

  if CountSel = 1 then
  begin
    for i := 0 to clbDatabases.Items.Count - 1 do
      if clbDatabases.Checked[i] then
        SaveDialog.FileName := clbDatabases.Items[i] + '_' + FormatDateTime('yyyymmdd_hhnnss', Now) + '.sql';
  end
  else
    SaveDialog.FileName := 'export_' + FormatDateTime('yyyymmdd_hhnnss', Now) + '.sql';

  if not SaveDialog.Execute then
    Exit;

  Cmd := '"' + DumpExe + '" -u "' + Trim(eUser.Text) + '" --port=' + IntToStr(Config.ServicePorts.MySQL);
  if ePass.Text <> '' then
    Cmd := Cmd + ' --password="' + ePass.Text + '"';
  Cmd := Cmd + ' --databases' + SelectedDBs + ' --result-file="' + SaveDialog.FileName + '"';

  fMain.AddLog('mysql', Format(_('Exporting database(s): %s'), [Trim(SelectedDBs)]), ltInfo);
  if RunCommandCapture(Cmd, OutStr, ExitCode) and (ExitCode = 0) and FileExists(SaveDialog.FileName) then
  begin
    fMain.AddLog('mysql', Format(_('Database export saved to "%s"'), [SaveDialog.FileName]));
    MessageDlg(_('Database export completed successfully!'), mtInformation, [mbOk], 0);
    Close;
  end
  else
  begin
    fMain.AddLog('mysql', _('Database export failed: ') + Trim(OutStr), ltError);
    MessageDlg(_('Database export failed!') + #13#10 + Trim(OutStr), mtError, [mbOk], 0);
  end;
end;

procedure TfExportDB.ImportDatabaseDialog;
var
  i, CountSel: Integer;
  TargetDB, MysqlExe, Cmd, OutStr, DefaultDir: string;
  ExitCode: DWORD;
begin
  if not fMain.IsMySQLRunning then
  begin
    MessageDlg(_('MySQL must be running to export or import databases.'), mtWarning, [mbOk], 0);
    Exit;
  end;
  TargetDB := '';
  CountSel := 0;
  for i := 0 to clbDatabases.Items.Count - 1 do
  begin
    if clbDatabases.Checked[i] then
    begin
      TargetDB := clbDatabases.Items[i];
      Inc(CountSel);
    end;
  end;

  if CountSel > 1 then
  begin
    MessageDlg(_('Please select at most one target database for import (or none if the SQL file creates/selects the database).'), mtWarning, [mbOk], 0);
    Exit;
  end;

  MysqlExe := BaseDir + 'mysql\bin\mysql.exe';
  if not FileExists(MysqlExe) then
  begin
    MessageDlg(_('mysql.exe not found.'), mtError, [mbOk], 0);
    Exit;
  end;

  DefaultDir := BaseDir + 'dbdump';
  if DirectoryExists(DefaultDir) then
    OpenDialog.InitialDir := DefaultDir
  else
    OpenDialog.InitialDir := BaseDir;

  if not OpenDialog.Execute then
    Exit;

  Cmd := '"' + MysqlExe + '" -u "' + Trim(eUser.Text) + '" --port=' + IntToStr(Config.ServicePorts.MySQL);
  if ePass.Text <> '' then
    Cmd := Cmd + ' --password="' + ePass.Text + '"';
  if TargetDB <> '' then
    Cmd := Cmd + ' "' + TargetDB + '"';

  fMain.AddLog('mysql', Format(_('Importing SQL file "%s"...'), [ExtractFileName(OpenDialog.FileName)]), ltInfo);
  if RunCommandCapture(Cmd, OutStr, ExitCode, OpenDialog.FileName) and (ExitCode = 0) then
  begin
    fMain.AddLog('mysql', _('Database import completed successfully!'));
    MessageDlg(_('Database import completed successfully!'), mtInformation, [mbOk], 0);
    LoadDatabases;
  end
  else
  begin
    fMain.AddLog('mysql', _('Database import failed: ') + Trim(OutStr), ltError);
    MessageDlg(_('Database import failed!') + #13#10 + Trim(OutStr), mtError, [mbOk], 0);
  end;
end;

procedure TfExportDB.bImportClick(Sender: TObject);
begin
  ImportDatabaseDialog;
end;

procedure TfExportDB.bCancelClick(Sender: TObject);
begin
  Close;
end;

end.
