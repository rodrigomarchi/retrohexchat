# ex_dna:disable-for-next-line a category's own texts: literal gettext data, one module per category
defmodule RetroHexChat.Dos.Content.Tools do
  @moduledoc "The DOS PC's tools: files, pictures, numbers and the machine itself, as the catalogue (`RetroHexChat.Dos.Catalog`) shows them."
  # ex_dna:disable-for-next-line a category's own texts: literal gettext data, one module per category
  use Gettext, backend: RetroHexChat.Gettext

  @doc "The programs, in the order they are shown."
  @spec programs() :: [map()]
  def programs do
    [
      %{
        id: "doszip",
        command: "DZ",
        name: "Doszip Commander",
        tagline: dgettext("dos", "A two-panel file manager with a built-in zip tool"),
        about: [
          dgettext(
            "dos",
            "Doszip Commander shows two panels of files side by side. You copy, move, view and edit files with the function keys. It can also open .ZIP files like folders and make new ones."
          ),
          dgettext(
            "dos",
            "Hjort Nidudsson wrote it, with help from other contributors, using JWasm and Open Watcom. It also runs on Windows and supports long file names. This is version 2.68."
          )
        ],
        open: %{
          lines: ["DZ"],
          note:
            dgettext(
              "dos",
              "Add a folder or a .ZIP file name to open it in the panel, for example DZ C:\\FDOS."
            )
        },
        keys: [
          {"F1", dgettext("dos", "Help")},
          {"F3", dgettext("dos", "View the file")},
          {"F4", dgettext("dos", "Edit the file")},
          {"F5", dgettext("dos", "Copy")},
          {"F6", dgettext("dos", "Move")},
          {"F7", dgettext("dos", "Make a folder")},
          {"F8", dgettext("dos", "Delete")},
          {"Insert", dgettext("dos", "Select a file")},
          {"Shift+F7", dgettext("dos", "Make a .ZIP archive")},
          {"Alt+F6", dgettext("dos", "Unpack the selected files")},
          {"Ctrl+O", dgettext("dos", "Hide or show the panels")},
          {"Alt+X", dgettext("dos", "Quit to the prompt")}
        ],
        quit: %{
          key: "Alt+X",
          action: dgettext("dos", "Quit to the prompt")
        },
        tips: [
          dgettext("dos", "The bottom line shows what each function key does."),
          dgettext("dos", "Press Enter on a .ZIP file to look inside it."),
          dgettext("dos", "You can type DOS commands on the command line under the panels."),
          dgettext("dos", "F10 also exits."),
          dgettext("dos", "Alt plus a menu letter opens the menus at the top.")
        ],
        license: "GNU General Public License, Version 2"
      },
      %{
        id: "grafx2",
        command: "GRAFX2",
        name: "GrafX2",
        tagline: dgettext("dos", "A pixel art paint program for 256-color pictures"),
        about: [
          dgettext(
            "dos",
            "GrafX2 is a paint program for pixel art and pictures with up to 256 colors. You draw with the mouse using brushes, lines, shapes, fills and many effects. Its layout is like the classic Deluxe Paint."
          ),
          dgettext(
            "dos",
            "Sunset Design (G. Dorme and K. Maritaud) wrote it for MS-DOS from 1995 and released the source under the GNU GPL in 2001. The GrafX2 Project Team then ported it to many systems. This is version 2.2, ported back to DOS by Devin Racher."
          )
        ],
        open: %{
          lines: ["GRAFX2"],
          note: dgettext("dos", "A title picture appears first. Press any key to close it.")
        },
        keys: [
          {"F1", dgettext("dos", "Help for what is under the pointer")},
          {"D", dgettext("dos", "Freehand drawing")},
          {"L", dgettext("dos", "Line")},
          {"R", dgettext("dos", "Empty rectangle")},
          {"F", dgettext("dos", "Flood fill")},
          {"U", dgettext("dos", "Undo")},
          {"Shift+U", dgettext("dos", "Redo")},
          {"P", dgettext("dos", "Palette menu")},
          {"M", dgettext("dos", "Magnifier on or off")},
          {"F2", dgettext("dos", "Save as")},
          {"F3", dgettext("dos", "Load a picture")},
          {"Q", dgettext("dos", "Quit to the prompt")}
        ],
        quit: %{
          key: "Q",
          action: dgettext("dos", "Quit; if the picture has changes it asks first")
        },
        tips: [
          dgettext(
            "dos",
            "The left and right mouse buttons often do different things, even on the tool buttons."
          ),
          dgettext("dos", "Press Shift+` to swap the front and back colors."),
          dgettext("dos", "If you hide the menu and get stuck, press F10 to show it again."),
          dgettext(
            "dos",
            "When you quit with changes, choose Stay, Save and quit, or Discard (Quit)."
          ),
          dgettext("dos", "Press . or , to make the brush bigger or smaller.")
        ],
        license: "GNU General Public License, version 2.0"
      },
      %{
        id: "imgedit",
        command: "IMGEDIT",
        name: "IMGEDIT",
        tagline: dgettext("dos", "A pixel editor for small game images and fonts"),
        about: [
          dgettext(
            "dos",
            "IMGEDIT is a pixel editor for small pictures, sprites and fonts used by DOS games. You draw one pixel at a time with the mouse. It is not meant for photos or big paintings."
          ),
          dgettext(
            "dos",
            "Jerome Shidel made it for the Danger Engine, his game engine for DOS, because no free program did what he needed. It still carries an alpha label. A small viewer, IMGVIEW, comes with it."
          )
        ],
        open: %{
          lines: ["IMGEDIT"],
          note:
            dgettext(
              "dos",
              "Add a file name to open or create it. Without one, it starts a new 16 by 16 image."
            )
        },
        keys: [
          {dpgettext("dos", "key", "Left mouse button"), dgettext("dos", "Draw a pixel")},
          {dpgettext("dos", "key", "Right mouse button"), dgettext("dos", "Erase a pixel")},
          {dpgettext("dos", "key", "Arrow keys"),
           dgettext("dos", "Move the edit box over the image")},
          {"Shift+Arrow", dgettext("dos", "Shift the whole image")},
          {"Alt+O", dgettext("dos", "Open a file")},
          {"Alt+S", dgettext("dos", "Save")},
          {"Alt+C", dgettext("dos", "Copy")},
          {"Alt+V", dgettext("dos", "Paste")},
          {"Alt+T", dgettext("dos", "Rotate")},
          {"Alt+L", dgettext("dos", "Flip")},
          {"Alt+E", dgettext("dos", "Clear the image")},
          {"Alt+X", dgettext("dos", "Exit to the prompt")}
        ],
        quit: %{
          key: "Alt+X",
          action: dgettext("dos", "Exit to the prompt")
        },
        tips: [
          dgettext("dos", "It needs a mouse."),
          dgettext(
            "dos",
            "Many buttons do a related but opposite thing with the right mouse button, such as rotating the other way."
          ),
          dgettext("dos", "The left and right Alt or Shift keys can also do opposite things."),
          dgettext("dos", "The File menu can also make a new font or sprite."),
          dgettext(
            "dos",
            "Save as can export to BMP, PCX, GIF and other formats, and to source code for programmers."
          )
        ],
        license: "BSD 3-Clause License"
      },
      %{
        id: "biew",
        command: "BIEW C:\\KERNEL.SYS",
        name: "BIEW",
        tagline: dgettext("dos", "A viewer for the bytes and code inside any file"),
        about: [
          dgettext(
            "dos",
            "BIEW shows the inside of a file in several ways: as plain bytes, as text, as hexadecimal numbers, or as processor instructions. It understands the headers of many program file formats. You can also change bytes and save them."
          ),
          dgettext(
            "dos",
            "Nickols_K started BIEW in 1995 because no viewer had all the features he wanted. Version 6.1.0 came out in December 2009. The project was later renamed Beye."
          )
        ],
        open: %{
          lines: ["BIEW C:\\KERNEL.SYS"],
          note:
            dgettext(
              "dos",
              "The first time, a Setup window shows its settings. Press Enter to accept them."
            )
        },
        keys: [
          {"F1", dgettext("dos", "About window")},
          {"Shift+F1", dgettext("dos", "Help for the current mode")},
          {"F2", dgettext("dos", "Change mode: binary, text, hex or disassembler")},
          {"F4", dgettext("dos", "Edit mode; F2 then saves the changes")},
          {"F5", dgettext("dos", "Go to a position in the file")},
          {"F7", dgettext("dos", "Search")},
          {"Shift+F7", dgettext("dos", "Search again")},
          {"F8", dgettext("dos", "Show the DOS header of a driver or program")},
          {"F9", dgettext("dos", "Setup")},
          {"Ctrl+O", dgettext("dos", "Show the DOS screen behind")},
          {"F10", dgettext("dos", "Quit to the prompt")},
          {"Esc", dgettext("dos", "Quit, or close a window")}
        ],
        quit: %{
          key: "F10",
          action: dgettext("dos", "Quit to the prompt")
        },
        tips: [
          dgettext("dos", "Try F2 to cycle through the view modes on the same file."),
          dgettext(
            "dos",
            "On a DOS driver or program, F8 shows its header, and Enter jumps to its entry point."
          ),
          dgettext(
            "dos",
            "The function key bar at the bottom changes when you hold Shift, Alt or Ctrl."
          ),
          dgettext("dos", "In edit mode, F9 or Ctrl+Backspace restores the original byte.")
        ],
        license: "GNU General Public License"
      },
      %{
        id: "hexed",
        command: "HEXED C:\\KERNEL.SYS",
        name: "DOSHEXED",
        tagline: dgettext("dos", "A small hex viewer and editor"),
        about: [
          dgettext(
            "dos",
            "DOSHEXED shows a file as rows of hexadecimal numbers, with the same bytes as letters on the right. You can scroll, search for text, jump to a position and change single bytes."
          ),
          dgettext(
            "dos",
            "Christopher Robert Evans wrote it in 2013 for FreeDOS with Borland C, and it also builds on Linux. It loads the whole file into memory."
          )
        ],
        open: %{
          lines: ["CD C:\\APPS\\DOSHEXED", "HEXED C:\\KERNEL.SYS"],
          note: dgettext("dos", "Put any file name after HEXED to look inside it.")
        },
        keys: [
          {"↑/↓", dgettext("dos", "Scroll one row")},
          {"PgUp/PgDn", dgettext("dos", "Scroll one screen")},
          {"Home", dgettext("dos", "Go to the start")},
          {"End", dgettext("dos", "Go to the end")},
          {"F", dgettext("dos", "Find text")},
          {"J", dgettext("dos", "Jump to a position, in hexadecimal")},
          {"E", dgettext("dos", "Edit one byte: give its position and new value in hexadecimal")},
          {"C", dgettext("dos", "Cut a range of bytes")},
          {"Esc", dgettext("dos", "Quit to the prompt")}
        ],
        quit: %{
          key: "Esc",
          action: dgettext("dos", "Quit to the prompt")
        },
        tips: [
          dgettext(
            "dos",
            "Be careful: if you changed anything, Esc saves the file without asking."
          ),
          dgettext("dos", "Do not edit C:\\KERNEL.SYS. Practise on a copy of a file instead."),
          dgettext("dos", "Positions and values are typed in hexadecimal, for example 1F."),
          dgettext("dos", "The ruler at the top numbers the 16 bytes in each row.")
        ],
        license: "GNU General Public License, Version 3"
      },
      %{
        id: "uhex",
        command: "UHEX C:\\KERNEL.SYS",
        name: "uHex",
        tagline: dgettext("dos", "A fast and tiny hex editor"),
        about: [
          dgettext(
            "dos",
            "uHex shows a file as hexadecimal numbers and as text side by side, and lets you change bytes. It can handle very large files while using very little memory. Your changes stay in memory until you save them."
          ),
          dgettext(
            "dos",
            "Mateusz Viste wrote it starting in 2013, for DOS first. It runs even on the first PC processors, the 8086. The name means micro hex."
          )
        ],
        open: %{
          lines: ["UHEX C:\\KERNEL.SYS"],
          note: dgettext("dos", "Put any file name after UHEX. Add /RO to open it read-only.")
        },
        keys: [
          {dpgettext("dos", "key", "Arrow keys"), dgettext("dos", "Move the cursor")},
          {"PgUp/PgDn", dgettext("dos", "Move one screen")},
          {"Tab", dgettext("dos", "Switch between the hex side and the text side")},
          {"F1 / Alt+H", dgettext("dos", "Help")},
          {"Alt+J", dgettext("dos", "Jump to a position")},
          {"Alt+F", dgettext("dos", "Find text or hex bytes")},
          {"Alt+S", dgettext("dos", "Save the changes")},
          {"Alt+U", dgettext("dos", "Undo all changes")},
          {"Esc", dgettext("dos", "Quit to the prompt")}
        ],
        quit: %{
          key: "Esc",
          action: dgettext("dos", "Quit to the prompt; with unsaved changes press Esc twice")
        },
        tips: [
          dgettext("dos", "Changed bytes are shown in another color until you save."),
          dgettext("dos", "Nothing is written to disk until you press Alt+S."),
          dgettext("dos", "Use /RO when you only want to look."),
          dgettext("dos", "Alt+U throws away every change and reloads the file.")
        ],
        license: "Simplified (2-clause) BSD License"
      },
      %{
        id: "foxcalc",
        command: "FOXCALC",
        name: "FoxCalc",
        tagline: dgettext("dos", "An on-screen calculator with very exact results"),
        about: [
          dgettext(
            "dos",
            "FoxCalc is a calculator that looks like a pocket calculator on the screen. Click its buttons with the mouse or type on the keyboard. It has memory keys, square root, powers, factorial and modulo."
          ),
          dgettext(
            "dos",
            "Mateusz Viste, known as Fox, wrote it in FreeBASIC in 2007. It uses the GMP and MPFR math libraries and works with 60 digits inside, so its results are very accurate."
          )
        ],
        open: %{
          lines: ["FOXCALC"],
          note: nil
        },
        keys: [
          {"0-9", dgettext("dos", "Type a number")},
          {"+ - * /", dgettext("dos", "Add, subtract, multiply, divide")},
          {"Enter / =", dgettext("dos", "Show the result")},
          {"Backspace", dgettext("dos", "Clear the last digit (C)")},
          {"Delete", dgettext("dos", "Clear all (AC)")},
          {"]", dgettext("dos", "Square root")},
          {"^", dgettext("dos", "Power")},
          {"m", dgettext("dos", "Add to memory (M+)")},
          {"r", dgettext("dos", "Recall memory (MR)")},
          {"F1", dgettext("dos", "Show the list of keys")},
          {"Esc", dgettext("dos", "Turn off and exit")}
        ],
        quit: %{
          key: "Esc",
          action: dgettext("dos", "Turn the calculator off and return to the prompt")
        },
        tips: [
          dgettext("dos", "Press F1 at any time to see every key."),
          dgettext("dos", "The \\ key changes the sign of the number."),
          dgettext("dos", "Press s to turn the button sounds on or off."),
          dgettext("dos", "Big numbers switch to scientific notation, like 1E+12."),
          dgettext(
            "dos",
            "With MOD, negative numbers can give a different answer than other calculators. The author explains this is a valid method."
          )
        ],
        license: "GNU General Public License, Version 2"
      },
      %{
        id: "foxtype",
        command: "FOXTYPE C:\\README.TXT",
        name: "FoxType",
        tagline: dgettext("dos", "A text viewer that shows many world alphabets"),
        about: [
          dgettext(
            "dos",
            "FoxType shows a text file one page at a time in a graphics screen. It reads UTF-8 text, so it can show many alphabets in the same file, such as Armenian, Georgian or French accents. Letters it does not know appear as red question marks."
          ),
          dgettext(
            "dos",
            "Mateusz Viste, known as Fox, wrote it in FreeBASIC in 2006 and 2007, and made it open source in version 0.15. Henrique Peron designed its Unicode fonts."
          )
        ],
        open: %{
          lines: ["FOXTYPE C:\\README.TXT"],
          note: dgettext("dos", "Put the name of any text file after FOXTYPE.")
        },
        keys: [
          {"Space", dgettext("dos", "Next page")},
          {"Backspace", dgettext("dos", "Go back to the start of the file")},
          {"S", dgettext("dos", "Save a screenshot as a BMP picture")},
          {"Esc", dgettext("dos", "Quit to the prompt")}
        ],
        quit: %{
          key: "Esc",
          action: dgettext("dos", "Quit to the prompt")
        },
        tips: [
          dgettext("dos", "The bottom line shows the page number and the keys."),
          dgettext("dos", "Long lines wrap at word boundaries."),
          dgettext("dos", "Screenshots are saved as SHOT0001.BMP and up, in the FoxType folder."),
          dgettext("dos", "Type FOXTYPE /? to see the about screen.")
        ],
        license: "GNU General Public License, Version 2"
      },
      %{
        id: "mysysinf",
        command: "MYSYSINF",
        name: "MySysInf",
        tagline: dgettext("dos", "Shows facts about this PC next to a DOS logo"),
        about: [
          dgettext(
            "dos",
            "MySysInf prints a short report about the computer: DOS version, processor, memory, disk drives, code page and more. A logo appears beside the list. It prints the report and returns to the prompt."
          ),
          dgettext(
            "dos",
            "Laaca wrote it in 2024 as a DOS version of NeoFetch, a well-known Linux tool. It builds on DOSFETCH by Leah Neukirchen and adds more checks and translations."
          )
        ],
        open: %{
          lines: ["MYSYSINF"],
          note: nil
        },
        keys: [
          {"MYSYSINF /?", dgettext("dos", "Show help")},
          {"MYSYSINF /G:1", dgettext("dos", "Force the FreeDOS logo")},
          {"MYSYSINF /G:2", dgettext("dos", "Force the general DOS logo")},
          {"MYSYSINF /L:DE", dgettext("dos", "Show the report in another language, here German")}
        ],
        quit: %{
          key: nil,
          action: dgettext("dos", "Returns to the prompt by itself")
        },
        tips: [
          dgettext(
            "dos",
            "It does not clear the screen, so earlier text stays above the report."
          ),
          dgettext("dos", "Save the report to a file with MYSYSINF > INFO.TXT."),
          dgettext("dos", "It lists every disk drive with its free space."),
          dgettext("dos", "It also shows memory drivers such as XMS, EMS and DPMI.")
        ],
        license: "GNU GPL license"
      }
    ]
  end
end
