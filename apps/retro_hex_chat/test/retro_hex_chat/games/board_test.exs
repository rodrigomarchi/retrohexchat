defmodule RetroHexChat.Games.BoardTest do
  @moduledoc """
  Who is playing what, worked out once for every screen.
  """
  use RetroHexChat.DataCase, async: false

  @moduletag :integration

  alias RetroHexChat.Games.{Activity, Board, Watchers}
  alias RetroHexChat.Topics

  defp playing(nickname, game_id) do
    test = self()

    pid =
      spawn(fn ->
        :ok = Activity.playing(nickname, game_id)
        send(test, :playing)
        receive do: (:stop -> :ok)
      end)

    assert_receive :playing
    on_exit(fn -> send(pid, :stop) end)
  end

  test "tells every screen who started playing, with the answer in hand" do
    Phoenix.PubSub.subscribe(RetroHexChat.PubSub, Topics.games_board())
    nick = "Brd#{System.unique_integer([:positive])}"

    playing(nick, "hex_pong")

    assert_receive {:games_board, board}, 3_000
    assert Enum.any?(Map.values(board.now), &(&1.nickname == nick))
    assert Board.current() == board
  end

  # The board runs for everybody and is restarted if it falls: it must not
  # depend on the database answering.
  test "works itself out without asking the database" do
    playing("Brd#{System.unique_integer([:positive])}", "hex_pong")
    board_pid = Process.whereis(Board)
    test = self()
    handler = "board-db-#{System.unique_integer([:positive])}"

    :telemetry.attach(
      handler,
      [:retro_hex_chat, :repo, :query],
      fn _event, _measurements, _metadata, _config ->
        if self() == board_pid, do: send(test, :queried)
      end,
      nil
    )

    on_exit(fn -> :telemetry.detach(handler) end)
    Board.refresh()
    :telemetry.detach(handler)

    refute_received :queried
  end

  describe "the watchers of a match, kept by their diffs" do
    test "a join already held is not counted twice" do
      keys = MapSet.new(["a", "b"])

      assert Watchers.apply_diff(keys, %{joins: %{"b" => %{}, "c" => %{}}, leaves: %{}}) ==
               MapSet.new(["a", "b", "c"])

      assert Watchers.apply_diff(keys, %{joins: %{}, leaves: %{"a" => %{}}}) == MapSet.new(["b"])
    end
  end
end
