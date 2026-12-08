# ex_dna:disable-for-next-line a game's own texts: literal gettext data, one module per game
defmodule RetroHexChat.Arcade.Content.ScummvmDrascula do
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
          "Drascula: The Vampire Strikes Back (1996) is a comic point-and-click adventure, the first adventure game by the Spanish studio Alcachofa Soft. British estate agent John Hacker travels to a village in Transylvania to sell some land to Count Drascula, not knowing he is a vampire who means to rule the world."
        ),
        dgettext(
          "arcade",
          "It sold poorly at release; an English version came out in the United Kingdom in 1999. In 2008 Alcachofa Soft gave its source code to the ScummVM team and made the game freeware. This is the English version, with its voices, subtitles and music pack, running on ScummVM."
        )
      ],
      license: Licenses.scummvm_drascula(),
      controls:
        Controls.adapt(Controls.scummvm(),
          walk:
            {dpgettext("arcade", "key", "Left Click"),
             dgettext("arcade", "Walk / use the chosen verb")},
          examine: [
            {dpgettext("arcade", "key", "Right Click"),
             dgettext("arcade", "Verbs and inventory")},
            {"F1–F6", dgettext("arcade", "Look, take, open, close, talk, push")},
            {"F8", dgettext("arcade", "Back to walking")}
          ],
          save: [
            {"F7", dgettext("arcade", "Load game")},
            {"F10", dgettext("arcade", "Save game")},
            {dpgettext("arcade", "key", "Ctrl + F5"), dgettext("arcade", "ScummVM options")}
          ],
          skip_cutscene:
            {dpgettext("arcade", "key", "Esc"),
             dgettext("arcade", "Skip the introduction; in play, Esc twice quits")},
          pause: {dpgettext("arcade", "key", "Space"), dgettext("arcade", "Pause a line")}
        ),
      tips: [
        dgettext(
          "arcade",
          "Try everything with everything — the game's puzzle logic follows cartoon comedy rules."
        ),
        dgettext(
          "arcade",
          "Talk to all characters exhaustively — some puzzles require specific dialogue choices."
        ),
        dgettext(
          "arcade",
          "When a click on the floor does nothing, a verb is still chosen: F8, or the verbs opened and closed again, goes back to walking."
        ),
        dgettext(
          "arcade",
          "Don't forget to look at items in your inventory — descriptions often contain hints."
        ),
        dgettext(
          "arcade",
          "Move the pointer to the top of the picture for the bar of verbs."
        )
      ]
    }
  end
end
