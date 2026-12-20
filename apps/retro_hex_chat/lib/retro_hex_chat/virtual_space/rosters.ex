defmodule RetroHexChat.VirtualSpace.Rosters do
  @moduledoc """
  Who is inside each running space room, kept where anyone can read it without
  asking the room.

  The antechamber, a space's card in the chat and a shared link to a space all
  say who is inside. Each asking the space and every room behind its gates was
  a call per room per reader. A room publishes its list here whenever it
  changes — the same moment it tells the roster topic — and readers read the
  table, checking first that the room is still running.
  """

  use GenServer

  @table :space_rosters

  @spec start_link(keyword()) :: GenServer.on_start()
  def start_link(opts \\ []), do: GenServer.start_link(__MODULE__, opts, name: __MODULE__)

  @doc "Publishes who is inside `space_id`."
  @spec put(String.t(), [String.t()]) :: :ok
  def put(space_id, nicknames) do
    :ets.insert(@table, {space_id, nicknames})
    :ok
  end

  @doc "Who `space_id` last said was inside, or `:none`."
  @spec get(String.t()) :: {:ok, [String.t()]} | :none
  def get(space_id) do
    case :ets.lookup(@table, space_id) do
      [{_id, nicknames}] -> {:ok, nicknames}
      [] -> :none
    end
  rescue
    # No table: the application is not running here (a script, a release
    # command), so no process has published anything.
    ArgumentError -> :none
  end

  @doc "Forgets a room that is stopping."
  @spec delete(String.t()) :: :ok
  def delete(space_id) do
    :ets.delete(@table, space_id)
    :ok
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
