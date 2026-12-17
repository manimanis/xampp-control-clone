unit uArchive;

interface

uses
  GnuGettext, Windows, Messages, SysUtils, Variants, Classes, Graphics,
  Controls, Forms, Dialogs, StdCtrls, Buttons, CheckLst, uTools
  {$IFDEF FPC}, zipper{$ENDIF};

type
  TfArchive = class(TForm)
    lblFolders: TLabel;
    clbFolders: TCheckListBox;
    bFoldersAll: TButton;
    bFoldersNone: TButton;
    lblDBs: TLabel;
    clbDatabases: TCheckListBox;
    bDBsAll: TButton;
    bDBsNone: TButton;
    lblUser: TLabel;
    eUser: TEdit;
    lblPass: TLabel;
    ePass: TEdit;
    bRefresh: TButton;
    lblStatus: TLabel;
    cbDeleteAfterArchive: TCheckBox;
    bArchive: TBitBtn;
    bCancel: TBitBtn;
    SaveDialog: TSaveDialog;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormKeyPress(Sender: TObject; var Key: Char);
    procedure bFoldersAllClick(Sender: TObject);
    procedure bFoldersNoneClick(Sender: TObject);
    procedure bDBsAllClick(Sender: TObject);
    procedure bDBsNoneClick(Sender: TObject);
    procedure bRefreshClick(Sender: TObject);
    procedure bArchiveClick(Sender: TObject);
    procedure bCancelClick(Sender: TObject);
  private
    function RunCommandCapture(const CmdLine: string; out OutputStr: string; out ExitCode: DWORD; CaptureStdErr: Boolean = True): Boolean;
    procedure LoadFolders;
    procedure LoadDatabases;
    {$IFDEF FPC}
    procedure AddFolderToZip(AZipper: TZipper; const DiskDir, ArchivePrefix: string);
    {$ENDIF}
    function DeleteDirectoryRecursive(const DirPath: string): Boolean;
  public
  end;

var
  fArchive: TfArchive;

implementation

uses uMain;

{$IFDEF FPC}{$R *.lfm}{$ELSE}{$R *.dfm}{$ENDIF}

procedure TfArchive.FormCreate(Sender: TObject);
begin
  TranslateComponent(Self);
  ApplyModernTheme(Self);
  SetBitBtnIcon(bArchive, bikArchive);
  SetBitBtnIcon(bCancel, bikClose);
end;

procedure TfArchive.FormShow(Sender: TObject);
begin
  ApplyModernTheme(Self);
  clbFolders.Color := GetThemeCardColor;
  clbFolders.Font.Color := GetThemeTextColor;
  clbDatabases.Color := GetThemeCardColor;
  clbDatabases.Font.Color := GetThemeTextColor;
  LoadFolders;
  LoadDatabases;
end;

procedure TfArchive.FormKeyPress(Sender: TObject; var Key: Char);
begin
  if Key = #27 then
  begin
    Key := #0;
    Close;
  end;
end;

function TfArchive.RunCommandCapture(const CmdLine: string; out OutputStr: string; out ExitCode: DWORD; CaptureStdErr: Boolean = True): Boolean;
var
  SA: TSecurityAttributes;
  ReadPipe, WritePipe: THandle;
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

  SA.nLength := SizeOf(TSecurityAttributes);
  SA.bInheritHandle := True;
  SA.lpSecurityDescriptor := nil;

  if not CreatePipe(ReadPipe, WritePipe, @SA, 0) then
    Exit;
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
    if WritePipe <> 0 then
      CloseHandle(WritePipe);
    CloseHandle(ReadPipe);
  end;
end;

procedure TfArchive.LoadFolders;
var
  HtdocsDir: string;
  SR: TSearchRec;
