defmodule RetroHexChat.Dsl.Catalog do
  @moduledoc """
  What is on DSL (Damn Small Linux), for people who have never used
  it: every program with what it is, how to open it, its keys, how to close
  it and its licence, grouped as the DSL window and public page show them.
  Only what is on DSL's own CD: nothing is added to the system.

  The programs are the ones `retro-wasm-builder` photographed on the running machine
  (`priv/dsl/programs.json`, `scripts/dsl_shots.mjs`); a test
  here keeps the two lists the same. Each category's texts live in its own
  module under `RetroHexChat.Dsl.Content`, in the `dsl` gettext
  domain.
  """

  alias RetroHexChat.Dsl.Content

  @type category :: :games | :apps | :system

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
      apps: Content.Apps,
      system: Content.System
    ]
end
