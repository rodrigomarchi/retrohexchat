defmodule RetroHexChat.ShareLinks.Memo do
  @moduledoc """
  A card described once per event, for every reader of it.

  When a room a card names changes — a conference gains somebody, a seat is
  taken, a space fills — every screen showing that card hears the same news at
  the same moment and redraws it. Each one describing it again is the same
  database read and the same room lookups, once per reader. The first reader
  describes it here under the event's identity, and the others read that.

  Entries are only good for the event they were made for, so they are swept a
  minute later.
  """

  use GenServer

  require Logger

  @table :share_link_memo
  @sweep_every :timer.seconds(30)
  @keep_for_seconds 60

  @spec start_link(keyword()) :: GenServer.on_start()
  def start_link(opts \\ []), do: GenServer.start_link(__MODULE__, opts, name: __MODULE__)

  @doc """
  The descriptions of `slugs` for the event `key`: those already made for it
  are read, the rest made with `describe` and kept.
  """
  @spec fetch([String.t()], term(), ([String.t()] -> %{String.t() => map()})) ::
          %{String.t() => map()}
  def fetch(slugs, key, describe) do
    case read(slugs, key) do
      {known, []} ->
        known

      {known, missing} ->
        case GenServer.call(__MODULE__, {:fill, slugs, key, describe}, 15_000) do
          {:ok, made} -> Map.merge(known, made)
          # Could not be described here; the reader describes its own, as it
          # did before there was a memo.
          {:error, _reason} -> Map.merge(known, describe.(missing))
        end
    end
  end

  defp read(slugs, key) do
    Enum.reduce(slugs, {%{}, []}, fn slug, {known, missing} ->
      case :ets.lookup(@table, {key, slug}) do
        [{_id, card, _at}] -> {Map.put(known, slug, card), missing}
        [] -> {known, [slug | missing]}
      end
    end)
  end

  # Readers of the same news arrive together and all find it missing; the
  # description is made here, one reader after another, so only the first of
  # them makes it and the rest find it made.
  @impl true
  def handle_call({:fill, slugs, key, describe}, _from, state) do
    {known, missing} = read(slugs, key)
    {:reply, fill(known, missing, key, describe), state}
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

    schedule_sweep()
    {:ok, %{}}
  end

  @impl true
  def handle_info(:sweep, state) do
    cutoff = System.os_time(:second) - @keep_for_seconds
    :ets.select_delete(@table, [{{:_, :_, :"$1"}, [{:<, :"$1", cutoff}], [true]}])
    schedule_sweep()
    {:noreply, state}
  end

  # A description that fails here — the database away, a room gone mid-call —
  # must not take the memo and every reader down with it: it is logged and the
  # reader describes the card itself.
  defp fill(known, [], _key, _describe), do: {:ok, known}

  defp fill(known, missing, key, describe) do
    made = describe.(missing)
    now = System.os_time(:second)
    Enum.each(made, fn {slug, card} -> :ets.insert(@table, {{key, slug}, card, now}) end)
    {:ok, Map.merge(known, made)}
  rescue
    error ->
      Logger.warning("share cards not memoised: #{Exception.message(error)}")
      {:error, error}
  end

  defp schedule_sweep, do: Process.send_after(self(), :sweep, @sweep_every)
end
