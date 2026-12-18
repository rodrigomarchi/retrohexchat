# ex_dna:disable-for-next-line a category's own texts: literal gettext data, one module per category
defmodule RetroHexChat.Dsl.Content.Apps do
  @moduledoc "DSL's programs, as the catalogue (`RetroHexChat.Dsl.Catalog`) shows them."
  # ex_dna:disable-for-next-line a category's own texts: literal gettext data, one module per category
  use Gettext, backend: RetroHexChat.Gettext

  alias RetroHexChat.Dsl.Content.Shared

  @doc "The programs, in the order they are shown."
  @spec programs() :: [map()]
  def programs do
    [
      %{
        id: "mtpaint",
        command: "/usr/bin/X11/mtpaint",
        name: "mtPaint",
        tagline: dgettext("dsl", "A painting program for pixel art and photos"),
        about: [
          dgettext(
            "dsl",
            "Draw with brushes, lines, shapes, text and flood fills, on a palette of colours or in full colour."
          ),
          dgettext(
            "dsl",
            "Made for pixel art, it also opens and saves PNG, JPEG and GIF pictures."
          )
        ],
        open: %{lines: ["Menu ▸ Apps ▸ Graphics ▸ mtPaint"], note: Shared.menu_note()},
        keys: [
          {"Ctrl+Z", dgettext("dsl", "Undo")},
          {"Ctrl+N", dgettext("dsl", "A new picture")},
          {"= −", dgettext("dsl", "Zoom in and out")}
        ],
        quit: Shared.close_window(),
        tips: [
          dgettext(
            "dsl",
            "Nothing is saved when the PC is closed: a picture lives only while it runs."
          )
        ],
        license: dgettext("dsl", "GNU GPL version 2 or later (mtPaint)")
      },
      %{
        id: "ted",
        command: "ted",
        name: "Ted",
        tagline: dgettext("dsl", "A word processor for letters and documents"),
        about: [
          dgettext(
            "dsl",
            "Write and lay out text with fonts, bold and italic, tables and pictures; it reads and writes RTF, which every word processor opens."
          ),
          dgettext("dsl", "Small and quick, as everything on DSL.")
        ],
        open: %{lines: ["Menu ▸ Apps ▸ Office ▸ Ted Word Processing"], note: Shared.menu_note()},
        keys: [
          {"Ctrl+B", dgettext("dsl", "Bold")},
          {"Ctrl+I", dgettext("dsl", "Italic")},
          {"Ctrl+F", dgettext("dsl", "Find")}
        ],
        quit: Shared.close_window(),
        tips: [
          dgettext(
            "dsl",
            "Its window opens with Ted's own picture: File ▸ New starts a document."
          )
        ],
        license: Shared.gpl()
      },
      %{
        id: "siag",
        command: "/usr/local/bin/siag",
        name: "Siag Spreadsheet",
        tagline: dgettext("dsl", "A spreadsheet, with formulas in Scheme"),
        about: [
          dgettext(
            "dsl",
            "Type numbers and formulas in its cells, sum columns and draw charts, as in any spreadsheet."
          ),
          dgettext("dsl", "Siag stands for Scheme In A Grid: its formulas can be small programs.")
        ],
        open: %{lines: ["Menu ▸ Apps ▸ Office ▸ Siag Spreadsheet"], note: Shared.menu_note()},
        keys: [
          {"Arrows", dgettext("dsl", "Move between cells")},
          {"Enter", dgettext("dsl", "Finish a cell")}
        ],
        quit: Shared.close_window(),
        tips: [dgettext("dsl", "Formulas start with =, as =A1+A2.")],
        license: Shared.gpl()
      },
      %{
        id: "beaver",
        command: "beaver",
        name: "Beaver",
        tagline: dgettext("dsl", "A text editor with tabs and coloured code"),
        about: [
          dgettext(
            "dsl",
            "Edit several files at once, each in its tab, with the words of programming languages in colour."
          ),
          dgettext("dsl", "Beaver stands for Beaver is an Early AdVanced EditoR.")
        ],
        open: %{lines: ["Menu ▸ Apps ▸ Editors ▸ Beaver"], note: Shared.menu_note()},
        keys: [
          {"Ctrl+N", dgettext("dsl", "A new file")},
          {"F6", dgettext("dsl", "Find")},
          {"Ctrl+Z", dgettext("dsl", "Undo")}
        ],
        quit: Shared.close_window(),
        tips: [dgettext("dsl", "Files saved on the PC are lost when it is closed.")],
        license: Shared.gpl()
      },
      %{
        id: "notepad",
        command: "editor",
        name: "Notepad",
        tagline: dgettext("dsl", "DSL's own simple text editor"),
        about: [
          dgettext(
            "dsl",
            "A plain window to type text in, with the usual File, Edit and Search menus."
          ),
          dgettext("dsl", "The quickest way to write a note on DSL.")
        ],
        open: %{lines: ["Menu ▸ Apps ▸ Editors ▸ Notepad"], note: Shared.menu_note()},
        keys: [{"Ctrl+F", dgettext("dsl", "Find")}, {"Ctrl+Z", dgettext("dsl", "Undo")}],
        quit: Shared.close_window(),
        tips: [dgettext("dsl", "Files saved on the PC are lost when it is closed.")],
        license: Shared.gpl()
      },
      %{
        id: "vim",
        command: "aterm +tr -T \"Vim\" -e vi",
        name: "Vim",
        tagline: dgettext("dsl", "The programmer's editor, in a terminal"),
        about: [
          dgettext(
            "dsl",
            "The Vi editor improved, as Unix programmers have used it for decades: you move and edit with keys alone."
          ),
          dgettext("dsl", "It starts in command mode: press i to type, Esc to go back.")
        ],
        open: %{lines: ["Menu ▸ Apps ▸ Editors ▸ Vim"], note: Shared.menu_note()},
        keys: [
          {"i", dgettext("dsl", "Start typing")},
          {"Esc", dgettext("dsl", "Back to commands")},
          {":w note.txt", dgettext("dsl", "Save the text as note.txt")},
          {":q!", dgettext("dsl", "Quit without saving")}
        ],
        quit: Shared.quit_vim(),
        tips: [dgettext("dsl", "Files saved on the PC are lost when it is closed.")],
        license: dgettext("dsl", "The Vim licence: free, and charityware")
      },
      %{
        id: "xcalc",
        command: "xcalc",
        name: "Calculator",
        tagline: dgettext("dsl", "A scientific calculator from the X Window System"),
        about: [
          dgettext(
            "dsl",
            "Sines, logarithms, powers and a memory, with buttons as on a pocket calculator."
          ),
          dgettext("dsl", "Part of the X Window System since the 1980s.")
        ],
        open: %{lines: ["Menu ▸ Apps ▸ Office ▸ Calculator"], note: Shared.menu_note()},
        keys: [
          {"0 – 9 + − * /", dgettext("dsl", "Type the sum")},
          {"=", dgettext("dsl", "Equals, as does Enter on the number pad")}
        ],
        quit: Shared.close_window(),
        tips: [dgettext("dsl", "The DRG button switches between degrees, radians and grads.")],
        license: dgettext("dsl", "The X11 licence (the X Window System)")
      },
      %{
        id: "calendar",
        command: "/usr/local/bin/calendar.lua",
        name: "Calendar",
        tagline: dgettext("dsl", "A month calendar with your own events"),
        about: [
          dgettext(
            "dsl",
            "Its New button adds an event to a day of the month; its View button draws the whole month as a page, with its events."
          ),
          dgettext("dsl", "One of the small programs DSL wrote for itself, in Lua.")
        ],
        open: %{lines: ["Menu ▸ Apps ▸ Office ▸ Calendar"], note: Shared.menu_note()},
        keys: [
          {"◀ ▶", dgettext("dsl", "The previous or next month")},
          {"New", dgettext("dsl", "Add an event to a day")},
          {"View", dgettext("dsl", "See the month as a page")}
        ],
        quit: Shared.close_window(),
        tips: [dgettext("dsl", "Events are lost when the PC is closed.")],
        license: Shared.gpl()
      },
      %{
        id: "xmms",
        command: "xmms",
        name: "XMMS",
        tagline: dgettext("dsl", "The music player that looks like Winamp"),
        about: [
          dgettext(
            "dsl",
            "Plays MP3, Ogg and CD music, with a playlist and an equaliser, in a small skin of its own."
          ),
          dgettext("dsl", "The PC has no music of its own, but its playlist holds a test tone.")
        ],
        open: %{lines: ["Menu ▸ Apps ▸ Sound ▸ Xmms Audio/MPEG"], note: Shared.menu_note()},
        keys: [
          {"X", dgettext("dsl", "Play")},
          {"C", dgettext("dsl", "Pause")},
          {"V", dgettext("dsl", "Stop")}
        ],
        quit: Shared.close_window(),
        tips: [
          dgettext(
            "dsl",
            "For sound, first type %{command} in a terminal and press Enter: then X plays the test tone.",
            command: "sudo modprobe sb io=0x220 irq=5 dma=1 dma16=5"
          ),
          dgettext("dsl", "Its menu opens with a right click on the player.")
        ],
        license: Shared.gpl()
      },
      %{
        id: "dillo",
        command: "dillo file:/usr/share/doc/dsl/getting_started.html",
        name: "Dillo",
        tagline: dgettext("dsl", "A tiny web browser, opened on DSL's own guide"),
        about: [
          dgettext(
            "dsl",
            "Dillo is a browser small enough to fit on DSL; it opens Getting Started with DSL, the guide the PC shows when it starts."
          ),
          dgettext(
            "dsl",
            "The PC has no internet connection, so Dillo shows only the pages on the CD."
          )
        ],
        open: %{lines: ["Menu ▸ Apps ▸ Net ▸ Browsers ▸ Dillo"], note: Shared.menu_note()},
        keys: [
          {"Click", dgettext("dsl", "Follow a link")},
          {"Back", dgettext("dsl", "The previous page")}
        ],
        quit: Shared.close_window(),
        tips: [
          dgettext("dsl", "The guide explains DSL's menus and programs, from the project itself.")
        ],
        license: Shared.gpl()
      }
    ]
  end
end
