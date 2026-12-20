defmodule RetroHexChatWeb.RenderedContent do
  @moduledoc """
  A line's text drawn as HTML, and read as plain text, kept for the node.

  What a line looks like depends on the line alone — its content, its format,
  whether the reader strips formatting — and on the server's own emoji. A line
  said in a room reaches every screen in it, and each used to draw it again: a
  Markdown line cost a few hundred microseconds per reader. Here the first
  screen draws it and the rest read what it drew.

  Keys are the inputs themselves, so a hit is never another line's drawing; the
  server's emoji generation is part of the key, so a new emoji is drawn as soon
  as it exists. Screens asking at the same moment for a line not drawn yet
  share one drawing (`RetroHexChat.Flight`). The table is bounded: past `@max_entries` it starts over. If the
  table is not there — a node still booting — every call draws for itself.
  """

  use GenServer

  alias RetroHexChat.Flight

  @table :rendered_content
  @max_entries 20_000

  @spec start_link(keyword()) :: GenServer.on_start()
  def start_link(opts \\ []), do: GenServer.start_link(__MODULE__, opts, name: __MODULE__)

  @doc "The value `draw` makes for `key`, drawn by the first caller and kept."
  @spec fetch(term(), (-> value)) :: value when value: term()
  def fetch(key, draw) do
    case :ets.lookup(@table, key) do
      [{^key, value}] -> value
      # Every screen in the room gets the line at the same moment and finds
      # nothing kept yet: the first one draws, the others wait for its drawing.
      [] -> Flight.run({__MODULE__, key}, fn -> keep(key, draw.()) end)
    end
  rescue
    ArgumentError -> draw.()
  end

  defp keep(key, value) do
    if :ets.info(@table, :size) >= @max_entries, do: :ets.delete_all_objects(@table)
    :ets.insert(@table, {key, value})
    value
  end

  @doc "Forgets everything drawn."
  @spec clear() :: :ok
  def clear do
    :ets.delete_all_objects(@table)
    :ok
  rescue
    ArgumentError -> :ok
  end

  @impl true
  def init(_opts) do
    :ets.new(@table, [
      :named_table,
      :public,
      :set,
      read_concurrency: true,
      write_concurrency: true
    ])

    {:ok, %{}}
  end
end
