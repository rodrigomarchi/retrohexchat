defmodule RetroHexChatWeb.CallLive.PrejoinRosterTest do
  @moduledoc """
  The antechamber's roster follows the room's news.

  Every page at the door of a call hears each join and leave; the summary the
  news carries says who is in, so the page draws it without asking the room
  back — and a call that ended has nobody left in it.
  """
  use RetroHexChat.DataCase, async: true

  @moduletag :integration

  alias RetroHexChatWeb.CallLive.Events

  defp at_the_door(channel, roster \\ []) do
    %Phoenix.LiveView.Socket{
      assigns: %{
        __changed__: %{},
        group_call_prejoin: %{channel_name: channel},
        prejoin_roster: roster
      }
    }
  end

  # The channel has no room at all, so a roster read back from the room would
  # be empty: the names can only have come from the news.
  test "the roster is the one the news carried" do
    channel = "#door#{System.unique_integer([:positive])}"
    summary = %{room: %{channel_name: channel}, participants: [%{id: 1, nickname: "Ann"}]}

    assert Events.refresh_roster(at_the_door(channel), summary).assigns.prejoin_roster == ["Ann"]
  end

  test "a call that ended leaves nobody at the door" do
    socket = at_the_door("#door", ["Ann"])

    assert Events.refresh_roster(socket, :ended).assigns.prejoin_roster == []
  end

  test "a page that is not at a door is left alone" do
    socket = %Phoenix.LiveView.Socket{assigns: %{__changed__: %{}}}

    assert Events.refresh_roster(socket, %{participants: []}) == socket
  end
end
