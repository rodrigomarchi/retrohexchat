# ex_dna:disable-for-next-line a game's own texts: literal gettext data, one module per game
defmodule RetroHexChat.Arcade.Content.ScummvmLure do
  @moduledoc false
  # ex_dna:disable-for-next-line a game's own texts: literal gettext data, one module per game
  use Gettext, backend: RetroHexChat.Gettext

  alias RetroHexChat.Arcade.Content.Controls
  alias RetroHexChat.Arcade.Content.Licenses

  @spec data() :: map()
  def data do
    %{
      about: [
        dgettext(
          "arcade",
          "Lure of the Temptress (1992) is the first game by Revolution Software, published by Virgin for the Amiga, the Atari ST and DOS. You are Diermot, a peasant who wakes in a cell in Turnvale, a town taken by the apprentice sorceress Selena and the Skorl, her monsters for hire."
        ),
        dgettext(
          "arcade",
          "It was the first game on Revolution's Virtual Theatre: the people of Turnvale go about their own lives, walking the streets, talking to each other and passing on gossip. It reached number one in the British charts in July 1992. Revolution made it freeware in 2003; this is the DOS version, running on ScummVM."
        )
      ],
      license: Licenses.scummvm_lure(),
      controls:
        Controls.adapt(Controls.scummvm(),
          walk:
            {dpgettext("arcade", "key", "Left Click"),
             dgettext("arcade", "Walk; on a person or a thing, look at it")},
          examine: [
            {dpgettext("arcade", "key", "Right Click"),
             dgettext(
               "arcade",
               "What you can do: on a person or a thing, its actions; elsewhere, Look and Status"
             )},
            {"↑ / ↓", dgettext("arcade", "Move through a menu of actions")}
          ],
          save: [
            {"F5", dgettext("arcade", "Save game")},
            {"F7", dgettext("arcade", "Load game")},
            {"F9", dgettext("arcade", "Restart")},
            {dpgettext("arcade", "key", "Ctrl + F5"), dgettext("arcade", "ScummVM options")}
          ],
          skip_cutscene:
            {dpgettext("arcade", "key", "Esc"),
             dgettext("arcade", "Skip the introduction; in play, asks whether to quit (Y or N)")},
          pause: nil,
          skip_line: nil
        ),
      tips: [
        dgettext(
          "arcade",
          "The people of Turnvale keep their own routines: if someone isn't where you expect, look elsewhere or come back later."
        ),
        dgettext(
          "arcade",
          "In a menu of actions, a right click goes back a step; it is how a wrong choice is undone."
        ),
        dgettext(
          "arcade",
          "Ratpouch, the prisoner on the rack near your cell, takes orders: Tell him to go somewhere and do something, and he does it."
        ),
        dgettext(
          "arcade",
          "In a fight, where the pointer sits picks the move: ahead of Diermot he advances, behind him he retreats, over him an axe high, middle or low. The button on your enemy's side attacks, the other parries."
        ),
        dgettext(
          "arcade",
          "In a fight, Esc quits the game at once: save before one."
        ),
        dgettext(
          "arcade",
          "The bar at the top of the picture holds Info, File (restart, save, load) and Help (quit, text speed, sound)."
        )
      ]
    }
  end
end
