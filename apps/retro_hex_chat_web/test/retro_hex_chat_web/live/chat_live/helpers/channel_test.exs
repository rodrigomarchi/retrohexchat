defmodule RetroHexChatWeb.ChatLive.Helpers.ChannelTest do
  @moduledoc """
  Joining a room this session already holds.

  The chat's own address names a channel — `/c/lobby` — and a reload of it
  mounts the desktop, which joins the default channel and then the one the
  address names. When the two are the same room, the second join used to
  subscribe the page to the room's topic a second time: every broadcast there
  then arrived twice, and somebody walking in was announced twice on every
  screen that had reloaded.
  """
  use RetroHexChatWeb.LiveViewCase, async: false

  @moduletag :liveview

  import ExUnit.CaptureLog

  require Logger

  alias RetroHexChat.Channels.Server
  alias RetroHexChat.Topics

  # The topic's subscriptions held by one process.
  defp subscriptions(pid, channel) do
    RetroHexChat.PubSub
    |> Registry.lookup(Topics.channel(channel))
    |> Enum.count(fn {subscriber, _value} -> subscriber == pid end)
  end

  defp path_of(channel), do: "/c/" <> String.trim_leading(channel, "#")

  # A join reaches the screen in two hops: the channel's broadcast, then the
  # `send_update` its handler queues for the message viewport. The first call
  # returns once the broadcasts are handled, which puts those updates ahead of
  # the ping `render/1` sends.
  defp settled_html(view) do
    _ = :sys.get_state(view.pid)
    render(view)
  end

  describe "opening the chat at the address of the default channel" do
    setup do
      previous = Logger.level()
      Logger.configure(level: :warning)
      on_exit(fn -> Logger.configure(level: previous) end)
      %{channel: Server.default_channel()}
    end

    test "listens to the room once, and is tracked there once", %{conn: conn, channel: channel} do
      nickname = "Twice#{uid()}"

      log =
        capture_log(fn ->
          {:ok, view, _html} = conn |> chat_conn(nickname) |> live(path_of(channel))
          send(self(), {:view, view})
        end)

      assert_received {:view, view}
      assert subscriptions(view.pid, channel) == 1
      refute log =~ "already tracked"
    end

    test "somebody walking in is announced once", %{conn: conn, channel: channel} do
      {:ok, view, _html} = conn |> chat_conn("Reader#{uid()}") |> live(path_of(channel))

      arriving = "Zephyr#{uid()}"
      {:ok, _arrival, _html} = build_conn() |> chat_conn(arriving) |> live("/")

      line = "#{arriving} has joined the channel"

      lines =
        view
        |> settled_html()
        |> Floki.parse_document!()
        |> Floki.find("#chat-message-stream > *")
        |> Enum.count(&(Floki.text(&1) =~ line))

      assert lines == 1
    end
  end

  # mIRC brings the window forward; answering "you are already in it" left the
  # room out of sight on a phone, whose tab bar shows only the room in focus.
  describe "/join of a room already joined" do
    test "brings it forward instead of joining again", %{conn: conn} do
      default = Server.default_channel()
      other = "#forward-#{uid()}"
      {:ok, view, _html} = conn |> chat_conn("Fwd#{uid()}") |> live("/")

      submit_command_sync(view, "/join #{other}")
      submit_command_sync(view, "/join #{default}")

      session = :sys.get_state(view.pid).socket.assigns.session
      assert session.active_channel == default
      assert subscriptions(view.pid, default) == 1
      assert subscriptions(view.pid, other) == 1
    end
  end
end
