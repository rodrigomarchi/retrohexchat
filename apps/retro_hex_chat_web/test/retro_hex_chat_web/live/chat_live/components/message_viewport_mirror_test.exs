defmodule RetroHexChatWeb.ChatLive.Components.MessageViewportMirrorTest do
  @moduledoc """
  The viewport's mirror of the rows on screen, kept step by step as lines
  arrive: the rows, the index of their ids and the Spaces their cards point
  at stay what the rows say, the tail's pruning included.
  """
  use ExUnit.Case, async: false

  @moduletag :unit

  alias Ecto.Adapters.SQL.Sandbox
  alias RetroHexChatWeb.ChatLive.Components.MessageViewport
  alias RetroHexChatWeb.ChatLive.StreamItem

  setup do
    :ok = Sandbox.checkout(RetroHexChat.Repo)
    :ok
  end

  @facts %{avatars: %{}, locales: %{}, cards?: false, root: nil, highlight_text: ""}

  defp line(id, extra \\ %{}) do
    %{
      id: id,
      author: "A#{rem(id, 3)}",
      content: "line #{id}",
      inserted_at: DateTime.utc_now(),
      type: :normal,
      content_format: "irc",
      facts: @facts
    }
    |> StreamItem.from_message_like()
    |> Map.merge(extra)
  end

  defp space_line(id, space_id),
    do: line(id, %{share_card: %{kind: "space", target: %{"space_id" => space_id}}})

  defp viewport do
    socket = %Phoenix.LiveView.Socket{
      assigns: %{__changed__: %{}},
      private: %{lifecycle: %Phoenix.LiveView.Lifecycle{}, live_temp: %{}}
    }

    {:ok, socket} = MessageViewport.mount(socket)
    {:ok, socket} = MessageViewport.update(%{action: {:reset, []}}, socket)
    socket
  end

  defp insert(socket, msg) do
    {:ok, socket} = MessageViewport.update(%{action: {:insert, msg}}, socket)
    socket
  end

  defp consistent!(socket) do
    rendered = socket.assigns.rendered
    assert socket.assigns.rendered_ids == MapSet.new(rendered, & &1.id)

    spaces =
      for %{share_card: %{kind: "space", target: %{"space_id" => id}}} <- rendered,
          into: MapSet.new(),
          do: id

    assert (socket.assigns[:share_card_spaces] || MapSet.new()) == spaces
  end

  test "past the tail's length, the oldest rows leave the mirror and its index" do
    socket = Enum.reduce(1..200, viewport(), &insert(&2, line(&1)))

    consistent!(socket)
    assert length(socket.assigns.rendered) < 200
    assert List.last(socket.assigns.rendered).id == 200
    refute MapSet.member?(socket.assigns.rendered_ids, 1)
  end

  test "a Space card is counted as it arrives and forgotten as it leaves the top" do
    socket = viewport() |> insert(space_line(1, "sp-1"))
    assert socket.assigns.share_card_spaces == MapSet.new(["sp-1"])
    consistent!(socket)

    socket = Enum.reduce(2..200, socket, &insert(&2, line(&1)))
    consistent!(socket)
    assert socket.assigns.share_card_spaces == MapSet.new()
  end

  test "a line already on screen is redrawn in place, not added again" do
    socket = viewport() |> insert(line(1)) |> insert(line(2))
    socket = insert(socket, %{line(1) | content: "edited"})

    consistent!(socket)
    assert Enum.map(socket.assigns.rendered, & &1.id) == [1, 2]
  end

  # Every screen a visitor opens gets a greeting and the server's notices of
  # its own; their author is never drawn with a flag or a portrait.
  test "a line of narration asks the database nothing about its author" do
    test = self()
    handler = "narration-#{System.unique_integer([:positive])}"

    :telemetry.attach(
      handler,
      [:retro_hex_chat, :repo, :query],
      fn _e, _m, metadata, _c -> send(test, {:query, metadata.query}) end,
      nil
    )

    on_exit(fn -> :telemetry.detach(handler) end)
    socket = viewport()

    for type <- [:system, :service, :visitor_greeting, :inline_help] do
      # Lines a screen writes for itself are numbered apart from the stored ones.
      row = %{
        line(System.unique_integer([:positive]))
        | id: "sys-#{System.unique_integer([:positive])}",
          type: type,
          author: "Greeter"
      }

      _ = insert(socket, Map.delete(row, :facts))
    end

    refute_received {:query, _sql}
  end
end
