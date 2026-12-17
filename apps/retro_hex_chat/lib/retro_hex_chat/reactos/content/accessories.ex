# ex_dna:disable-for-next-line a category's own texts: literal gettext data, one module per category
defmodule RetroHexChat.Reactos.Content.Accessories do
  @moduledoc "The ReactOS PC's accessories — drawing, writing, the calculator and the tools for reading the screen — as the catalogue (`RetroHexChat.Reactos.Catalog`) shows them."
  # ex_dna:disable-for-next-line a category's own texts: literal gettext data, one module per category
  use Gettext, backend: RetroHexChat.Gettext

  alias RetroHexChat.Reactos.Content.Shared

  @doc "The programs, in the order they are shown."
  @spec programs() :: [map()]
  def programs do
    [
      %{
        id: "paint",
        command: "mspaint",
        name: "Paint",
        tagline: dgettext("reactos", "Draw with a pencil, brushes, shapes and a paint bucket"),
        about: [
          dgettext(
            "reactos",
            "The drawing program of the era: pick a tool on the left and a colour at the top, then draw with the mouse. Lines, rectangles, ellipses, text, the spray can and the bucket fill are all there."
          ),
          dgettext("reactos", "ReactOS's Paint is its own, written by its volunteers.")
        ],
        open: %{
          lines: ["Start ▸ Programs ▸ Accessories ▸ Paint"],
          note: Shared.run_note("mspaint")
        },
        keys: [
          {dpgettext("reactos", "key", "Click a colour"),
           dgettext("reactos", "Draw with it (right-click: the second colour)")},
          {"Delete", dgettext("reactos", "Erase the selected part")}
        ],
        quit: Shared.close_window(),
        tips: [
          dgettext(
            "reactos",
            "Image ▸ Attributes sets the size of the picture."
          ),
          dgettext(
            "reactos",
            "Nothing is saved when the PC is switched off: keep a drawing by taking a screenshot of your own screen."
          )
        ],
        license: "GNU Lesser General Public License, Version 2 or later"
      },
      %{
        id: "wordpad",
        command: "wordpad",
        name: "WordPad",
        tagline: dgettext("reactos", "A word processor with fonts, bold, italics and alignment"),
        about: [
          dgettext(
            "reactos",
            "Write a letter or a page with formatting: choose fonts and sizes, bold and italics, colours, and align paragraphs left, centre or right."
          ),
          dgettext(
            "reactos",
            "WordPad comes from Wine, the free project that runs Windows programs on other systems; ReactOS shares much of its code."
          )
        ],
        open: %{
          lines: ["Start ▸ Programs ▸ Accessories ▸ WordPad"],
          note: Shared.run_note("wordpad")
        },
        keys: [
          {"Ctrl+L / Ctrl+E / Ctrl+R", dgettext("reactos", "Align left, centre or right")},
          {"Ctrl+F", dgettext("reactos", "Find a word")},
          {"Ctrl+A", dgettext("reactos", "Select everything")}
        ],
        quit: Shared.close_window(),
        tips: [
          dgettext("reactos", "Format ▸ Font changes the font of the selected text.")
        ],
        license: "GNU Lesser General Public License, Version 2.1 or later (Wine)"
      },
      %{
        id: "notepad",
        command: "notepad",
        name: "Notepad",
        tagline: dgettext("reactos", "The plain text editor"),
        about: [
          dgettext(
            "reactos",
            "Notepad writes plain text, with no formatting: notes, lists, and the .TXT and .INI files programs read."
          ),
          dgettext(
            "reactos",
            "It began in Wine, the free project that runs Windows programs on other systems, and ReactOS has kept working on it."
          )
        ],
        open: %{
          lines: ["Start ▸ Programs ▸ Accessories ▸ Notepad"],
          note: Shared.run_note("notepad")
        },
        keys: [
          {"F5", dgettext("reactos", "Write the time and date")},
          {"Ctrl+H", dgettext("reactos", "Replace a word")},
          {"F3", dgettext("reactos", "Find the next one")}
        ],
        quit: Shared.close_window(),
        tips: [
          dgettext("reactos", "Format ▸ Word Wrap keeps long lines inside the window.")
        ],
        license: "GNU Lesser General Public License, Version 2.1 or later"
      },
      %{
        id: "calculator",
        command: "calc",
        name: "Calculator",
        tagline: dgettext("reactos", "A desk calculator, and a scientific one"),
        about: [
          dgettext(
            "reactos",
            "Click the buttons or type on the keyboard. The View menu switches to the scientific calculator, with powers, roots, trigonometry and other number bases."
          ),
          dgettext(
            "reactos",
            "It comes from Wine, the free project that runs Windows programs on other systems."
          )
        ],
        open: %{
          lines: ["Start ▸ Programs ▸ Accessories ▸ Calculator"],
          note: Shared.run_note("calc")
        },
        keys: [
          {"0–9 + - * /", dgettext("reactos", "Type the numbers and operations")},
          {"Enter", dgettext("reactos", "Equals")},
          {"Esc", dgettext("reactos", "Clear")}
        ],
        quit: Shared.close_window(),
        tips: [dgettext("reactos", "View ▸ Scientific shows the scientific calculator.")],
        license: "GNU Lesser General Public License, Version 2.1 or later (Wine)"
      },
      %{
        id: "charmap",
        command: "charmap",
        name: "Character Map",
        tagline: dgettext("reactos", "Every character of a font, to copy into your text"),
        about: [
          dgettext(
            "reactos",
            "Pick a font and see all of its characters: accents, symbols, arrows and pictures. Select one, copy it and paste it into WordPad or Notepad."
          )
        ],
        open: %{
          lines: ["Start ▸ Programs ▸ Accessories ▸ System Tools ▸ Character Map"],
          note: Shared.run_note("charmap")
        },
        keys: [
          {dpgettext("reactos", "key", "Double-click"),
           dgettext("reactos", "Add the character to the box for copying")}
        ],
        quit: Shared.close_window(),
        tips: [dgettext("reactos", "The Wingdings fonts are pictures, not letters.")],
        license: "GNU General Public License, Version 2"
      },
      %{
        id: "osk",
        command: "osk",
        name: "On-Screen Keyboard",
        tagline: dgettext("reactos", "A keyboard you type on with the mouse"),
        about: [
          dgettext(
            "reactos",
            "A whole keyboard in a window: click its keys and they go to the program you were using. Made for people who cannot use a keyboard, and handy on a touch screen."
          )
        ],
        open: %{
          lines: ["Start ▸ Programs ▸ Accessories ▸ Accessibility ▸ On-Screen Keyboard"],
          note: Shared.run_note("osk")
        },
        keys: [
          {dpgettext("reactos", "key", "Click a key"),
           dgettext("reactos", "Type it in the last window you used")}
        ],
        quit: Shared.close_by_its_cross(),
        tips: [dgettext("reactos", "A notice about what it is made for opens first: click OK.")],
        license: "GNU General Public License, Version 2 or later"
      },
      %{
        id: "magnify",
        command: "magnify",
        name: "Magnify",
        tagline: dgettext("reactos", "A magnifying glass that follows the mouse"),
        about: [
          dgettext(
            "reactos",
            "Magnify shows the part of the screen around the mouse, enlarged, in a strip at the top. Made for people who see small text with difficulty."
          )
        ],
        open: %{
          lines: ["Start ▸ Programs ▸ Accessories ▸ Accessibility ▸ Magnify"],
          note: Shared.run_note("magnify")
        },
        keys: [],
        quit: Shared.close_window(),
        tips: [
          dgettext("reactos", "A notice about what it is made for opens first: click OK."),
          dgettext("reactos", "Its settings window chooses how much it enlarges.")
        ],
        license: "GNU General Public License, Version 2 or later"
      }
    ]
  end
end
