# ex_dna:disable-for-next-line a game's own texts: literal gettext data, one module per game
defmodule RetroHexChat.Arcade.Content.Rekkr do
  @moduledoc false
  # ex_dna:disable-for-next-line a game's own texts: literal gettext data, one module per game
  use Gettext, backend: RetroHexChat.Gettext

  alias RetroHexChat.Arcade.Content.{Controls, Licenses}

  # Facts from REKKR's own files (REKKR.txt on /idgames, REK_CREDS.txt and
  # the standalone WAD's DEHACKED strings), checked 2026-12-07.
  @spec data() :: map()
  def data do
    %{
      about: [
        dgettext(
          "arcade",
          "REKKR is a Viking-themed total conversion for DOOM: every picture, sound and level in it is new, drawn and made by hand. Its thirty-six levels, in four episodes, are fought with a bow, an axe, a steelshot launcher, a soul launcher and a staff of runes."
        ),
        dgettext(
          "arcade",
          "Matthew Little (Revae) made it with a few friends — music by Tom Jensen, sounds by TerminusEst13 — and released it on July 9, 2018. That year it won a Cacoward, the Doom community's own awards."
        ),
        dgettext(
          "arcade",
          "This is the free original, as its author released it to run on its own, with no DOOM files needed. REKKR: Sunken Land, sold since 2021, is a separate, expanded edition."
        )
      ],
      controls:
        Controls.adapt(Controls.doom(),
          fire:
            {dpgettext("arcade", "key", "Left Click / Ctrl"),
             dgettext("arcade", "Fire / swing weapon")}
        ),
      tips: [
        dgettext("arcade", "The axe needs no ammunition — keep it for the weaker foes."),
        dgettext(
          "arcade",
          "Medicinal herbs and bottled health heal you; ringmail and platemail are your armour."
        ),
        dgettext(
          "arcade",
          "Steelshot, souls and runes are your ammunition: each weapon has its own."
        ),
        dgettext(
          "arcade",
          "The hand-drawn walls hide secrets well — press Space on any that looks a little different."
        )
      ],
      license: Licenses.rekkr()
    }
  end
end
