defmodule RetroHexChat.Pdp11.Catalog do
  @moduledoc """
  What is on the PDP-11 (Unix V5 and 2.11BSD), for people who have never used
  it: every program with what it is, how to open it, its keys, how to close
  it and its licence, grouped as the PDP-11 window and public page show them.
  Only what is on the disks it boots: nothing is added to the system.

  The programs are the ones `retro-wasm-builder` photographed on the running machine
  (`priv/pdp11/programs.json`, `scripts/pdp11_shots.mjs`); a test
  here keeps the two lists the same. Each category's texts live in its own
  module under `RetroHexChat.Pdp11.Content`, in the `pdp11` gettext
  domain.
  """

  alias RetroHexChat.Pdp11.Content

  @type category :: :games | :tools

  @type program :: %{
          id: String.t(),
          system: String.t(),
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
      tools: Content.Tools
    ]
end
