unit uExportDB;

interface

uses
  GnuGettext, Windows, Messages, SysUtils, Variants, Classes, Graphics,
  Controls, Forms, Dialogs, StdCtrls, Buttons, ComCtrls, uTools;

type
  TfExportDB = class(TForm)
    lblInfo: TLabel;
    sbDatabases: TScrollBox;
    bRefresh: TButton;
    bSelectAll: TButton;
    bSelectNone: TButton;
    lblUser: TLabel;
    eUser: TEdit;
    lblPass: TLabel;
    ePass: TEdit;
    lblStatus: TLabel;
    pbProgress: TProgressBar;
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
    procedure SetBusyState(Busy: Boolean);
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
  sbDatabases.Color := cModernCardColor;
  sbDatabases.Font.Name := 'Segoe UI';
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
  sbDatabases.Color := GetThemeCardColor;
  sbDatabases.Font.Color := GetThemeTextColor;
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

procedure TfExportDB.SetBusyState(Busy: Boolean);
begin
  bExport.Enabled := not Busy;
  bImport.Enabled := not Busy;
  bCancel.Enabled := not Busy;
  bRefresh.Enabled := not Busy;
  bSelectAll.Enabled := not Busy;
  bSelectNone.Enabled := not Busy;
  lblStatus.Visible := not Busy;
  pbProgress.Visible := Busy;
  if Busy then
    Screen.Cursor := crHourGlass
  else
    Screen.Cursor := crDefault;
  Application.ProcessMessages;
end;

procedure TfExportDB.LoadDatabases;
var
  MysqlExe, Cmd, OutStr, Line: string;
  ExitCode: DWORD;
  SL: TStringList;
  i, DBCount: Integer;
begin
  ClearScrollBoxCheckBoxes(sbDatabases);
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
          AddScrollBoxCheckBox(sbDatabases, Line);
      end;
    finally
      SL.Free;
    end;

    DBCount := CountScrollBoxCheckBoxes(sbDatabases);
    if DBCount = 0 then
      lblStatus.Caption := _('No user databases found.')
    else
      lblStatus.Caption := Format(_('%d database(s) available'), [DBCount]);
    bExport.Enabled := DBCount > 0;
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
begin
  SetAllScrollBoxCheckBoxes(sbDatabases, True);
end;

procedure TfExportDB.bSelectNoneClick(Sender: TObject);
begin
  SetAllScrollBoxCheckBoxes(sbDatabases, False);
end;

procedure TfExportDB.bExportClick(Sender: TObject);
var
  i: Integer;
  SelectedDBs, DumpExe, Cmd, OutStr, DefaultDir: string;
  ExitCode: DWORD;
  SelList: TStringList;
begin
  if not fMain.IsMySQLRunning then
  begin
    MessageDlg(_('MySQL must be running to export or import databases.'), mtWarning, [mbOk], 0);
    Exit;
  end;

  SelList := TStringList.Create;
  try
    GetCheckedScrollBoxItems(sbDatabases, SelList);
    if SelList.Count = 0 then
    begin
      MessageDlg(_('Please select at least one database to export.'), mtWarning, [mbOk], 0);
      Exit;
    end;

    SelectedDBs := '';
    for i := 0 to SelList.Count - 1 do
      SelectedDBs := SelectedDBs + ' "' + SelList[i] + '"';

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

    if SelList.Count = 1 then
      SaveDialog.FileName := SelList[0] + '_' + FormatDateTime('yyyymmdd_hhnnss', Now) + '.sql'
    else
      SaveDialog.FileName := 'export_' + FormatDateTime('yyyymmdd_hhnnss', Now) + '.sql';

    if not SaveDialog.Execute then
      Exit;

    Cmd := '"' + DumpExe + '" -u "' + Trim(eUser.Text) + '" --port=' + IntToStr(Config.ServicePorts.MySQL);
    if ePass.Text <> '' then
      Cmd := Cmd + ' --password="' + ePass.Text + '"';
    Cmd := Cmd + ' --databases' + SelectedDBs + ' --result-file="' + SaveDialog.FileName + '"';

    fMain.AddLog('mysql', Format(_('Exporting database(s): %s'), [Trim(SelectedDBs)]), ltInfo);
    SetBusyState(True);
    try
      if RunCommandCapture(Cmd, OutStr, ExitCode) and (ExitCode = 0) and FileExists(SaveDialog.FileName) then
      begin
        SetBusyState(False);
        fMain.AddLog('mysql', Format(_('Database export saved to "%s"'), [SaveDialog.FileName]));
        MessageDlg(_('Database export completed successfully!'), mtInformation, [mbOk], 0);
        Close;
      end
      else
      begin
        SetBusyState(False);
        fMain.AddLog('mysql', _('Database export failed: ') + Trim(OutStr), ltError);
        MessageDlg(_('Database export failed!') + #13#10 + Trim(OutStr), mtError, [mbOk], 0);
      end;
    finally
      SetBusyState(False);
    end;
  finally
    SelList.Free;
  end;
end;

procedure TfExportDB.ImportDatabaseDialog;
var
  TargetDB, MysqlExe, Cmd, OutStr, DefaultDir: string;
  ExitCode: DWORD;
  SelList: TStringList;
begin
  if not fMain.IsMySQLRunning then
  begin
    MessageDlg(_('MySQL must be running to export or import databases.'), mtWarning, [mbOk], 0);
    Exit;
  end;

  SelList := TStringList.Create;
  try
    GetCheckedScrollBoxItems(sbDatabases, SelList);
    if SelList.Count > 1 then
    begin
      MessageDlg(_('Please select at most one target database for import (or none if the SQL file creates/selects the database).'), mtWarning, [mbOk], 0);
      Exit;
    end;

    if SelList.Count = 1 then
      TargetDB := SelList[0]
    else
      TargetDB := '';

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
    SetBusyState(True);
    try
      if RunCommandCapture(Cmd, OutStr, ExitCode, OpenDialog.FileName) and (ExitCode = 0) then
      begin
        SetBusyState(False);
        fMain.AddLog('mysql', _('Database import completed successfully!'));
        MessageDlg(_('Database import completed successfully!'), mtInformation, [mbOk], 0);
        LoadDatabases;
      end
      else
      begin
        SetBusyState(False);
        fMain.AddLog('mysql', _('Database import failed: ') + Trim(OutStr), ltError);
        MessageDlg(_('Database import failed!') + #13#10 + Trim(OutStr), mtError, [mbOk], 0);
      end;
    finally
      SetBusyState(False);
    end;
  finally
    SelList.Free;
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
