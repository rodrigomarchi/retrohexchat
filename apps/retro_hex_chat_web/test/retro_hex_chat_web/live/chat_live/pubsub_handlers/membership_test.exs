defmodule RetroHexChatWeb.ChatLive.PubsubHandlers.MembershipTest do
  @moduledoc """
  Visitors arriving in and leaving a room a member has open.

  The channel announces each visitor on its topic, one at a time — the room's
  bots greet the arrival, and every screen in the room adds or drops that one
  row. A burst of visitors must cost each screen one row per visitor, never the
  whole list redrawn and every flag asked again.
  """
  use RetroHexChatWeb.LiveViewCase, async: false

  @moduletag :liveview

  import ExUnit.CaptureLog

  require Logger

  alias RetroHexChat.Accounts.GuestNames
  alias RetroHexChat.Channels.Server
  alias RetroHexChat.Chat.Roster
  alias RetroHexChat.DataCase
  alias RetroHexChatWeb.ChatLive.Helpers.Channel, as: ChannelHelpers
  alias RetroHexChatWeb.ChatLive.PubsubHandlers.Membership

  setup do
    DataCase.keep_lobby_open()

    previous = Logger.level()
    Logger.configure(level: :warning)
    on_exit(fn -> Logger.configure(level: previous) end)
    :ok
  end

  test "a visitor opening the room is drawn on a member's screen and logs nothing",
       %{conn: conn} do
    channel = Server.default_channel()
    {:ok, member, _html} = conn |> chat_conn("Host#{uid()}") |> live("/")

    log =
      capture_log(fn ->
        {:ok, visitor, _html} = live(build_conn(), "/")
        guest = :sys.get_state(visitor.pid).socket.assigns.visitor_nick
        send(self(), {:guest, guest})

        # Both announcements are handled once this returns.
        _ = :sys.get_state(member.pid)
      end)

    assert_received {:guest, guest}
    refute log =~ "unhandled message"

    assert guest in ChannelHelpers.channel_guest_names(
             :sys.get_state(member.pid).socket.assigns.channel_guests,
             channel
           )
  end

  defp guest_of(view), do: :sys.get_state(view.pid).socket.assigns.visitor_nick

  test "a visitor leaving drops their row from a member's screen", %{conn: conn} do
    channel = Server.default_channel()
    {:ok, member, _html} = conn |> chat_conn("Host#{uid()}") |> live("/")
    {:ok, visitor, _html} = live(build_conn(), "/")
    guest = guest_of(visitor)

    assert render(member) =~ ~s(data-testid="nicklist-guest-#{guest}")

    :ok = Server.unwatch(channel, visitor.pid)

    refute render(member) =~ ~s(data-testid="nicklist-guest-#{guest}")

    refute guest in ChannelHelpers.channel_guest_names(
             :sys.get_state(member.pid).socket.assigns.channel_guests,
             channel
           )
  end

  test "a visitor arriving asks the guest registry about that visitor alone", %{conn: conn} do
    {:ok, member, _html} = conn |> chat_conn("Host#{uid()}") |> live("/")
    {:ok, _first, _html} = live(build_conn(), "/")
    _ = render(member)

    registry = Process.whereis(GuestNames)
    :erlang.trace(registry, true, [:receive])
    on_exit(fn -> if Process.alive?(registry), do: :erlang.trace(registry, false, [:receive]) end)

    {:ok, second, _html} = live(build_conn(), "/")
    newcomer = guest_of(second)
    assert render(member) =~ ~s(data-testid="nicklist-guest-#{newcomer}")
    :erlang.trace(registry, false, [:receive])

    member_pid = member.pid

    asked =
      for {:trace, _, :receive, {:"$gen_call", {^member_pid, _}, {:locales, names}}} <-
            drain_trace(),
          do: names

    assert asked == [[newcomer]]
  end

  defp drain_trace(acc \\ []) do
    receive do
      {:trace, _, :receive, _} = msg -> drain_trace([msg | acc])
    after
      100 -> Enum.reverse(acc)
    end
  end

  # A member row carries a portrait and a flag, each a lookup; it is built only
  # for the room on screen, which is the only list it could be drawn in.
  test "somebody joining a room in the background builds no row", %{conn: conn} do
    background = "#bg-#{uid()}"
    {:ok, member, _html} = conn |> chat_conn("Host#{uid()}") |> live("/")

    member
    |> element(~s([data-testid="chat-input-form"]))
    |> render_submit(%{"input" => "/join #{background}"})

    _ = :sys.get_state(member.pid)
    render_click(member, "switch_channel", %{"channel" => Server.default_channel()})

    :erlang.trace_pattern({Roster, :channel_member, 2}, true, [:local])
    :erlang.trace(member.pid, true, [:call])

    on_exit(fn -> :erlang.trace_pattern({Roster, :channel_member, 2}, false, [:local]) end)

    {:ok, _} = Server.join(background, "Late#{uid()}")
    _ = :sys.get_state(member.pid)
    refute_received {:trace, _, :call, {Roster, :channel_member, _}}

    {:ok, _} = Server.join(Server.default_channel(), "Near#{uid()}")
    _ = :sys.get_state(member.pid)
    assert_received {:trace, _, :call, {Roster, :channel_member, _}}

    :erlang.trace(member.pid, false, [:call])
  end

  # The new modes travel with the change; every screen in the room asking the
  # channel back for them would be one call per reader.
  test "a mode change updates the bar without asking the channel", %{conn: conn} do
    channel = "#modes-#{uid()}"
    nick = "Op#{uid()}"
    {:ok, member, _html} = conn |> chat_conn(nick) |> live("/")

    member
    |> element(~s([data-testid="chat-input-form"]))
    |> render_submit(%{"input" => "/join #{channel}"})

    _ = :sys.get_state(member.pid)

    :erlang.trace_pattern({Server, :get_state, 1}, true, [:local])
    :erlang.trace(member.pid, true, [:call])
    on_exit(fn -> :erlang.trace_pattern({Server, :get_state, 1}, false, [:local]) end)

    :ok = Server.set_mode(channel, nick, "+m")
    _ = :sys.get_state(member.pid)
    :erlang.trace(member.pid, false, [:call])

    assert :sys.get_state(member.pid).socket.assigns.current_modes =~ "m"
    refute_received {:trace, _, :call, {Server, :get_state, _}}
  end
end
