defmodule RetroHexChat.Arcade.Content.Quake2Shareware do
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
          "Quake II (1997) — the official demo, as id Software shipped it in version 3.14: the campaign's first three levels, Outer Base, Installation and Comm Center. Earth's counter-offensive on the Strogg's home planet, Stroggos, has gone wrong: your pod crash-lands far from the landing zone, and you are the last of your squad."
        ),
        dgettext(
          "arcade",
          "Quake II traded its predecessor's Lovecraftian horror for a military campaign against the Strogg, cyborgs that capture other creatures and turn them into machines of war. Its levels connect in hubs you can travel back and forth between, with mission objectives, and its engine allows colored lighting."
        ),
        dgettext(
          "arcade",
          "It runs on Qwasm2, Yamagi Quake II compiled to WebAssembly, with mouselook on. The game's music played from its CD, which the demo files do not include."
        )
      ],
      controls: Controls.adapt(Controls.quake2()),
      license: Licenses.quake2_demo(),
      tips: [
        dgettext(
          "arcade",
          "Unlike Quake 1, levels are interconnected — you'll revisit areas with new keys and equipment."
        ),
        dgettext(
          "arcade",
          "Crouching (C) lets you access vents and low passages — essential for progression."
        ),
        dgettext(
          "arcade",
          "The Strogg come in many varieties — learn which weapons work best against each type."
        ),
        dgettext(
          "arcade",
          "Your starting Blaster never runs out of ammo, but it is weak — switch as soon as you find a better weapon."
        ),
        dgettext(
          "arcade",
          "Press F1 to read your mission objectives on the help computer when you lose track of where to go."
        )
      ]
    }
  end
end
