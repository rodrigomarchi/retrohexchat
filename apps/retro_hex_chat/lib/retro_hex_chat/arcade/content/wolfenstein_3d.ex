defmodule RetroHexChat.Arcade.Content.Wolfenstein3d do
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
          "Wolfenstein 3D (1992) — the grandfather of first-person shooters. Episode 1: \"Escape from Castle Wolfenstein\" — 10 levels of castle-storming action as American spy B.J. Blazkowicz fights his way out of a Nazi fortress."
        ),
        dgettext(
          "arcade",
          "Created by id Software before DOOM, Wolfenstein 3D established the FPS genre. The gameplay is pure and immediate: navigate maze-like castle floors, collect keys, find secrets, and shoot everything that moves. No jumping, no looking up or down — just raw, fast-paced shooting."
        ),
        dgettext(
          "arcade",
          "This shareware episode features 10 levels (including a secret level) with guards, SS troops, officers, and the boss Hans Grösse. The game uses the classic arrow keys + Ctrl scheme, running on ECWolf compiled to WebAssembly."
        )
      ],
      controls: Controls.adapt(Controls.wolfenstein()),
      license: Licenses.wolfenstein_3d(),
      tips: [
        dgettext(
          "arcade",
          "Push every wall — Wolfenstein 3D is famous for its push-wall secrets hiding treasure and ammo."
        ),
        dgettext(
          "arcade",
          "Gunfire alerts the guards in nearby rooms — the knife makes no sound."
        ),
        dgettext(
          "arcade",
          "The chaingun (weapon 4) is your best friend — it fires faster than anything else."
        ),
        dgettext(
          "arcade",
          "Conserve ammo on guards (use the knife or pistol) and save the chaingun for officers and bosses."
        ),
        dgettext(
          "arcade",
          "Treasure counts toward your score — try for 100% on each level for maximum points."
        )
      ]
    }
  end
end
