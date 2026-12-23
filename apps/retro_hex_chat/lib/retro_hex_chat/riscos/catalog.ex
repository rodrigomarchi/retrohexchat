defmodule RetroHexChat.Riscos.Catalog do
  @moduledoc """
  What is on the Risc PC, for people who have never used it: every
  program with what it is, how to open it, its keys, how to close it and its
  licence, grouped as the RISC OS window and public page show them. Only
  what RISC OS Open ships, the ROM and HardDisc4: nothing is added.

  The programs are the ones `retro-wasm-builder` photographed on the running machine
  (`priv/riscos/programs.json`, `scripts/riscos_shots.mjs`); a test
  here keeps the two lists the same. Each category's texts live in its own
  module under `RetroHexChat.Riscos.Content`, in the `riscos` gettext
  domain.
  """

  alias RetroHexChat.Riscos.Content

  @type category :: :games | :accessories | :system

  @type program :: %{
          id: String.t(),
          command: String.t(),
          category: category(),
          name: String.t(),
          tagline: String.t(),
          about: [String.t()],
          open: %{lines: [String.t()], note: String.t() | nil},
          keys: [{String.t(), String.t()}],
          quit: %{key: String.t() | nil, action: String.t()},
          tips: [String.t()],
          license: String.t()
        }

  use RetroHexChat.Pcs.Catalog,
    categories: [
      games: Content.Games,
      accessories: Content.Accessories,
      system: Content.System
    ]
end
