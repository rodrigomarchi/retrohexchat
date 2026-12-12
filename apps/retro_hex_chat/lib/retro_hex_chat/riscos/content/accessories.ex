# ex_dna:disable-for-next-line a category's own texts: literal gettext data, one module per category
defmodule RetroHexChat.Riscos.Content.Accessories do
  @moduledoc "The RISC OS PC's accessories: drawing, painting, writing, music and small tools, as the catalogue (`RetroHexChat.Riscos.Catalog`) shows them."
  # ex_dna:disable-for-next-line a category's own texts: literal gettext data, one module per category
  use Gettext, backend: RetroHexChat.Gettext

  alias RetroHexChat.Riscos.Content.Shared

  @doc "The programs, in the order they are shown."
  @spec programs() :: [map()]
  def programs do
    [
      %{
        id: "draw",
        command: "Filer_Run HostFS:$.Documents.UserGuide.DrawTutor.Map",
        name: "Draw",
        tagline: dgettext("riscos", "Draw with lines, curves, shapes and text"),
        about: [
          dgettext(
            "riscos",
            "The drawing program of RISC OS: everything stays a shape you can move, stretch and recolour, and it prints sharp at any size."
          ),
          dgettext("riscos", "Here it opens on a map from the RISC OS tutorial.")
        ],
        open: %{
          lines: ["Icon bar ▸ Apps ▸ !Draw"],
          note: Shared.run_note("Filer_Run HostFS:$.Documents.UserGuide.DrawTutor.Map")
        },
        keys: [
          {dpgettext("riscos", "key", "Toolbox"),
           dgettext("riscos", "Pick lines, curves, shapes or text")},
          {dpgettext("riscos", "key", "The wheel"),
           dgettext("riscos", "Opens its menus: style, colours, saving")}
        ],
        quit: Shared.quit_app(),
        tips: [dgettext("riscos", "Double-click a shape's edge to change its points.")],
        license: Shared.rool()
      },
      %{
        id: "paint",
        command: "Filer_Run HostFS:$.Documents.UserGuide.PaintTutor.Flower",
        name: "Paint",
        tagline: dgettext("riscos", "Paint pictures pixel by pixel"),
        about: [
          dgettext(
            "riscos",
            "The painting program of RISC OS, with brushes, sprays, fills and its own colour palette."
          ),
          dgettext("riscos", "Here it opens on a flower from the RISC OS tutorial.")
        ],
        open: %{
          lines: ["Icon bar ▸ Apps ▸ !Paint"],
          note: Shared.run_note("Filer_Run HostFS:$.Documents.UserGuide.PaintTutor.Flower")
        },
        keys: [
          {dpgettext("riscos", "key", "Click"), dgettext("riscos", "Paint with the chosen tool")},
          {dpgettext("riscos", "key", "The wheel"),
           dgettext("riscos", "Opens its menus: tools, zoom, saving")}
        ],
        quit: Shared.quit_app(),
        tips: [
          dgettext("riscos", "The tool window opens from the picture's menu: Paint ▸ Show tools.")
        ],
        license: Shared.rool()
      },
      %{
        id: "edit",
        command: "Filer_Run Resources:$.Apps.!Edit",
        name: "Edit",
        tagline: dgettext("riscos", "Write and change plain text"),
        about: [dgettext("riscos", "The text editor of RISC OS, for notes, lists and programs.")],
        open: %{
          lines: ["Icon bar ▸ Apps ▸ !Edit"],
          note: Shared.run_note("Filer_Run Resources:$.Apps.!Edit")
        },
        keys: [
          {dpgettext("riscos", "key", "Type"), dgettext("riscos", "Write")},
          {dpgettext("riscos", "key", "The wheel"),
           dgettext("riscos", "Opens its menus: find, save, display")}
        ],
        quit: Shared.quit_app(),
        tips: [
          dgettext("riscos", "Clicking its icon on the icon bar opens a new, empty document.")
        ],
        license: Shared.rool()
      },
      %{
        id: "maestro",
        command: "Filer_Run HostFS:$.Documents.Music.Maestro.BachFXVI",
        name: "Maestro",
        tagline: dgettext("riscos", "Write music on a stave and play it"),
        about: [
          dgettext(
            "riscos",
            "Put notes, rests and keys on a stave and play them back; here it opens on a piece by Bach."
          ),
          dgettext("riscos", "Acorn's music program, from 1993.")
        ],
        open: %{
          lines: ["Icon bar ▸ Apps ▸ !Maestro"],
          note: Shared.run_note("Filer_Run HostFS:$.Documents.Music.Maestro.BachFXVI")
        },
        keys: [
          {dpgettext("riscos", "key", "Click a note"),
           dgettext("riscos", "Pick it, then click the stave to place it")},
          {dpgettext("riscos", "key", "The wheel"),
           dgettext("riscos", "Opens its menus: play, stop, tempo")}
        ],
        quit: Shared.quit_app(),
        tips: [dgettext("riscos", "Menu ▸ Play plays the tune.")],
        license: Shared.rool()
      },
      %{
        id: "scicalc",
        command: "Filer_Run Resources:$.Apps.!SciCalc",
        name: "SciCalc",
        tagline: dgettext("riscos", "A scientific calculator"),
        about: [
          dgettext("riscos", "Sums, powers, brackets and trigonometry, in four number bases.")
        ],
        open: %{
          lines: ["Icon bar ▸ Apps ▸ !SciCalc"],
          note: Shared.run_note("Filer_Run Resources:$.Apps.!SciCalc")
        },
        keys: [
          {"0–9 + - * /", dgettext("riscos", "Type a sum")},
          {"Return", dgettext("riscos", "Result")},
          {"Esc", dgettext("riscos", "Clear")}
        ],
        quit: Shared.quit_app(),
        tips: [dgettext("riscos", "A to F type hexadecimal digits.")],
        license: Shared.rool()
      },
      %{
        id: "alarm",
        command: "Filer_Run Resources:$.Apps.!Alarm",
        name: "Alarm",
        tagline: dgettext("riscos", "A clock that reminds you of things"),
        about: [
          dgettext(
            "riscos",
            "The clock on the icon bar; set an alarm with a message for any day and time."
          )
        ],
        open: %{
          lines: ["Icon bar ▸ Apps ▸ !Alarm"],
          note: Shared.run_note("Filer_Run Resources:$.Apps.!Alarm")
        },
        keys: [
          {dpgettext("riscos", "key", "Click"), dgettext("riscos", "Open the alarm window")},
          {dpgettext("riscos", "key", "The wheel"),
           dgettext("riscos", "Over the clock: set the time format")}
        ],
        quit: Shared.quit_app(),
        tips: [],
        license: Shared.rool()
      },
      %{
        id: "chars",
        command: "Filer_Run Resources:$.Apps.!Chars",
        name: "Chars",
        tagline: dgettext("riscos", "Every character of a font"),
        about: [
          dgettext("riscos", "Click a symbol and it is typed into the window you are writing in.")
        ],
        open: %{
          lines: ["Icon bar ▸ Apps ▸ !Chars"],
          note: Shared.run_note("Filer_Run Resources:$.Apps.!Chars")
        },
        keys: [{dpgettext("riscos", "key", "Click"), dgettext("riscos", "Type that character")}],
        quit: Shared.quit_app(),
        tips: [dgettext("riscos", "Pick another font at the top of its window.")],
        license: Shared.rool()
      },
      %{
        id: "closeup",
        command: "Filer_Run Resources:$.Apps.!CloseUp",
        name: "CloseUp",
        tagline: dgettext("riscos", "A magnifying glass for the screen"),
        about: [
          dgettext(
            "riscos",
            "Enlarges the part of the screen around the pointer or the text cursor."
          )
        ],
        open: %{
          lines: ["Icon bar ▸ Apps ▸ !CloseUp"],
          note: Shared.run_note("Filer_Run Resources:$.Apps.!CloseUp")
        },
        keys: [
          {dpgettext("riscos", "key", "The wheel"),
           dgettext("riscos", "Over its window: change the zoom")}
        ],
        quit: Shared.quit_app(),
        tips: [],
        license: Shared.rool()
      }
    ]
  end
end
