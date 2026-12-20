defmodule RetroHexChat.Presence.Activity do
  @moduledoc """
  When each person last did something in the chat — what `/whois` and the
  hover card show as idle time.

  Kept apart from presence on purpose. A presence meta update is broadcast to
  everybody on the topic as a `presence_diff`, so recording activity there would
  send every reader of a channel one more message for each line anybody says.
  Here a line is one write to a public ETS table, and the time is read only by
  whoever asks.

  The table lives on the node (lost on restart, like presence itself), keyed by
  `Nickname.key/1`. Entries nobody touched for a day are dropped on a periodic
  sweep.
  """

  use GenServer

  alias RetroHexChat.Nickname

  @table :presence_activity
  @sweep_every :timer.hours(1)
  @keep_for_seconds 24 * 60 * 60

  @spec start_link(keyword()) :: GenServer.on_start()
  def start_link(opts \\ []), do: GenServer.start_link(__MODULE__, opts, name: __MODULE__)

  @doc "Records that `nickname` did something just now."
  @spec touch(String.t()) :: :ok
  def touch(nickname) when is_binary(nickname) do
    :ets.insert(@table, {Nickname.key(nickname), System.os_time(:second)})
    :ok
  end

  @doc "When `nickname` last did something, or nil if nothing was recorded."
  @spec last(String.t() | nil) :: DateTime.t() | nil
  def last(nickname) when is_binary(nickname) do
    case :ets.lookup(@table, Nickname.key(nickname)) do
      [{_key, at}] -> DateTime.from_unix!(at)
      [] -> nil
    end
  rescue
    # No table: the application is not running here (a script, a release
    # command), so no process has published anything.
    ArgumentError -> nil
  end

  def last(_nickname), do: nil

  @impl true
  def init(_opts) do
    :ets.new(@table, [
      :named_table,
      :public,
      :set,
      write_concurrency: true,
      read_concurrency: true
    ])

    schedule_sweep()
    {:ok, %{}}
  end

  @impl true
  def handle_info(:sweep, state) do
    cutoff = System.os_time(:second) - @keep_for_seconds
    :ets.select_delete(@table, [{{:_, :"$1"}, [{:<, :"$1", cutoff}], [true]}])
    schedule_sweep()
    {:noreply, state}
  end

  defp schedule_sweep, do: Process.send_after(self(), :sweep, @sweep_every)
end
