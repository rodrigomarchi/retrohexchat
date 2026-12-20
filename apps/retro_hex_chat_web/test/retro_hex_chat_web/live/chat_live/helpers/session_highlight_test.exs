defmodule RetroHexChatWeb.ChatLive.Helpers.SessionHighlightTest do
  @moduledoc """
  A line that arrives with its facts is checked against the text those facts
  carry, rendered once where it was sent; any other line is read here.
  """
  use ExUnit.Case, async: true

  @moduletag :unit

  alias RetroHexChat.Accounts.Session
  alias RetroHexChatWeb.ChatLive.Helpers.Session, as: SessionHelpers

  defp session, do: Session.new("Reader")

  test "a line with facts is checked against the text they carry" do
    payload = %{
      type: :message,
      author: "Alice",
      content: "nothing to see",
      content_format: "irc",
      facts: %{highlight_text: "hello Reader"}
    }

    assert %{highlighted: true} = SessionHelpers.maybe_highlight(payload, session())
  end

  test "a line without them is read from its content" do
    payload = %{type: :message, author: "Alice", content: "hello Reader", content_format: "irc"}

    assert %{highlighted: true} = SessionHelpers.maybe_highlight(payload, session())

    refute Map.has_key?(
             SessionHelpers.maybe_highlight(%{payload | content: "hi"}, session()),
             :highlighted
           )
  end
end
