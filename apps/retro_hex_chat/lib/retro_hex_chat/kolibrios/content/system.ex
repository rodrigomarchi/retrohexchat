# ex_dna:disable-for-next-line a category's own texts: literal gettext data, one module per category
defmodule RetroHexChat.Kolibrios.Content.System do
  @moduledoc "KolibriOS's system tools, as the catalogue (`RetroHexChat.Kolibrios.Catalog`) shows them."
  # ex_dna:disable-for-next-line a category's own texts: literal gettext data, one module per category
  use Gettext, backend: RetroHexChat.Gettext

  alias RetroHexChat.Kolibrios.Content.Shared

  @doc "The programs, in the order they are shown."
  @spec programs() :: [map()]
  def programs do
    [
      %{
        id: "syspanel",
        command: "/sys/syspanel",
        name: "System panel",
        tagline: dgettext("kolibrios", "Every setting and system tool in one window"),
        about: [
          dgettext(
            "kolibrios",
            "Icons that open KolibriOS's settings, its monitors and its tests."
          )
        ],
        open: %{
          lines: ["Desktop ▸ SYSPANEL", "Menu ▸ System panel"],
          note: Shared.run_note("/sys/syspanel")
        },
        keys: [
          {"← → ↑ ↓", dgettext("kolibrios", "Pick an icon")},
          {"Enter", dgettext("kolibrios", "Open it")}
        ],
        quit: Shared.close_window(),
        tips: [
          dgettext(
            "kolibrios",
            "It opens with no icon picked: press an arrow before Enter."
          )
        ],
        license: Shared.gpl()
      },
      %{
        id: "cpu",
        command: "/sys/cpu",
        name: "Process manager",
        tagline: dgettext("kolibrios", "The programs running, and the memory they use"),
        about: [
          dgettext(
            "kolibrios",
            "Lists every running program with its share of the processor and its memory; a click ends one."
          )
        ],
        open: %{lines: ["Menu ▸ System ▸ Process manager"], note: Shared.run_note("/sys/cpu")},
        keys: [
          {"PgUp PgDn", dgettext("kolibrios", "Page through")},
          {dpgettext("kolibrios", "key", "Click"),
           dgettext("kolibrios", "End a program, without asking")},
          {"Esc", dgettext("kolibrios", "Close")}
        ],
        quit: Shared.close_with_esc(),
        tips: [dgettext("kolibrios", "The Ctrl+Alt+Del button at the top of the tab opens it.")],
        license: Shared.gpl()
      },
      %{
        id: "sysmon",
        command: "/sys/sysmon",
        name: "SysMonitor",
        tagline: dgettext("kolibrios", "Processor load, memory and programs, live"),
        about: [
          dgettext("kolibrios", "Graphs of the processor and memory with the list of programs.")
        ],
        open: %{
          lines: ["Menu ▸ System panel ▸ Monitoring ▸ SysMonitor"],
          note: Shared.run_note("/sys/sysmon")
        },
        keys: [
          {"↑ ↓", dgettext("kolibrios", "Pick a program")},
          {"Del", dgettext("kolibrios", "End it")},
          {"Space", dgettext("kolibrios", "Graphs on or off")},
          {"Esc", dgettext("kolibrios", "Close")}
        ],
        quit: Shared.close_with_esc(),
        tips: [],
        license: Shared.gpl()
      },
      %{
        id: "eolite",
        command: "\"/sys/File Managers/eolite\"",
        name: "Eolite",
        tagline: dgettext("kolibrios", "The file manager"),
        about: [
          dgettext(
            "kolibrios",
            "Browse KolibriOS's folders and files, open, copy, rename and delete them."
          )
        ],
        open: %{
          lines: ["Desktop ▸ EOLITE", "Menu ▸ System ▸ File Managers ▸ Eolite"],
          note: Shared.run_note("\"/sys/File Managers/eolite\"")
        },
        keys: [
          {"Enter", dgettext("kolibrios", "Open")},
          {"Backspace", dgettext("kolibrios", "Up one folder")},
          {"F2", dgettext("kolibrios", "Rename")},
          {"F7", dgettext("kolibrios", "New folder")}
        ],
        quit: Shared.close_window(),
        tips: [],
        license: Shared.gpl()
      },
      %{
        id: "kfar",
        command: "\"/sys/File Managers/kfar\"",
        name: "KFAR",
        tagline: dgettext("kolibrios", "A two-panel file manager like Norton Commander"),
        about: [
          dgettext(
            "kolibrios",
            "Two panels of files side by side, worked from the keyboard with the function keys."
          )
        ],
        open: %{
          lines: ["Desktop ▸ KFAR", "Menu ▸ System ▸ File Managers ▸ KFAR"],
          note: Shared.run_note("\"/sys/File Managers/kfar\"")
        },
        keys: [
          {"Tab", dgettext("kolibrios", "Switch panel")},
          {"F3 F4", dgettext("kolibrios", "View, edit")},
          {"F5", dgettext("kolibrios", "Copy")},
          {"F8", dgettext("kolibrios", "Delete")}
        ],
        quit: %{
          key: "F10",
          action: dgettext("kolibrios", "or Alt+F4, or the × at the window's top right")
        },
        tips: [],
        license: Shared.gpl()
      },
      %{
        id: "kfm2",
        command: "\"/sys/File Managers/kfm2\"",
        name: "KFM2",
        tagline: dgettext("kolibrios", "The file manager in two panels"),
        about: [
          dgettext("kolibrios", "Eolite with two panels, for copying and moving between folders.")
        ],
        open: %{
          lines: ["Desktop ▸ KFM2", "Menu ▸ System ▸ File Managers ▸ KFM2"],
          note: Shared.run_note("\"/sys/File Managers/kfm2\"")
        },
        keys: [
          {"Tab", dgettext("kolibrios", "Switch panel")},
          {"F5 F6", dgettext("kolibrios", "Copy, move to the other panel")}
        ],
        quit: Shared.close_window(),
        tips: [],
        license: Shared.gpl()
      },
      %{
        id: "shell",
        command: "/sys/shell",
        name: "Shell",
        tagline: dgettext("kolibrios", "A text command line"),
        about: [dgettext("kolibrios", "Type commands and read their answers, as on a terminal.")],
        open: %{
          lines: ["Desktop ▸ SHELL", "Menu ▸ System ▸ Shell"],
          note: Shared.run_note("/sys/shell")
        },
        keys: [
          {"Enter", dgettext("kolibrios", "Run the command")},
          {"↑ ↓", dgettext("kolibrios", "Earlier commands")}
        ],
        quit: %{
          key: nil,
          action:
            dgettext(
              "kolibrios",
              "Type exit and press Enter, or click the × at the window's top right"
            )
        },
        tips: [
          dgettext("kolibrios", "Type help for the list of commands; kfetch shows the system.")
        ],
        license: Shared.gpl()
      },
      %{
        id: "docpack",
        command: "/sys/docpack",
        name: "Documentation",
        tagline: dgettext("kolibrios", "KolibriOS's own help files"),
        about: [
          dgettext(
            "kolibrios",
            "Hot keys, credits, the licence and more, opened in the code editor."
          )
        ],
        open: %{
          lines: ["Desktop ▸ DOCPACK", "Menu ▸ Documentation"],
          note: Shared.run_note("/sys/docpack")
        },
        keys: [
          {"A–J", dgettext("kolibrios", "Open a document")},
          {"Esc", dgettext("kolibrios", "Close")}
        ],
        quit: Shared.close_with_esc(),
        tips: [dgettext("kolibrios", "The hot keys file lists every shortcut.")],
        license: Shared.gpl()
      },
      %{
        id: "cpuid",
        command: "/sys/cpuid",
        name: "CPUID",
        tagline: dgettext("kolibrios", "What the processor is and what it can do"),
        about: [
          dgettext(
            "kolibrios",
            "The processor's maker, model, speed and features, as KolibriOS sees them."
          )
        ],
        open: %{
          lines: ["Menu ▸ System panel ▸ Testing ▸ CpuID"],
          note: Shared.run_note("/sys/cpuid")
        },
        keys: [],
        quit: Shared.close_window(),
        tips: [],
        license: dgettext("kolibrios", "Free to use and share, naming its author, Sergey Kuzmin")
      },
      %{
        id: "pcidev",
        command: "/sys/pcidev",
        name: "PCI devices",
        tagline: dgettext("kolibrios", "The chips and cards inside the emulated PC"),
        about: [
          dgettext("kolibrios", "Every device on the emulated PC's PCI bus, by maker and kind.")
        ],
        open: %{
          lines: ["Menu ▸ System panel ▸ Monitoring ▸ PciDevice"],
          note: Shared.run_note("/sys/pcidev")
        },
        keys: [{"Esc", dgettext("kolibrios", "Close")}],
        quit: Shared.close_with_esc(),
        tips: [],
        license: Shared.gpl()
      },
      %{
        id: "skincfg",
        command: "/sys/skincfg",
        name: "SkinConfig",
        tagline: dgettext("kolibrios", "Change the colours and skin of the windows"),
        about: [
          dgettext(
            "kolibrios",
            "Pick colours for every part of a window, or another skin, then apply them."
          )
        ],
        open: %{
          lines: ["Menu ▸ System panel ▸ Configuration ▸ SkinConfig"],
          note: Shared.run_note("/sys/skincfg")
        },
        keys: [{dpgettext("kolibrios", "key", "Click"), dgettext("kolibrios", "Change a colour")}],
        quit: Shared.close_window(),
        tips: [dgettext("kolibrios", "Colour changes wait for APPLY.")],
        license: Shared.gpl()
      },
      %{
        id: "mousecfg",
        command: "/sys/mousecfg",
        name: "Mouse",
        tagline: dgettext("kolibrios", "Test the mouse and set its speed"),
        about: [
          dgettext(
            "kolibrios",
            "A drawing of a mouse lights up as you click and scroll; the settings change its speed and double-click."
          )
        ],
        open: %{
          lines: ["Menu ▸ System panel ▸ Configuration ▸ Mouse"],
          note: Shared.run_note("/sys/mousecfg")
        },
        keys: [{"Esc", dgettext("kolibrios", "Close and keep the settings")}],
        quit: Shared.close_with_esc(),
        tips: [],
        license: Shared.gpl()
      },
      %{
        id: "fasm",
        command: "/sys/develop/fasm",
        name: "Flat Assembler",
        tagline: dgettext("kolibrios", "Turn assembly code into a program"),
        about: [
          dgettext(
            "kolibrios",
            "The assembler KolibriOS itself is written with; it opens ready to build the sample program."
          )
        ],
        open: %{
          lines: ["Desktop ▸ FASM", "Menu ▸ Development ▸ Flat Assembler"],
          note: Shared.run_note("/sys/develop/fasm")
        },
        keys: [
          {dpgettext("kolibrios", "key", "COMPILE"), dgettext("kolibrios", "Build the program")},
          {dpgettext("kolibrios", "key", "RUN"), dgettext("kolibrios", "Start what was built")}
        ],
        quit: Shared.close_window(),
        tips: [dgettext("kolibrios", "Click COMPILE, then RUN, to see the sample work.")],
        license:
          dgettext("kolibrios", "The Flat Assembler's own licence (Tomasz Grysztar), BSD-style")
      },
      %{
        id: "h2d2b",
        command: "/sys/develop/h2d2b",
        name: "Base Converter",
        tagline: dgettext("kolibrios", "A number in hex, decimal and binary at once"),
        about: [
          dgettext(
            "kolibrios",
            "Type a number and see it in the three bases, then shift its bits."
          )
        ],
        open: %{
          lines: ["Menu ▸ Development ▸ Base Converter"],
          note: Shared.run_note("/sys/develop/h2d2b")
        },
        keys: [{"Enter", dgettext("kolibrios", "Convert")}],
        quit: Shared.close_window(),
        tips: [dgettext("kolibrios", "End a number with h for hex or b for binary.")],
        license: Shared.gpl()
      }
    ]
  end
end
