defmodule RetroHexChatWeb.ChatLive.Helpers.ChannelGuestsTest do
  @moduledoc """
  The visitors a screen keeps per channel: in name order, one per person
  however their name is cased, and the count beside the channel moved by
  each arrival and leaving.
  """
  use ExUnit.Case, async: true

  @moduletag :unit

  alias RetroHexChatWeb.ChatLive.Helpers.Channel, as: ChannelHelpers

  defp socket do
    %Phoenix.LiveView.Socket{
      assigns: %{
        __changed__: %{},
        channel_user_counts: %{"#lobby" => 3},
        channel_guests: %{},
        channel_locales: %{},
        channel_categories: %{}
      }
    }
  end

  defp names(socket),
    do: ChannelHelpers.channel_guest_names(socket.assigns.channel_guests, "#lobby")

  defp count(socket), do: socket.assigns.channel_user_counts["#lobby"]

  test "arrivals are kept in name order and counted" do
    socket =
      socket()
      |> ChannelHelpers.put_channel_state("#lobby", %{
        member_count: 1,
        guests: ["Guest30", "guest10"]
      })
      |> ChannelHelpers.add_channel_guest("#lobby", "Guest20")

    assert names(socket) == ["guest10", "Guest20", "Guest30"]
    assert count(socket) == 4
  end

  test "the same visitor arriving again, in any case, is one visitor" do
    socket =
      socket()
      |> ChannelHelpers.put_channel_state("#lobby", %{member_count: 0, guests: ["Guest1"]})
      |> ChannelHelpers.add_channel_guest("#lobby", "GUEST1")

    assert length(names(socket)) == 1
    assert count(socket) == 1
  end

  test "a leaving is matched however it is cased, and an unknown one changes nothing" do
    socket =
      socket()
      |> ChannelHelpers.put_channel_state("#lobby", %{
        member_count: 2,
        guests: ["Guest1", "Guest2"]
      })
      |> ChannelHelpers.remove_channel_guest("#lobby", "guest1")

    assert names(socket) == ["Guest2"]
    assert count(socket) == 3

    same = ChannelHelpers.remove_channel_guest(socket, "#lobby", "Guest404")
    assert names(same) == ["Guest2"]
    assert count(same) == 3

    assert ChannelHelpers.remove_channel_guest(socket, "#elsewhere", "Guest2") == socket
  end

  test "a channel nobody watches has no visitors" do
    assert ChannelHelpers.channel_guest_names(%{}, "#lobby") == []
    assert ChannelHelpers.channel_guest_names(%{}, nil) == []
  end
end
