defmodule RetroHexChatWeb.ChatLive.ChannelCentralRefreshTest do
  @moduledoc """
  What a room's comings and goings cost Channel Central.

  Open on a room, it shows who is there: somebody joining redraws that, and
  reads nothing of the room's registration, which a join does not change. A
  screen without the window — a visitor's — is told nothing at all.
  """
  use RetroHexChatWeb.LiveViewCase, async: false

  @moduletag :liveview

  alias RetroHexChat.Channels.Server
  alias RetroHexChat.DataCase
  alias RetroHexChat.Services.ChanServ
  alias RetroHexChatWeb.ChatLive.Components.ChannelCentralDialog

  setup do
    DataCase.keep_lobby_open()
    :ok
  end

  defp settle(view) do
    _ = :sys.get_state(view.pid)
    _ = :sys.get_state(view.pid)
    render(view)
  end

  test "a join redraws who is there without reading the registration", %{conn: conn} do
    channel = Server.default_channel()
    {:ok, view, _html} = conn |> chat_conn("Central#{uid()}") |> live("/")
    render_click(view, "open_channel_central", %{"cc_channel" => channel})
    settle(view)

    :erlang.trace_pattern({ChanServ, :registration_snapshot, :_}, true, [:local])
    :erlang.trace(view.pid, true, [:call])
    joiner = "Comer#{uid()}"

    try do
      {:ok, _} = Server.join(channel, joiner)
      settle(view)
    after
      :erlang.trace(view.pid, false, [:call])
      :erlang.trace_pattern({ChanServ, :registration_snapshot, :_}, false, [:local])
    end

    refute_received {:trace, _pid, :call, {ChanServ, :registration_snapshot, _args}}

    state = :sys.get_state(view.pid)
    assert state.socket.assigns.conversation_members |> Enum.any?(&(&1.nickname == joiner))
  end

  test "a screen without the window is told nothing" do
    socket = %Phoenix.LiveView.Socket{
      assigns: %{__changed__: %{}, hidden_windows: ["channel-central"]}
    }

    ChannelCentralDialog.refresh(socket, "#lobby", :members)
    refute_received {:phoenix, :send_update, _}

    shown = %Phoenix.LiveView.Socket{assigns: %{__changed__: %{}, hidden_windows: []}}
    ChannelCentralDialog.refresh(shown, "#lobby", :members)
    assert_received {:phoenix, :send_update, _}
  end
end
