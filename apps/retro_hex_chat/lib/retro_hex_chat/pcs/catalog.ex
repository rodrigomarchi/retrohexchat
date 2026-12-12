defmodule RetroHexChat.Pcs.Catalog do
  @moduledoc """
  What every PC's catalogue (`RetroHexChat.Dos.Catalog`,
  `RetroHexChat.Reactos.Catalog`) does with its categories: list them in
  order, list a category's programs (each tagged with its category) or all of
  them, and find one by its id.

      use RetroHexChat.Pcs.Catalog, categories: [games: Content.Games, ...]

  Each category is a module whose `programs/0` returns its programs in order.
  """

  defmacro __using__(opts) do
    quote bind_quoted: [categories: Keyword.fetch!(opts, :categories)] do
      @pc_categories categories

      @doc "The categories, in the order they are shown."
      @spec categories() :: [category()]
      def categories, do: Keyword.keys(@pc_categories)

      @doc "Every program, category by category."
      @spec programs() :: [program()]
      def programs, do: Enum.flat_map(categories(), &programs/1)

      @doc "The programs of one category, in the order they are shown."
      @spec programs(category()) :: [program()]
      def programs(category) do
        module = Keyword.fetch!(@pc_categories, category)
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
  end
end
