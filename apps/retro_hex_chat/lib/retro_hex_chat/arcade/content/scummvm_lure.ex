# ex_dna:disable-for-next-line a game's own texts: literal gettext data, one module per game
defmodule RetroHexChat.Arcade.Content.ScummvmLure do
  @moduledoc false
  # ex_dna:disable-for-next-line a game's own texts: literal gettext data, one module per game
  use Gettext, backend: RetroHexChat.Gettext

  alias RetroHexChat.Arcade.Content.Controls

  @spec data() :: map()
  def data do
    %{
      about: [
        dgettext(
          "arcade",
          "Lure of the Temptress (1992) is Revolution Software's debut game — a medieval fantasy adventure featuring the innovative Virtual Theatre engine. The village of Turnvale has been conquered by the sorceress Selena and her army of orcs known as Skorl."
        ),
        dgettext(
          "arcade",
          "As Diermot, a young peasant, you must free Turnvale from Selena's grip. The Virtual Theatre system means NPCs follow their own schedules, walk around town independently, and react to events — groundbreaking for 1992 and still impressive today."
        ),
        dgettext(
          "arcade",
          "Made freeware by Revolution Software, Lure of the Temptress is a piece of adventure game history. While shorter and rougher than later Revolution games (Beneath a Steel Sky, Broken Sword), its autonomous NPC system was years ahead of its time."
        )
      ],
      controls:
        Controls.adapt(Controls.scummvm(),
          walk: {dpgettext("arcade", "key", "Left Click"), dgettext("arcade", "Walk / interact")},
          examine:
            {dpgettext("arcade", "key", "Right Click"), dgettext("arcade", "Open verb menu")}
        ),
      tips: [
        dgettext(
          "arcade",
          "NPCs wander on their own schedules — if someone isn't where you expect, wait or look elsewhere."
        ),
        dgettext(
          "arcade",
          "The verb menu (right-click) is essential — try different verbs on objects and people."
        ),
        dgettext(
          "arcade",
          "Ratpouch (your companion) can be told to perform actions — sometimes he can go where you can't."
        ),
        dgettext(
          "arcade",
          "The game is relatively short but the NPC AI can make timing-based puzzles tricky."
        ),
        dgettext(
          "arcade",
          "Save often — the Skorl guards can catch you, and some situations are unrecoverable."
        )
      ]
    }
  end
end
