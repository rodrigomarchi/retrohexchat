# ex_dna:disable-for-next-line a category's own texts: literal gettext data, one module per category
defmodule RetroHexChat.Atarist.Content.Games do
  @moduledoc "The Atari ST's games, as the catalogue (`RetroHexChat.Atarist.Catalog`) shows them."
  # ex_dna:disable-for-next-line a category's own texts: literal gettext data, one module per category
  use Gettext, backend: RetroHexChat.Gettext

  alias RetroHexChat.Atarist.Content.Shared

  @doc "The programs, in the order they are shown."
  @spec programs() :: [map()]
  def programs do
    [
      %{
        id: "uranus",
        command: "uranus",
        name: "Uranus Lander",
        tagline: dgettext("atarist", "Land your craft on Uranus without crashing"),
        about: [
          dgettext(
            "atarist",
            "Turn and fire your thrusters to set the lander down gently on the landing pad, before the fuel runs out."
          ),
          dgettext(
            "atarist",
            "Chris Collins wrote it in 2026 for the Amiga, and brought it to the Atari ST the same year."
          )
        ],
        open: %{lines: ["Disk ▸ Uranus Lander"], note: Shared.disk_note("Uranus Lander")},
        keys: [
          {"← →", dgettext("atarist", "Turn")},
          {"Space", dgettext("atarist", "Thrust; on the title, start")},
          {"M", dgettext("atarist", "Music on or off")}
        ],
        quit: Shared.change_disk(),
        tips: [dgettext("atarist", "Land slowly and upright: a hard landing is a crash.")],
        license: dgettext("atarist", "MIT licence (Chris Collins)")
      },
      %{
        id: "nova",
        command: "nova",
        name: "Nova Defense",
        tagline: dgettext("atarist", "Shoot down the waves of aliens before they land"),
        about: [
          dgettext(
            "atarist",
            "Move your ship along the bottom and shoot the aliens marching down, from behind your shields."
          ),
          dgettext(
            "atarist",
            "Chris Collins wrote it in 2026 for the Amiga, and brought it to the Atari ST the same year."
          )
        ],
        open: %{lines: ["Disk ▸ Nova Defense"], note: Shared.disk_note("Nova Defense")},
        keys: [
          {"← →", dgettext("atarist", "Move")},
          {"Space", dgettext("atarist", "Fire; on the title, start")}
        ],
        quit: Shared.change_disk(),
        tips: [dgettext("atarist", "The comet flying across is worth extra points.")],
        license: dgettext("atarist", "MIT licence (Chris Collins)")
      },
      %{
        id: "frog",
        command: "frog",
        name: "Frank the Frog",
        tagline: dgettext("atarist", "Help a frog across the road and the river"),
        about: [
          dgettext(
            "atarist",
            "Hop across the traffic, then over the logs on the river, to reach a home on the far bank."
          ),
          dgettext(
            "atarist",
            "Chris Collins wrote it in 2026 for the Amiga, and brought it to the Atari ST the same year."
          )
        ],
        open: %{lines: ["Disk ▸ Frank the Frog"], note: Shared.disk_note("Frank the Frog")},
        keys: [
          {"← → ↑ ↓", dgettext("atarist", "Hop")},
          {"Space", dgettext("atarist", "Start")},
          {"Esc", dgettext("atarist", "Quit the game")}
        ],
        quit: Shared.change_disk(),
        tips: [],
        license: dgettext("atarist", "MIT licence (Chris Collins)")
      },
      %{
        id: "core",
        command: "core",
        name: "CORE",
        tagline: dgettext("atarist", "A neon arcade game through rotating gates"),
        about: [
          dgettext(
            "atarist",
            "Fly through the grid's rotating gates, jumping at the yellow ones, before time runs out. Three levels of difficulty."
          )
        ],
        open: %{lines: ["Disk ▸ CORE"], note: Shared.disk_note("CORE")},
        keys: [
          {"1 2 3", dgettext("atarist", "Pick the difficulty")},
          {"Space", dgettext("atarist", "Enter the grid")},
          {"M", dgettext("atarist", "Music on or off")}
        ],
        quit: Shared.change_disk(),
        tips: [
          dgettext(
            "atarist",
            "It uses the blitter chip when the ST has one, and plain code when not."
          )
        ],
        license: dgettext("atarist", "MIT licence (flindholm-lab)")
      },
      %{
        id: "rayoid",
        command: "rayoid",
        name: "Rayoïd",
        tagline:
          dgettext("atarist", "An Asteroids-style shooter from 1992, with two-player games"),
        about: [
          dgettext(
            "atarist",
            "Turn, thrust and fire to blast the rocks in space; two players can share the keyboard, too. Raymond Hill wrote it at the end of 1992 and has since put it in the public domain."
          ),
          dgettext("atarist", "Its menus also speak French.")
        ],
        open: %{lines: ["Disk ▸ Rayoïd"], note: Shared.disk_note("Rayoïd")},
        keys: [
          {"↑ ↓", dgettext("atarist", "Walk through the menus")},
          {"Return", dgettext("atarist", "Choose")},
          {"Page Up", dgettext("atarist", "The ST's Undo key: back to the previous menu")},
          {"Z X", dgettext("atarist", "Turn left, turn right")},
          {dpgettext("atarist", "key", "Right Shift"), dgettext("atarist", "Fire")},
          {"/", dgettext("atarist", "Motor")},
          {".", dgettext("atarist", "Brake")},
          {"Space", dgettext("atarist", "Hyperspace")},
          {"Esc", dgettext("atarist", "Pause")}
        ],
        quit: Shared.change_disk(),
        tips: [
          dgettext(
            "atarist",
            "It still says \"unregistered copy\": it was shareware once, and is free now."
          )
        ],
        license: dgettext("atarist", "Public domain (Raymond Hill)")
      }
    ]
  end
end
