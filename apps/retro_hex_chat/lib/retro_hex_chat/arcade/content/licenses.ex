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
end
