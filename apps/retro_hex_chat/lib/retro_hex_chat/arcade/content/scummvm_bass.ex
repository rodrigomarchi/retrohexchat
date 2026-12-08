defmodule RetroHexChat.Arcade.Content.ScummvmBass do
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
          "Beneath a Steel Sky (1994) is a cyberpunk point-and-click adventure by Revolution Software, set in a dystopian future Australia. Robert Foster was raised in the radioactive wasteland known as \"the Gap\" but is kidnapped and brought to Union City — a massive, stratified metropolis ruled by the supercomputer LINC."
        ),
        dgettext(
          "arcade",
          "With his robot companion Joey (whose personality chip can be inserted into different robot bodies), Robert must navigate the city's social layers, uncover conspiracies, and discover the truth about his past. The game features artwork by Dave Gibbons (Watchmen) and a rich cyberpunk narrative."
        ),
        dgettext(
          "arcade",
          "Revolution Software made it freeware in August 2003, with its source code. This CD version, with all its voices, runs on ScummVM."
        )
      ],
      license: Licenses.scummvm_bass(),
      controls:
        Controls.adapt(Controls.scummvm(),
          walk:
            {dpgettext("arcade", "key", "Left Click"), dgettext("arcade", "Walk / look / talk")},
          examine: {dpgettext("arcade", "key", "Right Click"), dgettext("arcade", "Use")},
          save: [
            {"F5", dgettext("arcade", "Control panel: save, load, options")},
            {dpgettext("arcade", "key", "Ctrl + F5"), dgettext("arcade", "ScummVM options")}
          ],
          skip_cutscene:
            {dpgettext("arcade", "key", "Esc"), dgettext("arcade", "Skip cutscene / close")},
          pause: {"P", dgettext("arcade", "Pause game")}
        ),
      tips: [
        dgettext(
          "arcade",
          "Talk to everyone multiple times — NPCs often have new dialogue after events change."
        ),
        dgettext(
          "arcade",
          "Joey can be inserted into different robot bodies — some puzzles require specific robot forms."
        ),
        dgettext(
          "arcade",
          "Pay attention to the social stratification — each city level has its own culture and rules."
        ),
        dgettext(
          "arcade",
          "The game's humor is subtle and British — read item descriptions for entertaining commentary."
        ),
        dgettext(
          "arcade",
          "Save frequently — some puzzle sequences are complex and easy to get stuck in."
        )
      ]
    }
  end
end
