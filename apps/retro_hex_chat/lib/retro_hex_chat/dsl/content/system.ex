# ex_dna:disable-for-next-line a category's own texts: literal gettext data, one module per category
defmodule RetroHexChat.Dsl.Content.System do
  @moduledoc "DSL's desktop and system tools, as the catalogue (`RetroHexChat.Dsl.Catalog`) shows them."
  # ex_dna:disable-for-next-line a category's own texts: literal gettext data, one module per category
  use Gettext, backend: RetroHexChat.Gettext

  alias RetroHexChat.Dsl.Content.Shared

  @doc "The programs, in the order they are shown."
  @spec programs() :: [map()]
  def programs do
    [
      %{
        id: "desktop",
        command: "",
        name: "The desktop",
        tagline: dgettext("dsl", "DSL's desktop, with its icons and system monitor"),
        about: [
          dgettext(
            "dsl",
            "Icons for the main programs down the left, a system monitor on the right showing memory, processor and uptime, and the taskbar along the bottom."
          ),
          dgettext("dsl", "The DSL button at the bottom left opens the menu with every program.")
        ],
        open: %{lines: ["The PC starts here"], note: nil},
        keys: [
          {"Alt+F1", dgettext("dsl", "Open the menu")},
          {"Alt+Tab", dgettext("dsl", "Switch windows")},
          {"Alt+F4", dgettext("dsl", "Close the window in front")}
        ],
        quit: Shared.desktop_stays(),
        tips: [dgettext("dsl", "The PC starts here after its boot prompt; Enter skips the wait.")],
        license: Shared.gpl()
      },
      %{
        id: "aterm",
        command: "aterm",
        name: "aTerm",
        tagline: dgettext("dsl", "A Linux terminal, to type commands"),
        about: [
          dgettext(
            "dsl",
            "A command line for the Linux under DSL: ls lists files, cd moves between folders, top shows what is running."
          ),
          dgettext("dsl", "Ctrl+Alt+Enter opens one anywhere.")
        ],
        open: %{lines: ["Taskbar ▸ aTerm"], note: Shared.terminal_note()},
        keys: [
          {"Ctrl+Alt+Enter", dgettext("dsl", "Open a terminal")},
          {"exit", dgettext("dsl", "Close it")}
        ],
        quit: Shared.quit_terminal(),
        tips: [dgettext("dsl", "sudo runs a command as the administrator, without a password.")],
        license: Shared.gpl()
      },
      %{
        id: "emelfm",
        command: "/usr/X11R6/bin/emelfm",
        name: "emelFM",
        tagline: dgettext("dsl", "A file manager with two panels"),
        about: [
          dgettext(
            "dsl",
            "Two lists of files side by side: copy, move, rename and delete between them with the buttons in the middle."
          ),
          dgettext("dsl", "It shows the whole Linux system that runs from the CD.")
        ],
        open: %{
          lines: ["Menu ▸ Apps ▸ Tools ▸ Emelfm File Manager ▸ Emelfm"],
          note: Shared.menu_note()
        },
        keys: [
          {"Tab", dgettext("dsl", "Switch panel")},
          {"Enter", dgettext("dsl", "Open a folder or file")}
        ],
        quit: Shared.close_window(),
        tips: [
          dgettext(
            "dsl",
            "The buttons in the middle copy or move the files picked in one panel to the folder shown in the other."
          )
        ],
        license: Shared.gpl()
      },
      %{
        id: "cpanel",
        command: "cpanel.lua",
        name: "Control Panel",
        tagline: dgettext("dsl", "DSL's settings, as buttons"),
        about: [
          dgettext(
            "dsl",
            "Date and time, keyboard, backgrounds, printers, network and more, each a button that opens its tool."
          ),
          dgettext("dsl", "Settings are lost when the PC is closed: it starts afresh every time.")
        ],
        open: %{lines: ["Menu ▸ System ▸ Control Panel"], note: Shared.menu_note()},
        keys: [{"Click", dgettext("dsl", "Open a tool")}],
        quit: Shared.close_window(),
        tips: [dgettext("dsl", "Backgrounds changes the desktop's picture.")],
        license: Shared.gpl()
      }
    ]
  end
end
