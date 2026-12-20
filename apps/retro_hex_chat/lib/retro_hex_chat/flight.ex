defmodule RetroHexChat.Flight do
  @moduledoc """
  Identical reads at the same moment, done once.

  When a crowd arrives together — hundreds of visitors opening the same room
  in the same seconds — each would read the same page of the same room. Here
  the first caller for a key reads it; whoever asks for the same key while
  that read is in flight waits for it and gets its answer. Nothing is kept
  once the read lands: the next caller reads afresh, so no answer is older
  than the read it shared.

  If the reader fails, each waiter reads for itself; if this process is not
  running, every caller does. Coalescing is switched off by
  `config :retro_hex_chat, :flight, false` — the test suite, whose concurrent
  tests each see their own database, sets it.
  """

  use GenServer

  @wait_ms 30_000

  @spec start_link(keyword()) :: GenServer.on_start()
  def start_link(opts \\ []), do: GenServer.start_link(__MODULE__, opts, name: __MODULE__)

  @doc "`read`'s answer for `key`, shared with every caller asking for `key` meanwhile."
  @spec run(term(), (-> value)) :: value when value: term()
  def run(key, read) do
    if Application.get_env(:retro_hex_chat, :flight, true), do: coalesce(key, read), else: read.()
  end

  defp coalesce(key, read) do
    case GenServer.call(__MODULE__, {:join, key}, @wait_ms) do
      :lead -> lead(key, read)
      {:ok, value} -> value
      :failed -> read.()
    end
  catch
    :exit, _not_answered -> read.()
  end

  defp lead(key, read) do
    value = read.()
    GenServer.cast(__MODULE__, {:done, key, {:ok, value}})
    value
  catch
    kind, reason ->
      GenServer.cast(__MODULE__, {:done, key, :failed})
      :erlang.raise(kind, reason, __STACKTRACE__)
  end

  @impl true
  def init(_opts), do: {:ok, %{flights: %{}, leaders: %{}}}

  @impl true
  def handle_call({:join, key}, {pid, _tag} = from, state) do
    case Map.fetch(state.flights, key) do
      {:ok, flight} ->
        {:noreply, put_in(state.flights[key], %{flight | waiters: [from | flight.waiters]})}

      :error ->
        ref = Process.monitor(pid)

        {:reply, :lead,
         %{
           state
           | flights: Map.put(state.flights, key, %{ref: ref, waiters: []}),
             leaders: Map.put(state.leaders, ref, key)
         }}
    end
  end

  @impl true
  def handle_cast({:done, key, answer}, state), do: {:noreply, land(state, key, answer)}

  # The reader went away without answering: its waiters read for themselves.
  @impl true
  def handle_info({:DOWN, ref, :process, _pid, _reason}, state) do
    case Map.fetch(state.leaders, ref) do
      {:ok, key} -> {:noreply, land(state, key, :failed)}
      :error -> {:noreply, state}
    end
  end

  defp land(state, key, answer) do
    case Map.pop(state.flights, key) do
      {nil, _flights} ->
        state

      {%{ref: ref, waiters: waiters}, flights} ->
        Process.demonitor(ref, [:flush])
        Enum.each(waiters, &GenServer.reply(&1, answer))
        %{state | flights: flights, leaders: Map.delete(state.leaders, ref)}
    end
  end
end
