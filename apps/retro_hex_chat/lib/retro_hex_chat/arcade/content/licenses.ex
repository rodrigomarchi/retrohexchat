defmodule RetroHexChat.Arcade.Content.Licenses do
  @moduledoc """
  The licence sections games share: the engine compiled into a family's pages
  and the terms one project gives all its games. Each is written from the
  game's primary sources, as its licence file in `retro-wasm-builder` is.
  """
  use Gettext, backend: RetroHexChat.Gettext

  alias RetroHexChat.Arcade.Content

  @doc "Dwasm (PrBoom+), the DOOM-engine pages: at the commit they are built from."
  @spec dwasm() :: %{engine: String.t(), engine_license: String.t(), source_url: String.t()}
  def dwasm do
    %{
      engine: "Dwasm (PrBoom+)",
      engine_license: "GNU GPL v2+",
      source_url:
        "https://github.com/GMH-Code/Dwasm/tree/ddf0347a4fc115b11ffb1c5710768b7c47c46698"
    }
  end

  @doc "A Freedoom project game: BSD 3-Clause, on the DOOM engine."
  @spec freedoom(String.t()) :: Content.license()
  def freedoom(name) do
    Map.put(
      dwasm(),
      :data,
      dgettext(
        "arcade",
        "%{game} is made by the contributors to the Freedoom project and released under the BSD license: anyone may copy it and share it, keeping its copyright notice. It is served exactly as the project released it.",
        game: name
      )
    )
  end

  @doc """
  Chex Quest: no formal licence exists. What is documented is said as it is:
  a free cereal-box premium, called freeware by its makers, and a fan download
  of its levels linked by General Mills itself.
  """
  @spec chex_quest() :: Content.license()
  def chex_quest do
    Map.put(
      dwasm(),
      :data,
      dgettext(
        "arcade",
        "Chex Quest was given away free in 5.7 million boxes of Chex cereal in 1996. No formal license lets others share it, but its makers called it freeware, and General Mills itself linked a fan download of its levels. It is offered here on that understanding: free, unchanged, and never for money."
      )
    )
  end

  @doc """
  HacX: sold by Banjo Software in 1997, made freeware in 2000. Its own text
  (HACX.TXT) lets any site distribute it freely, never to make money.
  """
  @spec hacx() :: Content.license()
  def hacx do
    Map.put(
      dwasm(),
      :data,
      dgettext(
        "arcade",
        "HacX was sold by Banjo Software in 1997 and made freeware in 2000. Its makers' own text lets any site share it freely, on one condition: it may never be used to make money, or to promote anything that does. It is served here unchanged, free, and with no ads."
      )
    )
  end

  @doc """
  REKKR: by Revae and friends, released under CC BY-NC 4.0 (its /idgames
  text, "Copyright / Permissions"): shared with credit, never for money.
  """
  @spec rekkr() :: Content.license()
  def rekkr do
    Map.put(
      dwasm(),
      :data,
      dgettext(
        "arcade",
        "REKKR is by Matthew Little (Revae) and the friends credited with him, released under the Creative Commons Attribution-NonCommercial 4.0 license: anyone may copy it and share it, crediting its makers, but never for money. It is served here unchanged, as the standalone release its author published, free and with no ads."
      )
    )
  end

  @doc "FTEQW, the LibreQuake page's engine: at the commit it is built from."
  @spec fteqw() :: %{engine: String.t(), engine_license: String.t(), source_url: String.t()}
  def fteqw do
    %{
      engine: "FTEQW",
      engine_license: "GNU GPL v2+",
      source_url:
        "https://github.com/fte-team/fteqw/tree/f09ac7cccd2d713ddf881d3f1324703082c2cfe4"
    }
  end

  @doc """
  LibreQuake: its levels, art and sounds under BSD 3-Clause, its game code
  (progs.dat) under the GPL v2 (the release's README-IMPORTANT-LICENCE-INFO).
  """
  @spec librequake() :: Content.license()
  def librequake do
    Map.put(
      fteqw(),
      :data,
      dgettext(
        "arcade",
        "LibreQuake is made by the contributors to the LibreQuake project. Its levels, art and sounds are under the BSD license, and its game code under the GNU GPL: anyone may copy it, share it and change it, keeping its notices. It is served exactly as the project released it."
      )
    )
  end

  @doc "ECWolf-JS, the Wolfenstein 3D page's engine: its GPL edition, at the commit it is built from."
  @spec ecwolf() :: %{engine: String.t(), engine_license: String.t(), source_url: String.t()}
  def ecwolf do
    %{
      engine: "ECWolf-JS (ECWolf)",
      engine_license: "GNU GPL v2+",
      source_url:
        "https://github.com/54ac/ecwolf-js/tree/7a635c89225686bab870513e3c4441f07585b473"
    }
  end

  @doc """
  Wolfenstein 3D's shareware episode: no licence file of its own. Its 1992
  READ1ST.TXT invites players to share it, asking that it not be given away
  altered or as part of another system; said as it is, with how it is served.
  """
  @spec wolfenstein_3d() :: Content.license()
  def wolfenstein_3d do
    Map.put(
      ecwolf(),
      :data,
      dgettext(
        "arcade",
        "Wolfenstein 3D's first episode, © 1992 id Software, was given away by Apogee as shareware. Its own notes say: feel free to share it with your friends, but do not give it away altered or as part of another system. Here its original data files, unchanged, run on ECWolf, a free engine, at no charge and with no ads."
      )
    )
  end

  @doc "Qwasm (WinQuake), the Quake shareware page's engine: at the commit it is built from."
  @spec qwasm() :: %{engine: String.t(), engine_license: String.t(), source_url: String.t()}
  def qwasm do
    %{
      engine: "Qwasm (WinQuake)",
      engine_license: "GNU GPL v2+",
      source_url:
        "https://github.com/GMH-Code/Qwasm/tree/f56b5e71e4be8effede29bae1785a5306dcc0249"
    }
  end

  @doc """
  Quake's shareware episode: id Software's licence (SLICNSE.TXT) lets anyone
  give the shareware version away free of charge, as a whole; it forbids
  selling, changing or publicly displaying it. Said as it is, with how the
  arcade serves it and where the licence is.
  """
  @spec quake_shareware() :: Content.license()
  def quake_shareware do
    Map.put(
      qwasm(),
      :data,
      dgettext(
        "arcade",
        "Quake's first episode, © 1996 id Software, is shareware. Its licence lets anyone give the shareware version away free of charge, as a whole and with the licence alongside; it forbids selling it, changing it or showing it publicly. Here its original data file, pak0.pak, unchanged, runs on Qwasm, at no charge and with no ads, and the licence's full text is in this game's licence file."
      )
    )
  end

  @doc "Qwasm2 (Yamagi Quake II), the Quake II demo page's engine: at the commit it is built from."
  @spec qwasm2() :: %{engine: String.t(), engine_license: String.t(), source_url: String.t()}
  def qwasm2 do
    %{
      engine: "Qwasm2 (Yamagi Quake II)",
      engine_license: "GNU GPL v2+",
      source_url:
        "https://github.com/GMH-Code/Qwasm2/tree/c9ab09343d587ee36392aaefe29755e9a149e3af"
    }
  end

  @doc """
  The Quake II demo: id Software's demo licence (license.txt) lets anyone
  distribute it free of charge, electronically, with the licence alongside;
  it forbids selling, changing or publicly displaying it. Said as it is.
  """
  @spec quake2_demo() :: Content.license()
  def quake2_demo do
    Map.put(
      qwasm2(),
      :data,
      dgettext(
        "arcade",
        "The Quake II demo, © 1997 id Software, comes with its own licence. It lets anyone distribute the demo free of charge, by electronic means, with the licence alongside; it forbids selling it, changing it or showing it publicly. Here its original data file, pak0.pak, unchanged, runs on Qwasm2, at no charge and with no ads, and the licence's full text is in this game's licence file."
      )
    )
  end

  @doc "ScummVM, the adventure games' engine: at the commit it is built from."
  @spec scummvm() :: %{engine: String.t(), engine_license: String.t(), source_url: String.t()}
  def scummvm do
    %{
      engine: "ScummVM",
      engine_license: "GNU GPL v3+",
      source_url:
        "https://github.com/scummvm/scummvm/tree/e51035f2e79f21ab2b8d1c3536b4c9c2986c7f62"
    }
  end

  @doc """
  Beneath a Steel Sky: freeware from Revolution Software since August 2003.
  Its readme's licence lets anyone distribute it free on any medium, with the
  readme and notices intact, and even modify it.
  """
  @spec scummvm_bass() :: Content.license()
  def scummvm_bass do
    Map.put(
      scummvm(),
      :data,
      dgettext(
        "arcade",
        "Revolution Software made Beneath a Steel Sky freeware in August 2003. Its licence lets anyone give it away for free on any medium, with its readme and copyright notices left intact, and even change it; only a fee for the game itself is ruled out. It is served here as released, with its readme, at no charge and with no ads."
      )
    )
  end

  @spec scummvm_drascula() :: map()
  def scummvm_drascula do
    Map.put(
      scummvm(),
      :data,
      dgettext(
        "arcade",
        "Alcachofa Soft made Drascula freeware in 2008. Its licence lets anyone give it away for free on any medium, with its readme and copyright notices left intact, and change it, if the changed version says so; only a fee for the game itself is ruled out. Its music is converted from MP3 to Ogg Vorbis for this player, so it is served as a modified version, marked as such, with both its readmes, at no charge and with no ads."
      )
    )
  end

  @spec scummvm_dreamweb() :: map()
  def scummvm_dreamweb do
    Map.put(
      scummvm(),
      :data,
      dgettext(
        "arcade",
        "Creative Reality made Dreamweb freeware in 2012. Its licence lets anyone give it away for free on any medium, with the licence and copyright notices left intact; a fee for the game itself is ruled out, and it grants no right to change the game. Every file of the CD release is served here as released, with its licence, at no charge and with no ads."
      )
    )
  end

  @doc """
  Lure of the Temptress: freeware from Revolution Software since April 2003.
  Its licence lets anyone give it away free on any medium, with the licence
  and notices intact; every file is served as released.
  """
  @spec scummvm_lure() :: map()
  def scummvm_lure do
    Map.put(
      scummvm(),
      :data,
      dgettext(
        "arcade",
        "Revolution Software made Lure of the Temptress freeware in 2003. Its licence lets anyone give it away for free on any medium, with the licence and copyright notices left intact; only a fee for the game itself is ruled out. Every file of the release is served here as released, with its licence, at no charge and with no ads."
      )
    )
  end

  @doc """
  Sołtys: freeware from LK Avalon since November 2011. Its licence lets
  anyone give it away free on any medium, with the licence and notices
  intact; every file is served as released.
  """
  @spec scummvm_soltys() :: map()
  def scummvm_soltys do
    Map.put(
      scummvm(),
      :data,
      dgettext(
        "arcade",
        "LK Avalon made Sołtys freeware in 2011. Its licence lets anyone give it away for free on any medium, with the licence and copyright notices left intact; only a fee for the game itself is ruled out. Every file of the release is served here as released, with its licence, at no charge and with no ads."
      )
    )
  end

  @spec scummvm_fotaq() :: map()
  def scummvm_fotaq do
    Map.put(
      scummvm(),
      :data,
      dgettext(
        "arcade",
        "John Passfield and Steve Stamatiadis made Flight of the Amazon Queen freeware in 2004. Its licence lets anyone give it away for free on any medium, with its readme and copyright notices left intact, and even change it; only a fee for the game itself is ruled out. It is served here as released, with its readme, at no charge and with no ads."
      )
    )
  end
end