begin
  clbFolders.Items.Clear;
  HtdocsDir := IncludeTrailingPathDelimiter(BaseDir) + 'htdocs';
  if not DirectoryExists(HtdocsDir) then
    Exit;

  if FindFirst(IncludeTrailingPathDelimiter(HtdocsDir) + '*', faDirectory, SR) = 0 then
  begin
    try
      repeat
        if ((SR.Attr and faDirectory) <> 0) and (SR.Name <> '.') and (SR.Name <> '..') then
          clbFolders.Items.Add(SR.Name);
      until FindNext(SR) <> 0;
    finally
      FindClose(SR);
    end;
  end;
end;

procedure TfArchive.LoadDatabases;
var
  MysqlExe, Cmd, OutStr, Line: string;
  ExitCode: DWORD;
  SL: TStringList;
  i: Integer;
begin
  clbDatabases.Items.Clear;
  lblStatus.Caption := '';
  lblStatus.Font.Color := GetThemeMutedColor;

  if not fMain.IsMySQLRunning then
  begin
    lblStatus.Caption := _('MySQL is not running (only folders can be archived).');
    Exit;
  end;

  MysqlExe := BaseDir + 'mysql\bin\mysql.exe';
  if not FileExists(MysqlExe) then
  begin
    lblStatus.Caption := _('mysql.exe not found.');
    Exit;
  end;

  Cmd := '"' + MysqlExe + '" -u "' + Trim(eUser.Text) + '" --port=' + IntToStr(Config.ServicePorts.MySQL);
  if ePass.Text <> '' then
    Cmd := Cmd + ' --password="' + ePass.Text + '"';
  Cmd := Cmd + ' -N -B -e "SHOW DATABASES;"';

  if RunCommandCapture(Cmd, OutStr, ExitCode, False) and (ExitCode = 0) then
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
    lblStatus.Caption := Format(_('%d folder(s), %d database(s) available'), [clbFolders.Items.Count, clbDatabases.Items.Count]);
  end
  else
  begin
    lblStatus.Font.Color := clRed;
    lblStatus.Caption := _('Unable to list MySQL databases.');
  end;
end;

procedure TfArchive.bFoldersAllClick(Sender: TObject);
var
  i: Integer;
begin
  for i := 0 to clbFolders.Items.Count - 1 do
    clbFolders.Checked[i] := True;
end;

procedure TfArchive.bFoldersNoneClick(Sender: TObject);
var
  i: Integer;
begin
  for i := 0 to clbFolders.Items.Count - 1 do
    clbFolders.Checked[i] := False;
end;

procedure TfArchive.bDBsAllClick(Sender: TObject);
var
  i: Integer;
begin
  for i := 0 to clbDatabases.Items.Count - 1 do
    clbDatabases.Checked[i] := True;
end;

procedure TfArchive.bDBsNoneClick(Sender: TObject);
var
  i: Integer;
begin
  for i := 0 to clbDatabases.Items.Count - 1 do
    clbDatabases.Checked[i] := False;
end;

procedure TfArchive.bRefreshClick(Sender: TObject);
begin
  LoadFolders;
  LoadDatabases;
end;

{$IFDEF FPC}
procedure TfArchive.AddFolderToZip(AZipper: TZipper; const DiskDir, ArchivePrefix: string);
var
  SR: TSearchRec;
  FullPath, RelPath: string;
begin
  if FindFirst(IncludeTrailingPathDelimiter(DiskDir) + '*', faAnyFile, SR) = 0 then
  begin
    try
      repeat
        if (SR.Name = '.') or (SR.Name = '..') then
          Continue;
        FullPath := IncludeTrailingPathDelimiter(DiskDir) + SR.Name;
        RelPath := ArchivePrefix + '/' + SR.Name;
        if (SR.Attr and faDirectory) <> 0 then
          AddFolderToZip(AZipper, FullPath, RelPath)
        else
          AZipper.Entries.AddFileEntry(FullPath, RelPath);
      until FindNext(SR) <> 0;
    finally
      FindClose(SR);
    end;
  end;
end;
{$ENDIF}

function TfArchive.DeleteDirectoryRecursive(const DirPath: string): Boolean;
var
  SR: TSearchRec;
  FullPath: string;
