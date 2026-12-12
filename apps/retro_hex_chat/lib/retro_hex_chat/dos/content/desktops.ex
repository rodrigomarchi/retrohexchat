# ex_dna:disable-for-next-line a category's own texts: literal gettext data, one module per category
defmodule RetroHexChat.Dos.Content.Desktops do
  @moduledoc "The DOS PC's desktops and menus: what puts windows, icons or a menu over the prompt, as the catalogue (`RetroHexChat.Dos.Catalog`) shows them."
  # ex_dna:disable-for-next-line a category's own texts: literal gettext data, one module per category
  use Gettext, backend: RetroHexChat.Gettext

  @doc "The programs, in the order they are shown."
  @spec programs() :: [map()]
  def programs do
    [
      %{
        id: "opengem",
        command: "GEM",
        name: "OpenGEM",
        tagline: dgettext("dos", "A graphical desktop with windows, icons and a mouse"),
        about: [
          dgettext(
            "dos",
            "OpenGEM gives DOS a graphical desktop. You see disk drives as icons, open them into windows and start programs with the mouse. It works one program at a time."
          ),
          dgettext(
            "dos",
            "It is based on GEM, a desktop that Digital Research first released in 1985. GEM was later released under the GNU GPL, and Shane Coughlan put together OpenGEM from that code and the FreeGEM project. This release, Release 7, came out in 2017."
          )
        ],
        open: %{
          lines: ["GEM"],
          note: dgettext("dos", "It takes a few seconds to load. Use the mouse to work in it.")
        },
        keys: [
          {dpgettext("dos", "key", "Point at a menu name"), dgettext("dos", "Open that menu")},
          {dpgettext("dos", "key", "Click"),
           dgettext("dos", "Choose an item, or select an icon")},
          {dpgettext("dos", "key", "Double-click"),
           dgettext("dos", "Open a drive, folder or program")}
        ],
        quit: %{
          key: nil,
          action: dgettext("dos", "With the mouse, point at File at the top left and click Quit")
        },
        tips: [
          dgettext("dos", "Double-click the C drive icon to see the files on the disk."),
          dgettext(
            "dos",
            "Drag a file to the trash can to delete it. The deletion is permanent."
          ),
          dgettext(
            "dos",
            "The Options menu has Enter DOS Commands, to run a command without leaving the desktop."
          ),
          dgettext(
            "dos",
            "Text files such as .TXT and .BAT open in a built-in viewer when you double-click them."
          ),
          dgettext(
            "dos",
            "To leave, use the File menu at the top: Quit takes you back to the prompt."
          )
        ],
        license: "GNU General Public License, Version 2"
      },
      %{
        id: "dosshell",
        command: "DOSSHELL",
        name: "DOS Shell",
        tagline: dgettext("dos", "A file manager with menus, in the style of the old DOSSHELL"),
        about: [
          dgettext(
            "dos",
            "DOS Shell shows your drives, folders and files in lists on one screen. From its menus you can copy, move, rename and delete files, make folders and run programs."
          ),
          dgettext(
            "dos",
            "It is FDSHELL, a free version of the DOSSHELL program that came with MS-DOS. Emanuele Cipolla wrote it for FreeDOS, starting in 2002. It is written in BASIC and is still an early beta."
          )
        ],
        open: %{
          lines: ["DOSSHELL"],
          note: nil
        },
        keys: [
          {"Alt", dgettext("dos", "Go to the menu bar")},
          {"Ctrl+Q", dgettext("dos", "Exit to the prompt")},
          {"Shift+F9", dgettext("dos", "Go to a DOS prompt for a moment")},
          {"Shift+F5", dgettext("dos", "Redraw the screen")}
        ],
        quit: %{
          key: "Ctrl+Q",
          action: dgettext("dos", "Exit to the prompt")
        },
        tips: [
          dgettext("dos", "Click a drive, then a folder, to see its files."),
          dgettext(
            "dos",
            "The File menu has Run, Copy, Move, Delete, Rename and Create Directory."
          ),
          dgettext("dos", "After Shift+F9, type EXIT and press Enter to come back to DOS Shell."),
          dgettext("dos", "The Options menu has Colors, to change the look."),
          dgettext(
            "dos",
            "The program list starts with the editor and a DOS prompt. They are set in the file DOSSHELL.INI."
          )
        ],
        license: "GNU General Public License, Version 2"
      },
      %{
        id: "fdtui",
        command: "FDTUI",
        name: "FreeDOS TUI",
        tagline: dgettext("dos", "A simple text-mode desktop with a file manager"),
        about: [
          dgettext(
            "dos",
            "FreeDOS TUI, or FDTUI, is a small desktop drawn with text characters. Its menu bar opens a file manager for your drives, folders and files."
          ),
          dgettext(
            "dos",
            "Ercan Ersoy wrote it for FreeDOS, with a first version in 2018. It is built on the FDOSTUI library and is translated into several languages."
          )
        ],
        open: %{
          lines: ["FDTUI"],
          note: nil
        },
        keys: [
          {"←/→", dgettext("dos", "Move between the menus on the bar")},
          {"↓", dgettext("dos", "Open the selected menu")},
          {"↑/↓", dgettext("dos", "Move inside an open menu")},
          {"Enter", dgettext("dos", "Choose the selected item")},
          {"I", dgettext("dos", "Open the Internal Applications menu")},
          {"E", dgettext("dos", "Open the Exit menu")},
          {"F6", dgettext("dos", "Switch to the next window")},
          {"Esc", dgettext("dos", "Close a dialog box")}
        ],
        quit: %{
          key: "E ⏎",
          action: dgettext("dos", "Open the Exit menu and choose Quit")
        },
        tips: [
          dgettext("dos", "A mouse works too: click a menu, then an item."),
          dgettext("dos", "Internal Applications opens the File Manager."),
          dgettext(
            "dos",
            "The File Manager has File, Edit, View and Go menus, for copying, renaming and deleting files."
          ),
          dgettext(
            "dos",
            "On this PC, Run and starting a program from the File Manager freeze the PC: the simulated processor lacks a step FDTUI needs. To start a program, leave FDTUI and type its command."
          ),
          dgettext("dos", "Esc does not quit the program. Use the Exit menu.")
        ],
        license: "GNU General Public License, Version 2 & 3"
      },
      %{
        id: "pgme",
        command: "PGM",
        name: "Program Manager Eternity",
        tagline: dgettext("dos", "A menu that lists your programs and starts them"),
        about: [
          dgettext(
            "dos",
            "Program Manager Eternity, or PGME, is a program launcher. It shows menus of programs on the screen. You pick one and PGME starts it, then comes back when the program ends."
          ),
          dgettext(
            "dos",
            "Jerome Shidel wrote PGME as the successor of his earlier PGM 7.2 launcher. It has themes, several languages, screen savers and a font designer. This version is from 2024."
          )
        ],
        open: %{
          lines: ["PGM"],
          note:
            dgettext(
              "dos",
              "You can add a word after PGM to search the menus for it, for example PGM STATIC."
            )
        },
        keys: [
          {"Enter", dgettext("dos", "Start the selected program")},
          {"Alt+F", dgettext("dos", "Go to the Find box to search")},
          {"Alt+H", dgettext("dos", "Show help for the current window")},
          {"Alt+W", dgettext("dos", "Close the current window")},
          {"Esc", dgettext("dos", "Close the current window")},
          {"Alt+N", dgettext("dos", "Add a new program to the menu")},
          {"Alt+E", dgettext("dos", "Edit the selected program")},
          {"Alt+Q", dgettext("dos", "Quit to the prompt")}
        ],
        quit: %{
          key: "Alt+Q",
          action: dgettext("dos", "Quit to the prompt")
        },
        tips: [
          dgettext(
            "dos",
            "A mouse works best. With the default theme and keys, the author says a mouse is needed."
          ),
          dgettext("dos", "Menus can hide programs that are not on this PC."),
          dgettext(
            "dos",
            "The Eternal Menu has previews of the screen savers, such as a clock and an old TV with no signal."
          ),
          dgettext("dos", "Press Alt+H in any window to read help about that window.")
        ],
        license: "GNU General Public License, Version 2"
      }
    ]
  end
end
