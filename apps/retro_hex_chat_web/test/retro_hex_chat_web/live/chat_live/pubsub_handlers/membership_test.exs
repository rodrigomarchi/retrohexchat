defmodule RetroHexChatWeb.ChatLive.PubsubHandlers.MembershipTest do
  @moduledoc """
  A visitor arriving in a room a member has open.

  The channel announces a visitor's arrival on its topic so the room's bots can
  greet them, and every member's screen is on that topic too. The screen has
  nothing to do with the announcement — it draws the visitor from the
  `:watchers_changed` sent alongside — but it has to say so: unclaimed, the
  message fell to the desktop's catch-all, which logged one warning per screen
  for every visitor who opened the room.
  """
  use RetroHexChatWeb.LiveViewCase, async: false

  @moduletag :liveview

  import ExUnit.CaptureLog

  require Logger

  alias RetroHexChat.Channels.Server
  alias RetroHexChat.DataCase
  alias RetroHexChatWeb.ChatLive.PubsubHandlers.Membership

  setup do
    DataCase.keep_lobby_open()

    previous = Logger.level()
    Logger.configure(level: :warning)
    on_exit(fn -> Logger.configure(level: previous) end)
    :ok
  end

  test "the handler claims the arrival" do
    assert {:halt, :socket} =
             Membership.handle_info(
               {:visitor_arrived, %{channel: "#x", nickname: "Guest1"}},
               :socket
             )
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
    assert guest in Map.get(:sys.get_state(member.pid).socket.assigns.channel_guests, channel, [])
  end
end
