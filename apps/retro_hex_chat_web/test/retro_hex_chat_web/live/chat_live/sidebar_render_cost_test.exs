defmodule RetroHexChatWeb.ChatLive.SidebarRenderCostTest do
  @moduledoc """
  What a change to one room costs the sidebar.

  The sidebar lists every room a person has open. A visitor arriving in one
  of them, or a line said in one, changes that room's row — its count, its
  unread mark, its place in the order — and only that row is drawn again:
  on a busy server those changes reach every screen many times a second.
  """
  use RetroHexChatWeb.LiveViewCase, async: false

  @moduletag :liveview

  alias RetroHexChat.Channels.Server
  alias RetroHexChat.Chat.Service
  alias RetroHexChat.DataCase
  alias RetroHexChatWeb.ChatLive.Components.Composer
  alias RetroHexChatWeb.ChatLive.Components.UserContextMenus
  alias RetroHexChatWeb.ChatLive.SpaceReadModel
  alias RetroHexChatWeb.Components.UI.Conversations

  setup do
    DataCase.keep_lobby_open()
    :ok
  end

  defp join(view, channel) do
    view
    |> element(~s([data-testid="chat-input-form"]))
    |> render_submit(%{"input" => "/join #{channel}"})

    render(view)
  end

  defp settle(view) do
    _ = :sys.get_state(view.pid)
    _ = :sys.get_state(view.pid)
    render(view)
  end

  # How many channel rows the screen draws while `fun` runs.
  defp rows_drawn(view, fun) do
    :erlang.trace_pattern({Conversations, :channel_item, 1}, true, [:local])
    :erlang.trace(view.pid, true, [:call])

    try do
      fun.()
      settle(view)
    after
      :erlang.trace(view.pid, false, [:call])
      :erlang.trace_pattern({Conversations, :channel_item, 1}, false, [:local])
    end

    Stream.repeatedly(fn ->
      receive do
        {:trace, _pid, :call, {Conversations, :channel_item, _args}} -> 1
      after
        0 -> nil
      end
    end)
    |> Enum.take_while(&(&1 != nil))
    |> length()
  end

  setup %{conn: conn} do
    {:ok, view, _html} = conn |> chat_conn("Side#{uid()}") |> live("/")
    rooms = for i <- 1..4, do: "#side#{i}-#{uid()}"
    Enum.each(rooms, &join(view, &1))
    settle(view)
    %{view: view, rooms: rooms}
  end

  test "every open room has a row", %{view: view, rooms: rooms} do
    html = render(view)
    for room <- rooms, do: assert(html =~ room)
  end

  test "a visitor arriving in one room draws that room's row alone", %{view: view, rooms: rooms} do
    [room | _] = rooms

    drawn =
      rows_drawn(view, fn ->
        send(view.pid, {:visitor_arrived, %{channel: room, nickname: "Guest#{uid()}"}})
      end)

    assert drawn == 1
  end

  test "a line in a room behind the active one draws that room's row alone",
       %{view: view, rooms: rooms} do
    room = Enum.at(rooms, 1)
    author = "Talk#{uid()}"
    {:ok, _} = Server.join(room, author)

    drawn =
      rows_drawn(view, fn -> {:ok, _} = Service.send_message(room, author, "hi", "message") end)

    assert drawn == 1
  end

  test "nothing that touches no room draws a row", %{view: view} do
    assert rows_drawn(view, fn ->
             send(view.pid, {:visitor_arrived, %{channel: "#nowhere", nickname: "Guest1"}})
           end) ==
             0
  end

  # The composer draws nothing of the roster: names to complete are handed to
  # it when somebody completes one, and the flags it draws come with what it
  # draws them on.
  test "somebody joining the room on screen leaves the composer and the menus alone",
       %{view: view} do
    room = Server.default_channel()
    render_click(view, "switch_channel", %{"channel" => room})
    settle(view)

    :erlang.trace_pattern({Composer, :update, 2}, true, [:local])
    :erlang.trace_pattern({UserContextMenus, :update, 2}, true, [:local])
    :erlang.trace(view.pid, true, [:call])

    try do
      {:ok, _} = Server.join(room, "Joiner#{uid()}")
      settle(view)
    after
      :erlang.trace(view.pid, false, [:call])
      :erlang.trace_pattern({Composer, :update, 2}, false, [:local])
      :erlang.trace_pattern({UserContextMenus, :update, 2}, false, [:local])
    end

    refute_received {:trace, _pid, :call, {Composer, :update, _args}}
    refute_received {:trace, _pid, :call, {UserContextMenus, :update, _args}}
    assert render(view) =~ "Joiner"
  end

  # The tab bar's Space and P2P entries are worked out from the session alone:
  # a room's arrivals do not work them out again.
  test "somebody joining the room on screen does not look up its Space again", %{view: view} do
    room = Server.default_channel()
    render_click(view, "switch_channel", %{"channel" => room})
    settle(view)

    :erlang.trace_pattern({SpaceReadModel, :conversation_space, 2}, true, [:local])
    :erlang.trace(view.pid, true, [:call])

    try do
      {:ok, _} = Server.join(room, "Joiner#{uid()}")
      settle(view)
    after
      :erlang.trace(view.pid, false, [:call])
      :erlang.trace_pattern({SpaceReadModel, :conversation_space, 2}, false, [:local])
    end

    refute_received {:trace, _pid, :call, {SpaceReadModel, :conversation_space, _args}}
  end
end
