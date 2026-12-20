defmodule RetroHexChatWeb.ChatLive.Components.NicklistTest do
  use RetroHexChatWeb.ConnCase, async: true

  import Phoenix.LiveViewTest

  alias Phoenix.LiveView.LiveStream
  alias RetroHexChatWeb.ChatLive.Components.Nicklist

  @moduletag :unit

  @users [
    %{nickname: "alice", role: :operator, away: false, muted: false},
    %{nickname: "Bob", role: :regular, away: true, muted: false}
  ]

  @semantic_users [
    %{nickname: "Zed", role: :regular, away: false, muted: true},
    %{nickname: "Alice", role: :owner, away: false, muted: false},
    %{nickname: "Marta", role: :operator, away: false, muted: false},
    %{nickname: "Vic", role: :voiced, away: true, muted: false},
    %{nickname: "Bob", role: :regular, away: false, muted: false}
  ]

  test "dom_id/1 keys rows by the normalized nick" do
    assert Nicklist.dom_id("Bob") == "nick-bob"
    assert Nicklist.dom_id("alice") == "nick-alice"
  end

  test "collapses when not visible and hides when unavailable" do
    collapsed = render_component(Nicklist, id: Nicklist.id(), visible: false)
    assert collapsed =~ "chat-sidebar-shell--collapsed"
    assert collapsed =~ ~s(data-testid="nicklist-rail")

    shown = render_component(Nicklist, id: Nicklist.id(), visible: true)
    assert shown =~ "chat-sidebar-shell--expanded"
    assert shown =~ ~s(title="Collapse user list")
    refute shown =~ ~s(data-testid="nicklist-rail")

    unavailable = render_component(Nicklist, id: Nicklist.id(), available: false, visible: true)
    assert unavailable =~ "hidden"
  end

  test "a reset action streams one row per user, keyed by nick" do
    html =
      render_component(Nicklist,
        id: Nicklist.id(),
        visible: true,
        nick_color_fn: fn _nick -> nil end,
        action: {:reset, @users}
      )

    assert html =~ ~s(id="nick-alice")
    assert html =~ ~s(id="nick-bob")
    assert html =~ ~s(id="nicklist-users-operator")
    assert html =~ ~s(id="nicklist-users-regular")
    assert html =~ ~s(data-nick="alice")
    assert html =~ ~s(data-nick="Bob")
    assert html =~ ~s(data-testid="nicklist-item-alice")
  end

  test "renders a semantic channel roster grouped by IRC role and status" do
    html =
      render_component(Nicklist,
        id: Nicklist.id(),
        visible: true,
        conversation_label: "#lobby",
        current_modes: "+nt",
        current_nick: "Alice",
        nick_color_fn: fn _nick -> nil end,
        action: {:reset, @semantic_users}
      )

    assert html =~ ~s(data-testid="nicklist-header")
    assert html =~ "#lobby"
    assert html =~ "+nt"
    assert html =~ ~s(data-testid="nicklist-online-count")
    assert html =~ ~s(data-testid="nicklist-away-count")
    assert html =~ ~s(data-testid="nicklist-muted-count")

    assert html =~ ~s(data-testid="nicklist-section-owner")
    assert html =~ ~s(data-testid="nicklist-section-operator")
    assert html =~ ~s(data-testid="nicklist-section-voiced")
    assert html =~ ~s(data-testid="nicklist-section-regular")

    assert html =~ ~r/data-testid="nicklist-section-owner".*data-nick="Alice"/s
    assert html =~ ~r/data-testid="nicklist-section-operator".*data-nick="Marta"/s
    assert html =~ ~r/data-testid="nicklist-section-voiced".*data-nick="Vic"/s
    assert html =~ ~r/data-testid="nicklist-section-regular".*data-nick="Bob"/s
    assert html =~ ~s(data-current="true")
    assert html =~ ~s(data-muted="true")
    assert html =~ ~s(data-status="away")
  end

  describe "a private conversation" do
    @participants [
      %{nickname: "Joe", role: :regular, away: false, muted: false, online: true, rank: 0},
      %{nickname: "Troll", role: :regular, away: false, muted: false, online: true, rank: 1}
    ]

    defp private_roster(users, overrides \\ []) do
      render_component(
        Nicklist,
        Keyword.merge(
          [
            id: Nicklist.id(),
            visible: true,
            conversation_kind: :private,
            conversation_label: "Joe",
            current_nick: "Troll",
            nick_color_fn: fn _nick -> nil end,
            action: {:reset, users}
          ],
          overrides
        )
      )
    end

    test "lists both people under one participants section, the peer first" do
      html = private_roster(@participants)

      assert html =~ "Participants"
      refute html =~ ~s(<span class="chat-nicklist-section__label">Users</span>)
      assert html =~ ~r/data-nick="Joe".*data-nick="Troll"/s
      assert html =~ ~s(data-testid="nicklist-item-Joe")
      assert html =~ ~s(data-current="true")
    end

    # Alphabetically "Joe" follows nothing and "Troll" would sort after it by
    # accident. Rank is what actually decides, so hand it the list backwards.
    test "the roster's rank decides the order, not the order it arrives in" do
      html = private_roster(Enum.reverse(@participants))

      assert html =~ ~r/data-nick="Joe".*data-nick="Troll"/s
    end

    test "a peer that outranks you alphabetically still comes first" do
      users = [
        %{nickname: "Zed", role: :regular, away: false, muted: false, online: true, rank: 0},
        %{nickname: "Ann", role: :regular, away: false, muted: false, online: true, rank: 1}
      ]

      html = private_roster(users, conversation_label: "Zed", current_nick: "Ann")

      assert html =~ ~r/data-nick="Zed".*data-nick="Ann"/s
    end

    # A channel member is present by being in the channel; the other person in a
    # query may simply not be connected, and the list has to say so.
    test "an unconnected peer reads as offline and is not counted online" do
      offline = [%{Enum.at(@participants, 0) | online: false} | tl(@participants)]

      html = private_roster(offline)

      assert html =~ ~r/data-testid="nicklist-item-Joe"[^>]*data-status="offline"/
      assert html =~ ~r/data-testid="nicklist-online-count">1</
    end

    test "a bot peer keeps its own section" do
      bot = [%{Enum.at(@participants, 0) | role: :bot} | tl(@participants)]

      html = private_roster(bot)

      assert html =~ ~s(data-testid="nicklist-section-bot")
      assert html =~ ~s(data-testid="nicklist-section-regular")
    end
  end

  # The conference marker reads the summary the chat already holds for the tab
  # badge and the card. It is on the row rather than around it because these
  # are stream items: a stream item is drawn when it is inserted, not when an
  # assign around it changes.
  describe "who is in the channel's call" do
    test "marks exactly the people the summary named" do
      html =
        render_component(Nicklist,
          id: Nicklist.id(),
          visible: true,
          nick_color_fn: fn _nick -> nil end,
          action: {:reset, @users},
          call_nicks: MapSet.new(["alice"])
        )

      assert html =~ ~s(data-testid="nicklist-in-call-alice")
      refute html =~ ~s(data-testid="nicklist-in-call-Bob")
    end

    test "nobody in the call means no marker anywhere" do
      html =
        render_component(Nicklist,
          id: Nicklist.id(),
          visible: true,
          nick_color_fn: fn _nick -> nil end,
          action: {:reset, @users}
        )

      refute html =~ "nicklist-in-call-"
      assert html =~ ~s(data-in-call="false")
    end

    # The summary spells a nickname however its owner typed it; the row is keyed
    # by the normalised form, and matching them by hand is how the marker comes
    # to be right for `bob` and wrong for `Bob`.
    test "matches however the summary spelled the nickname" do
      html =
        render_component(Nicklist,
          id: Nicklist.id(),
          visible: true,
          nick_color_fn: fn _nick -> nil end,
          action: {:reset, @users},
          call_nicks: MapSet.new(["bob"])
        )

      assert html =~ ~s(data-testid="nicklist-in-call-Bob")
    end
  end

  # What each change sends to the browser. A stream keeps the operations of
  # one update until the page renders it; `settle/1` stands in for that render,
  # so the next update's operations are read on their own.
  describe "a change streams only the rows it touches" do
    @room [
      %{nickname: "Alice", role: :operator, away: false, muted: false},
      %{nickname: "Bob", role: :regular, away: false, muted: false},
      %{nickname: "Carol", role: :regular, away: false, muted: false}
    ]

    defp shown(users) do
      socket = %Phoenix.LiveView.Socket{private: %{lifecycle: %Phoenix.LiveView.Lifecycle{}}}
      {:ok, socket} = Nicklist.mount(socket)
      {:ok, socket} = Nicklist.update(%{nick_color_fn: fn _ -> nil end}, socket)
      {:ok, socket} = Nicklist.update(%{action: {:reset, users}}, socket)
      settle(socket)
    end

    defp settle(socket) do
      streams =
        Map.new(socket.assigns.streams, fn
          {name, %LiveStream{} = stream} ->
            {name, LiveStream.prune(stream)}

          other ->
            other
        end)

      put_in(socket.assigns.streams, streams)
    end

    defp ops(socket, stream) do
      %{inserts: inserts, deletes: deletes, reset?: reset?} = socket.assigns.streams[stream]

      %{
        inserted: inserts |> Enum.map(&elem(&1, 0)) |> Enum.sort(),
        deleted: Enum.sort(deletes),
        reset: reset?
      }
    end

    defp untouched?(socket, stream),
      do: ops(socket, stream) == %{inserted: [], deleted: [], reset: false}

    test "a member joining sends that member's row alone" do
      {:ok, socket} =
        Nicklist.update(%{action: {:upsert, %{nickname: "Dave", role: :regular}}}, shown(@room))

      assert ops(socket, :regulars) == %{inserted: ["nick-dave"], deleted: [], reset: false}
      assert untouched?(socket, :operators)
    end

    test "a member leaving deletes that member's row alone" do
      {:ok, socket} = Nicklist.update(%{action: {:remove, "Bob"}}, shown(@room))

      assert ops(socket, :regulars) == %{inserted: [], deleted: ["nick-bob"], reset: false}
      assert untouched?(socket, :operators)
    end

    test "a role change moves one row between sections" do
      {:ok, socket} =
        Nicklist.update(%{action: {:upsert, %{nickname: "Alice", role: :regular}}}, shown(@room))

      assert ops(socket, :operators) == %{inserted: [], deleted: ["nick-alice"], reset: false}
      assert ops(socket, :regulars) == %{inserted: ["nick-alice"], deleted: [], reset: false}
    end

    test "going away replaces that one row, even when the whole list is handed over" do
      away = Enum.map(@room, &if(&1.nickname == "Bob", do: %{&1 | away: true}, else: &1))
      {:ok, socket} = Nicklist.update(%{action: {:reset, away}}, shown(@room))

      assert ops(socket, :regulars) == %{inserted: ["nick-bob"], deleted: [], reset: false}
      assert untouched?(socket, :operators)
    end

    test "the conference marker restyles only the rows whose marker changed" do
      {:ok, socket} = Nicklist.update(%{action: {:in_call, ["carol"]}}, shown(@room))

      assert ops(socket, :regulars) == %{inserted: ["nick-carol"], deleted: [], reset: false}
      assert untouched?(socket, :operators)
    end

    test "nothing changed sends nothing" do
      {:ok, socket} = Nicklist.update(%{action: {:reset, @room}}, shown(@room))

      assert untouched?(socket, :regulars)
      assert untouched?(socket, :operators)
    end

    test "another conversation is drawn whole" do
      other = [%{nickname: "Zed", role: :regular, away: false, muted: false}]
      {:ok, socket} = Nicklist.update(%{action: {:reset, other}}, shown(@room))

      assert ops(socket, :regulars) == %{inserted: ["nick-zed"], deleted: [], reset: true}
    end
  end

  # The visitors watching a room can be many more than anyone scrolls through:
  # like the members, at most 500 are rows, the first in name order, and the
  # count is all of them.
  describe "visitors past the rows a list draws" do
    defp guests(n), do: for(i <- 1..n, do: "Guest" <> String.pad_leading("#{i}", 4, "0"))

    defp with_guests(all) do
      {:ok, socket} = Nicklist.update(%{guests: all}, shown(@room))
      socket
    end

    test "a crowd draws 500 rows and counts everyone" do
      socket = with_guests(guests(600))

      assert socket.assigns.guest_count == 600
      assert length(ops(socket, :guest_rows).inserted) == 500
      assert "guest-guest0500" in ops(socket, :guest_rows).inserted
      refute "guest-guest0501" in ops(socket, :guest_rows).inserted
    end

    test "a drawn visitor leaving brings the next one in" do
      socket = settle(with_guests(guests(600)))
      {:ok, socket} = Nicklist.update(%{guests: List.delete(guests(600), "Guest0007")}, socket)

      assert ops(socket, :guest_rows) == %{
               inserted: ["guest-guest0501"],
               deleted: ["guest-guest0007"],
               reset: false
             }

      assert socket.assigns.guest_count == 599
    end

    test "a visitor arriving past the drawn rows only moves the count" do
      socket = settle(with_guests(guests(600)))
      {:ok, socket} = Nicklist.update(%{guests: guests(600) ++ ["Guest9999"]}, socket)

      assert untouched?(socket, :guest_rows)
      assert socket.assigns.guest_count == 601
    end
  end
end
