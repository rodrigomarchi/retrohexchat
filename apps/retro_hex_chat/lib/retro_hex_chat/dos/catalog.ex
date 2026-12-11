defmodule RetroHexChat.Dos.Catalog do
  @moduledoc """
  What is on the DOS PC, for people who have never used DOS: every program
  with what it is, how to open it, its keys, how to quit it and its licence,
  grouped as the DOS Prompt's window and public page show them.

  The commands are the ones `retro-wasm-builder` proved on the real PC
  (`priv/dos/programs.json`, `make test.dos.programs`); a test here keeps the
  two lists the same. Each category's texts live in its own module under
  `RetroHexChat.Dos.Content`, in the `dos` gettext domain.

  A program may stand for a series (the Kroz games, Zork I to III): its
  `variants` are the other games of the series, each with its own command,
  shown on the same sheet.
  """

  alias RetroHexChat.Dos.Content

  @type category ::
          :action | :adventures | :puzzles | :desktops | :editors | :tools | :programming

  @type program :: %{
          optional(:variants) => [%{command: String.t(), name: String.t()}],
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

  @categories [
    action: Content.Action,
    adventures: Content.Adventures,
    puzzles: Content.Puzzles,
    desktops: Content.Desktops,
    editors: Content.Editors,
    tools: Content.Tools,
    programming: Content.Programming
  ]

  @doc "The categories, in the order they are shown."
  @spec categories() :: [category()]
  def categories, do: Keyword.keys(@categories)

  @doc "Every program, category by category."
  @spec programs() :: [program()]
  def programs, do: Enum.flat_map(categories(), &programs/1)

  @doc "The programs of one category, in the order they are shown."
  @spec programs(category()) :: [program()]
  def programs(category) do
    module = Keyword.fetch!(@categories, category)
    Enum.map(module.programs(), &Map.put(&1, :category, category))
  end

  @doc "A program by its id."
  @spec get(String.t()) :: {:ok, program()} | :error
  def get(id) do
    case Enum.find(programs(), &(&1.id == id)) do
      nil -> :error
      program -> {:ok, program}
    end
  end
end
