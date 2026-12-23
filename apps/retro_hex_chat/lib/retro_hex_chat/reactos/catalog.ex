defmodule RetroHexChat.Reactos.Catalog do
  @moduledoc """
  What is on ReactOS, for people who have never used it: every
  program with what it is, how to open it, its keys, how to close it and its
  licence, grouped as the ReactOS window and public page show them. Only what
  ships in ReactOS itself: nothing is added to the system.

  The programs are the ones `retro-wasm-builder` photographed on the running machine
  (`priv/reactos/programs.json`, `scripts/reactos_shots.mjs`); a test here
  keeps the two lists the same. Each category's texts live in its own module
  under `RetroHexChat.Reactos.Content`, in the `reactos` gettext domain.
  """

  alias RetroHexChat.Reactos.Content

  @type category :: :games | :accessories | :system | :screensavers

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
      system: Content.System,
      screensavers: Content.Screensavers
    ]
end
