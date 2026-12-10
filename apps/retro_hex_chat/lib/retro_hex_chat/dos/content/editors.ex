# ex_dna:disable-for-next-line a category's own texts: literal gettext data, one module per category
defmodule RetroHexChat.Dos.Content.Editors do
  @moduledoc "The DOS PC's text editors, as the catalogue (`RetroHexChat.Dos.Catalog`) shows them."
  # ex_dna:disable-for-next-line a category's own texts: literal gettext data, one module per category
  use Gettext, backend: RetroHexChat.Gettext

  @doc "The programs, in the order they are shown."
  @spec programs() :: [map()]
  def programs do
    [
      %{
        id: "blocek",
        command: "BLOCEK",
        name: "Blocek",
        tagline: dgettext("dos", "A graphical text editor with Unicode and image viewing"),
        about: [
          dgettext(
            "dos",
            "Blocek is a text editor that runs in a graphics mode, so it can show thousands of Unicode characters instead of the usual 256. It works with UTF-8 and UTF-16 files, has several keyboard layouts and interface languages, and keeps seven separate clipboards."
          ),
          dgettext(
            "dos",
            "It is written in Free Pascal by Laaca, who calls it the only DOS editor with Unicode support. It can also show pictures such as BMP, PCX, GIF, PNG and JPG, and it can make QR codes and bar codes."
          )
        ],
        open: %{
          lines: ["CD C:\\APPS\\BLOCEK", "BLOCEK"],
          note: dgettext("dos", "Add a file name to open that file, for example BLOCEK INFO.TXT.")
        },
        keys: [
          {"F10", dgettext("dos", "Open the main menu")},
          {"F1", dgettext("dos", "New file")},
          {"F3", dgettext("dos", "Open a file")},
          {"F2", dgettext("dos", "Save the file")},
          {"Alt+F3", dgettext("dos", "Close the file")},
          {"Ctrl+F", dgettext("dos", "Search")},
          {"Ctrl+H", dgettext("dos", "Replace")},
          {"Shift+arrows", dgettext("dos", "Select text")},
          {"Ctrl+1 to Ctrl+7", dgettext("dos", "Copy the selection to clipboard 1 to 7")},
          {"Alt+1 to Alt+7", dgettext("dos", "Paste from clipboard 1 to 7")},
          {"Alt+F1", dgettext("dos", "Open the manual (INFO.TXT)")},
          {"Esc", dgettext("dos", "Quit to the prompt")}
        ],
        quit: %{
          key: "Esc",
          action:
            dgettext(
              "dos",
              "Quit to the prompt. With a file open, Blocek asks Really quit? Press Y."
            )
        },
        tips: [
          dgettext("dos", "F1 makes a new file here. The manual is on Alt+F1."),
          dgettext(
            "dos",
            "Left Shift+Alt switches the keyboard layout. The current layout shows at the top right."
          ),
          dgettext("dos", "Right-click a character to see information about it."),
          dgettext("dos", "Open a picture file with F3 to use Blocek as an image viewer.")
        ],
        license: "GNU General Public License"
      },
      %{
        id: "e3",
        command: "E3",
        name: "e3",
        tagline: dgettext("dos", "A tiny editor written in assembly language"),
        about: [
          dgettext(
            "dos",
            "e3 is a very small text editor. On this PC it runs its 16-bit DOS version, which uses WordStar-style keys: you hold Ctrl and press a letter, or Ctrl+K or Ctrl+Q followed by a second letter. When it starts, it shows a help screen and asks for a file name."
          ),
          dgettext(
            "dos",
            "e3 was written by Albrecht Kleine entirely in assembly language, with no C library. The main e3 also runs on Linux, BSD and other systems and can copy the keys of Emacs, Pico, vi and Nedit. The 16-bit DOS version is a smaller relative with WordStar keys only."
          )
        ],
        open: %{
          lines: ["CD C:\\APPS\\E3", "E3"],
          note:
            dgettext(
              "dos",
              "At the FILENAME: prompt, type a file name and press Enter. You can also add the name to the command, for example E3 NOTE.TXT."
            )
        },
        keys: [
          {dpgettext("dos", "key", "Arrow keys"), dgettext("dos", "Move the cursor")},
          {"Ctrl+E / Ctrl+X", dgettext("dos", "Move up / down")},
          {"Ctrl+S / Ctrl+D", dgettext("dos", "Move left / right")},
          {"Ctrl+R / Ctrl+C", dgettext("dos", "Page up / page down")},
          {"Ctrl+Y", dgettext("dos", "Delete the line")},
          {"Ctrl+K B, Ctrl+K K", dgettext("dos", "Mark the start and end of a block")},
          {"Ctrl+K C", dgettext("dos", "Copy the block to the cursor")},
          {"Ctrl+Q F", dgettext("dos", "Find text")},
          {"Ctrl+K S", dgettext("dos", "Save and keep editing")},
          {"Ctrl+K X", dgettext("dos", "Save and exit")},
          {"Ctrl+K Q", dgettext("dos", "Exit without saving")}
        ],
        quit: %{
          key: "Ctrl+K Q",
          action:
            dgettext(
              "dos",
              "Exit to the prompt. At the first FILENAME: prompt, pressing Enter alone also exits."
            )
        },
        tips: [
          dgettext(
            "dos",
            "The start screen lists all the keys. Read it before you type a file name."
          ),
          dgettext(
            "dos",
            "Ctrl+K Q asks SAVE? Y/n if you changed the text. Press N to leave without saving."
          ),
          dgettext("dos", "This DOS version is for small files of up to about 32 KB."),
          dgettext(
            "dos",
            "Ctrl+K and Ctrl+Q are prefixes: hold Ctrl, press K, then press the second letter."
          )
        ],
        license: "GNU General Public License, Version 2"
      },
      %{
        id: "elvis",
        command: "ELVIS",
        name: "Elvis",
        tagline: dgettext("dos", "A free clone of vi, the classic Unix editor"),
        about: [
          dgettext(
            "dos",
            "Elvis is a text editor that works like vi, the standard editor on Unix systems. It has a Normal mode where keys are commands and an input mode where keys become text. It adds many extras, such as several windows, syntax colors and a built-in help with links."
          ),
          dgettext(
            "dos",
            "Elvis was written by Steve Kirkendall and is free, with its source code available. Its documentation calls it a superset of vi. This is version 2.2. It can even show HTML pages in a formatted view."
          )
        ],
        open: %{
          lines: ["CD C:\\APPS\\ELVIS", "ELVIS"],
          note:
            dgettext("dos", "Add a file name to open that file, for example ELVIS README.HTM.")
        },
        keys: [
          {"i", dgettext("dos", "Insert text before the cursor")},
          {"Esc", dgettext("dos", "Stop inserting and go back to command mode")},
          {"h j k l", dgettext("dos", "Move left, down, up, right")},
          {"x", dgettext("dos", "Delete the character under the cursor")},
          {"u", dgettext("dos", "Undo")},
          {"/text", dgettext("dos", "Search forward for text")},
          {":w FILE.TXT", dgettext("dos", "Save to a file (then press Enter)")},
          {"ZZ", dgettext("dos", "Save and exit")},
          {":q!", dgettext("dos", "Exit without saving (then press Enter)")},
          {":help", dgettext("dos", "Open the online manual (then press Enter)")}
        ],
        quit: %{
          key: ":q!",
          action: dgettext("dos", "Press Esc, type :q! and press Enter to leave without saving")
        },
        tips: [
          dgettext("dos", "Press Esc whenever you are not sure which mode you are in."),
          dgettext("dos", "All commands that start with a colon end with Enter."),
          dgettext(
            "dos",
            "Type :help to read the full manual inside Elvis. It has links you can follow."
          ),
          dgettext(
            "dos",
            "Open README.HTM in the Elvis folder to see Elvis display an HTML page."
          )
        ],
        license: "Clarified Artistic License"
      },
      %{
        id: "fed",
        command: "FED",
        name: "FED",
        tagline: dgettext("dos", "A folding text editor for programmers"),
        about: [
          dgettext(
            "dos",
            "FED is a fast text editor with color syntax highlighting and pull-down menus. It can fold blocks of text out of sight based on their indentation, which helps when you read long programs. It also has undo and redo, search as you type, keystroke macros and a hex mode for binary files."
          ),
          dgettext(
            "dos",
            "FED was written by Shawn Hargreaves. It began in 1994 on the Atari ST and was ported to DOS later that year. Robert Riebisch maintains the DOS version. It even hides a small falling blocks game and a screensaver."
          )
        ],
        open: %{
          lines: ["CD C:\\APPS\\FED", "FED"],
          note: dgettext("dos", "Add a file name to open that file, for example FED README.TXT.")
        },
        keys: [
          {"Alt+letter", dgettext("dos", "Open a menu, for example Alt+F for File")},
          {"Ctrl+O", dgettext("dos", "Open a file")},
          {"Ctrl+C", dgettext("dos", "Close the current file")},
          {"Ctrl+X", dgettext("dos", "Cut the line or marked block")},
          {"F9", dgettext("dos", "Copy")},
          {"Ctrl+Y", dgettext("dos", "Paste")},
          {"Ctrl+Backspace", dgettext("dos", "Undo")},
          {"F10", dgettext("dos", "Redo")},
          {"Ctrl+S", dgettext("dos", "Search and replace")},
          {"Ctrl+F", dgettext("dos", "Fold or unfold a block")},
          {"F1", dgettext("dos", "Help")},
          {"Ctrl+Q", dgettext("dos", "Quit to the prompt")}
        ],
        quit: %{
          key: "Ctrl+Q",
          action: dgettext("dos", "Quit to the prompt. FED asks first if a file has changed.")
        },
        tips: [
          dgettext(
            "dos",
            "Hold Shift and move with the arrow keys to select text. Esc cancels the selection."
          ),
          dgettext("dos", "Ctrl+Z saves all changed files and quits in one step."),
          dgettext(
            "dos",
            "In the help, move the cursor to a topic and press Ctrl+F to open it. Ctrl+C leaves the help."
          ),
          dgettext("dos", "Press Ctrl+J to play the built-in falling blocks game.")
        ],
        license: "GNU General Public License, Version 2"
      },
      %{
        id: "freemacs",
        command: "EMACS",
        name: "Freemacs",
        tagline: dgettext("dos", "A small Emacs-style editor for DOS"),
        about: [
          dgettext(
            "dos",
            "Freemacs is a text editor that works like GNU Emacs. You give commands with Ctrl and Alt key combinations, such as Ctrl+X Ctrl+S to save. Most of the editor is written in MINT, a small string language, so you can change almost everything about it."
          ),
          dgettext(
            "dos",
            "Freemacs was written by Russell Nelson. Its README says it is the only PC editor that tries to be like GNU Emacs. Later Russell allowed the code to be released under the GNU GPL, and Jim Hall prepared that release for FreeDOS."
          )
        ],
        open: %{
          lines: ["CD C:\\APPS\\EMACS", "EMACS"],
          note:
            dgettext(
              "dos",
              "The first time, Freemacs asks if it should build its .ED files. Press Y and wait, then type EMACS again. The second run finishes the help files."
            )
        },
        keys: [
          {"Ctrl+F / Ctrl+B", dgettext("dos", "Move forward / back one character")},
          {"Ctrl+N / Ctrl+P", dgettext("dos", "Move to the next / previous line")},
          {"Ctrl+A / Ctrl+E", dgettext("dos", "Go to the start / end of the line")},
          {"Ctrl+V / Alt+V", dgettext("dos", "Page down / page up")},
          {"Ctrl+K", dgettext("dos", "Cut to the end of the line")},
          {"Ctrl+Y", dgettext("dos", "Paste what you cut")},
          {"Ctrl+S", dgettext("dos", "Search as you type")},
          {"Ctrl+X Ctrl+F", dgettext("dos", "Open a file")},
          {"Ctrl+X Ctrl+S", dgettext("dos", "Save the file")},
          {"F1", dgettext("dos", "Help")},
          {"Ctrl+X Ctrl+C", dgettext("dos", "Exit to the prompt")}
        ],
        quit: %{
          key: "Ctrl+X Ctrl+C",
          action:
            dgettext(
              "dos",
              "Exit to the prompt. Freemacs asks to save if you changed something. At the first-run build question, pressing N also exits."
            )
        },
        tips: [
          dgettext(
            "dos",
            "In the key names, Ctrl+X Ctrl+S means: hold Ctrl and press X, then hold Ctrl and press S."
          ),
          dgettext("dos", "Freemacs has no undo, so save often."),
          dgettext("dos", "It cannot edit files larger than 64 KB."),
          dgettext("dos", "The opening screen tells you how to reach the help.")
        ],
        license: "GNU General Public License, Version 1"
      },
      %{
        id: "mbedit",
        command: "MBEDIT",
        name: "MBEDIT",
        tagline: dgettext("dos", "A full screen editor with a calculator and hex mode"),
        about: [
          dgettext(
            "dos",
            "MBEDIT is a full screen text editor without pull-down menus. You press one letter for a command, for example I to start inserting text. It also has an online calculator, a command history, macros and a hex editor."
          ),
          dgettext(
            "dos",
            "Michael Braun started MBEDIT in 1992 because he worked on many different computers and wanted one editor that ran on all of them. Its keys follow Intel's Aedit editor."
          )
        ],
        open: %{
          lines: ["CD C:\\APPS\\MBEDIT", "MBEDIT"],
          note: dgettext("dos", "Add a file name to open that file, for example MBEDIT NOTE.TXT.")
        },
        keys: [
          {"I", dgettext("dos", "Insert mode: typed text is inserted")},
          {"X", dgettext("dos", "Exchange mode: typed text overwrites")},
          {"Esc", dgettext("dos", "Back to command mode")},
          {dpgettext("dos", "key", "Arrow keys"), dgettext("dos", "Move the cursor in any mode")},
          {"F", dgettext("dos", "Find text forward")},
          {"Ctrl+Z", dgettext("dos", "Delete the whole line")},
          {"Ctrl+U", dgettext("dos", "Undo the last line delete")},
          {"C", dgettext("dos", "Open the calculator")},
          {"F1", dgettext("dos", "Help screen with all commands")},
          {"Q → E", dgettext("dos", "Save the file and exit")},
          {"Q → A", dgettext("dos", "Exit without saving")}
        ],
        quit: %{
          key: "Q → A",
          action: dgettext("dos", "In command mode, press Q then A to leave without saving")
        },
        tips: [
          dgettext(
            "dos",
            "Commands only work in command mode. Press Esc first if you were typing text."
          ),
          dgettext(
            "dos",
            "If the file has changes, Q A asks: press Y to leave anyway, N to stay, or W to save and leave."
          ),
          dgettext("dos", "You can start MBEDIT with no file just to use the calculator."),
          dgettext("dos", "Press Esc or Ctrl+C to cancel any command you started.")
        ],
        license: "GNU General Public License, Version 2"
      },
      %{
        id: "mined",
        command: "MINED",
        name: "MinEd",
        tagline: dgettext("dos", "A text editor with strong Unicode support"),
        about: [
          dgettext(
            "dos",
            "MinEd is a text editor with pull-down menus, mouse support and no modes, so you can just start typing. It is known for its very complete Unicode and CJK support, and it has helpers for typing accented letters and special characters."
          ),
          dgettext(
            "dos",
            "Its roots go back to an editor for Minix by Michiel Huisjes. Achim Mueller brought it to Unix, and Thomas Wolff develops it today. Its help says it was the first editor with Unicode support in a plain text terminal."
          )
        ],
        open: %{
          lines: ["MINED"],
          note: dgettext("dos", "Add a file name to open that file, for example MINED NOTE.TXT.")
        },
        keys: [
          {"F10", dgettext("dos", "Open the pull-down menu")},
          {"Alt+F", dgettext("dos", "Open the File menu")},
          {"F2", dgettext("dos", "Save the file")},
          {"F3", dgettext("dos", "Open another file")},
          {"F7 / F8", dgettext("dos", "Search")},
          {"F9", dgettext("dos", "Search again")},
          {"Home / End (right keypad)", dgettext("dos", "Set a mark / copy from the mark")},
          {"Insert", dgettext("dos", "Paste")},
          {"F1", dgettext("dos", "Help")},
          {"Esc Esc", dgettext("dos", "Save if needed and exit")},
          {"Esc → Q", dgettext("dos", "Exit without saving")}
        ],
        quit: %{
          key: "Esc → Q",
          action: dgettext("dos", "Exit to the prompt. MinEd asks first if the text was changed.")
        },
        tips: [
          dgettext("dos", "There are no modes: what you type goes straight into the text."),
          dgettext(
            "dos",
            "Many commands start with Esc followed by a letter, for example Esc then H for help."
          ),
          dgettext("dos", "Press F1 twice to see a quick list of the function keys."),
          dgettext(
            "dos",
            "MinEd will not leave a changed text without saving or asking you first."
          )
        ],
        license: "GNU General Public License, Version 3"
      },
      %{
        id: "msedit",
        command: "MSEDIT",
        name: "MSEdit",
        tagline: dgettext("dos", "A small editor that looks like the classic DOS EDIT"),
        about: [
          dgettext(
            "dos",
            "MSEdit, short for Mateusz's Saucy Editor, is a simple full screen text editor with a menu bar. It looks and works much like the classic DOS EDIT. You can keep up to 9 files open and switch between them from the Window menu."
          ),
          dgettext(
            "dos",
            "Mateusz Viste wrote it in 2008 in FreeBASIC because he missed the editor he had used for years. It also has an FB mode for compiling and running FreeBASIC programs from inside the editor."
          )
        ],
        open: %{
          lines: ["MSEDIT"],
          note: dgettext("dos", "Add a file name to open that file, for example MSEDIT NOTE.TXT.")
        },
        keys: [
          {"Alt", dgettext("dos", "Press and release to select the menu bar")},
          {"Enter", dgettext("dos", "Open the selected menu or run the selected item")},
          {"← / →", dgettext("dos", "Move between menus")},
          {"Esc", dgettext("dos", "Close the menu")},
          {dpgettext("dos", "key", "Arrow keys"), dgettext("dos", "Move the cursor in the text")},
          {"PgUp / PgDn", dgettext("dos", "Move one page")},
          {"Ctrl+↑ / Ctrl+↓", dgettext("dos", "Scroll without moving the cursor")},
          {"F2", dgettext("dos", "About MSEdit")}
        ],
        quit: %{
          key: "Alt → Enter → X",
          action:
            dgettext(
              "dos",
              "Tap Alt alone to reach the menu bar, press Enter to open File, then X for Exit"
            )
        },
        tips: [
          dgettext("dos", "Exit does not ask to save. Use File, Save before you leave."),
          dgettext("dos", "Save as and Open ask you to type a file name and press Enter."),
          dgettext(
            "dos",
            "Many menu items, like Find and Copy, are not finished yet and show a short notice."
          ),
          dgettext("dos", "The program needs a screen at least 80 columns wide.")
        ],
        license: "GNU General Public License, Version 2"
      },
      %{
        id: "ospedit",
        command: "OSPEDIT",
        name: "OSPlus Text Editor",
        tagline: dgettext("dos", "A friendly editor with windows, menus and a calculator"),
        about: [
          dgettext(
            "dos",
            "OSPlus Text Editor is a friendly editor with pull-down menus, a status bar and overlapping windows, in the style of Turbo Vision programs. You can open several files, tile or cascade their windows, and use a small calculator. It can also open Rich Text (RTF) and Windows Write files through converters."
          ),
          dgettext(
            "dos",
            "It was written by Owen Rudge between 2000 and 2005, first as closed source and later as open source. This PC runs the real mode DOS version."
          )
        ],
        open: %{
          lines: ["OSPEDIT"],
          note:
            dgettext("dos", "Add a file name to open that file, for example OSPEDIT NOTE.TXT.")
        },
        keys: [
          {"F10", dgettext("dos", "Open the menu bar")},
          {"F3", dgettext("dos", "Open a file")},
          {"F2", dgettext("dos", "Save the file")},
          {"Alt+F3", dgettext("dos", "Close the window")},
          {"Shift+Del", dgettext("dos", "Cut")},
          {"Ctrl+Ins", dgettext("dos", "Copy")},
          {"Shift+Ins", dgettext("dos", "Paste")},
          {"F5", dgettext("dos", "Zoom the window")},
          {"F6", dgettext("dos", "Go to the next window")},
          {"Alt+X", dgettext("dos", "Exit to the prompt")}
        ],
        quit: %{
          key: "Alt+X",
          action: dgettext("dos", "Exit to the prompt. It asks to save files that changed.")
        },
        tips: [
          dgettext("dos", "The bottom line shows the most useful keys at all times."),
          dgettext("dos", "Use File, New to start an empty document."),
          dgettext("dos", "The first menu has a Calculator and a DOS Shell."),
          dgettext("dos", "Undo, Find and Replace are in the Edit and Search menus.")
        ],
        license: "GNU General Public License, Version 2"
      },
      %{
        id: "pico",
        command: "PICO",
        name: "Pico",
        tagline: dgettext("dos", "A simple editor with its commands shown on screen"),
        about: [
          dgettext(
            "dos",
            "Pico is a very simple text editor. As you type, the characters go straight into the text, and the main commands are always listed at the bottom of the screen. It can justify paragraphs, search, cut and paste lines, and browse files."
          ),
          dgettext(
            "dos",
            "Pico was made at the University of Washington by Michael Seibel and Laurence Lundblade as the message composer of the Pine email program. It was first derived from MicroEmacs 3.6. This DOS version, taken from Pine 3.96, was ported by Tim Van Holder."
          )
        ],
        open: %{
          lines: ["PICO"],
          note: dgettext("dos", "Add a file name to open that file, for example PICO NOTE.TXT.")
        },
        keys: [
          {"Ctrl+G", dgettext("dos", "Get help")},
          {"Ctrl+O", dgettext("dos", "Write out (save) the file")},
          {"Ctrl+R", dgettext("dos", "Read a file into the text")},
          {"Ctrl+W", dgettext("dos", "Where is (search)")},
          {"Ctrl+Y / Ctrl+V", dgettext("dos", "Previous page / next page")},
          {"Ctrl+K", dgettext("dos", "Cut the line")},
          {"Ctrl+U", dgettext("dos", "Uncut (paste)")},
          {"Ctrl+J", dgettext("dos", "Justify the paragraph")},
          {"Ctrl+C", dgettext("dos", "Show the cursor position")},
          {"Ctrl+X", dgettext("dos", "Exit to the prompt")}
        ],
        quit: %{
          key: "Ctrl+X",
          action:
            dgettext("dos", "Exit to the prompt. Pico asks to save if you changed the text.")
        },
        tips: [
          dgettext("dos", "In the bottom menu, ^ means the Ctrl key. ^X is Ctrl+X."),
          dgettext(
            "dos",
            "Mark a block with Ctrl+^, move the cursor, then press Ctrl+K to cut it."
          ),
          dgettext(
            "dos",
            "If your keyboard loses a Ctrl key, press Esc twice and then the letter."
          ),
          dgettext("dos", "Searches do not care about upper or lower case.")
        ],
        license: "GNU General Public License"
      },
      %{
        id: "setedit",
        command: "SETEDIT",
        name: "SETEDIT",
        tagline: dgettext("dos", "A programmer's editor in the style of Borland's IDE"),
        about: [
          dgettext(
            "dos",
            "SETEDIT is a powerful editor made for programmers, with windows, menus, syntax colors, macros and a built-in help reader. It was designed to feel like the Borland C++ IDE editor and supports many WordStar and CUA keys."
          ),
          dgettext(
            "dos",
            "It was written by Salvador Eduardo Tropea in Argentina, starting in 1996, with some code from Robert Hoehne. Its look is close to RHIDE, a programming environment for the DJGPP compiler."
          )
        ],
        open: %{
          lines: ["SETEDIT"],
          note:
            dgettext(
              "dos",
              "When it starts, an About box and then a Tip of the day appear. Press Enter to close each one."
            )
        },
        keys: [
          {"F3", dgettext("dos", "Open a file")},
          {"F2", dgettext("dos", "Save the file")},
          {"Alt+Backspace", dgettext("dos", "Undo")},
          {"Shift+arrows", dgettext("dos", "Select text")},
          {"Shift+Del / Ctrl+Ins / Shift+Ins", dgettext("dos", "Cut / copy / paste")},
          {"Ctrl+Q F", dgettext("dos", "Find")},
          {"Ctrl+L", dgettext("dos", "Search again")},
          {"F5", dgettext("dos", "Zoom the window")},
          {"F6", dgettext("dos", "Next window")},
          {"Alt+F3", dgettext("dos", "Close the window")},
          {"F1", dgettext("dos", "Help")},
          {"Alt+X", dgettext("dos", "Exit to the prompt")}
        ],
        quit: %{
          key: "Alt+X",
          action:
            dgettext("dos", "Exit to the prompt. It asks about each window with unsaved changes.")
        },
        tips: [
          dgettext("dos", "Undo can take back up to 32 changes."),
          dgettext("dos", "The help (F1) is a full manual you can browse inside the editor."),
          dgettext(
            "dos",
            "Alt+Q is a different exit that also deletes backup and desktop files in the folder, after asking."
          ),
          dgettext("dos", "Starting it may take a few seconds on this PC.")
        ],
        license: "GNU General Public License, Version 2"
      },
      %{
        id: "tde",
        command: "TDER",
        name: "TDE",
        tagline: dgettext("dos", "A public domain editor for text and binary files"),
        about: [
          dgettext(
            "dos",
            "TDE, the Thomson-Davis Editor, is a fast editor for text and binary files. It can open many files in split windows, mark lines, streams or boxes of text, and color the syntax of programs. It also has a pull-down menu and a read-only viewer mode."
          ),
          dgettext(
            "dos",
            "It grew from an editor written by Douglas Thomson around 1989 and 1990. Frank Davis turned it into TDE, and Jason Hood maintained it for many years. TDE is in the public domain, so anyone may use it freely. This PC runs the 16-bit DOS version."
          )
        ],
        open: %{
          lines: ["TDER"],
          note:
            dgettext(
              "dos",
              "Without a file name, TDE shows its help and asks for a file. Type a name and press Enter, or press Enter alone for a list of files."
            )
        },
        keys: [
          {"Ctrl+\\", dgettext("dos", "Open the pull-down menu")},
          {"F1", dgettext("dos", "Help")},
          {"F2", dgettext("dos", "Save the file")},
          {"Shift+F4", dgettext("dos", "Open another file")},
          {"Alt+F1", dgettext("dos", "Directory list")},
          {"Alt+L / Alt+B / Alt+X", dgettext("dos", "Mark a line / box / stream block")},
          {"Alt+U", dgettext("dos", "Unmark the block")},
          {"Alt+Backspace", dgettext("dos", "Undo")},
          {"Shift+F5", dgettext("dos", "Find text")},
          {"F5", dgettext("dos", "Find the next match")},
          {"Esc", dgettext("dos", "Abort the current command")},
          {"F3", dgettext("dos", "Quit the current file")}
        ],
        quit: %{
          key: "F3",
          action:
            dgettext(
              "dos",
              "Quit the file; quitting the last file returns to the prompt. At the first file name prompt, Esc exits."
            )
        },
        tips: [
          dgettext(
            "dos",
            "The first help screen shows the keys. # means Shift, @ means Alt and ^ means Ctrl."
          ),
          dgettext("dos", "Alt+X marks a stream block here. It does not exit."),
          dgettext("dos", "F3 and Alt+Q quit a file. TDE asks if you want to save changes."),
          dgettext("dos", "F8 and F9 split the screen to see two places at once.")
        ],
        license: "Public Domain"
      },
      %{
        id: "vim",
        command: "VIM",
        name: "Vim",
        tagline: dgettext("dos", "The famous modal editor from the Unix world"),
        about: [
          dgettext(
            "dos",
            "Vim is a powerful text editor that you drive entirely from the keyboard. It has modes: in Normal mode letters are commands, and in Insert mode letters become text. It takes some practice, but people who learn it can edit very fast."
          ),
          dgettext(
            "dos",
            "Vim means Vi IMproved. It is an almost compatible version of vi, the classic Unix editor, and it is based on an earlier clone called Stevie. Most of Vim was written by Bram Moolenaar. This is version 7.3, the 32-bit DOS build."
          )
        ],
        open: %{
          lines: ["VIM"],
          note: dgettext("dos", "Add a file name to open that file, for example VIM NOTES.TXT.")
        },
        keys: [
          {"i", dgettext("dos", "Start Insert mode to type text")},
          {"Esc", dgettext("dos", "Go back to Normal mode")},
          {"h j k l", dgettext("dos", "Move left, down, up, right (arrow keys work too)")},
          {"x", dgettext("dos", "Delete the character under the cursor")},
          {"dd", dgettext("dos", "Delete the whole line")},
          {"u", dgettext("dos", "Undo")},
          {":w FILE.TXT", dgettext("dos", "Save to a file (then press Enter)")},
          {"ZZ", dgettext("dos", "Save and exit")},
          {":q!", dgettext("dos", "Exit without saving (then press Enter)")},
          {":help", dgettext("dos", "Open the built-in help (then press Enter)")}
        ],
        quit: %{
          key: ":q!",
          action: dgettext("dos", "Press Esc, type :q! and press Enter to leave without saving")
        },
        tips: [
          dgettext(
            "dos",
            "If you are lost, press Esc once or twice. That always takes you back to Normal mode."
          ),
          dgettext(
            "dos",
            "Commands that start with a colon appear on the bottom line. Press Enter to run them."
          ),
          dgettext("dos", "When you are in Insert mode, the bottom line shows -- INSERT --."),
          dgettext(
            "dos",
            "Type :help followed by a word, for example :help x, to read about one command."
          ),
          dgettext("dos", "Vim has a step-by-step tutor. Type :help tutor to read how it works.")
        ],
        license: "Vim License (charityware, see UGANDA.TXT)"
      },
      %{
        id: "edit",
        command: "EDIT",
        name: "FreeDOS Edit",
        tagline: dgettext("dos", "The standard FreeDOS text editor, with menus"),
        about: [
          dgettext(
            "dos",
            "Edit is the everyday text editor of FreeDOS. It has a menu bar, windows and a mouse pointer, so it feels like a simple notepad. You can open several files at once, each in its own window."
          ),
          dgettext(
            "dos",
            "Edit is a free clone of the MS-DOS editor, built on the D-Flat window library first published by Dr. Dobb's Journal. Shaun Raven, Joe Cosentino, Eric Auer and others improved it over many versions, and Aitor Santamaria maintains it."
          )
        ],
        open: %{
          lines: ["EDIT"],
          note: dgettext("dos", "Add a file name to open that file, for example EDIT README.TXT.")
        },
        keys: [
          {"F10 / Alt", dgettext("dos", "Open the menu bar")},
          {"Alt+letter", dgettext("dos", "Open the menu with that highlighted letter")},
          {"Ctrl+N", dgettext("dos", "New file")},
          {"Ctrl+O", dgettext("dos", "Open a file")},
          {"Ctrl+S", dgettext("dos", "Save the file")},
          {"Shift+arrows", dgettext("dos", "Mark a block of text")},
          {"Ctrl+X / Ctrl+C / Ctrl+V", dgettext("dos", "Cut, copy and paste the marked block")},
          {"Ctrl+F", dgettext("dos", "Find text")},
          {"F3", dgettext("dos", "Find the next match")},
          {"Ins", dgettext("dos", "Switch between insert and overwrite")},
          {"F1", dgettext("dos", "Help for the part you are using")},
          {"Alt+X", dgettext("dos", "Exit to the prompt")}
        ],
        quit: %{
          key: "Alt+X",
          action:
            dgettext("dos", "Exit to the prompt. Edit asks first if a file has unsaved changes.")
        },
        tips: [
          dgettext(
            "dos",
            "Press Alt or F10 and use the arrow keys to explore the menus. The status bar at the bottom explains each item."
          ),
          dgettext("dos", "The Utilities menu has a calendar and an ASCII table."),
          dgettext(
            "dos",
            "Use EDIT /R FILE.TXT to open a file read-only, so you cannot change it by mistake."
          ),
          dgettext("dos", "The Help menu has a Keys help page with all the shortcuts.")
        ],
        license: "GNU General Public License, Version 2"
      }
    ]
  end
end
