unit rmQt5ex;

// Qt5 counterpart of rmGtk2ex: clipboard commands and hiding the text cursor
// for the RichMemo text view. Used when the program is built with the qt5 widgetset.

interface

uses
  qt5, qtwidgets;

procedure Qt5Copy(Handle: PtrUInt);
procedure Qt5Cut(Handle: PtrUInt);
procedure Qt5Paste(Handle: PtrUInt);
procedure Qt5HideCursor(Handle: PtrUInt);

implementation

function GetTextEdit(Handle: PtrUInt): TQtTextEdit;
begin
  Result := nil;
  if Handle = 0 then Exit;
  Result := TQtTextEdit(Handle);
end;

procedure Qt5Copy(Handle: PtrUInt);
var
  Edit : TQtTextEdit;
begin
  Edit := GetTextEdit(Handle);
  if Assigned(Edit) then Edit.Copy;
end;

procedure Qt5Cut(Handle: PtrUInt);
var
  Edit : TQtTextEdit;
begin
  Edit := GetTextEdit(Handle);
  if Assigned(Edit) then Edit.Cut;
end;

procedure Qt5Paste(Handle: PtrUInt);
var
  Edit : TQtTextEdit;
begin
  Edit := GetTextEdit(Handle);
  if Assigned(Edit) then Edit.Paste;
end;

procedure Qt5HideCursor(Handle: PtrUInt);
var
  Edit : TQtTextEdit;
begin
  Edit := GetTextEdit(Handle);
  if Assigned(Edit) then QTextEdit_setCursorWidth(QTextEditH(Edit.Widget), 0);
end;

end.
