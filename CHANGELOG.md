# Changes

## Unreleased

- Bibles are sorted by what they contain: the Bible list is grouped under Full Bibles, New Testament, Old Testament, With Apocrypha and Partial, with a short description next to each Bible ("OT + NT", "NT", "Psalms + NT", "OT + NT + Apocrypha"...). Tools → Modules has a Contents column. The books of each Bible are looked up once and kept in modules.ini until the file changes.
- Tools → Modules: after sorting by a column, selecting a row or deleting could act on another module.
- Linux (Qt5): the Bible list opens below the box instead of covering the whole screen.

## 6.6.2

- Linux (Qt5): the menu bar and the tab headers follow the color theme. With a dark desktop theme they showed light text on the light Sepia background, and the area next to the search box stayed dark.

## 6.6.1

- Linux: the release build links again (it failed since 6.5 with the Qt5 library of Ubuntu 22.04), so the `.tar.gz` and `.deb` are back on the Releases page.

## 6.6

- Import of e-Sword Bibles:
  - also `.bbli` files (the newer e-Sword format): their HTML is converted, `&amp;` and other entities become real characters, line breaks no longer glue words together, red letter is kept, and interlinear tables become the English words with their Strong's numbers and morphology;
  - Strong's numbers of `.bblx` files are real Strong's tags (they were glued to the words as plain text);
  - broken characters in a module no longer leave whole chapters blank (the reader also skips a verse it cannot load);
  - the language of the module is guessed from its letters (it was empty), titles with a line break are put on one line;
  - in Greek modules the "?" that stood for the ano teleia is shown as "·".
- Bold text in Bibles is shown as bold.
- Linux: `packaging/build-linux.sh` fetches ZeosLib by itself and builds with GTK2 when the `qt5pas` library is not installed.

## 6.5

- Compare tab: a link to the next verse beside the reference moves on to the next verse (then the next chapter and book) without leaving the tab.
- Copy As...: new options to add the translation name (full or abbreviated) to the copied reference.
- Linux: the program is now built with the Qt5 widgetset instead of GTK2 (`packaging/build-linux.sh`; set `LCL_WIDGETSET=gtk2` to get the old build). GTK2 has no dark themes on most current desktops, so menus, toolbars and dialogs stayed light grey next to the program's own dark theme, and combo boxes and fields in the Options window looked empty. The Qt5 build follows the desktop's own Qt theme (qt5ct, Kvantum, ...). It needs the `qt5pas` library (package `qt5pas` on Arch, `libqt5pas1` on Debian and Ubuntu).

## 6.4

- Import of e-Sword Bibles: Modules window -> Import, choose one or more `.bblx` files (usually in `C:\ProgramData\e-Sword`). They are converted and added at once. Modules that e-Sword encrypts (most of those it downloads itself) cannot be imported and are reported as such.

## 6.3

- Runs inside a Flatpak sandbox: data and settings go to the XDG folders there (`~/.var/app/io.github.doonoo.StraitBible`).
- The desktop file and icons are named after the application id (`io.github.doonoo.StraitBible`).

## 6.2

First release with the macOS build working (Apple Silicon `.dmg`), together with the Linux `.tar.gz`/`.deb` and the
Arch packages.

## 6.1

- New macOS build (Apple Silicon `.dmg`, signed ad hoc) and a Linux `.deb`, built automatically by GitHub Actions.
- Packages for Arch Linux (AUR: `straitbible-git`, `straitbible`).
- The RichMemo Cocoa backend follows the Lazarus 4 Cocoa units.

## 6.0 - Strait Bible

The program is now called **Strait Bible** and has a logo of its own, a gate with a scroll behind it. It is based on
Unbound Bible 5.4 by Vladimir Rybant; this is the first version of the new project. Your Bibles, notes and settings from
Unbound Bible are found and used as they are.

**Look**
- Themes: light, dark, sepia, solarized dark, high contrast and your own (editor included); a night theme that switches on
  by itself from 19:00 to 07:00
- On Windows the whole window follows the theme: title bar, menu bar, drop-down menus, tabs, scroll bars, lists, status
  bar, dialogs and the colors of the text
- Your own fonts (Add font), background pictures (cover, stretch, tile, with a visibility slider), text margins,
  justified text, line spacing

**Reading**
- Bookmarks, five highlight colors, your own notes on verses, lists of all of them
- Reading plans: the Bible in a year, the New Testament in 90 days, Psalms and Proverbs in 60 days
- Verse of the day (also on startup), random verse, read aloud (Windows), chapter keys (Ctrl+Left/Right), zoom with
  Ctrl + mouse wheel, full screen (F11), Ctrl+G to go to a verse
- Grey notes of translations such as the Amplified Bible: shown, hidden, or shown when the pointer rests on them
- Compare page: next and previous verse links

**Copying and data**
- Copy Verses: translation name, abbreviated translation name
- Copy chapter, save chapter as text, back up and restore bookmarks, highlights, notes and reading plan
- Settings are saved as soon as they are changed

**Project**
- New name, logo, About box and links; credit to the original author kept; GPL v3
- Files for packaging on Linux (`packaging/`), an optional GitHub build for Linux
