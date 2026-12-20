defmodule RetroHexChat.Channels.Snapshots do
  @moduledoc """
  Each running channel's state as `Channels.Server.get_state/1` answers it,
  kept where anyone can read it without asking the channel.

  A channel process also writes every line said in it to the database, so a
  question put to it waits behind those writes; and every screen in a busy room
  asking it the same thing at once is a queue on one process. The channel
  publishes its state here whenever something a reader sees changed — its
  members, visitors, modes, topic, lists — and the readers read the table.

  The table is the hot copy, not the authority: a channel that is not running
  has no entry worth trusting, which is why readers check the registry first.
  """

  use GenServer

  @table :channel_snapshots

  @spec start_link(keyword()) :: GenServer.on_start()
  def start_link(opts \\ []), do: GenServer.start_link(__MODULE__, opts, name: __MODULE__)

  @doc "Publishes `snapshot` as the state of `channel_name`."
  @spec put(String.t(), map()) :: :ok
  def put(channel_name, snapshot) do
    :ets.insert(@table, {channel_name, snapshot})
    :ok
  end

  @doc "The last state `channel_name` published, or `:none`."
  @spec get(String.t()) :: {:ok, map()} | :none
  def get(channel_name) do
    case :ets.lookup(@table, channel_name) do
      [{_name, snapshot}] -> {:ok, snapshot}
      [] -> :none
    end
  rescue
    # No table: the application is not running here (a script, a release
    # command), so no process has published anything.
    ArgumentError -> :none
  end

  @doc "Forgets `channel_name`, whose process is stopping."
  @spec delete(String.t()) :: :ok
  def delete(channel_name) do
    :ets.delete(@table, channel_name)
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
