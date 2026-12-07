# ex_dna:disable-for-next-line a game's own texts: literal gettext data, one module per game
defmodule RetroHexChat.Arcade.Content.Librequake do
  @moduledoc false
  use Gettext, backend: RetroHexChat.Gettext

  alias RetroHexChat.Arcade.Content.Controls
  alias RetroHexChat.Arcade.Content.Licenses

  @spec data() :: map()
  def data do
    %{
      about: [
        dgettext(
          "arcade",
          "LibreQuake is a free replacement for Quake's game data: its own levels, monsters, weapons, sounds and soundtrack, made by a community of volunteers since 2019. Nothing from the original Quake is needed to play it."
        ),
        dgettext(
          "arcade",
          "It is still in beta: version 0.09, from November 2025, already holds 38 levels in five episodes, which you pick from a hub level at the start, as in Quake."
        ),
        dgettext(
          "arcade",
          "LibreQuake runs on FTEQW, a Quake engine compiled to WebAssembly, with its own soundtrack, mouselook, jumping, and all the movement mechanics Quake is known for."
        )
      ],
      controls: Controls.adapt(Controls.quake()),
      tips: [
        dgettext(
          "arcade",
          "The first level is a hub: walk into a portal to start its episode."
        ),
        dgettext(
          "arcade",
          "The movement system is identical to Quake — bunny hopping and strafe jumping work here too."
        ),
        dgettext("arcade", "Q switches to the next weapon; 1 to 8 pick one."),
        dgettext(
          "arcade",
          "Explore thoroughly — the community level designers have hidden secrets throughout."
        )
      ],
      license: Licenses.librequake()
    }
  end
end
