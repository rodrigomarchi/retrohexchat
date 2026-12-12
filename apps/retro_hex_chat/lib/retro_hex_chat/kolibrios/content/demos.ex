# ex_dna:disable-for-next-line a category's own texts: literal gettext data, one module per category
defmodule RetroHexChat.Kolibrios.Content.Demos do
  @moduledoc "The KolibriOS PC's 2D and 3D demos, as the catalogue (`RetroHexChat.Kolibrios.Catalog`) shows them."
  # ex_dna:disable-for-next-line a category's own texts: literal gettext data, one module per category
  use Gettext, backend: RetroHexChat.Gettext

  alias RetroHexChat.Kolibrios.Content.Shared

  @doc "The programs, in the order they are shown."
  @spec programs() :: [map()]
  def programs do
    [
      %{
        id: "plasma",
        command: "/sys/demos/plasma",
        name: "Plasma",
        tagline: dgettext("kolibrios", "The classic colour-cycling plasma"),
        about: [
          dgettext(
            "kolibrios",
            "Waves of colour flow across the window, the effect every demo of the 1990s had."
          )
        ],
        open: %{lines: ["Menu ▸ 2D Demos ▸ Plasma"], note: Shared.run_note("/sys/demos/plasma")},
        keys: [{dpgettext("kolibrios", "key", "Any key"), dgettext("kolibrios", "Close")}],
        quit: %{
          key: dpgettext("kolibrios", "key", "Any key"),
          action: dgettext("kolibrios", "closes it, or Alt+F4")
        },
        tips: [],
        license: Shared.gpl()
      },
      %{
        id: "firework",
        command: "/sys/demos/firework",
        name: "FireWork",
        tagline: dgettext("kolibrios", "Fireworks bursting in the night sky"),
        about: [
          dgettext("kolibrios", "Rockets rise and burst into falling sparks, over and over.")
        ],
        open: %{
          lines: ["Menu ▸ 2D Demos ▸ FireWork"],
          note: Shared.run_note("/sys/demos/firework")
        },
        keys: [{"Esc", dgettext("kolibrios", "Close")}],
        quit: Shared.close_with_esc(),
        tips: [],
        license: Shared.gpl()
      },
      %{
        id: "tube",
        command: "/sys/demos/tube",
        name: "Tube",
        tagline: dgettext("kolibrios", "A flight through a 3D tunnel"),
        about: [dgettext("kolibrios", "The window flies forever down a textured tunnel.")],
        open: %{lines: ["Menu ▸ 2D Demos ▸ Tube"], note: Shared.run_note("/sys/demos/tube")},
        keys: [{dpgettext("kolibrios", "key", "Any key"), dgettext("kolibrios", "Close")}],
        quit: %{
          key: dpgettext("kolibrios", "key", "Any key"),
          action: dgettext("kolibrios", "closes it, or Alt+F4")
        },
        tips: [],
        license: Shared.gpl()
      },
      %{
        id: "unvwater",
        command: "/sys/demos/unvwater",
        name: "UnvWater",
        tagline: dgettext("kolibrios", "Water that ripples on the screen"),
        about: [dgettext("kolibrios", "Drops fall on a pool and their ripples spread and cross.")],
        open: %{
          lines: ["Menu ▸ 2D Demos ▸ UnvWater"],
          note: Shared.run_note("/sys/demos/unvwater")
        },
        keys: [{"Esc", dgettext("kolibrios", "Close")}],
        quit: Shared.close_with_esc(),
        tips: [],
        license: Shared.gpl()
      },
      %{
        id: "spiral",
        command: "/sys/demos/spiral",
        name: "Spiral",
        tagline: dgettext("kolibrios", "A colour spiral over the whole screen"),
        about: [
          dgettext(
            "kolibrios",
            "Lines turn and turn into a colour spiral; it is also the PC's screen saver."
          )
        ],
        open: %{lines: ["Menu ▸ 2D Demos ▸ Spiral"], note: Shared.run_note("/sys/demos/spiral")},
        keys: [{dpgettext("kolibrios", "key", "Any key"), dgettext("kolibrios", "Close")}],
        quit: %{
          key: dpgettext("kolibrios", "key", "Any key"),
          action: dgettext("kolibrios", "closes it, or Alt+F4")
        },
        tips: [],
        license: Shared.gpl()
      },
      %{
        id: "web",
        command: "/sys/demos/web",
        name: "Web",
        tagline: dgettext("kolibrios", "A spinning web of lines over the whole screen"),
        about: [dgettext("kolibrios", "A screen saver: lines spin into a moving web.")],
        open: %{lines: ["Menu ▸ 2D Demos ▸ Web"], note: Shared.run_note("/sys/demos/web")},
        keys: [{"Esc", dgettext("kolibrios", "Close")}],
        quit: Shared.close_with_esc(),
        tips: [],
        license: dgettext("kolibrios", "BSD licence (Alexander Meshcheryakov)")
      },
      %{
        id: "movback",
        command: "/sys/demos/movback",
        name: "Moveback",
        tagline: dgettext("kolibrios", "A hypnotic moving pattern"),
        about: [dgettext("kolibrios", "A grey pattern that seems to move forever.")],
        open: %{
          lines: ["Menu ▸ 2D Demos ▸ Moveback"],
          note: Shared.run_note("/sys/demos/movback")
        },
        keys: [{dpgettext("kolibrios", "key", "Any key"), dgettext("kolibrios", "Close")}],
        quit: %{
          key: dpgettext("kolibrios", "key", "Any key"),
          action: dgettext("kolibrios", "closes it, or Alt+F4")
        },
        tips: [],
        license: Shared.gpl()
      },
      %{
        id: "eyes",
        command: "/sys/demos/eyes",
        name: "Eyes",
        tagline: dgettext("kolibrios", "Cartoon eyes that follow your pointer"),
        about: [
          dgettext(
            "kolibrios",
            "A pair of eyes on the desktop watches the mouse wherever it goes."
          )
        ],
        open: %{lines: ["Menu ▸ 2D Demos ▸ Eyes"], note: Shared.run_note("/sys/demos/eyes")},
        keys: [
          {dpgettext("kolibrios", "key", "Mouse"),
           dgettext("kolibrios", "Move it and the eyes follow")}
        ],
        quit: %{key: nil, action: dgettext("kolibrios", "Click the eyes to close them")},
        tips: [],
        license: Shared.gpl()
      },
      %{
        id: "trantest",
        command: "/sys/demos/trantest",
        name: "TranTest",
        tagline: dgettext("kolibrios", "Coloured triangles as fast as the PC can draw"),
        about: [
          dgettext(
            "kolibrios",
            "A speed test: random triangles fill the window, with frames per second counted."
          )
        ],
        open: %{
          lines: ["Menu ▸ 2D Demos ▸ TranTest"],
          note: Shared.run_note("/sys/demos/trantest")
        },
        keys: [],
        quit: Shared.close_window(),
        tips: [],
        license: Shared.gpl()
      },
      %{
        id: "bcdclk",
        command: "/sys/demos/bcdclk",
        name: "Binary clock",
        tagline: dgettext("kolibrios", "The time in binary lights"),
        about: [
          dgettext(
            "kolibrios",
            "A clock that shows each digit of the time as a column of lights."
          )
        ],
        open: %{
          lines: ["Menu ▸ Other ▸ Binary clock"],
          note: Shared.run_note("/sys/demos/bcdclk")
        },
        keys: [],
        quit: Shared.close_window(),
        tips: [],
        license: Shared.gpl()
      },
      %{
        id: "gears",
        command: "/sys/3d/gears",
        name: "Gears",
        tagline: dgettext("kolibrios", "Three spinning 3D gears"),
        about: [
          dgettext(
            "kolibrios",
            "The classic 3D demo: three gears turn together, drawn by KolibriOS's small 3D library."
          )
        ],
        open: %{lines: ["Menu ▸ 3D Demos ▸ Gears"], note: Shared.run_note("/sys/3d/gears")},
        keys: [
          {"← → ↑ ↓", dgettext("kolibrios", "Turn the view")},
          {"+ -", dgettext("kolibrios", "Zoom")},
          {"P", dgettext("kolibrios", "Pause")},
          {"Esc", dgettext("kolibrios", "Close")}
        ],
        quit: Shared.close_with_esc(),
        tips: [],
        license: Shared.gpl()
      },
      %{
        id: "ray",
        command: "/sys/3d/ray",
        name: "Ray tracing",
        tagline: dgettext("kolibrios", "A tiny ray tracer drawing a turning scene"),
        about: [
          dgettext(
            "kolibrios",
            "Each frame is worked out ray by ray, as film studios do, in a few kilobytes."
          )
        ],
        open: %{lines: ["Menu ▸ 3D Demos ▸ Ray tracing"], note: Shared.run_note("/sys/3d/ray")},
        keys: [],
        quit: Shared.close_window(),
        tips: [],
        license: Shared.gpl()
      },
      %{
        id: "free3d04",
        command: "/sys/3d/free3d04",
        name: "Labyrinth",
        tagline: dgettext("kolibrios", "Walk through a 3D maze"),
        about: [dgettext("kolibrios", "A first-person walk through textured corridors.")],
        open: %{lines: ["Menu ▸ 3D Demos ▸ Labyrinth"], note: Shared.run_note("/sys/3d/free3d04")},
        keys: [
          {"↑ ↓", dgettext("kolibrios", "Walk")},
          {"← →", dgettext("kolibrios", "Turn")},
          {"Esc", dgettext("kolibrios", "Close")}
        ],
        quit: Shared.close_with_esc(),
        tips: [dgettext("kolibrios", "The mouse over the window moves you too.")],
        license: Shared.gpl()
      },
      %{
        id: "3dcube2",
        command: "/sys/3d/3dcube2",
        name: "Cube",
        tagline: dgettext("kolibrios", "A spinning solid cube"),
        about: [
          dgettext("kolibrios", "A coloured cube turns in space, with its frame rate shown.")
        ],
        open: %{lines: ["Menu ▸ 3D Demos ▸ Cube"], note: Shared.run_note("/sys/3d/3dcube2")},
        keys: [],
        quit: Shared.close_window(),
        tips: [],
        license: Shared.gpl()
      },
      %{
        id: "3dwav",
        command: "/sys/3d/3dwav",
        name: "Waved area",
        tagline: dgettext("kolibrios", "A 3D surface of rolling waves"),
        about: [dgettext("kolibrios", "A grid rises and falls like the sea.")],
        open: %{lines: ["Menu ▸ 3D Demos ▸ Waved area"], note: Shared.run_note("/sys/3d/3dwav")},
        keys: [],
        quit: Shared.close_window(),
        tips: [],
        license: Shared.gpl()
      },
      %{
        id: "view3ds",
        command: "/sys/3d/view3ds",
        name: "View3DS",
        tagline: dgettext("kolibrios", "Turn and light a 3D model"),
        about: [
          dgettext(
            "kolibrios",
            "Opens a 3D house model: turn it, zoom it and try its shading and effects."
          )
        ],
        open: %{lines: ["Menu ▸ 3D Demos ▸ View3DS"], note: Shared.run_note("/sys/3d/view3ds")},
        keys: [
          {"← → ↑ ↓", dgettext("kolibrios", "Move the model")},
          {"+ -", dgettext("kolibrios", "Zoom")},
          {"PgUp PgDn", dgettext("kolibrios", "Turn it")}
        ],
        quit: Shared.close_window(),
        tips: [dgettext("kolibrios", "Try the shading buttons at the side.")],
        license: Shared.gpl()
      }
    ]
  end
end