begin
  Result := True;
  if not DirectoryExists(DirPath) then
    Exit;
  if FindFirst(IncludeTrailingPathDelimiter(DirPath) + '*', faAnyFile, SR) = 0 then
  begin
    try
      repeat
        if (SR.Name = '.') or (SR.Name = '..') then
          Continue;
        FullPath := IncludeTrailingPathDelimiter(DirPath) + SR.Name;
        if (SR.Attr and faDirectory) <> 0 then
        begin
          if not DeleteDirectoryRecursive(FullPath) then
            Result := False;
        end
        else
        begin
          SetFileAttributes(PChar(FullPath), FILE_ATTRIBUTE_NORMAL);
          if not DeleteFile(FullPath) then
            Result := False;
        end;
      until FindNext(SR) <> 0;
    finally
      FindClose(SR);
    end;
  end;
  SetFileAttributes(PChar(DirPath), FILE_ATTRIBUTE_NORMAL);
  if not RemoveDir(DirPath) then
    Result := False;
end;

procedure TfArchive.bArchiveClick(Sender: TObject);
var
  i, FolderSel, DBSel: Integer;
  DefaultDir, DumpExe, MysqlExe, TempDir, TempSql, Cmd, OutStr, DBName, FolderPath: string;
  ExitCode: DWORD;
  TempFiles: TStringList;
  DeleteErrors: Boolean;
  {$IFDEF FPC}
  Zip: TZipper;
  {$ENDIF}
