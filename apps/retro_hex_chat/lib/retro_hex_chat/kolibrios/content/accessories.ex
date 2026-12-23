# ex_dna:disable-for-next-line a category's own texts: literal gettext data, one module per category
defmodule RetroHexChat.Kolibrios.Content.Accessories do
  @moduledoc "KolibriOS's accessories: paint, text, numbers, music and clocks, as the catalogue (`RetroHexChat.Kolibrios.Catalog`) shows them."
  # ex_dna:disable-for-next-line a category's own texts: literal gettext data, one module per category
  use Gettext, backend: RetroHexChat.Gettext

  alias RetroHexChat.Kolibrios.Content.Shared

  @doc "The programs, in the order they are shown."
  @spec programs() :: [map()]
  def programs do
    [
      %{
        id: "animage",
        command: "/sys/media/animage",
        name: "Animage",
        tagline: dgettext("kolibrios", "A paint program for drawing pictures"),
        about: [
          dgettext(
            "kolibrios",
            "Pencil, brush, shapes, fill and spray, with zoom to the pixel; pictures can be saved and opened."
          )
        ],
        open: %{
          lines: ["Desktop ▸ ANIMAGE", "Menu ▸ Graphics ▸ Animage"],
          note: Shared.run_note("/sys/media/animage")
        },
        keys: [
          {dpgettext("kolibrios", "key", "Drag"),
           dgettext("kolibrios", "Draw with the chosen tool")},
          {"1 2 3 4 8 0", dgettext("kolibrios", "Zoom")},
          {"← → ↑ ↓", dgettext("kolibrios", "Scroll the picture")}
        ],
        quit: Shared.close_window(),
        tips: [dgettext("kolibrios", "Nothing is kept after KolibriOS is closed.")],
        license: Shared.gpl()
      },
      %{
        id: "iconedit",
        command: "/sys/media/iconedit",
        name: "IconEdit",
        tagline: dgettext("kolibrios", "Draw small icons pixel by pixel"),
        about: [
          dgettext(
            "kolibrios",
            "A pixel editor for icons, with a pencil, fill, lines and rectangles."
          )
        ],
        open: %{
          lines: ["Menu ▸ Graphics ▸ IconEdit"],
          note: Shared.run_note("/sys/media/iconedit")
        },
        keys: [
          {dpgettext("kolibrios", "key", "Click"),
           dgettext("kolibrios", "Paint with the first colour")},
          {dpgettext("kolibrios", "key", "Right-click"),
           dgettext("kolibrios", "Paint with the second colour")},
          {"P F L R", dgettext("kolibrios", "Pencil, fill, line, rectangle")},
          {"Z Y", dgettext("kolibrios", "Undo and redo")}
        ],
        quit: Shared.close_window(),
        tips: [],
        license: Shared.gpl()
      },
      %{
        id: "kiv",
        command: "/sys/media/kiv /sys/home.png",
        name: "Kolibri Image Viewer",
        tagline: dgettext("kolibrios", "Look at pictures: PNG, JPG, BMP and GIF"),
        about: [
          dgettext(
            "kolibrios",
            "An image viewer with a slideshow; it opens here on the desktop's own wallpaper."
          )
        ],
        open: %{
          lines: ["Menu ▸ Graphics ▸ Kolibri Image Viewer"],
          note: Shared.run_note("/sys/media/kiv /sys/home.png")
        },
        keys: [
          {"PgUp PgDn", dgettext("kolibrios", "Previous and next picture")},
          {"F", dgettext("kolibrios", "Slideshow")},
          {"= W", dgettext("kolibrios", "Actual size and fit the window")}
        ],
        quit: Shared.close_window(),
        tips: [],
        license: Shared.gpl()
      },
      %{
        id: "palitra",
        command: "/sys/media/palitra",
        name: "Palitra",
        tagline: dgettext("kolibrios", "Pick colours and paint the desktop with them"),
        about: [
          dgettext(
            "kolibrios",
            "Choose two colours and turn them into a gradient or a noisy pattern for the desktop background."
          )
        ],
        open: %{lines: ["Menu ▸ Graphics ▸ Palitra"], note: Shared.run_note("/sys/media/palitra")},
        keys: [
          {dpgettext("kolibrios", "key", "Click"),
           dgettext("kolibrios", "Pick the first colour")},
          {dpgettext("kolibrios", "key", "Right-click"),
           dgettext("kolibrios", "Pick the second colour")}
        ],
        quit: Shared.close_window(),
        tips: [dgettext("kolibrios", "Gradient and Noisy repaint the desktop at once.")],
        license: dgettext("kolibrios", "BSD-style licence (Sergei Steshin)")
      },
      %{
        id: "tinypad",
        command: "/sys/tinypad",
        name: "TinyPad",
        tagline: dgettext("kolibrios", "A small text editor with tabs"),
        about: [
          dgettext(
            "kolibrios",
            "Write and edit text files in tabs; it can also build assembly programs with the Flat Assembler."
          )
        ],
        open: %{
          lines: ["Desktop ▸ TINYPAD", "Menu ▸ Data processing ▸ Tinypad"],
          note: Shared.run_note("/sys/tinypad")
        },
        keys: [
          {"Ctrl+N Ctrl+O Ctrl+S", dgettext("kolibrios", "New, open, save")},
          {"Ctrl+F", dgettext("kolibrios", "Find")},
          {"F9", dgettext("kolibrios", "Build and run an assembly file")}
        ],
        quit: Shared.close_window(),
        tips: [
          dgettext(
            "kolibrios",
            "F9 works on a saved .asm file: open /sys/example.asm and press F9 to build and run it."
          )
        ],
        license: Shared.gpl()
      },
      %{
        id: "cedit",
        command: "/sys/develop/cedit",
        name: "CodeEdit",
        tagline: dgettext("kolibrios", "A code editor with colours"),
        about: [
          dgettext(
            "kolibrios",
            "An editor for programmers that colours the code of many languages, with find and replace and undo."
          )
        ],
        open: %{
          lines: ["Desktop ▸ CEDIT", "Menu ▸ Data processing ▸ CodeEdit"],
          note: Shared.run_note("/sys/develop/cedit")
        },
        keys: [
          {"Ctrl+O Ctrl+S", dgettext("kolibrios", "Open, save")},
          {"Ctrl+F", dgettext("kolibrios", "Find and replace")},
          {"Ctrl+Z Ctrl+Y", dgettext("kolibrios", "Undo, redo")}
        ],
        quit: Shared.close_window(),
        tips: [],
        license: dgettext("kolibrios", "GNU GPL version 3 or later (Anton Krotov)")
      },
      %{
        id: "table",
        command: "/sys/table",
        name: "Table processor",
        tagline: dgettext("kolibrios", "A small spreadsheet with formulas"),
        about: [
          dgettext(
            "kolibrios",
            "Rows and columns of cells that hold numbers, words or formulas worked out for you."
          )
        ],
        open: %{
          lines: ["Menu ▸ Data processing ▸ Table processor"],
          note: Shared.run_note("/sys/table")
        },
        keys: [
          {"← → ↑ ↓", dgettext("kolibrios", "Move")},
          {"F2", dgettext("kolibrios", "Edit a cell")},
          {"Ctrl+F", dgettext("kolibrios", "Show formulas or results")}
        ],
        quit: Shared.close_window(),
        tips: [],
        license: Shared.gpl()
      },
      %{
        id: "calc",
        command: "/sys/calc",
        name: "Calculator",
        tagline: dgettext("kolibrios", "A pocket calculator, also in hex and binary"),
        about: [
          dgettext(
            "kolibrios",
            "Sums in decimal, hexadecimal or binary, with sines, cosines and roots."
          )
        ],
        open: %{
          lines: ["Menu ▸ Data processing ▸ Calculator"],
          note: Shared.run_note("/sys/calc")
        },
        keys: [
          {"0–9", dgettext("kolibrios", "Digits")},
          {"Enter", dgettext("kolibrios", "Result")},
          {"Del", dgettext("kolibrios", "Clear")}
        ],
        quit: Shared.close_with_esc(),
        tips: [],
        license: Shared.gpl()
      },
      %{
        id: "calcplus",
        command: "/sys/calcplus",
        name: "Calculator+",
        tagline: dgettext("kolibrios", "Type a whole sum and get its result"),
        about: [dgettext("kolibrios", "Type an expression such as (2+3)*4 and press Enter.")],
        open: %{
          lines: ["Desktop ▸ CALC+", "Menu ▸ Data processing ▸ Calculator+"],
          note: Shared.run_note("/sys/calcplus")
        },
        keys: [{"Enter", dgettext("kolibrios", "Work it out")}],
        quit: Shared.close_with_esc(),
        tips: [],
        license: Shared.gpl()
      },
      %{
        id: "heed",
        command: "/sys/develop/heed",
        name: "Hex editor",
        tagline: dgettext("kolibrios", "See and change the bytes of any file"),
        about: [
          dgettext(
            "kolibrios",
            "Shows a file as hexadecimal bytes beside their letters; open one of its files to look inside."
          )
        ],
        open: %{
          lines: ["Desktop ▸ HEXEDIT", "Menu ▸ Data processing ▸ Hex editor"],
          note: Shared.run_note("/sys/develop/heed")
        },
        keys: [
          {"Ctrl+O", dgettext("kolibrios", "Open a file")},
          {"Ctrl+F", dgettext("kolibrios", "Find")},
          {"Ctrl+G", dgettext("kolibrios", "Go to a place")}
        ],
        quit: Shared.close_window(),
        tips: [],
        license: Shared.gpl()
      },
      %{
        id: "pixie",
        command: "/sys/media/pixie /sys/sine.mp3",
        name: "Pixie",
        tagline: dgettext("kolibrios", "A music player with a playlist, with sound"),
        about: [
          dgettext(
            "kolibrios",
            "Plays MP3, WAV and XM files aloud through the emulated sound card; here it opens on a short test tone."
          )
        ],
        open: %{
          lines: ["Menu ▸ Multimedia ▸ Pixie Audio"],
          note: Shared.run_note("/sys/media/pixie /sys/sine.mp3")
        },
        keys: [
          {"O", dgettext("kolibrios", "Open a file")},
          {"Space", dgettext("kolibrios", "Play or pause")},
          {"← →", dgettext("kolibrios", "Volume")}
        ],
        quit: Shared.close_window(),
        tips: [
          dgettext(
            "kolibrios",
            "The browser may need a click on the page before it lets sound out."
          )
        ],
        license: Shared.gpl()
      },
      %{
        id: "midamp",
        command: "/sys/media/midamp /sys/kuzkina.mid",
        name: "MidAMP",
        tagline: dgettext("kolibrios", "A MIDI player in the style of WinAmp"),
        about: [
          dgettext(
            "kolibrios",
            "Plays MIDI music through the PC speaker; here it opens on a Russian folk tune."
          )
        ],
        open: %{
          lines: ["Menu ▸ Multimedia ▸ MidAMP"],
          note: Shared.run_note("/sys/media/midamp /sys/kuzkina.mid")
        },
        keys: [
          {"X", dgettext("kolibrios", "Play")},
          {"C", dgettext("kolibrios", "Pause")},
          {"V", dgettext("kolibrios", "Stop")},
          {"Esc", dgettext("kolibrios", "Close")}
        ],
        quit: Shared.close_with_esc(),
        tips: [],
        license: Shared.gpl()
      },
      %{
        id: "piano",
        command: "/sys/media/piano",
        name: "Toy piano",
        tagline: dgettext("kolibrios", "Play the piano on your keyboard"),
        about: [
          dgettext(
            "kolibrios",
            "Two octaves of piano keys, played with the keyboard or the mouse, through the PC speaker."
          )
        ],
        open: %{
          lines: ["Menu ▸ Multimedia ▸ Toy piano"],
          note: Shared.run_note("/sys/media/piano")
        },
        keys: [
          {"Z S X D C", dgettext("kolibrios", "The lower octave")},
          {"Q 2 W E", dgettext("kolibrios", "The upper octave")},
          {dpgettext("kolibrios", "key", "Click"), dgettext("kolibrios", "Play a key")}
        ],
        quit: Shared.close_window(),
        tips: [dgettext("kolibrios", "Double-click the title bar for the help.")],
        license: Shared.gpl()
      },
      %{
        id: "aclock",
        command: "/sys/aclock",
        name: "Analog clock",
        tagline: dgettext("kolibrios", "A clock with hands"),
        about: [dgettext("kolibrios", "The time, on a round clock face.")],
        open: %{lines: ["Menu ▸ Other ▸ Analog clock"], note: Shared.run_note("/sys/aclock")},
        keys: [],
        quit: Shared.close_window(),
        tips: [],
        license: Shared.gpl()
      },
      %{
        id: "calendar",
        command: "/sys/calendar",
        name: "Calendar",
        tagline: dgettext("kolibrios", "A month on a page"),
        about: [dgettext("kolibrios", "Any month of any year; Today brings you back.")],
        open: %{lines: ["Menu ▸ System ▸ Calendar"], note: Shared.run_note("/sys/calendar")},
        keys: [{"← →", dgettext("kolibrios", "Change the year")}],
        quit: Shared.close_window(),
        tips: [dgettext("kolibrios", "Clicking the clock on the taskbar opens it too.")],
        license: Shared.gpl()
      },
      %{
        id: "timer",
        command: "/sys/timer",
        name: "Timer",
        tagline: dgettext("kolibrios", "A stopwatch"),
        about: [dgettext("kolibrios", "Start, pause and reset a stopwatch.")],
        open: %{lines: ["Menu ▸ Other ▸ Timer"], note: Shared.run_note("/sys/timer")},
        keys: [],
        quit: Shared.close_window(),
        tips: [],
        license: Shared.gpl()
      },
      %{
        id: "easyshot",
        command: "/sys/easyshot",
        name: "Easyshot",
        tagline: dgettext("kolibrios", "Take a picture of the screen"),
        about: [
          dgettext(
            "kolibrios",
            "Saves the whole screen as a PNG file on KolibriOS's memory disk."
          )
        ],
        open: %{lines: ["Menu ▸ Other ▸ Easyshot"], note: Shared.run_note("/sys/easyshot")},
        keys: [
          {"Enter", dgettext("kolibrios", "Take the picture")},
          {"Esc", dgettext("kolibrios", "Close")}
        ],
        quit: Shared.close_with_esc(),
        tips: [dgettext("kolibrios", "Ctrl+PrintScreen opens Easyshot too.")],
        license: Shared.gpl()
      },
      %{
        id: "magnify",
        command: "/sys/magnify",
        name: "Screen magnifier",
        tagline: dgettext("kolibrios", "Enlarge the screen around the pointer"),
        about: [dgettext("kolibrios", "A window that shows what is under the mouse, larger.")],
        open: %{
          lines: ["Menu ▸ System ▸ Accessibility ▸ Screen magnifier"],
          note: Shared.run_note("/sys/magnify")
        },
        keys: [
          {dpgettext("kolibrios", "key", "Mouse"),
           dgettext("kolibrios", "Move it over what you want to see")}
        ],
        quit: Shared.close_window(),
        tips: [],
        license: Shared.gpl()
      },
      %{
        id: "zkey",
        command: "/sys/zkey",
        name: "Screen keyboard",
        tagline: dgettext("kolibrios", "A keyboard on the screen"),
        about: [dgettext("kolibrios", "Click its keys to type into the window you used last.")],
        open: %{
          lines: ["Menu ▸ System ▸ Accessibility ▸ Screen keyboard"],
          note: Shared.run_note("/sys/zkey")
        },
        keys: [{dpgettext("kolibrios", "key", "Click"), dgettext("kolibrios", "Type a key")}],
        quit: Shared.close_window(),
        tips: [],
        license: Shared.gpl()
      }
    ]
  end
end
