defmodule RetroHexChatWeb.ChatLive.Components.MessageViewportRestyleTest do
  @moduledoc """
  One person's colour changing redraws the rows that print their name — the
  lines they said and the lines answering them — and no other.
  """
  use ExUnit.Case, async: true

  @moduletag :unit

  alias RetroHexChatWeb.ChatLive.Components.MessageViewport

  defp row(id, author, reply_to_author \\ nil) do
    %{
      id: id,
      author: author,
      reply_to_author: reply_to_author,
      content: "line #{id}",
      type: :normal
    }
  end

  defp viewport(rows) do
    # A component's socket as the LiveView gives it: streams need its lifecycle.
    socket = %Phoenix.LiveView.Socket{
      assigns: %{__changed__: %{}},
      private: %{lifecycle: %Phoenix.LiveView.Lifecycle{}, live_temp: %{}}
    }

    {:ok, socket} = MessageViewport.mount(socket)
    %{socket | assigns: Map.put(socket.assigns, :rendered, rows)}
  end

  defp inserted(socket), do: Enum.map(socket.assigns.streams.chat_messages.inserts, &elem(&1, 0))

  test "the rows by the person and the rows answering them, in any case" do
    socket =
      viewport([row(1, "Bob"), row(2, "Ann"), row(3, "Ann", "bob"), row(4, "Cid", "Ann")])

    {:ok, socket} = MessageViewport.update(%{action: {:restyle_nick, "BOB"}}, socket)

    assert Enum.sort(inserted(socket)) == ["chat_messages-1", "chat_messages-3"]
  end

  test "nobody's rows, nothing drawn" do
    {:ok, socket} =
      MessageViewport.update(%{action: {:restyle_nick, "Zed"}}, viewport([row(1, "Bob")]))

    assert inserted(socket) == []
  end
end
