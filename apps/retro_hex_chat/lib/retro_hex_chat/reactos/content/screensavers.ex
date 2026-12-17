# ex_dna:disable-for-next-line a category's own texts: literal gettext data, one module per category
defmodule RetroHexChat.Reactos.Content.Screensavers do
  @moduledoc "The ReactOS PC's screen savers, as the catalogue (`RetroHexChat.Reactos.Catalog`) shows them: each starts at once from the Run box, or is chosen in Display."
  # ex_dna:disable-for-next-line a category's own texts: literal gettext data, one module per category
  use Gettext, backend: RetroHexChat.Gettext

  alias RetroHexChat.Reactos.Content.Shared

  @doc "The screen savers, in the order they are shown."
  @spec programs() :: [map()]
  def programs do
    [
      saver(
        "matrix",
        "Matrix",
        dgettext("reactos", "Green characters raining down a black screen"),
        dgettext(
          "reactos",
          "Columns of green glyphs fall and flicker, in the style of the film. Written by J Brown and given to ReactOS in the public domain."
        ),
        dgettext("reactos", "Public domain (J Brown)")
      ),
      saver(
        "starfield",
        "Starfield",
        dgettext("reactos", "Flying through the stars"),
        dgettext("reactos", "Stars stream past as if the screen were a ship's window."),
        "GNU General Public License, Version 2"
      ),
      saver(
        "mazescr",
        "Maze",
        dgettext("reactos", "A maze that builds itself and then solves itself"),
        dgettext(
          "reactos",
          "A maze is drawn corridor by corridor, then a path finds its way through it, again and again. It began as a Sun workstation demo in 1985."
        ),
        dgettext("reactos", "Permissive licence of Sun Microsystems and MIT (see its source)")
      ),
      saver(
        "butterflies",
        "Butterflies",
        dgettext("reactos", "Butterflies fluttering in 3D"),
        dgettext("reactos", "Butterflies flap across the screen, drawn with OpenGL."),
        dgettext("reactos", "Part of ReactOS (GNU General Public License, Version 2)")
      ),
      saver(
        "3dtext",
        "3D Text",
        dgettext("reactos", "Words turning in three dimensions"),
        dgettext(
          "reactos",
          "The words \"ReactOS Rocks!\" spin and tumble in 3D, drawn with OpenGL."
        ),
        "GNU General Public License"
      ),
      saver(
        "cylfrac",
        "Cylinder Fractal",
        dgettext("reactos", "A spinning fractal of coloured cylinders"),
        dgettext("reactos", "Cylinders branch into a turning fractal tree, drawn with OpenGL."),
        "GNU General Public License"
      ),
      saver(
        "circles",
        "Circles",
        dgettext("reactos", "Coloured circles drifting and overlapping"),
        dgettext("reactos", "Circles of colour drift and overlap across the screen."),
        "GNU General Public License"
      ),
      saver(
        "ssstars",
        "Stars",
        dgettext("reactos", "A starfield drawn with OpenGL"),
        dgettext("reactos", "A field of stars rushing towards you, drawn with OpenGL."),
        "GNU Lesser General Public License"
      )
    ]
  end

  # Measured on the PC: these OpenGL ones take 10 to 20 seconds to appear.
  defp slow_start(id) when id in ~w(butterflies 3dtext ssstars),
    do: [dgettext("reactos", "It takes ten to twenty seconds to appear.")]

  defp slow_start(_id), do: []

  defp saver(id, name, tagline, about, license) do
    command = "#{id}.scr /s"

    %{
      id: id,
      command: command,
      name: name,
      tagline: tagline,
      about: [about],
      open: %{lines: [command], note: Shared.run_note(command)},
      keys: [],
      quit: Shared.stop_screensaver(),
      tips:
        slow_start(id) ++
          [
            dgettext(
              "reactos",
              "To have it start by itself: Control Panel ▸ Display ▸ Screen Saver."
            )
          ],
      license: license
    }
  end
end
