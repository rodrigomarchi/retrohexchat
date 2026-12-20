defmodule RetroHexChat.Games.Board do
  @moduledoc """
  Who is playing what, and which matches may be watched — worked out once for
  everybody.

  Every chat screen, visitors' included, shows who is in a match and the live
  matches with their audiences. Each of them reading presence on every change
  was a full read of the playing topic, plus one per live match for its
  watchers, times every screen. The board follows those topics itself, works
  the answer out once a moment after a change (`@settle_ms`), keeps it where
  anyone can read it (`current/0`) and tells the screens on
  `Topics.games_board/0` with the answer in hand.
  """

  use GenServer

  alias RetroHexChat.Accounts.NickLocales
  alias RetroHexChat.Games.Activity
  alias RetroHexChat.Games.Catalog
  alias RetroHexChat.Topics

  @table :games_board
  @settle_ms 1_000

  @type t :: %{
          now: %{String.t() => Activity.entry()},
          live_matches: [Activity.live_match()],
          locales: %{String.t() => String.t()}
        }

  @spec start_link(keyword()) :: GenServer.on_start()
  def start_link(opts \\ []), do: GenServer.start_link(__MODULE__, opts, name: __MODULE__)

  @doc "The board as last worked out."
  @spec current() :: t()
  def current do
    case :ets.lookup(@table, :board) do
      [{:board, board}] -> board
      [] -> empty()
    end
  rescue
    # No table: the application is not running here (a script, a release
    # command), so no process has published anything.
    ArgumentError -> empty()
  end

  @doc "The nicknames playing `base_id` or one of its modes, in order — `Activity.playing_in/1` from the board."
  @spec playing_in(t(), String.t()) :: [String.t()]
  def playing_in(board, base_id) do
    for(
      %{nickname: nickname, game_id: game_id} <- Map.values(board.now),
      Catalog.base_id(game_id) == base_id,
      do: nickname
    )
    |> Enum.sort()
  end

  @doc "The live matches of `base_id` and its modes — `Activity.live_matches/1` from the board."
  @spec live_matches(t(), :all | String.t()) :: [Activity.live_match()]
  def live_matches(board, :all), do: board.live_matches

  def live_matches(board, base_id),
    do: Enum.filter(board.live_matches, &(Catalog.base_id(&1.game_id) == base_id))

  @doc """
  Works the board out now rather than a moment after the last change, and
  returns it — for a caller that has just changed who plays and needs the
  answer at once.
  """
  @spec refresh() :: t()
  def refresh, do: GenServer.call(__MODULE__, :work_out)

  @impl true
  def handle_call(:work_out, _from, state) do
    state = work_out(state)
    {:reply, current(), state}
  end

  @impl true
  def init(_opts) do
    :ets.new(@table, [:named_table, :protected, :set, read_concurrency: true])
    Phoenix.PubSub.subscribe(RetroHexChat.PubSub, Topics.games_playing())
    {:ok, work_out(%{due: false, watched: MapSet.new()})}
  end

  # A diff on the playing topic or on a live match's watchers: worked out once,
  # a moment after the first of a burst.
  @impl true
  def handle_info(%Phoenix.Socket.Broadcast{event: "presence_diff"}, %{due: true} = state),
    do: {:noreply, state}

  def handle_info(%Phoenix.Socket.Broadcast{event: "presence_diff"}, state) do
    Process.send_after(self(), :work_out, @settle_ms)
    {:noreply, %{state | due: true}}
  end

  def handle_info(:work_out, state), do: {:noreply, work_out(%{state | due: false})}

  defp work_out(state) do
    now = Activity.now()
    matches = Activity.live_matches()

    nicks =
      matches
      |> Enum.flat_map(& &1.players)
      |> Enum.concat(Enum.map(Map.values(now), & &1.nickname))

    # Everybody in a match is connected, so presence knows their language; the
    # board never asks the database, which it could not survive losing.
    board = %{now: now, live_matches: matches, locales: NickLocales.live(nicks)}
    :ets.insert(@table, {:board, board})
    Phoenix.PubSub.broadcast(RetroHexChat.PubSub, Topics.games_board(), {:games_board, board})

    follow_watchers(state, MapSet.new(matches, & &1.token))
  end

  # The audience of each live match moves the board too.
  defp follow_watchers(state, tokens) do
    tokens
    |> MapSet.difference(state.watched)
    |> Enum.each(&Phoenix.PubSub.subscribe(RetroHexChat.PubSub, Topics.lobby_watchers(&1)))

    state.watched
    |> MapSet.difference(tokens)
    |> Enum.each(&Phoenix.PubSub.unsubscribe(RetroHexChat.PubSub, Topics.lobby_watchers(&1)))

    %{state | watched: tokens}
  end

  defp empty, do: %{now: %{}, live_matches: [], locales: %{}}
end
