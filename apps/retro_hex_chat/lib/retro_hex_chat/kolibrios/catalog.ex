defmodule RetroHexChat.Kolibrios.Catalog do
  @moduledoc """
  What is on KolibriOS, for people who have never used it: every
  program with what it is, how to open it, its keys, how to close it and its
  licence, grouped as the KolibriOS window and public page show them. Only
  what is on KolibriOS's own floppy: nothing is added to the system.

  The programs are the ones `retro-wasm-builder` photographed on the running machine
  (`priv/kolibrios/programs.json`, `scripts/kolibrios_shots.mjs`); a test
  here keeps the two lists the same. Each category's texts live in its own
  module under `RetroHexChat.Kolibrios.Content`, in the `kolibrios` gettext
  domain.
  """

  alias RetroHexChat.Kolibrios.Content

  @type category :: :games | :demos | :accessories | :system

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
      accessories: Content.Accessories,
      system: Content.System
    ]
end
