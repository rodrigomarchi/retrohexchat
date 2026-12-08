# ex_dna:disable-for-next-line a game's own texts: literal gettext data, one module per game
defmodule RetroHexChat.Arcade.Content.ScummvmDreamweb do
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
          "Dreamweb (1994) is a top-down cyberpunk adventure by Creative Reality (Neil Dodwell and David Dew), published by Empire Interactive. Ryan, a bartender in a dystopian city, dreams of the Dreamweb, the threads that hold reality together, and of seven people tampering with it, and sets out to stop them."
        ),
        dgettext(
          "arcade",
          "It was rated 15 at release for its disturbing story and violence: it is not a game for children. Creative Reality made it freeware in 2012. This is the CD version, with its voices and subtitles, running on ScummVM."
        )
      ],
      license: Licenses.scummvm_dreamweb(),
      controls:
        Controls.adapt(Controls.scummvm(),
          walk:
            {dpgettext("arcade", "key", "Left Click"),
             dgettext("arcade", "Walk / examine / use: the box at the bottom left says which")},
          examine: nil,
          save: [
            {dpgettext("arcade", "key", "Disk icon"),
             dgettext("arcade", "Save, load or quit (top right)")},
            {dpgettext("arcade", "key", "Keyboard"),
             dgettext("arcade", "Type at the game's computers")}
          ],
          skip_cutscene:
            {dpgettext("arcade", "key", "Esc"),
             dgettext("arcade", "Skip the introduction, a part at a time, and long speeches")},
          pause:
            {dpgettext("arcade", "key", "Space"), dgettext("arcade", "Pause a computer's text")},
          skip_line: nil
        ),
      tips: [
        dgettext(
          "arcade",
          "Point at things before clicking: the box at the bottom left names each one and what a click will do."
        ),
        dgettext(
          "arcade",
          "The network computers answer typed commands: HELP lists them."
        ),
        dgettext(
          "arcade",
          "The top-down view makes small things hard to spot: move the pointer slowly over a room."
        ),
        dgettext(
          "arcade",
          "Save often, from the disk icon at the top right."
        )
      ]
    }
  end
end
