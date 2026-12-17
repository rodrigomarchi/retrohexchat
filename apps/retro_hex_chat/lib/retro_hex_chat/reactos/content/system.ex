# ex_dna:disable-for-next-line a category's own texts: literal gettext data, one module per category
defmodule RetroHexChat.Reactos.Content.System do
  @moduledoc "The ReactOS PC's system programs — the files, the prompt, the settings and the machine's insides — as the catalogue (`RetroHexChat.Reactos.Catalog`) shows them."
  # ex_dna:disable-for-next-line a category's own texts: literal gettext data, one module per category
  use Gettext, backend: RetroHexChat.Gettext

  alias RetroHexChat.Reactos.Content.Shared

  @doc "The programs, in the order they are shown."
  @spec programs() :: [map()]
  def programs do
    [
      %{
        id: "explorer",
        command: "explorer",
        name: "ReactOS Explorer",
        tagline: dgettext("reactos", "Browse the drives, folders and files"),
        about: [
          dgettext(
            "reactos",
            "Explorer shows the PC's disk as folders and files in windows: open them with a double click, copy them, rename them, delete them. It also draws the desktop, the taskbar and the Start menu."
          )
        ],
        open: %{
          lines: ["Start ▸ Programs ▸ ReactOS Explorer"],
          note: Shared.run_note("explorer")
        },
        keys: [
          {dpgettext("reactos", "key", "Double-click"),
           dgettext("reactos", "Open a drive, folder or file")},
          {"Backspace", dgettext("reactos", "Go up one folder")}
        ],
        quit: Shared.close_window(),
        tips: [
          dgettext(
            "reactos",
            "My Computer, on the desktop, shows the drives: the floppy A, the C disk and the CD drive D. Changes stay only until the PC is switched off."
          )
        ],
        license: "GNU General Public License, Version 2"
      },
      %{
        id: "command-prompt",
        command: "cmd",
        name: "Command Prompt",
        tagline: dgettext("reactos", "Type commands, as in DOS"),
        about: [
          dgettext(
            "reactos",
            "A window where you type commands: DIR lists the files, CD changes folder, HELP lists the commands. It works like the prompt of DOS, which it grew out of."
          )
        ],
        open: %{
          lines: ["Start ▸ Programs ▸ Accessories ▸ Command Prompt"],
          note: Shared.run_note("cmd")
        },
        keys: [
          {"↑ / ↓", dgettext("reactos", "Bring back an earlier command")},
          {"Tab", dgettext("reactos", "Complete a file name")}
        ],
        quit: %{key: "EXIT", action: dgettext("reactos", "then Enter, or close the window")},
        tips: [
          dgettext("reactos", "HELP lists the commands; a command followed by /? explains it.")
        ],
        license: "GNU General Public License, Version 2"
      },
      %{
        id: "taskmgr",
        command: "taskmgr",
        name: "Task Manager",
        tagline: dgettext("reactos", "See what is running, and end what stopped answering"),
        about: [
          dgettext(
            "reactos",
            "Task Manager lists the open programs and every process, with how much of the processor and memory each one uses, and draws the PC's load as it changes."
          )
        ],
        open: %{
          lines: ["Start ▸ Programs ▸ Accessories ▸ System Tools ▸ Task Manager"],
          note: Shared.run_note("taskmgr")
        },
        keys: [
          {"Ctrl+Alt+Del",
           dgettext(
             "reactos",
             "The page's button opens the Security window, whose Task Manager button opens it"
           )}
        ],
        quit: Shared.close_window(),
        tips: [
          dgettext(
            "reactos",
            "The Performance tab draws the processor and memory as they change."
          )
        ],
        license: "GNU Lesser General Public License, Version 2.1 or later"
      },
      %{
        id: "control",
        command: "control",
        name: "Control Panel",
        tagline: dgettext("reactos", "The PC's settings: display, mouse, date, sounds and more"),
        about: [
          dgettext(
            "reactos",
            "One icon per part of the PC. Display changes the wallpaper, the colours and the screen saver; Date and Time sets the clock; Mouse sets how the pointer moves."
          )
        ],
        open: %{lines: ["Start ▸ Settings ▸ Control Panel"], note: Shared.run_note("control")},
        keys: [],
        quit: Shared.close_window(),
        tips: [
          dgettext(
            "reactos",
            "Display ▸ Screen Saver tries every screen saver of the PC."
          ),
          dgettext("reactos", "It takes about half a minute to draw its icons.")
        ],
        license: "GNU General Public License, Version 2 or later"
      },
      %{
        id: "regedit",
        command: "regedit",
        name: "Registry Editor",
        tagline: dgettext("reactos", "The settings database every program reads"),
        about: [
          dgettext(
            "reactos",
            "The registry holds the settings of the system and of every program, as a tree of keys and values. The editor lets you look through it and change it."
          ),
          dgettext(
            "reactos",
            "Here nothing you change can do harm: switching the PC off throws it all away."
          )
        ],
        open: %{
          lines: ["Start ▸ Programs ▸ Accessories ▸ System Tools ▸ Registry Editor"],
          note: Shared.run_note("regedit")
        },
        keys: [
          {"Ctrl+F", dgettext("reactos", "Find a key or value")},
          {"F3", dgettext("reactos", "Find the next one")},
          {"F5", dgettext("reactos", "Refresh")}
        ],
        quit: Shared.close_window(),
        tips: [],
        license: "GNU Lesser General Public License, Version 2.1 or later"
      },
      %{
        id: "devmgmt",
        command: "devmgmt",
        name: "Device Manager",
        tagline: dgettext("reactos", "The emulated PC's hardware, part by part"),
        about: [
          dgettext(
            "reactos",
            "Device Manager lists the hardware ReactOS found: here, the parts the emulator imitates, such as its disk controller, its video card and its keyboard."
          )
        ],
        open: %{
          lines: ["Start ▸ Programs ▸ Administrative Tools ▸ Device Manager"],
          note: Shared.run_note("devmgmt")
        },
        keys: [],
        quit: Shared.close_window(),
        tips: [],
        license: "GNU General Public License, Version 2"
      },
      %{
        id: "msconfig",
        command: "msconfig",
        name: "System Configuration",
        tagline: dgettext("reactos", "What starts with the PC, and how it boots"),
        about: [
          dgettext(
            "reactos",
            "System Configuration shows the boot menu's settings, the services and the programs that start with the system."
          )
        ],
        open: %{
          lines: ["Start ▸ Programs ▸ Administrative Tools ▸ System Configuration"],
          note: Shared.run_note("msconfig")
        },
        keys: [],
        quit: Shared.close_window(),
        tips: [],
        license: "GNU Lesser General Public License"
      },
      %{
        id: "dxdiag",
        command: "dxdiag",
        name: "ReactX Diagnostic",
        tagline: dgettext("reactos", "A report on the PC's display, sound and input"),
        about: [
          dgettext(
            "reactos",
            "ReactX is ReactOS's version of DirectX, what Windows games used for graphics and sound. Its diagnostic tool reports what the PC has, tab by tab."
          )
        ],
        open: %{
          lines: ["Start ▸ Programs ▸ Accessories ▸ System Tools ▸ ReactX Diagnostic"],
          note: Shared.run_note("dxdiag")
        },
        keys: [],
        quit: Shared.close_window(),
        tips: [],
        license: "GNU General Public License"
      }
    ]
  end
end
