# ex_dna:disable-for-next-line a game's own texts: literal gettext data, one module per game
defmodule RetroHexChat.Arcade.Content.ScummvmSoltys do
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
          "Sołtys (1995) is a Polish point-and-click comedy by LK Avalon, made for DOS. You are the sołtys, the chief of the village of Poraż, and Leon, who was to marry your daughter, has run away from the wedding: bring him back."
        ),
        dgettext(
          "arcade",
          "It was made for Polish players, with village humour some of its puzzles lean on. LK Avalon released it as freeware in November 2011, in Polish and in English, on the ScummVM website. This is the English version, running on ScummVM."
        )
      ],
      license: Licenses.scummvm_soltys(),
      controls:
        Controls.adapt(Controls.scummvm(),
          walk:
            {dpgettext("arcade", "key", "Left Click"),
             dgettext("arcade", "Walk; on a pocket, pick the item up to use it")},
          examine: [
            {dpgettext("arcade", "key", "Right Click"),
             dgettext(
               "arcade",
               "Take or use what is in front of you, with the item in hand if one is picked"
             )},
            {"1–8", dgettext("arcade", "Pick an item from the pockets")}
          ],
          save: [
            {"F5", dgettext("arcade", "Save game")},
            {"F7", dgettext("arcade", "Load game")},
            {dpgettext("arcade", "key", "Alt + X"), dgettext("arcade", "Quit, after asking")}
          ],
          skip_cutscene:
            {dpgettext("arcade", "key", "Esc"),
             dgettext("arcade", "Skip the opening; in play, close what is being said")},
          pause: nil,
          skip_line: nil
        ),
      tips: [
        dgettext(
          "arcade",
          "The line in the panel names whatever the pointer is on: sweep the picture with it."
        ),
        dgettext(
          "arcade",
          "Things can only be used up close: walk to them first, or the chief says he can't do anything from that range."
        ),
        dgettext(
          "arcade",
          "The numbered squares at the bottom left take you to the places you have already reached."
        ),
        dgettext(
          "arcade",
          "Items go into the eight pockets: click one to hold it, then right-click what to use it on."
        ),
        dgettext(
          "arcade",
          "The small buttons in the middle of the panel switch the music and the colours; a right click on the music one opens ScummVM's menu."
        )
      ]
    }
  end
end
