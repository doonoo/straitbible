unit UnitUtils;

interface

uses
  Classes, Forms, SysUtils, Graphics, FileUtil, Zipper, UnitLib;

const
  ApplicationName = 'Strait Bible';
  LegacyName = 'Unbound Bible';   // the name of the program this one is based on (see README);
                                  // a folder with this name that already exists keeps being used
  ProjectURL = 'https://github.com/doonoo/straitbible';
  OriginalURL = 'https://github.com/vrybant/unboundbible';
  ApplicationVersion = '6.6.2';
  LangDirectory = 'localization';
  Untitled = 'Untitled';
  RecentMax = 10;

var
  ApplicationUpdate : boolean = false;
  IsPortable : boolean = false;

function DataPath: string;
function DatabaseList: TStringArray;
function ConfigFile: string;
function ModulesFile: string;
function HistoryFile: string;

function HomeURL: string;
function DownloadsURL: string;
function IssueURL: string;
function DonateURL: string;
function BibleHubURL(book, chapter, number: integer): string;

procedure CreateDataDirectory;
procedure UnzipDefaultsFiles;

implementation

uses UnitLocal;

const
  BibleHubArray : array [1..66] of string = (
    'genesis','exodus','leviticus','numbers','deuteronomy','joshua','judges','ruth','1_samuel','2_samuel',
    '1_kings','2_kings','1_chronicles','2_chronicles','ezra','nehemiah','esther','job','psalms','proverbs',
    'ecclesiastes','songs','isaiah','jeremiah','lamentations','ezekiel','daniel','hosea','joel','amos',
    'obadiah','jonah','micah','nahum','habakkuk','zephaniah','haggai','zechariah','malachi','matthew',
    'mark','luke','john','acts','romans','1_corinthians','2_corinthians','galatians','ephesians','philippians',
    'colossians','1_thessalonians','2_thessalonians','1_timothy','2_timothy','titus','philemon','hebrews',
    'james','1_peter','2_peter','1_john','2_john','3_john','jude','revelation'
    );

function PortableDataPath: string;
begin
  Result := Application.Location + 'data';
end;

// The folder of the Bibles. People who used "Unbound Bible" before keep their folder (and their
// Bibles, notes and settings); new users get a folder named after this program.
{$ifdef unix}
function InFlatpak: boolean;
begin
  Result := GetEnvironmentVariable('FLATPAK_ID') <> '';
end;

function XdgDir(const EnvName, Fallback: string): string;
begin
  Result := GetEnvironmentVariable(EnvName);
  if Result = '' then Result := GetUserDir + Fallback;
  Result := IncludeTrailingPathDelimiter(Result);
end;
{$endif}

function DataPath: string;
begin
  if IsPortable then
    Result := PortableDataPath
  {$ifdef unix}
  else if InFlatpak then
    Result := XdgDir('XDG_DATA_HOME', '.local/share') + 'straitbible'   // inside the Flatpak sandbox
  {$endif}
  else
    begin
      Result := GetUserDir + ApplicationName;
      if not DirectoryExists(Result) and DirectoryExists(GetUserDir + LegacyName) then
        Result := GetUserDir + LegacyName;
    end;
end;

function DatabaseList: TStringArray;
var
  s, item : string;
const
  ext : array [1..4] of string = ('.unbound','.bbli','.mybible','.SQLite3');
begin
  Result := [];
  for item in GetFileList(DataPath, '*.*') do
    for s in ext do
      if Suffix(s, item) then Result.Add(item);
end;

function GetUnboundBiblesList: TStringArray;
begin
  Result := GetFileList(DataPath, '*.bbl.unbound');
end;

function ConfigPath: string;
begin
  if IsPortable then
    Result := Application.Location + Slash + 'configs'
  {$ifdef unix}
  else if InFlatpak then
    begin
      Result := XdgDir('XDG_CONFIG_HOME', '.config') + 'straitbible';
      ForceDirectories(Result);
    end
  {$endif}
  else
    begin
      {$ifdef windows}
        Result := LocalAppDataPath + ApplicationName;
        if not DirectoryExists(Result) and DirectoryExists(LocalAppDataPath + LegacyName) then
          Result := LocalAppDataPath + LegacyName;
      {$endif}
      {$ifdef unix}
        Result := GetUserDir + '.config/straitbible';
        if not DirectoryExists(Result) and DirectoryExists(GetUserDir + '.config/unboundbible') then
          Result := GetUserDir + '.config/unboundbible';
      {$endif}
    end;
end;

function ConfigFile: string;
begin
  Result := ConfigPath + Slash + 'config.ini';
end;

function ModulesFile: string;
begin
  Result := ConfigPath + Slash + 'modules.ini';
end;

function HistoryFile: string;
begin
  Result := ConfigPath + Slash + 'history.ini';
end;

function ru: string;
begin
  Result := '';
  if (Localization.id = 'ru') or (Localization.id = 'uk') then Result := 'ru';
end;

function HomeURL: string;
begin
  Result := ProjectURL;
end;

function DownloadsURL: string;
begin
  Result := ProjectURL + '/releases';
end;

function IssueURL: string;
begin
  Result := ProjectURL + '/issues';
end;

// Donations go to the author of the program this one is based on.
function DonateURL: string;
begin
  Result := 'https://unboundbible.net/goto/donate' + ru + '.php'
end;

function BibleHubURL(book, chapter, number: integer): string;
begin
  if not (book in [1..66]) then Exit('');
  Result := 'http://biblehub.com/interlinear/' + BibleHubArray[book] + '/';
  Result += ToStr(chapter) + '-' + ToStr(number) + '.htm';
end;

procedure CreateDataDirectory;
begin
  if not DirectoryExists(DataPath) then ForceDirectories(DataPath);
end;

procedure UnzipDefaultsFiles;
var
  UnZipper: TUnZipper;
  List : TStringArray;
  Empty : boolean;
  f, d : string;
begin
  if not DirectoryExists(DataPath) then ForceDirectories(DataPath);

  Empty := GetUnboundBiblesList.IsEmpty;
  if not ApplicationUpdate and not Empty then Exit;

  List := GetFileList(SharePath + 'modules', '*.zip');

  UnZipper := TUnZipper.Create;
  UnZipper.UseUTF8 := True;
  UnZipper.OutputPath := DataPath;

  for f in List do
    begin
      d := DataPath + Slash + ExtractOnlyName(f);
      if not empty and not FileExists(d) then Continue;
      try
        UnZipper.FileName := f;
        UnZipper.UnZipAllFiles;
      except
        //
      end;
    end;

  UnZipper.Free;
end;

initialization
  if DirectoryExists(PortableDataPath) then IsPortable := true;

end.

