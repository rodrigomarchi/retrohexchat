# ex_dna:disable-for-next-line a game's own texts: literal gettext data, one module per game
defmodule RetroHexChat.Arcade.Content.ScummvmFotaq do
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
          "Flight of the Amazon Queen (1995) is a comic point-and-click adventure by Interactive Binary Illusions, John Passfield and Steve Stamatiadis. In 1949, pilot-for-hire Joe King flies the film star Faye Russel into the Amazon, crash-lands in a storm, and runs into a tribe of Amazon women, six-foot-tall pygmies and Dr. Ironstein, a mad scientist with a ray to turn the Amazons into dinosaur warriors."
        ),
        dgettext(
          "arcade",
          "Made on the Amiga and ported to DOS, it took after Monkey Island and Raiders of the Lost Ark. Its authors made it freeware in 2004, when ScummVM learned to run it. This is the CD version, with its voices and subtitles."
        )
      ],
      license: Licenses.scummvm_fotaq(),
      controls:
        Controls.adapt(Controls.scummvm(),
          walk:
            {dpgettext("arcade", "key", "Left Click"),
             dgettext("arcade", "Walk / use the chosen verb")},
          examine: [
            {dpgettext("arcade", "key", "Right Click"),
             dgettext("arcade", "Walk / skip / an item's usual action")},
            {"O C M G L P T U",
             dgettext("arcade", "Open, close, move, give, look at, pick up, talk to, use")}
          ],
          save: [
            {"F1 / F5", dgettext("arcade", "Journal: save, load, options")},
            {"F11 / F12", dgettext("arcade", "Quick save / quick load")}
          ],
          skip_cutscene:
            {dpgettext("arcade", "key", "Esc"),
             dgettext("arcade", "Skip a scene or a conversation")},
          pause: {dpgettext("arcade", "key", "Space"), dgettext("arcade", "Skip a line")},
          skip_line: nil
        ),
      tips: [
        dgettext(
          "arcade",
          "Talk to everyone and exhaust all dialogue options — Joe's quips are half the fun."
        ),
        dgettext(
          "arcade",
          "The verbs sit in the panel under the picture, with the inventory beside them."
        ),
        dgettext(
          "arcade",
          "The journal in your inventory saves, loads and sets the options."
        ),
        dgettext(
          "arcade",
          "A right click on an inventory item does its usual action, without choosing a verb."
        )
      ]
    }
  end
end
