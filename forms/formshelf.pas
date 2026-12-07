unit FormShelf;

interface

uses
  Classes, Graphics, Dialogs, Forms, Controls, ComCtrls, StdCtrls, Buttons, ExtCtrls, Grids,
  SysUtils, LCLIntf, LCLType, LazUtf8, Menus, UnitLib, UnitModule;

type

  { TShelfForm }

  TShelfForm = class(TForm)
    ButtonDelete: TButton;
    ButtonOpen: TButton;
    ButtonExtract: TButton;
    ButtonImport: TButton;
    Images: TImageList;
    LabelFile: TLabel;
    LabelFilename: TLabel;
    LabelTest: TLabel;
    Memo: TMemo;
    PageControl: TPageControl;
    Panel: TPanel;
    BiblesGrid: TStringGrid;
    CommentariesGrid: TStringGrid;
    DictionariesGrid: TStringGrid;
    BiblesSheet: TTabSheet;
    CommentariesSheet: TTabSheet;
    DictionariesSheet: TTabSheet;
    ToggleBox1: TToggleBox;
    ButtonClose: TButton;
    procedure ButtonDeleteClick(Sender: TObject);
    procedure ButtonOpenClick(Sender: TObject);
    procedure ButtonImportClick(Sender: TObject);
    procedure ButtonFolderClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormPaint(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure GridCheckboxToggled(sender: TObject; aCol, aRow: Integer; aState: TCheckboxState);
    procedure GridGetCheckboxState(Sender: TObject; ACol, ARow: Integer; var Value: TCheckboxState);
    procedure GridSelection(Sender: TObject; aCol, aRow: Integer);
    procedure GridGetCellHint(Sender: TObject; aCol, ARow: Integer; var HintText: String);
    procedure PageControlChange(Sender: TObject);
  private
    CurrModule : TModule;
    {$ifdef windows} MemoWidth : integer; {$endif}
    procedure LoadGrids;
    function ActiveGrid: TStringGrid;
    procedure ShowDetails;
  public
    procedure Localize;
  end;

var
  ShelfForm: TShelfForm;

implementation

uses
  UnitTools, UnitUtils, UnitLocal, UnitBible, UnitCommentary,
    UnitDictionary, UnitReference, UnitESword;

{$R *.lfm}

const
  apBible        = 0; // active page
  apCommentaries = 1;
  apDictionaries = 2;

const
  clFavr = 0; // column
  clName = 1;
  clLang = 2;
  clCont = 3; // Bibles only: what the Bible contains (OT + NT, NT, ...)
  clsMax = 4;

procedure TShelfForm.Localize;
begin
  Caption := ' ' + T('Modules');

  BiblesGrid      .Columns[clName].Title.Caption := T('Title');
  BiblesGrid      .Columns[clCont].Title.Caption := T('Contents');
  CommentariesGrid.Columns[clName].Title.Caption := T('Title');
  DictionariesGrid.Columns[clName].Title.Caption := T('Title');

  BiblesSheet      .Caption := T('Bible');
  CommentariesSheet.Caption := T('Commentaries');
  DictionariesSheet.Caption := T('Dictionaries');;

  LabelFile.Caption := T('File Name') + ' : ';
  ButtonOpen.Caption := T('Open');
  ButtonImport.Caption := T('Import');
  ButtonImport.Hint := T('Import Bibles from e-Sword (.bblx)');
  ButtonImport.ShowHint := True;
  ButtonDelete.Caption := T('Delete');
  ButtonClose.Caption := T('Close');
end;

procedure TShelfForm.FormCreate(Sender: TObject);
begin
  CurrModule := nil;
  Application.HintPause := 1;
  LabelFilename.Caption := '';
  {$ifdef windows} MemoWidth := Memo.Width; {$endif}

  {$ifdef linux}
    BiblesGrid.Top := BiblesGrid.Top + 1;
    BiblesGrid.Height := BiblesGrid.Height - 1;
  {$endif}
end;

procedure TShelfForm.FormPaint(Sender: TObject);
begin
  Caption := ' ' + T('Modules');

  ButtonOpen.Enabled := PageControl.ActivePageIndex = apBible;
  ButtonDelete.Caption := T('Delete');

  LabelFilename.Left := LabelFile.Left + LabelFile.Width;
  {$ifdef windows} Memo.Width := MemoWidth - iif(Memo.ScrollBars = ssNone, 10, 0); {$endif}
end;

procedure TShelfForm.FormShow(Sender: TObject);
begin
  LoadGrids;
  GridSelection(BiblesGrid, 1, 1);
end;

//-------------------------------------------------------------------------------------------------
//                                     CheckboxStates
//-------------------------------------------------------------------------------------------------

procedure TShelfForm.GridGetCheckboxState(Sender: TObject; aCol, aRow: Integer; var Value: TCheckboxState);
begin
  if (aRow > 0) and (aCol = 0) then
    Value := iif((Sender as TStringGrid).Cells[aCol, aRow] = '*', cbChecked, cbUnchecked);
end;

//-------------------------------------------------------------------------------------------------
//                                       Actions
//-------------------------------------------------------------------------------------------------

// the module shown in a row (the rows are sorted when a column title is clicked)
function RowModule(Grid: TStringGrid; aRow: integer): TModule;
begin
  Result := nil;
  if (aRow > 0) and (aRow < Grid.RowCount) then Result := TModule(Grid.Objects[clName, aRow]);
end;

procedure TShelfForm.GridCheckboxToggled(Sender: TObject; aCol, aRow: Integer; aState: TCheckboxState);
begin
  if (aCol <> 0) or (aRow <= 0) then Exit;

  if Sender = BiblesGrid then
    begin
      if CurrBible = RowModule(BiblesGrid, aRow) then aState := cbChecked;
      RowModule(BiblesGrid, aRow).favorite := aState = cbChecked
    end;

  if Sender = CommentariesGrid then
    RowModule(CommentariesGrid, aRow).favorite := aState = cbChecked;

  (Sender as TStringGrid).Cells[aCol, aRow] := iif(aState = cbChecked, '*', '');
end;

//-------------------------------------------------------------------------------------------------

procedure TShelfForm.LoadGrids;
var
  Module: TModule;

  procedure Insert(Grid: TStringGrid; const Module: TModule);
  var
    List : TStringArray = [];
  begin
    if Module = nil then Exit;
    SetLength(List,clsMax);

    List[clFavr] := iif(Module.favorite,'*','');
    List[clName] := ' ' + Module.Name;
    List[clLang] := Module.language;
    if Module is TBible then List[clCont] := ' ' + TBible(Module).ContentsTag;
    SetLength(List, Grid.ColCount);

    Grid.InsertRowWithValues(Grid.RowCount, List);
    Grid.Objects[clName, Grid.RowCount - 1] := Module; // rows can be sorted: keep the module with its row
  end;

begin
  BiblesGrid.RowCount := 1;
  CommentariesGrid.RowCount := 1;
  DictionariesGrid.RowCount := 1;

  for Module in Tools.Bibles do Insert(BiblesGrid, Module);
  for Module in Tools.Commentaries do Insert(CommentariesGrid, Module);
  for Module in Tools.Dictionaries do Insert(DictionariesGrid, Module);
end;

function TShelfForm.ActiveGrid: TStringGrid;
begin
  case PageControl.ActivePageIndex of
    apBible        : Result := BiblesGrid;
    apCommentaries : Result := CommentariesGrid;
    apDictionaries : Result := DictionariesGrid;
  end;
end;

procedure TShelfForm.ShowDetails;
begin
  if ActiveGrid.Row < 1 then
    begin
      CurrModule := nil;
      LabelFile.Visible := false;
      LabelFilename.Caption := '';
      Memo.Clear;
      Exit;
    end;

  CurrModule := RowModule(ActiveGrid, ActiveGrid.Row);
  if CurrModule = nil then Exit;

  LabelFilename.Caption := CurrModule.fileName;
  LabelFile.Visible := LabelFilename.Caption <> '';
  Memo.Clear;
  Memo.ScrollBars := ssAutoVertical;
  if Length(CurrModule.info) < 400 then Memo.ScrollBars := ssNone;
  Memo.Lines.Add(CurrModule.info);
  Memo.SelStart := 1;

  ButtonDelete.Enabled := (CurrBible <> CurrModule) and not CurrModule.embedded;
end;

procedure TShelfForm.GridSelection(Sender: TObject; aCol, aRow: Integer);
begin
  ShowDetails;
end;

procedure TShelfForm.GridGetCellHint(Sender: TObject; aCol, aRow: Integer; var HintText: String);
const
  delta = {$ifdef windows} 4 {$else} 6 {$endif};
begin
  HintText := '';
  LabelTest.Visible := True;
  LabelTest.Caption := (Sender as TStringGrid).Cells[aCol, aRow];
  if LabelTest.Width > (Sender as TStringGrid).Columns[aCol].Width - delta then
    HintText := (Sender as TStringGrid).Cells[aCol, aRow];
  LabelTest.Visible := False;
end;

procedure TShelfForm.PageControlChange(Sender: TObject);
begin
  ShowDetails;
end;

procedure TShelfForm.ButtonFolderClick(Sender: TObject);
begin
  CreateDataDirectory;
  OpenFolder(DataPath);
end;

procedure TShelfForm.ButtonDeleteClick(Sender: TObject);
begin
  if QuestionDlg(' ' + T('Confirmation'), T('Do you wish to delete this module?') +
    LineBreak + LineBreak + CurrModule.name + LineBreak, mtWarning,
      [mrYes, T('Delete'), mrCancel, T('Cancel'), 'IsDefault'], 0) <> idYes then Exit;

  if not Tools.DeleteModule(CurrModule) then
    if QuestionDlg(' ' + T('Error'), T('Cannot delete the module.') + LineBreak,
      mtError, [mrCancel, T('Close')], 0) = idCancel then Exit;

  ActiveGrid.DeleteRow(ActiveGrid.Row);
  GridSelection(Sender, BiblesGrid.Col, BiblesGrid.Row);
end;

procedure TShelfForm.ButtonOpenClick(Sender: TObject);
begin
  Tools.SetCurrBible(CurrModule as TBible);
end;

// Bible modules of e-Sword (.bblx, .bbli) are converted to the format of this program and added to the list.
procedure TShelfForm.ButtonImportClick(Sender: TObject);
var
  Dlg : TOpenDialog;
  f, Target, report, line : string;
  Bible, Last : TBible;
  ok, encrypted : integer;
begin
  Dlg := TOpenDialog.Create(Self);
  try
    Dlg.Title := T('Import Bibles from e-Sword (.bblx)');
    Dlg.Filter := 'e-Sword (*.bblx, *.bbli)|*.bblx;*.BBLX;*.bbli;*.BBLI|*.*|*.*';
    Dlg.Options := Dlg.Options + [ofAllowMultiSelect, ofFileMustExist];
    {$ifdef windows}
      if DirectoryExists('C:\ProgramData\e-Sword') then Dlg.InitialDir := 'C:\ProgramData\e-Sword'
      else if DirectoryExists(DocumentsPath + 'eSword') then Dlg.InitialDir := DocumentsPath + 'eSword';
    {$endif}
    if not Dlg.Execute then Exit;

    CreateDataDirectory;
    report := '';
    ok := 0;
    encrypted := 0;
    Last := nil;

    for f in Dlg.Files do
      begin
        line := ExtractFileName(f);
        case ImportESwordBible(f, DataPath, Target) of
          irOk :
            begin
              Inc(ok);
              Bible := Tools.Bibles.AddFile(Target);
              if Bible <> nil then Last := Bible;
            end;
          irEncrypted :
            begin
              Inc(encrypted);
              report += line + ' - ' + T('the text is encrypted by e-Sword and cannot be imported') + LineBreak;
            end;
          irExists   : report += line + ' - ' + T('already imported') + LineBreak;
          irNotModule: report += line + ' - ' + T('not a Bible module') + LineBreak;
          else         report += line + ' - ' + T('cannot be imported') + LineBreak;
        end;
      end;

    LoadGrids;
    if Last <> nil then
      begin
        PageControl.ActivePageIndex := apBible;
        BiblesGrid.Row := Tools.Bibles.IndexOf(Last) + 1;
      end;
    ShowDetails;

    line := T('Imported') + ': ' + ToStr(ok);
    if report <> '' then line += LineBreak + LineBreak + report;
    QuestionDlg(' ' + T('Import'), line, mtInformation, [mrOk, T('Close')], 0);
  finally
    Dlg.Free;
  end;
end;

end.

