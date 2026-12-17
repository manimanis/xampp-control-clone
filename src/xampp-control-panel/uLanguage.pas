unit uLanguage;

interface

uses
  GnuGettext, Windows, Messages, SysUtils, Variants, Classes, Graphics,
  Controls, Forms,
  Dialogs, StdCtrls, Buttons, {$IFNDEF FPC}jpeg,{$ENDIF} ExtCtrls, Registry;

type
  TfLanguage = class(TForm)
    gbOptions: TGroupBox;
    ImgEn: TImage;
    ImgDe: TImage;
    ImgFr: TImage;
    rbEn: TRadioButton;
    rbDe: TRadioButton;
    rbFr: TRadioButton;
    bOkay: TBitBtn;
    bAbort: TBitBtn;
    procedure bOkClick(Sender: TObject);
    procedure FormKeyPress(Sender: TObject; var Key: Char);
    procedure RadioGroup1Click(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure bAbortClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
  private
    OldLang: string;
  public
  end;

var
  fLanguage: TfLanguage;

implementation

uses uTools, uMain;

{$IFDEF FPC}{$R *.lfm}{$ELSE}{$R *.dfm}{$ENDIF}

procedure TfLanguage.bAbortClick(Sender: TObject);
begin
  ModalResult := mrAbort;
end;

procedure TfLanguage.bOkClick(Sender: TObject);
begin
  if rbEn.Checked then
    Config.Language := 'en'
  else if rbDe.Checked then
    Config.Language := 'de'
  else if rbFr.Checked then
    Config.Language := 'fr'
  else
    Config.Language := 'en';
  ModalResult := mrOk;

  if (OldLang <> '') and (OldLang <> Config.Language) then
    MessageDlg(_('Restart application to apply changes!'), mtInformation, [mbOk], 0);
end;

procedure TfLanguage.FormCreate(Sender: TObject);
var
  Bmp: TBitmap;
begin
  TranslateComponent(self);
  ApplyModernTheme(Self);

  Bmp := TBitmap.Create;
  try
    Bmp.SetSize(80, 42);
    Bmp.Canvas.Brush.Color := $00A45500; // #0055A4 (BGR)
    Bmp.Canvas.FillRect(Rect(0, 0, 27, 42));
    Bmp.Canvas.Brush.Color := clWhite;
    Bmp.Canvas.FillRect(Rect(27, 0, 53, 42));
    Bmp.Canvas.Brush.Color := $003541EF; // #EF4135 (BGR)
    Bmp.Canvas.FillRect(Rect(53, 0, 80, 42));
    Bmp.Canvas.Brush.Style := bsClear;
    Bmp.Canvas.Pen.Color := $00E1D5CB;
    Bmp.Canvas.Rectangle(0, 0, 80, 42);
    ImgFr.Picture.Assign(Bmp);
  finally
    Bmp.Free;
  end;
end;

procedure TfLanguage.FormKeyPress(Sender: TObject; var Key: Char);
begin
  if Key = #27 then
  begin
    Key := #0;
    ModalResult := mrAbort;
    Close;
  end;
end;

procedure TfLanguage.FormShow(Sender: TObject);
begin
  OldLang := Config.Language;
  if Config.Language = 'en' then
    rbEn.Checked := true
  else if Config.Language = 'de' then
    rbDe.Checked := true
  else if Config.Language = 'fr' then
    rbFr.Checked := true
  else
    rbEn.Checked := true;
end;

procedure TfLanguage.RadioGroup1Click(Sender: TObject);
begin
  if (Sender = rbEn) or (Sender = ImgEn) then
    rbEn.Checked := true;
  if (Sender = rbDe) or (Sender = ImgDe) then
    rbDe.Checked := true;
  if (Sender = rbFr) or (Sender = ImgFr) then
    rbFr.Checked := true;
end;

end.