begin
  FolderSel := 0;
  for i := 0 to clbFolders.Items.Count - 1 do
    if clbFolders.Checked[i] then Inc(FolderSel);

  DBSel := 0;
  for i := 0 to clbDatabases.Items.Count - 1 do
    if clbDatabases.Checked[i] then Inc(DBSel);

  if (FolderSel = 0) and (DBSel = 0) then
  begin
    MessageDlg(_('Please select at least one folder or database to archive.'), mtWarning, [mbOk], 0);
    Exit;
  end;

  if (DBSel > 0) and (not fMain.IsMySQLRunning) then
  begin
    MessageDlg(_('MySQL must be running to export or import databases.'), mtWarning, [mbOk], 0);
    Exit;
  end;

  DefaultDir := BaseDir + 'dbdump';
  if DirectoryExists(DefaultDir) then
    SaveDialog.InitialDir := DefaultDir
  else
    SaveDialog.InitialDir := BaseDir;

  SaveDialog.FileName := 'xampp_archive_' + FormatDateTime('yyyymmdd_hhnnss', Now) + '.zip';
  if not SaveDialog.Execute then
    Exit;

  {$IFDEF FPC}
  TempFiles := TStringList.Create;
  Zip := TZipper.Create;
  try
    Zip.FileName := SaveDialog.FileName;

    // 1. Add selected htdocs folders
    for i := 0 to clbFolders.Items.Count - 1 do
    begin
      if clbFolders.Checked[i] then
        AddFolderToZip(Zip, BaseDir + 'htdocs\' + clbFolders.Items[i], 'htdocs/' + clbFolders.Items[i]);
    end;

    // 2. Dump selected databases to temp .sql files and add to ZIP
    if DBSel > 0 then
    begin
      DumpExe := BaseDir + 'mysql\bin\mysqldump.exe';
      if not FileExists(DumpExe) then
      begin
        MessageDlg(_('mysqldump.exe not found.'), mtError, [mbOk], 0);
        Exit;
      end;

      TempDir := GetTempDir(False);
      for i := 0 to clbDatabases.Items.Count - 1 do
      begin
        if clbDatabases.Checked[i] then
        begin
          DBName := clbDatabases.Items[i];
          TempSql := IncludeTrailingPathDelimiter(TempDir) + DBName + '.sql';
          Cmd := '"' + DumpExe + '" -u "' + Trim(eUser.Text) + '" --port=' + IntToStr(Config.ServicePorts.MySQL);
          if ePass.Text <> '' then
            Cmd := Cmd + ' --password="' + ePass.Text + '"';
          Cmd := Cmd + ' --databases "' + DBName + '" --result-file="' + TempSql + '"';

          if RunCommandCapture(Cmd, OutStr, ExitCode, True) and (ExitCode = 0) and FileExists(TempSql) then
          begin
            TempFiles.Add(TempSql);
            Zip.Entries.AddFileEntry(TempSql, 'databases/' + DBName + '.sql');
          end
          else
          begin
            fMain.AddLog('archive', Format(_('Failed to dump database "%s": %s'), [DBName, Trim(OutStr)]), ltError);
            MessageDlg(Format(_('Failed to dump database "%s"!'), [DBName]) + #13#10 + Trim(OutStr), mtError, [mbOk], 0);
            Exit;
          end;
        end;
      end;
    end;

    fMain.AddLog('archive', Format(_('Creating ZIP archive "%s"...'), [SaveDialog.FileName]), ltInfo);
    Zip.ZipAllFiles;
    fMain.AddLog('archive', Format(_('Archive created successfully: "%s"'), [SaveDialog.FileName]));

    if cbDeleteAfterArchive.Checked then
    begin
      if MessageDlg(
        _('Archive created successfully!') + #13#10#13#10 +
        _('Do you want to delete the archived folders and databases?') + #13#10 +
        _('This action cannot be undone.'),
        mtConfirmation, [mbYes, mbNo], 0) = mrYes then
      begin
        DeleteErrors := False;
        for i := 0 to clbFolders.Items.Count - 1 do
        begin
          if clbFolders.Checked[i] then
          begin
            FolderPath := BaseDir + 'htdocs\' + clbFolders.Items[i];
            if DeleteDirectoryRecursive(FolderPath) then
              fMain.AddLog('archive', Format(_('Deleted folder "%s"'), [clbFolders.Items[i]]))
            else
            begin
              DeleteErrors := True;
              fMain.AddLog('archive', Format(_('Failed to delete folder "%s"'), [clbFolders.Items[i]]), ltError);
            end;
          end;
        end;

        if DBSel > 0 then
        begin
          MysqlExe := BaseDir + 'mysql\bin\mysql.exe';
          for i := 0 to clbDatabases.Items.Count - 1 do
          begin
            if clbDatabases.Checked[i] then
            begin
              DBName := clbDatabases.Items[i];
              Cmd := '"' + MysqlExe + '" -u "' + Trim(eUser.Text) + '" --port=' + IntToStr(Config.ServicePorts.MySQL);
              if ePass.Text <> '' then
                Cmd := Cmd + ' --password="' + ePass.Text + '"';
              Cmd := Cmd + ' -e "DROP DATABASE IF EXISTS `' + DBName + '`;"';
              if RunCommandCapture(Cmd, OutStr, ExitCode, True) and (ExitCode = 0) then
                fMain.AddLog('archive', Format(_('Dropped database "%s"'), [DBName]))
              else
              begin
                DeleteErrors := True;
                fMain.AddLog('archive', Format(_('Failed to drop database "%s": %s'), [DBName, Trim(OutStr)]), ltError);
              end;
            end;
          end;
        end;

        if DeleteErrors then
          MessageDlg(_('Cleanup completed with some errors. Check the log for details.'), mtWarning, [mbOk], 0)
        else
          MessageDlg(_('Archived folders and databases deleted successfully.'), mtInformation, [mbOk], 0);
      end;
    end
    else
      MessageDlg(_('Archive created successfully!'), mtInformation, [mbOk], 0);

    Close;
  finally
    Zip.Free;
    for i := 0 to TempFiles.Count - 1 do
      if FileExists(TempFiles[i]) then
        DeleteFile(TempFiles[i]);
    TempFiles.Free;
  end;
  {$ENDIF}
end;

procedure TfArchive.bCancelClick(Sender: TObject);
begin
  Close;
end;

end.
