# ex_dna:disable-for-next-line a game's own texts: literal gettext data, one module per game
defmodule RetroHexChat.Arcade.Content.Librequake do
  @moduledoc false
  use Gettext, backend: RetroHexChat.Gettext

  alias RetroHexChat.Arcade.Content.Controls

  @spec data() :: map()
  def data do
    %{
      about: [
        dgettext(
          "arcade",
          "LibreQuake is a complete free and open-source replacement for Quake — original levels, models, textures, sounds, and music all created by the community under the BSD license. No commercial Quake files are needed."
        ),
        dgettext(
          "arcade",
          "The project aims to provide a fully libre alternative to id Software's original assets while maintaining the fast-paced, atmospheric gameplay that made Quake legendary. Community contributors have recreated the entire game experience from scratch."
        ),
        dgettext(
          "arcade",
          "LibreQuake runs on FTEQW, a limit-removing Quake engine compiled to WebAssembly, with its own soundtrack, mouselook, jumping, and all the movement mechanics Quake is known for."
        )
      ],
      controls: Controls.adapt(Controls.quake()),
      tips: [
        dgettext(
          "arcade",
          "LibreQuake uses original community-made assets — the weapons and enemies look different from Quake but play similarly."
        ),
        dgettext(
          "arcade",
          "The movement system is identical to Quake — bunny hopping and strafe jumping work here too."
        ),
        dgettext("arcade", "All content is BSD-licensed — the ultimate libre FPS experience."),
        dgettext(
          "arcade",
          "Explore thoroughly — the community level designers have hidden secrets throughout."
        )
      ]
    }
  end
end
