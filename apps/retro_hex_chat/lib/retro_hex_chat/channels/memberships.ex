defmodule RetroHexChat.Channels.Memberships do
  @moduledoc """
  Which channels each person is in, kept the other way round from the
  channels themselves.

  `/whois` and the hover card name somebody's channels. Finding them by asking
  every running channel for its members meant reading every channel's whole
  state to answer about one person. Each channel keeps its own rows here as
  its membership changes — only who arrived and who left — and the question is
  one lookup.
  """

  use GenServer

  alias RetroHexChat.Nickname

  @table :channel_memberships

  @spec start_link(keyword()) :: GenServer.on_start()
  def start_link(opts \\ []), do: GenServer.start_link(__MODULE__, opts, name: __MODULE__)

  @doc "The channels `nickname` is in, as their processes last said."
  @spec of(String.t()) :: [String.t()]
  def of(nickname) do
    @table |> :ets.lookup(Nickname.key(nickname)) |> Enum.map(fn {_key, channel} -> channel end)
  rescue
    # No table: the application is not running here (a script, a release
    # command), so no process has published anything.
    ArgumentError -> []
  end

  @doc """
  Brings `channel_name`'s rows from the member keys `before` to `now`: only
  the difference is written.
  """
  @spec change(String.t(), MapSet.t(String.t()), MapSet.t(String.t())) :: :ok
  def change(channel_name, before, now) do
    now |> MapSet.difference(before) |> Enum.each(&:ets.insert(@table, {&1, channel_name}))
    before |> MapSet.difference(now) |> Enum.each(&:ets.delete_object(@table, {&1, channel_name}))
    :ok
  end

  @doc "Forgets every row of a channel that is stopping."
  @spec forget(String.t()) :: :ok
  def forget(channel_name) do
    :ets.match_delete(@table, {:_, channel_name})
    :ok
  end

  @impl true
  def init(_opts) do
    :ets.new(@table, [
      :named_table,
      :public,
      :bag,
      read_concurrency: true,
      write_concurrency: true
    ])

    {:ok, %{}}
  end
end
