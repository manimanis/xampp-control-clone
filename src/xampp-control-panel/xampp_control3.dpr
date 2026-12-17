// JCL_DEBUG_EXPERT_INSERTJDBG OFF
program xampp_control3;

{$IFNDEF FPC}
{$R *.dres}
{$ENDIF}

uses
  {$IFDEF FPC}
  Interfaces,
  {$ENDIF}
  Forms,
  Windows,
  ExtCtrls,
  Controls,
  Graphics,
  uMain in 'uMain.pas' {fMain},
  uApache in 'uApache.pas',
  uBaseModule in 'uBaseModule.pas',
  uTools in 'uTools.pas',
  uNetstatTable in 'uNetstatTable.pas',
  uNetstat in 'uNetstat.pas' {fNetstat},
  uConfig in 'uConfig.pas' {fConfig},
  uMySQL in 'uMySQL.pas',
  uProcesses in 'uProcesses.pas',
  uHelp in 'uHelp.pas' {fHelp},
  uServices in 'uServices.pas',
  gnugettext in 'gnugettext.pas',
  uLanguage in 'uLanguage.pas' {fLanguage},
  VersInfo in 'VersInfo.pas',
  uConfigUserDefined in 'uConfigUserDefined.pas' {fConfigUserDefined},
  uLogOptions in 'uLogOptions.pas' {Form1},
  uServiceSettings in 'uServiceSettings.pas' {fServiceSettings},
  uExportDB in 'uExportDB.pas' {fExportDB},
  uArchive in 'uArchive.pas' {fArchive},
  uProcesses_new in 'uProcesses_new.pas';//,
  //uExceptionDialog in 'uExceptionDialog.pas' {ExceptionDialog};

{$IFNDEF FPC}
{$R *.res}
{$ELSE}
{$R xampp_control3_fpc.rc}
{$ENDIF}

var
  SingleInstanceMutex: THandle;
  ExistingWnd: HWND;

begin
  SingleInstanceMutex := CreateMutex(nil, True, 'Local\XAMPP_ControlPanel_SingleInstance');
  if (SingleInstanceMutex <> 0) and (GetLastError = ERROR_ALREADY_EXISTS) then
  begin
    ExistingWnd := FindWindow('TfMain', nil);
    if ExistingWnd <> 0 then
    begin
      ShowWindow(ExistingWnd, SW_RESTORE);
      SetForegroundWindow(ExistingWnd);
    end;
    CloseHandle(SingleInstanceMutex);
    Exit;
  end;
  try
  AddDomainForResourceString('delphi2006_de_en');
  AddDomainForResourceString('xampp_control');
  gnugettext.textdomain('xampp_control');

  TP_GlobalIgnoreClassProperty(TControl, 'HelpKeyword');
  TP_GlobalIgnoreClassProperty(TNotebook, 'Pages');
  TP_GlobalIgnoreClassProperty(TControl, 'ImeName');
  TP_GlobalIgnoreClass(TFont);

  IniFileName := Application.ExeName;
  IniFileName := copy(IniFileName, 1, length(IniFileName) - 3) + 'ini';

  LoadSettings;

  Application.Initialize;
  Application.MainFormOnTaskbar := True;

  if Config.Language = '' then
  begin
    Config.Language := GetSystemLangShort;
    {$IFDEF FPC}
    fLanguage := TfLanguage.Create(nil);
    try
      fLanguage.ShowModal;
    finally
      fLanguage.Free;
      fLanguage := nil;
    end;
    {$ELSE}
    Application.CreateForm(TfLanguage, fLanguage);
    fLanguage.ShowModal;
    fLanguage.Free;
    {$ENDIF}
    SaveSettings;
  end;
  UseLanguage(Config.Language);

  Application.CreateForm(TfMain, fMain);
  Application.CreateForm(TfNetstat, fNetstat);
  Application.CreateForm(TfConfig, fConfig);
  Application.CreateForm(TfHelp, fHelp);
  Application.CreateForm(TfLanguage, fLanguage);
  Application.CreateForm(TfConfigUserDefined, fConfigUserDefined);
  Application.CreateForm(TfLogOptions, fLogOptions);
  Application.CreateForm(TfServiceSettings, fServiceSettings);
  Application.CreateForm(TfExportDB, fExportDB);
  Application.CreateForm(TfArchive, fArchive);
  Application.Run;
  finally
    if SingleInstanceMutex <> 0 then
      CloseHandle(SingleInstanceMutex);
  end;

end.
