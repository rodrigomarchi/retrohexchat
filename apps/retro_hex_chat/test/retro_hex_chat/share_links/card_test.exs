defmodule RetroHexChat.ShareLinks.CardTest do
  @moduledoc """
  The room a shared link names, as of now.

  Two things are asserted here and nowhere else: that a link closed by hand
  outranks whatever the room is still doing, and that a match link dies by
  **success** — the seat it offered was taken, which is a different sentence
  from "expired" because it names something that worked.
  """
  use RetroHexChat.DataCase, async: true

  import RetroHexChat.Factory

  @moduletag :integration

  alias RetroHexChat.Channels.Server
  alias RetroHexChat.GroupCall.Schema.Participant
  alias RetroHexChat.GroupCall.Schema.Room
  alias RetroHexChat.Lobby
  alias RetroHexChat.Lobby.Queries
  alias RetroHexChat.Repo
  alias RetroHexChat.ShareLinks.Card
  alias RetroHexChat.ShareLinks.Schema.Link
  alias RetroHexChat.VirtualSpace.Queries, as: SpaceQueries

  describe "of/1 for a game" do
    test "a solo game is live as long as the catalogue has it" do
      assert %{state: :live, game_id: "hex_pong"} =
               Card.of(link("play", %{"game_id" => "hex_pong"}))
    end

    test "a game the catalogue does not have is over" do
      assert %{state: :ended, reason: :over} = Card.of(link("play", %{"game_id" => "nope"}))
    end
  end

  describe "of/1 for a match" do
    setup do
      creator = insert(:registered_nick)
      {:ok, session} = Lobby.create_open_session(creator.id)
      %{creator: creator, session: session}
    end

    test "an unclaimed seat is live and says there is one", %{session: session} do
      card = Card.of(link("play", %{"game_id" => "hex_pong", "session_token" => session.token}))

      assert card.state == :live
      assert card.count == 1
    end

    # Dying by success is the one ending that is not a failure, and the card
    # has to be able to say which it was.
    test "a seat somebody took is full, not expired", %{session: session} do
      claimer = insert(:registered_nick)
      # The conditional write is the claim; `Lobby.claim_open_session/2` also
      # starts the session's process, which cannot see this test's sandbox
      # connection. What the card reads is the row.
      {:ok, _claimed} = Queries.claim_open_session(session.token, claimer.id)

      card = Card.of(link("play", %{"game_id" => "hex_pong", "session_token" => session.token}))

      assert card.state == :ended
      assert card.reason == :full
    end

    # "Full" names something that worked. A seat nobody took before the window
    # closed is a room that ended like any other, and must not claim otherwise.
    test "a seat nobody took before the window closed is over, not full", %{session: session} do
      row = session.session
      after_window = DateTime.add(row.expires_at, 1, :second)
      {:ok, :expired} = Queries.expire_open_session(row, after_window)

      card = Card.of(link("play", %{"game_id" => "hex_pong", "session_token" => session.token}))

      assert card.state == :ended
      assert card.reason == :over
    end
  end

  describe "of/1 and a link closed by hand" do
    test "revoking outranks a room that is still running" do
      card = Card.of(%{link("play", %{"game_id" => "hex_pong"}) | revoked_at: DateTime.utc_now()})

      assert card.state == :ended
      assert card.reason == :revoked
    end

    test "an expiry in the past does the same" do
      past = DateTime.add(DateTime.utc_now(), -60, :second)
      card = Card.of(%{link("play", %{"game_id" => "hex_pong"}) | expires_at: past})

      assert card.state == :ended
      assert card.reason == :expired
    end

    test "an expiry in the future does not" do
      future = DateTime.add(DateTime.utc_now(), 3600, :second)
      card = Card.of(%{link("play", %{"game_id" => "hex_pong"}) | expires_at: future})

      assert card.state == :live
    end
  end

  describe "of/1 and a channel that may not be named" do
    # A channel nobody can reach is not nameable — silence is not permission —
    # so a card for a room in a channel with no process names nothing. That is
    # the safe direction, and it is the one a test can assert without standing
    # up a channel server.
    test "a call whose channel is unreachable carries no name" do
      card = Card.of(link("call", %{"room_token" => "nope", "channel_name" => "#secret"}))

      assert card.channel_name == nil
    end

    test "a space in an unreachable channel carries no name either" do
      card = Card.of(link("space", %{"space_id" => "#secret"}))

      assert card.channel_name == nil
    end
  end

  # What a card is for once the room is gone. The numbers are derived on read
  # rather than stored, because a stored count is a second source of truth about
  # a room and is wrong the moment somebody joins.
  describe "of/1 and the record a finished room keeps" do
    test "a conference says how long it ran and how many different people were in it" do
      # Both instants off one clock reading: two separate `minutes_ago/1` calls
      # are microseconds apart, and the duration lands a second short.
      activated_at = minutes_ago(30)
      closed_at = DateTime.add(activated_at, 25 * 60, :second)

      room =
        closed_room(
          activated_at: activated_at,
          closed_at: closed_at
        )

      # Four rows, three people: one of them dropped and came back, and a
      # conference is not busier for somebody's bad connection.
      for nick <- ~w(ana bob cleo ana), do: participant(room, nick)

      card = Card.of(link("call", %{"room_token" => room.token}))

      assert card.state == :ended
      assert card.metrics.duration_seconds == 25 * 60
      assert card.metrics.visitors == 3

      # How long it ran is not when it stopped: the line the card hangs under is
      # stamped with the room *opening*, so without this the record says an
      # afternoon passed and never says when.
      assert card.metrics.ended_at == closed_at
    end

    # A room nobody ever joined has no `activated_at`, and the honest measure of
    # it is how long it stood open waiting.
    test "a conference nobody entered is measured from when it opened" do
      room =
        closed_room(
          opened_at: minutes_ago(10),
          activated_at: nil,
          closed_at: minutes_ago(4)
        )

      card = Card.of(link("call", %{"room_token" => room.token}))

      assert card.metrics.duration_seconds == 6 * 60
      assert card.metrics.visitors == 0
    end

    # A number about a room that is still running is wrong the moment it is
    # read, and the two queries behind it are not worth paying for a card that
    # is about to change anyway.
    test "a running conference keeps no record yet" do
      room = closed_room(status: "open", closed_at: nil)
      participant(room, "ana")

      card = Card.of(link("call", %{"room_token" => room.token}))

      assert card.state == :live
      assert card.metrics == nil
    end

    test "a session says the time and does not count to two" do
      creator = insert(:registered_nick)
      {:ok, %{session: session}} = Lobby.create_open_session(creator.id)
      closed_at = minutes_ago(2)

      {:ok, _closed} =
        session
        |> Ecto.Changeset.change(%{
          status: "closed",
          closed_at: closed_at,
          duration_seconds: 615
        })
        |> Repo.update()

      card = Card.of(link("p2p", %{"session_token" => session.token}))

      assert card.state == :ended
      assert card.metrics.duration_seconds == 615
      assert card.metrics.visitors == nil
      assert card.metrics.ended_at == closed_at
    end

    # A place has no beginning to measure from. A duration here would be the age
    # of a catalogue entry wearing a session's clothes.
    test "a kind that never ends keeps no record" do
      card = Card.of(%{link("play", %{"game_id" => "hex_pong"}) | revoked_at: DateTime.utc_now()})

      assert card.state == :ended
      assert card.metrics == nil
    end

    test "a gathering says how long it lasted and how many people came" do
      opened_at = minutes_ago(20)
      closed_at = DateTime.add(opened_at, 900, :second)
      session = closed_gathering(opened_at: opened_at, closed_at: closed_at)
      :ok = SpaceQueries.record_arrival(session.id, "ana")
      :ok = SpaceQueries.record_arrival(session.id, "bob")
      :ok = SpaceQueries.record_arrival(session.id, "ana")

      card = Card.of(space_link(session))

      assert card.state == :ended
      assert card.metrics.duration_seconds == 900
      assert card.metrics.visitors == 2
      assert card.metrics.ended_at == closed_at
    end

    # The link died, not the room. There is no ending to name yet, and inventing
    # the moment somebody revoked an address as the moment a call finished would
    # be a card lying about the one fact it exists to carry.
    test "a link revoked over a room that is still running names no ending" do
      room = closed_room(status: "open", closed_at: nil)

      card =
        Card.of(%{link("call", %{"room_token" => room.token}) | revoked_at: DateTime.utc_now()})

      assert card.state == :ended
      assert card.reason == :revoked
      assert card.metrics.ended_at == nil
    end
  end

  # The address of a space is good forever; the gathering in it is not. A card
  # posted for one evening keeps describing that evening rather than borrowing
  # whatever is happening at the same address tonight.
  describe "of/1 for a space" do
    test "a link to the place says who is standing there, and never ends" do
      card = Card.of(link("space", %{"space_id" => "#nobody-here"}))

      assert card.state == :live
      assert card.count == 0
      assert card.participants == []
    end

    test "a gathering that is over stays over" do
      session = closed_gathering([])

      assert %{state: :ended, reason: :over} = Card.of(space_link(session))
    end

    test "a gathering still going is live" do
      {:ok, session} = SpaceQueries.insert_session(open_gathering_attrs([]))

      assert %{state: :live} = Card.of(space_link(session))
    end

    test "a session token naming nothing is over rather than an error" do
      card = Card.of(link("space", %{"space_id" => "#gone", "session_token" => "nope"}))

      assert %{state: :ended, reason: :over} = card
    end
  end

  defp open_gathering_attrs(overrides) do
    Enum.into(overrides, %{
      token: "space#{System.unique_integer([:positive])}",
      space_id: "#gather#{System.unique_integer([:positive])}",
      kind: "channel",
      status: "open",
      opened_by_nick: "ana",
      opened_at: minutes_ago(20)
    })
  end

  defp closed_gathering(overrides) do
    attrs =
      overrides
      |> open_gathering_attrs()
      |> Map.merge(%{
        status: "closed",
        closed_at: Enum.into(overrides, %{})[:closed_at] || minutes_ago(1),
        closed_reason: "emptied"
      })

    {:ok, session} = SpaceQueries.insert_session(attrs)
    session
  end

  defp space_link(session) do
    link("space", %{"space_id" => session.space_id, "session_token" => session.token})
  end

  defp closed_room(overrides) do
    creator = insert(:registered_nick)

    attrs =
      Enum.into(overrides, %{
        token: "room#{System.unique_integer([:positive])}",
        channel_name: "#metrics#{System.unique_integer([:positive])}",
        creator_id: creator.id,
        creator_nick: "ana",
        status: "closed",
        opened_at: minutes_ago(40),
        closed_at: minutes_ago(1)
      })

    Repo.insert!(struct(Room, attrs))
  end

  defp participant(room, nickname) do
    nick = insert(:registered_nick)

    Repo.insert!(%Participant{
      room_id: room.id,
      registered_nick_id: nick.id,
      nickname: nickname,
      normalized_nickname: String.downcase(nickname),
      status: "left",
      joined_at: minutes_ago(20),
      left_at: minutes_ago(6)
    })
  end

  defp minutes_ago(minutes) do
    DateTime.utc_now()
    |> DateTime.add(-minutes * 60, :second)
    |> DateTime.truncate(:microsecond)
  end

  defp link(kind, target) do
    %Link{
      slug: "abcdefghjk",
      kind: kind,
      target: target,
      creator_nick: "ana",
      revoked_at: nil,
      expires_at: nil
    }
  end

  # One read of the room answers whether it may be named, how many are in it
  # and its name; every reader of a busy room describes its card.
  describe "a channel's card" do
    test "reads the room once" do
      channel = "#card-#{System.unique_integer([:positive])}"
      {:ok, pid} = RetroHexChat.Channels.Supervisor.start_child(channel)

      on_exit(fn ->
        if Process.alive?(pid), do: RetroHexChat.Channels.Supervisor.stop_child(pid)
      end)

      {:ok, _} = Server.join(channel, "host")
      {:ok, _} = Server.join(channel, "guest")

      server = Server
      :erlang.trace_pattern({server, :get_state, 1}, true, [:local])
      on_exit(fn -> :erlang.trace_pattern({server, :get_state, 1}, false, [:local]) end)
      test = self()

      describer =
        spawn(fn ->
          receive do
            :go -> send(test, {:card, Card.of(link("channel", %{"channel" => channel}))})
          end
        end)

      :erlang.trace(describer, true, [:call])
      send(describer, :go)
      assert_receive {:card, card}

      assert %{state: :live, count: 2, channel_name: ^channel} = card
      assert_received {:trace, ^describer, :call, {^server, :get_state, _}}
      refute_received {:trace, ^describer, :call, {^server, :get_state, _}}
    end
  end
end
