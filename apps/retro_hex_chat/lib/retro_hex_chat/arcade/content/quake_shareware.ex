# ex_dna:disable-for-next-line a game's own texts: literal gettext data, one module per game
defmodule RetroHexChat.Arcade.Content.QuakeShareware do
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
          "Quake (1996) — Episode 1, \"Dimension of the Doomed\" — was id Software's first fully 3D game: true 3D levels and polygonal monsters instead of DOOM's flat sprites. id Software released this shareware episode on June 22, 1996."
        ),
        dgettext(
          "arcade",
          "The episode runs from a military base into castles and crypts of Lovecraftian horror: soldiers and their dogs, knights, ogres and zombies, up to Chthon, the lava beast of its last level. Trent Reznor and Nine Inch Nails made all of its audio; the music played from the game's CD, which the shareware files do not include."
        ),
        dgettext(
          "arcade",
          "This is the shareware release as id Software shipped it, version 1.06: seven levels and a secret one, running on Qwasm — id Software's own WinQuake/GLQuake compiled to WebAssembly — with mouselook on."
        )
      ],
      controls: Controls.adapt(Controls.quake()),
      license: Licenses.quake_shareware(),
      tips: [
        dgettext(
          "arcade",
          "Mouselook is enabled by default — aim up and down to hit enemies on different elevations."
        ),
        dgettext(
          "arcade",
          "The Grenade Launcher is devastating in tight corridors — bounce grenades around corners."
        ),
        dgettext(
          "arcade",
          "Shamblers take only half damage from explosions — nails and shotgun shells do better."
        ),
        dgettext(
          "arcade",
          "Swimming sections require managing your air supply — look for surface pockets."
        ),
        dgettext(
          "arcade",
          "Rocket jumping is possible (jump + shoot down) to reach secret areas, at the cost of health."
        )
      ]
    }
  end
end
