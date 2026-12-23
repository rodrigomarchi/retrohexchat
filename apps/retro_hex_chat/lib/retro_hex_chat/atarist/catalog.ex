defmodule RetroHexChat.Atarist.Catalog do
  @moduledoc """
  What is on the Atari ST, for people who have never used it: every
  program with what it is, how to open it, its keys, how to close it and its
  licence, grouped as the Atari ST window and public page show them. Only
  free programs whose authors let anyone share them, each on its own floppy.

  The programs are the ones `retro-wasm-builder` photographed on the running machine
  (`priv/atarist/programs.json`, `scripts/atarist_shots.mjs`); a test
  here keeps the two lists the same. Each category's texts live in its own
  module under `RetroHexChat.Atarist.Content`, in the `atarist` gettext
  domain.
  """

  alias RetroHexChat.Atarist.Content

  @type category :: :games | :demos | :system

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
      demos: Content.Demos,
      system: Content.System
    ]
end
