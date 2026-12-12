# ex_dna:disable-for-next-line a category's own texts: literal gettext data, one module per category
defmodule RetroHexChat.Riscos.Content.Games do
  @moduledoc "The RISC OS PC's games, as the catalogue (`RetroHexChat.Riscos.Catalog`) shows them."
  # ex_dna:disable-for-next-line a category's own texts: literal gettext data, one module per category
  use Gettext, backend: RetroHexChat.Gettext

  alias RetroHexChat.Riscos.Content.Shared

  @doc "The programs, in the order they are shown."
  @spec programs() :: [map()]
  def programs do
    [
      %{
        id: "blocks",
        command: "Filer_Run HostFS:$.Diversions.!Blocks",
        name: "Blocks",
        tagline: dgettext("riscos", "Falling blocks, the RISC OS way"),
        about: [
          dgettext(
            "riscos",
            "Steer the falling shapes so they fill whole rows; a full row disappears."
          ),
          dgettext("riscos", "Choose Auto from its menu and the computer plays by itself.")
        ],
        open: %{
          lines: ["Icon bar ▸ HostFS ▸ Diversions ▸ !Blocks"],
          note: Shared.run_note("Filer_Run HostFS:$.Diversions.!Blocks")
        },
        keys: [
          {"1", dgettext("riscos", "Move left")},
          {"2", dgettext("riscos", "Turn")},
          {"3", dgettext("riscos", "Move right")},
          {"Space", dgettext("riscos", "Drop")}
        ],
        quit: Shared.quit_app(),
        tips: [
          dgettext(
            "riscos",
            "Its menu (the wheel, over the window) starts a new game and changes the keys."
          )
        ],
        license: Shared.rool()
      },
      %{
        id: "meteors",
        command: "Filer_Run HostFS:$.Diversions.!Meteors",
        name: "Meteors",
        tagline: dgettext("riscos", "Blast the meteors in an Asteroids-style space game"),
        about: [
          dgettext(
            "riscos",
            "Turn your ship, thrust and fire to break up the meteors before they hit you."
          ),
          dgettext(
            "riscos",
            "Written by Neil Raine in 1990, one of the classic Archimedes games."
          )
        ],
        open: %{
          lines: ["Icon bar ▸ HostFS ▸ Diversions ▸ !Meteors"],
          note: Shared.run_note("Filer_Run HostFS:$.Diversions.!Meteors")
        },
        keys: [
          {"Z X", dgettext("riscos", "Turn")},
          {"Shift", dgettext("riscos", "Thrust")},
          {"Return", dgettext("riscos", "Fire")},
          {"Space", dgettext("riscos", "Hyperspace")},
          {"P", dgettext("riscos", "Pause")}
        ],
        quit: Shared.quit_app(),
        tips: [dgettext("riscos", "Esc switches between full screen and a window.")],
        license: dgettext("riscos", "BSD licence (Neil Raine), shipped with RISC OS 5")
      },
      %{
        id: "minehunt",
        command: "Filer_Run HostFS:$.Diversions.!MineHunt",
        name: "MineHunt",
        tagline: dgettext("riscos", "Minesweeper: clear the field without touching a mine"),
        about: [
          dgettext(
            "riscos",
            "Each number says how many mines touch that square; use them to find every mine."
          ),
          dgettext("riscos", "Five levels, from a small field to a huge one, and your own size.")
        ],
        open: %{
          lines: ["Icon bar ▸ HostFS ▸ Diversions ▸ !MineHunt"],
          note: Shared.run_note("Filer_Run HostFS:$.Diversions.!MineHunt")
        },
        keys: [
          {dpgettext("riscos", "key", "Click"), dgettext("riscos", "Uncover a square")},
          {dpgettext("riscos", "key", "Right-click"),
           dgettext("riscos", "Flag a mine, mark it ? or clear it")},
          {dpgettext("riscos", "key", "Click the man"), dgettext("riscos", "Start a new game")}
        ],
        quit: Shared.quit_app(),
        tips: [dgettext("riscos", "Shift and a click on a number uncovers everything around it.")],
        license: dgettext("riscos", "BSD licence (Paul LeBeau), shipped with RISC OS 5")
      },
      %{
        id: "patience",
        command: "Filer_Run HostFS:$.Diversions.!Patience",
        name: "Patience",
        tagline: dgettext("riscos", "Klondike solitaire, with RISC OS cards"),
        about: [
          dgettext(
            "riscos",
            "Build the four piles up from the ace, one suit symbol each, and move cards between the seven columns, from the king down."
          )
        ],
        open: %{
          lines: ["Icon bar ▸ HostFS ▸ Diversions ▸ !Patience"],
          note: Shared.run_note("Filer_Run HostFS:$.Diversions.!Patience")
        },
        keys: [
          {dpgettext("riscos", "key", "Drag"),
           dgettext("riscos", "Move a card or a run of cards")},
          {dpgettext("riscos", "key", "Right-click"),
           dgettext("riscos", "Send a card to its pile")},
          {"F2", dgettext("riscos", "New game")}
        ],
        quit: Shared.quit_app(),
        tips: [dgettext("riscos", "Click the deck at the right to turn over new cards.")],
        license: Shared.rool()
      },
      %{
        id: "puzzle",
        command: "Filer_Run HostFS:$.Diversions.!Puzzle",
        name: "Puzzle",
        tagline: dgettext("riscos", "The sliding fifteen puzzle"),
        about: [
          dgettext(
            "riscos",
            "Slide the numbered tiles into the gap until they read 1 to 15 in order."
          ),
          dgettext("riscos", "Its menu makes the board bigger.")
        ],
        open: %{
          lines: ["Icon bar ▸ HostFS ▸ Diversions ▸ !Puzzle"],
          note: Shared.run_note("Filer_Run HostFS:$.Diversions.!Puzzle")
        },
        keys: [
          {dpgettext("riscos", "key", "Click"), dgettext("riscos", "Slide a tile into the gap")}
        ],
        quit: Shared.quit_app(),
        tips: [dgettext("riscos", "Menu ▸ New board shuffles the tiles.")],
        license: Shared.rool()
      }
    ]
  end
end
